"""Business rules: login, taking quizzes, grading, instructor actions."""
import re
from datetime import timedelta

from sqlalchemy import text

from db import add, engine, md, now, one, rows, to_dt

GRACE = timedelta(seconds=30)


class AppError(Exception):
    pass


def normalize(s):
    """Ignore capital letters, punctuation and extra spaces when comparing answers."""
    return " ".join(re.sub(r"[^\w\s]", " ", s.casefold()).split())


def login(role, email, password):
    table = "student" if role == "Student" else "instructor"
    u = one(f"SELECT * FROM {table} WHERE LOWER(email) = LOWER(:e)", e=email.strip())
    if not u or u["password"] != password:
        return None
    return {"role": role, "id": u[f"{table}_id"], "name": u["full_name"]}


# ---------- student ----------
def student_quizzes(sid):
    return rows("""SELECT q.*, c.course_name, c.course_code, a.attempt_id, a.status, a.score, a.result,
        (SELECT SUM(marks) FROM quiz_question x WHERE x.quiz_id = q.quiz_id) AS total
        FROM quiz q JOIN course c ON c.course_id = q.course_id
        LEFT JOIN quiz_attempt a ON a.quiz_id = q.quiz_id AND a.student_id = :s
        WHERE q.is_published = 1 AND q.course_id IN (SELECT course_id FROM enrollment WHERE student_id = :s)
        ORDER BY q.start_time, q.quiz_id""", s=sid)


def deadline(attempt_id):
    r = one("""SELECT a.started_at, q.duration_min, q.end_time FROM quiz_attempt a
        JOIN quiz q ON q.quiz_id = a.quiz_id WHERE a.attempt_id = :a""", a=attempt_id)
    return min(to_dt(r["started_at"]) + timedelta(minutes=r["duration_min"]), to_dt(r["end_time"]))


def start_attempt(sid, quiz_id):
    q = next((x for x in student_quizzes(sid) if x["quiz_id"] == quiz_id), None)
    if not q:
        raise AppError("This quiz is not available to you.")
    if q["attempt_id"]:
        raise AppError("You have already attempted this quiz.")
    if not to_dt(q["start_time"]) <= now() < to_dt(q["end_time"]):
        raise AppError("This quiz is not open right now.")
    if not q["total"]:
        raise AppError("This quiz has no questions yet.")
    with engine().begin() as c:
        return add(c, "quiz_attempt", quiz_id=quiz_id, student_id=sid, started_at=now(), status="Started")[0]


def quiz_paper(quiz_id):
    qs = rows("""SELECT q.question_id, q.question_text, t.type_name, x.marks FROM quiz_question x
        JOIN question q ON q.question_id = x.question_id JOIN question_type t ON t.type_id = q.type_id
        WHERE x.quiz_id = :q ORDER BY x.q_order""", q=quiz_id)
    for q in qs:
        q["options"] = rows("SELECT option_id, option_text FROM answer_option WHERE question_id = :q "
                            "ORDER BY option_id", q=q["question_id"])
    return qs


def submit(sid, attempt_id, answers):
    """answers: {question_id: option_id (choice questions) or str (short answer)}"""
    a = one("SELECT * FROM quiz_attempt WHERE attempt_id = :a AND student_id = :s", a=attempt_id, s=sid)
    if not a or a["status"] != "Started":
        return
    if now() > deadline(attempt_id) + GRACE:
        answers = {}
    paper = quiz_paper(a["quiz_id"])
    t = md.tables["quiz_attempt"]
    with engine().begin() as c:
        # claim the attempt first so a double click cannot grade it twice
        claimed = c.execute(t.update().where(t.c.attempt_id == attempt_id, t.c.status == "Started")
                            .values(status="Submitted", submitted_at=now())).rowcount
        if not claimed:
            return
        for q in paper:
            given = answers.get(q["question_id"])
            row = {"attempt_id": attempt_id, "question_id": q["question_id"]}
            if q["type_name"] == "Short Answer":
                # auto grading: compare with the accepted answers stored in answer_option
                txt = (given or "").strip()[:255]
                keys = c.execute(text("SELECT option_text FROM answer_option WHERE question_id = :q "
                                      "AND is_correct = 1"), {"q": q["question_id"]}).scalars()
                ok = normalize(txt) in {normalize(k) for k in keys}
                row.update(answer_text=txt or None)
            else:
                ok = c.execute(text("SELECT is_correct FROM answer_option WHERE option_id = :o "
                                    "AND question_id = :q"), {"o": given, "q": q["question_id"]}).scalar()
                row.update(option_id=given)
            row.update(is_correct=bool(ok), marks_awarded=q["marks"] if ok else 0)
            add(c, "student_answer", **row)
        _finalize(c, attempt_id)


def _finalize(c, attempt_id):
    """Total the marks, decide Pass/Fail and notify the student."""
    p = {"a": attempt_id}
    score = c.execute(text("SELECT COALESCE(SUM(marks_awarded), 0) FROM student_answer "
                           "WHERE attempt_id = :a"), p).scalar()
    info = c.execute(text("SELECT a.student_id, q.title, q.pass_mark FROM quiz_attempt a "
                          "JOIN quiz q ON q.quiz_id = a.quiz_id WHERE a.attempt_id = :a"), p).mappings().one()
    t = md.tables["quiz_attempt"]
    c.execute(t.update().where(t.c.attempt_id == attempt_id).values(
        score=score, status="Graded", result="Pass" if score >= info["pass_mark"] else "Fail"))
    add(c, "notification", student_id=info["student_id"], attempt_id=attempt_id,
        message=f"Your result for {info['title']} is available.", sent_at=now())


