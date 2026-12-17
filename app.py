from datetime import datetime, timedelta

import pandas as pd
import streamlit as st

import services as S
import ui
from db import now, to_dt

st.set_page_config(page_title="Quiz Examination System", page_icon="🎓", layout="wide")
ui.style()


def num(v):
    return f"{float(v or 0):g}"


def login_page():
    _, mid, _ = st.columns([1, 1.5, 1])
    with mid:
        ui.hero("🎓 Quiz Examination System", "Take quizzes, get instant grades and follow results.")
        with st.form("login"):
            role = st.radio("I am a", ["Student", "Instructor"], horizontal=True)
            email = st.text_input("Email")
            password = st.text_input("Password", type="password")
            if st.form_submit_button("Sign in", type="primary", width="stretch"):
                user = S.login(role, email, password)
                if user:
                    st.session_state.user = user
                    st.rerun()
                st.error("Wrong email or password.")
        st.caption("Demo: student1@example.com or ahmed1@example.com · password: pass123")


# ---------- student ----------
def take_quiz(user, quiz):
    aid = quiz["attempt_id"]
    paper = S.quiz_paper(quiz["quiz_id"])
    end = S.deadline(aid)
    ui.hero(quiz["title"], f"{quiz['course_name']} · {len(paper)} question(s) · {num(quiz['total'])} marks")

    def answers():
        return {q["question_id"]: st.session_state.get(f"a{aid}_{q['question_id']}") for q in paper}

    @st.fragment(run_every=1)
    def timer():
        left = int((end - now()).total_seconds())
        if left <= 0:
            S.submit(user["id"], aid, answers())
            st.rerun()
        st.metric("⏱ Time left", f"{left // 60:02d}:{left % 60:02d}")

    timer()
    for n, q in enumerate(paper, 1):
        with st.container(border=True):
            st.caption(f"Question {n} · {num(q['marks'])} marks")
            st.text(q["question_text"])
            key = f"a{aid}_{q['question_id']}"
            if q["type_name"] == "Short Answer":
                st.text_area("Your answer", key=key, max_chars=255)
            else:
                names = {o["option_id"]: o["option_text"] for o in q["options"]}
                st.radio("Choose one", list(names), format_func=names.get, index=None, key=key)
    if st.button("Submit answers", type="primary"):
        S.submit(user["id"], aid, answers())
        st.rerun()


def student_home(user):
    quizzes = S.student_quizzes(user["id"])
    graded = [q for q in quizzes if q["status"] == "Graded"]
    ui.hero(f"Welcome, {user['name']}", "Your quizzes and results")
    ui.stats([("Quizzes", len(quizzes)), ("Completed", sum(bool(q["attempt_id"]) for q in quizzes)),
              ("Passed", sum(q["result"] == "Pass" for q in graded))])
    if not quizzes:
        st.info("No quizzes for your courses yet.")
    for q in quizzes:
        with st.container(border=True):
            left, right = st.columns([4, 1], vertical_alignment="center")
            left.subheader(q["title"])
            left.caption(f"{q['course_code']} · {q['course_name']} · {q['duration_min']} min · "
                         f"pass mark {num(q['pass_mark'])}/{num(q['total'])} · closes {to_dt(q['end_time']):%d %b %Y %H:%M}")
            with right:
                if q["status"] == "Graded":
                    ui.badge(f"{q['result']} · {num(q['score'])}/{num(q['total'])}",
                             "green" if q["result"] == "Pass" else "red")
                elif to_dt(q["start_time"]) > now():
                    ui.badge("Upcoming", "gray")
                elif to_dt(q["end_time"]) <= now():
                    ui.badge("Closed", "gray")
                elif st.button("Start quiz", key=f"start{q['quiz_id']}", type="primary"):
                    try:
                        S.start_attempt(user["id"], q["quiz_id"])
                        st.rerun()
                    except S.AppError as e:
                        st.error(str(e))


def student_notifications(user):
    ui.hero("Notifications", "Updates about your results")
    items = S.notifications(user["id"])
    if not items:
        st.info("Nothing yet.")
    for n in items:
        st.info(n["message"], icon="🔔" if not n["is_read"] else "✅")
    if any(not n["is_read"] for n in items) and st.button("Mark all as read"):
        S.mark_read(user["id"])
        st.rerun()


# ---------- instructor ----------
def overview(user):
    cs = S.courses(user["id"])
    ui.hero(f"Welcome, {user['name']}", "Your courses at a glance")
    ui.stats([("Courses", len(cs)), ("Students", sum(c["students"] for c in cs)),
              ("Questions", sum(c["questions"] for c in cs))])
    if cs:
        st.dataframe(pd.DataFrame(cs)[["course_code", "course_name", "students", "questions", "quizzes"]],
                     hide_index=True, width="stretch")


def pick_course(user):
    cs = {c["course_id"]: f"{c['course_code']} · {c['course_name']}" for c in S.courses(user["id"])}
    if not cs:
        st.info("No courses are assigned to you.")
        st.stop()
    return st.selectbox("Course", list(cs), format_func=cs.get)


