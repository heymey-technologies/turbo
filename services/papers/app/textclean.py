"""Deterministic clean-up of question text: stray markup, page furniture, numbering residue, broken line breaks.

Pure and idempotent, so it can run on every read as well as on every write. It never touches letters of any script
(Tamil and Hindi pass through unchanged) and leaves maths alone: text between $...$ and LaTeX commands (a backslash followed by letters).
The TypeScript twin is packages/ai-gateway/src/clean-text.ts; both share the same test vectors.
"""

from __future__ import annotations

import re

_MATH = re.compile(r"\$[^$\n]+\$")
_HEADING = re.compile(r"(?m)^[ \t]*#{1,6}(?![\w#])[ \t]*")
_HASH_STAR = re.compile(r"#+\*+|\*+#+")
_LONE_HASH = re.compile(r"(?<![\w#])#+(?=\s|$|\*)")
_BOLD = re.compile(r"\*\*(.+?)\*\*", re.S)
_ITALIC = re.compile(r"(?<![\w*])\*(?!\s)([^*\n]+?)(?<!\s)\*(?![\w*])")
_STRAY_STAR = re.compile(r"(?:(?<=\s)|^)\*+(?=\s|$)|(?<=\s)\*+(?=\w)|(?<=\w)\*+(?=\s|$)|^\*+(?=\w)", re.M)
_UNDER_PAIR = re.compile(r"(?<![\w_])_{1,2}(?=\S)([^_\n]+?)(?<=\S)_{1,2}(?![\w_])")
_BLANK = re.compile(r"_{3,}")
_BS = chr(92)
_ESCAPED = re.compile(re.escape(_BS) + r"([*_#\[\]()`>~|{}.!+\-])")
_STRAY_BACKSLASH = re.compile(re.escape(_BS) + r"(?![A-Za-z])")
_PAGE_LINE = re.compile(
    r"(?im)^[ \t]*(?:[-\u2013\u2014]+[ \t]*\d{1,4}[ \t]*[-\u2013\u2014]+|page[ \t]*\d{1,4}(?:[ \t]*(?:of|/)[ \t]*\d{1,4})?|\d{1,4}[ \t]*/[ \t]*\d{1,4})[ \t]*(?:\n|\Z)"
)
_QNUM = re.compile(r"^\s*(?:q(?:uestion)?\.?\s*)?\(?\d{1,3}[.)]\s+(?=\S)", re.I)
_LIST_START = re.compile(r"^\s*(?:[-\u2022*]\s|\(?[A-Ea-e1-5][.)]\s|\d+[.)]\s)")
_SPACES = re.compile(r"[ \t\u00a0]+")


def _outside_math(text: str, fn) -> str:
    out, pos = [], 0
    for m in _MATH.finditer(text):
        out.append(fn(text[pos : m.start()]))
        out.append(m.group(0))
        pos = m.end()
    out.append(fn(text[pos:]))
    return "".join(out)


def _strip_markup(t: str) -> str:
    t = _ESCAPED.sub(r"\1", t)
    t = _STRAY_BACKSLASH.sub("", t)
    t = _HASH_STAR.sub("", t)
    t = _HEADING.sub("", t)
    t = _BOLD.sub(r"\1", t)
    t = _ITALIC.sub(r"\1", t)
    t = _STRAY_STAR.sub("", t)
    t = _LONE_HASH.sub("", t)
    t = _UNDER_PAIR.sub(r"\1", t)
    return _BLANK.sub("_____", t)


def _join_lines(text: str) -> str:
    """Single line breaks inside a sentence become spaces; blank lines and list items stay."""
    out: list[str] = []
    for para in re.split(r"\n\s*\n", text):
        lines = [ln.strip() for ln in para.split("\n") if ln.strip()]
        buf = ""
        for ln in lines:
            if not buf:
                buf = ln
            elif _LIST_START.match(ln) or buf.endswith(":"):
                out.append(buf)
                buf = ln
            else:
                buf = f"{buf} {ln}"
        if buf:
            out.append(buf)
    return "\n".join(out)


def clean_text(text: str | None) -> str:
    if not text:
        return ""
    t = text.replace("\r\n", "\n").replace("\r", "\n")
    t = _PAGE_LINE.sub("", t)
    t = _outside_math(t, _strip_markup)
    t = _join_lines(t)
    t = _SPACES.sub(" ", t)
    t = re.sub(r" ?\n ?", "\n", t)
    return t.strip()


def clean_stem(text: str | None) -> str:
    """clean_text plus the question number that the page printed in front of the stem."""
    return _QNUM.sub("", clean_text(text), count=1).strip()


def clean_option(text: str | None, option_id: str | None = None) -> str:
    """clean_text plus the option's own label ("(B)", "B." or "B)"), only when it matches this option's id."""
    t = clean_text(text)
    if option_id:
        t = re.sub(rf"^\(?{re.escape(option_id)}[.)]\s*", "", t, count=1, flags=re.I).strip()
    return t