def close_expired(sid):
    for a in rows("SELECT attempt_id FROM quiz_attempt WHERE student_id = :s AND status = 'Started'", s=sid):
        if now() > deadline(a["attempt_id"]) + GRACE:
            submit(sid, a["attempt_id"], {})


def notifications(sid):
    return rows("SELECT * FROM notification WHERE student_id = :s ORDER BY notification_id DESC", s=sid)


def mark_read(sid):
    t = md.tables["notification"]
    with engine().begin() as c:
        c.execute(t.update().where(t.c.student_id == sid).values(is_read=True))


# ---------- instructor ----------
def courses(iid):
    return rows("""SELECT c.*, (SELECT COUNT(DISTINCT student_id) FROM enrollment e
        WHERE e.course_id = c.course_id) AS students,
        (SELECT COUNT(*) FROM question x WHERE x.course_id = c.course_id) AS questions,
        (SELECT COUNT(*) FROM quiz z WHERE z.course_id = c.course_id) AS quizzes
        FROM course c WHERE c.instructor_id = :i ORDER BY c.course_code""", i=iid)


def _own_course(iid, course_id):
    if course_id not in [c["course_id"] for c in courses(iid)]:
        raise AppError("This course is not yours.")


def bank(course_id):
    return rows("""SELECT q.question_id, q.question_text, t.type_name, q.difficulty, q.marks
        FROM question q JOIN question_type t ON t.type_id = q.type_id
        WHERE q.course_id = :c ORDER BY q.question_id""", c=course_id)


def add_question(iid, course_id, type_name, body, difficulty, marks, options, correct):
    _own_course(iid, course_id)
    if not body.strip():
        raise AppError("Write the question text.")
    if type_name == "True/False":
        options = ["True", "False"]
    elif type_name == "Short Answer":
        options = [o.strip() for o in options if normalize(o)]
        if not options:
            raise AppError("Write at least one accepted answer.")
        correct = None
    else:
        options = [o.strip() for o in options]
        if not all(options) or len({o.lower() for o in options}) != len(options):
            raise AppError("Fill in all the options, without repeats.")
    type_id = one("SELECT type_id FROM question_type WHERE type_name = :n", n=type_name)["type_id"]
    with engine().begin() as c:
        qid = add(c, "question", course_id=course_id, type_id=type_id, question_text=body.strip(),
                  difficulty=difficulty, marks=marks, created_by=iid)[0]
        for i, o in enumerate(options):
            add(c, "answer_option", question_id=qid, option_text=o, is_correct=correct is None or i == correct)


def create_quiz(iid, course_id, title, start, end, duration, pass_mark, publish, question_ids):
    _own_course(iid, course_id)
    marks = {q["question_id"]: q["marks"] for q in bank(course_id)}
    if not title.strip():
        raise AppError("Give the quiz a title.")
    if end <= start:
        raise AppError("The end time must be after the start time.")
    if not question_ids or any(q not in marks for q in question_ids):
        raise AppError("Choose at least one question from this course.")
    if pass_mark > sum(marks[q] for q in question_ids):
        raise AppError("The pass mark is higher than the quiz total.")
    with engine().begin() as c:
        quiz_id = add(c, "quiz", course_id=course_id, instructor_id=iid, title=title.strip(),
                      start_time=start, end_time=end, duration_min=duration,
                      pass_mark=pass_mark, is_published=publish)[0]
        for n, q in enumerate(question_ids, 1):
            add(c, "quiz_question", quiz_id=quiz_id, question_id=q, marks=marks[q], q_order=n)


def departments():
    return rows("SELECT dept_id, dept_name FROM department ORDER BY dept_id")


def all_students():
    return rows("SELECT student_id, full_name, email FROM student ORDER BY student_id")


def course_students(course_id):
    return rows("""SELECT s.student_id, s.full_name, s.email, s.phone, s.level_no FROM student s
        WHERE s.student_id IN (SELECT student_id FROM enrollment WHERE course_id = :c)
        ORDER BY s.student_id""", c=course_id)


def enroll(iid, course_id, student_id):
    _own_course(iid, course_id)
    if any(s["student_id"] == student_id for s in course_students(course_id)):
        raise AppError("This student is already in the course.")
    with engine().begin() as c:
        add(c, "enrollment", student_id=student_id, course_id=course_id, semester="Fall 2026")


def add_student(iid, course_id, name, email, password, phone, level, dept_id):
    _own_course(iid, course_id)
    name, email, phone = name.strip(), email.strip().lower(), phone.strip()
    if not name or not password:
        raise AppError("Name and password are required.")
    if not re.fullmatch(r"[^@\s]+@[^@\s]+\.[^@\s]+", email):
        raise AppError("Write a valid email.")
    if phone and not re.fullmatch(r"\d{11}", phone):
        raise AppError("The phone number must be 11 digits.")
    if one("SELECT student_id FROM student WHERE LOWER(email) = :e", e=email):
        raise AppError("This email is already used.")
    with engine().begin() as c:
        sid = add(c, "student", full_name=name, email=email, password=password, phone=phone or None,
                  level_no=level, dept_id=dept_id)[0]
        add(c, "enrollment", student_id=sid, course_id=course_id, semester="Fall 2026")


def results(iid):
    return rows("""SELECT z.title AS quiz, st.full_name AS student, a.score, a.status, a.result, a.submitted_at
        FROM quiz_attempt a JOIN quiz z ON z.quiz_id = a.quiz_id
        JOIN course c ON c.course_id = z.course_id JOIN student st ON st.student_id = a.student_id
        WHERE c.instructor_id = :i ORDER BY z.quiz_id, st.full_name""", i=iid)
