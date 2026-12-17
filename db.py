"""Database layer. SQLite demo by default; SQL Server if [database] url is set in secrets."""
import re
from datetime import datetime
from pathlib import Path
from zoneinfo import ZoneInfo

import pandas as pd
import streamlit as st
from sqlalchemy import (Boolean, CheckConstraint, Column, Date, DateTime, ForeignKey, Integer,
                        MetaData, Numeric, String, Table, Text, UniqueConstraint,
                        create_engine, func, text)

ROOT = Path(__file__).parent
md = MetaData()


def now():
    return datetime.now(ZoneInfo("Africa/Cairo")).replace(tzinfo=None, microsecond=0)


def to_dt(v):
    return v if isinstance(v, datetime) else datetime.fromisoformat(str(v))


def pk(name):
    return Column(name, Integer, primary_key=True, autoincrement=True)


def fk(name, target, **kw):
    kw.setdefault("nullable", False)
    return Column(name, Integer, ForeignKey(target), **kw)


Table("department", md, pk("dept_id"), Column("dept_name", String(100), nullable=False, unique=True))
Table("instructor", md, pk("instructor_id"), Column("full_name", String(100), nullable=False),
      Column("email", String(120), nullable=False, unique=True), Column("password", String(255), nullable=False),
      Column("academic_title", String(50)), fk("dept_id", "department.dept_id"))
Table("student", md, pk("student_id"), Column("full_name", String(100), nullable=False),
      Column("email", String(120), nullable=False, unique=True), Column("password", String(255), nullable=False),
      Column("phone", String(20)), Column("level_no", Integer), fk("dept_id", "department.dept_id"),
      Column("created_at", DateTime, server_default=func.current_timestamp()))
Table("course", md, pk("course_id"), Column("course_code", String(20), nullable=False, unique=True),
      Column("course_name", String(100), nullable=False), Column("description", String(500)),
      Column("credit_hours", Integer), fk("dept_id", "department.dept_id"),
      fk("instructor_id", "instructor.instructor_id"))
Table("enrollment", md, pk("enrollment_id"), fk("student_id", "student.student_id"),
      fk("course_id", "course.course_id"), Column("semester", String(20), nullable=False),
      Column("enrollment_date", Date, server_default=func.current_date()),
      UniqueConstraint("student_id", "course_id", "semester"))
Table("question_type", md, pk("type_id"), Column("type_name", String(30), nullable=False, unique=True))
Table("question", md, pk("question_id"), fk("course_id", "course.course_id"),
      fk("type_id", "question_type.type_id"), Column("question_text", Text, nullable=False),
      Column("difficulty", String(20)), Column("marks", Numeric(5, 2), nullable=False, server_default=text("5")),
      fk("created_by", "instructor.instructor_id"),
      CheckConstraint("difficulty IN ('Easy','Medium','Hard')"))
Table("quiz", md, pk("quiz_id"), fk("course_id", "course.course_id"),
      fk("instructor_id", "instructor.instructor_id"), Column("title", String(150), nullable=False),
      Column("start_time", DateTime, nullable=False), Column("end_time", DateTime, nullable=False),
      Column("duration_min", Integer, nullable=False), Column("pass_mark", Numeric(5, 2), nullable=False),
      Column("is_published", Boolean, server_default=text("0")),
      CheckConstraint("duration_min > 0"), CheckConstraint("end_time > start_time"),
      CheckConstraint("pass_mark >= 0"))
Table("quiz_question", md, pk("quiz_question_id"), fk("quiz_id", "quiz.quiz_id"),
      fk("question_id", "question.question_id"), Column("marks", Numeric(5, 2), nullable=False),
      Column("q_order", Integer, nullable=False), UniqueConstraint("quiz_id", "question_id"))
Table("answer_option", md, pk("option_id"), fk("question_id", "question.question_id"),
      Column("option_text", String(255), nullable=False), Column("is_correct", Boolean, server_default=text("0")))
Table("quiz_attempt", md, pk("attempt_id"), fk("quiz_id", "quiz.quiz_id"),
      fk("student_id", "student.student_id"), Column("started_at", DateTime, nullable=False),
      Column("submitted_at", DateTime), Column("score", Numeric(6, 2)), Column("status", String(15), nullable=False),
      Column("result", String(4)), UniqueConstraint("quiz_id", "student_id"),
      CheckConstraint("status IN ('Started','Submitted','Graded')"))
Table("student_answer", md,
      Column("attempt_id", Integer, ForeignKey("quiz_attempt.attempt_id"), primary_key=True, autoincrement=False),
      Column("question_id", Integer, ForeignKey("question.question_id"), primary_key=True, autoincrement=False),
      fk("option_id", "answer_option.option_id", nullable=True), Column("answer_text", String(255)),
      Column("is_correct", Boolean), Column("marks_awarded", Numeric(5, 2)))
Table("notification", md, pk("notification_id"), fk("student_id", "student.student_id"),
      fk("attempt_id", "quiz_attempt.attempt_id", nullable=True), Column("message", String(255), nullable=False),
      Column("sent_at", DateTime, server_default=func.current_timestamp()),
      Column("is_read", Boolean, server_default=text("0")))


def _seed(conn):
    """Load the project's INSERT statements, then add demo-only data so quizzes can be tried."""
    path = ROOT / "seed_data.sql"  # also works when uploaded without the sql folder
    if not path.exists():
        path = ROOT / "sql" / "seed_data.sql"
    script = path.read_text(encoding="utf-8-sig")
    for block in re.split(r"(?im)^\s*GO\s*$", script):
        if block.strip().upper().startswith("INSERT"):
            conn.exec_driver_sql(block.strip().rstrip(";"))
    conn.execute(text("UPDATE quiz_attempt SET result = CASE WHEN score >= (SELECT pass_mark FROM quiz "
                      "WHERE quiz.quiz_id = quiz_attempt.quiz_id) THEN 'Pass' ELSE 'Fail' END"))
    # Demo only: the original quiz windows ended on 2026-12-01
    conn.execute(md.tables["quiz"].update().values(end_time=datetime(2027, 12, 31, 23, 0)))
    # Demo only: enroll all 20 students in 4 courses (MCQ, MCQ, True/False, Short Answer)
    have = {tuple(r) for r in conn.execute(text("SELECT student_id, course_id FROM enrollment"))}
    conn.execute(md.tables["enrollment"].insert(),
                 [{"student_id": s, "course_id": c, "semester": "Fall 2026"}
                  for s in range(1, 21) for c in (1, 2, 6, 11) if (s, c) not in have])


@st.cache_resource
def engine():
    try:
        url = st.secrets["database"]["url"]
    except Exception:
        url = None
    if url:  # existing SQL Server database: run sql/migrate_sqlserver.sql once first
        return create_engine(url, pool_pre_ping=True)
    path = ROOT / "quiz_demo_v3.db"
    eng = create_engine(f"sqlite:///{path}")
    md.create_all(eng)
    with eng.begin() as conn:
        if not conn.execute(text("SELECT COUNT(*) FROM department")).scalar():
            _seed(conn)
    return eng


def rows(sql, **p):
    with engine().connect() as c:
        return [dict(r) for r in c.execute(text(sql), p).mappings()]


def one(sql, **p):
    r = rows(sql, **p)
    return r[0] if r else None


def frame(sql, **p):
    return pd.DataFrame(rows(sql, **p))


def add(conn, table, **values):
    return conn.execute(md.tables[table].insert().values(**values)).inserted_primary_key