def question_bank(user):
    ui.hero("Question bank", "Add and review questions")
    course = pick_course(user)
    kind = st.selectbox("Question type", ["Multiple Choice", "True/False", "Short Answer"])
    with st.form("question", clear_on_submit=False):
        body = st.text_area("Question text")
        a, b = st.columns(2)
        difficulty = a.selectbox("Difficulty", ["Easy", "Medium", "Hard"])
        marks = b.number_input("Marks", 0.5, 100.0, 5.0, 0.5)
        options, correct = [], 0
        if kind == "Multiple Choice":
            options = [st.text_input(f"Option {i}", key=f"opt{i}") for i in range(1, 5)]
            correct = st.radio("Correct option", range(4), format_func=lambda i: f"Option {i + 1}", horizontal=True)
        elif kind == "Short Answer":
            options = st.text_input("Accepted answer(s), separated by |").split("|")
        elif kind == "True/False":
            correct = st.radio("Correct answer", range(2), format_func=["True", "False"].__getitem__, horizontal=True)
        if st.form_submit_button("Add question", type="primary"):
            try:
                S.add_question(user["id"], course, kind, body, difficulty, marks, options, correct)
                st.success("Question added.")
            except S.AppError as e:
                st.error(str(e))
    qs = S.bank(course)
    if qs:
        st.dataframe(pd.DataFrame(qs).drop(columns="question_id"), hide_index=True, width="stretch")


def new_quiz(user):
    ui.hero("Create a quiz", "Pick questions, set the time window and publish")
    course = pick_course(user)
    qs = {q["question_id"]: f"{q['question_text']} ({num(q['marks'])} marks)" for q in S.bank(course)}
    today = now().date()
    with st.form("quiz"):
        title = st.text_input("Title")
        chosen = st.multiselect("Questions (in order)", list(qs), format_func=qs.get)
        a, b = st.columns(2)
        start_date = a.date_input("Opens on", today)
        start_time = b.time_input("Opening time", datetime.min.time())
        end_date = a.date_input("Closes on", today + timedelta(days=7))
        end_time = b.time_input("Closing time", datetime.max.time().replace(second=0, microsecond=0))
        duration = a.number_input("Duration (minutes)", 1, 300, 30)
        pass_mark = b.number_input("Pass mark", 0.0, 500.0, 3.0, 0.5)
        publish = st.checkbox("Publish now", value=True)
        if st.form_submit_button("Create quiz", type="primary"):
            try:
                S.create_quiz(user["id"], course, title, datetime.combine(start_date, start_time),
                              datetime.combine(end_date, end_time), duration, pass_mark, publish, chosen)
                st.success("Quiz created.")
            except S.AppError as e:
                st.error(str(e))


def students(user):
    ui.hero("Students", "Add students and enroll them in your course")
    course = pick_course(user)
    depts = {d["dept_id"]: d["dept_name"] for d in S.departments()}
    with st.form("student", clear_on_submit=False):
        a, b = st.columns(2)
        name = a.text_input("Full name")
        email = b.text_input("Email")
        password = a.text_input("Password", type="password")
        phone = b.text_input("Phone (11 digits)")
        level = a.selectbox("Level", [1, 2, 3, 4])
        dept = b.selectbox("Department", list(depts), format_func=depts.get)
        if st.form_submit_button("Add student", type="primary"):
            try:
                S.add_student(user["id"], course, name, email, password, phone, level, dept)
                st.success("Student added and enrolled.")
            except S.AppError as e:
                st.error(str(e))
    inside = {s["student_id"] for s in S.course_students(course)}
    others = {s["student_id"]: f"{s['full_name']} ({s['email']})" for s in S.all_students()
              if s["student_id"] not in inside}
    if others:
        sid = st.selectbox("Enroll an existing student", list(others), format_func=others.get)
        if st.button("Enroll"):
            S.enroll(user["id"], course, sid)
            st.rerun()
    enrolled = S.course_students(course)
    if enrolled:
        st.dataframe(pd.DataFrame(enrolled), hide_index=True, width="stretch")


def analytics(user):
    ui.hero("Results", "Performance across your quizzes")
    df = pd.DataFrame(S.results(user["id"]))
    if df.empty:
        st.info("No attempts yet.")
        return
    done = df[df.status == "Graded"]
    rate = f"{(done.result == 'Pass').mean():.0%}" if len(done) else "-"
    avg = f"{done.score.astype(float).mean():.1f}" if len(done) else "-"
    ui.stats([("Attempts", len(df)), ("Average score", avg), ("Pass rate", rate)])
    st.dataframe(df, hide_index=True, width="stretch")
    st.download_button("Download CSV", df.to_csv(index=False).encode("utf-8-sig"), "results.csv", "text/csv")


def main():
    user = st.session_state.get("user")
    if not user:
        login_page()
        return
    if user["role"] == "Student":
        pages = {"📝 My quizzes": student_home, "🔔 Notifications": student_notifications}
    else:
        pages = {"🏠 Overview": overview, "❓ Question bank": question_bank, "🧩 New quiz": new_quiz,
                 "👥 Students": students, "📈 Results": analytics}
    with st.sidebar:
        st.markdown(f"### 🎓 QuizExam\n{user['role']}: **{user['name']}**")
        page = st.radio("Menu", list(pages), label_visibility="collapsed")
        if st.button("Sign out", width="stretch"):
            st.session_state.clear()
            st.rerun()
    if user["role"] == "Student":
        S.close_expired(user["id"])
        running = next((q for q in S.student_quizzes(user["id"]) if q["status"] == "Started"), None)
        if running:  # an open attempt takes over the screen until it is submitted
            take_quiz(user, running)
            return
    pages[page](user)


main()
