"""Look and feel."""
from html import escape

import streamlit as st

CSS = """<style>
@import url('https://fonts.googleapis.com/css2?family=IBM+Plex+Sans+Arabic:wght@400;500;600;700&display=swap');
html, body, .stApp, button, input, textarea {font-family:'IBM Plex Sans Arabic',sans-serif}
.block-container {padding-top:2.2rem; max-width:1100px}
[data-testid="stSidebar"] {background:#14213D}
[data-testid="stSidebar"] p, [data-testid="stSidebar"] span, [data-testid="stSidebar"] label {color:#E8ECF4}
[data-testid="stSidebar"] button {background:transparent; border-color:#46557A}
.hero {background:linear-gradient(120deg,#14213D,#0F766E); border-radius:18px; padding:28px 32px; margin-bottom:22px}
.hero h1 {color:#fff; font-size:1.7rem; margin:0; padding:0}
.hero p {color:#CFE7E4; margin:6px 0 0}
.stat {background:#fff; border:1px solid #E4E8EF; border-top:4px solid #0F766E; border-radius:12px; padding:14px 18px; margin-bottom:12px}
.stat b {display:block; font-size:1.8rem; color:#14213D}
.stat span {color:#66708A; font-size:.85rem}
.badge {display:inline-block; border-radius:99px; padding:2px 12px; font-size:.78rem; font-weight:600}
.green {background:#DCFCE7; color:#166534} .red {background:#FEE2E2; color:#991B1B}
.amber {background:#FEF3C7; color:#92400E} .gray {background:#E9ECF2; color:#4B5568}
</style>"""


def style():
    st.markdown(CSS, unsafe_allow_html=True)


def hero(title, sub):
    st.markdown(f'<div class="hero"><h1>{escape(title)}</h1><p>{escape(sub)}</p></div>', unsafe_allow_html=True)


def stats(items):
    for col, (label, value) in zip(st.columns(len(items)), items):
        col.markdown(f'<div class="stat"><b>{escape(str(value))}</b><span>{escape(label)}</span></div>',
                     unsafe_allow_html=True)


def badge(label, color):
    st.markdown(f'<span class="badge {color}">{escape(label)}</span>', unsafe_allow_html=True)
