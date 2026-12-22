"""Descriptive papers (r23): CA (ICAI) and CS (ICSI) question papers and their official suggested answers.

These papers have no options. A paper is split into numbered questions, each with lettered sub-parts and the marks
printed beside them ("(5 Marks)", "[5 marks]", "5 Marks"). A suggested-answer file published by the same body is
matched to its question paper by exam, term, year and paper number, and its text is split the same way so each
answer lands on the question number (and sub-part) it belongs to. Everything stays a draft until Desk approves it.
"""

from __future__ import annotations

import re
from dataclasses import dataclass, field

DESCRIPTIVE_PREFIXES = ("ca-", "cs-")
# The CSEET and CA Foundation papers 3 and 4 are objective; the parser for options still reads those.
OBJECTIVE_HINT = re.compile(r"\bmcq\b|multiple choice|objective", re.I)

_Q_START = re.compile(r"^\s*(?:question\s*(?:no\.?)?\s*)?(\d{1,2})\s*[.):]?\s*(?=\S)(.*)$", re.I)
_ANS_START = re.compile(r"^\s*(?:answer|ans\.?)\s*(?:to\s*question\s*)?(?:no\.?\s*)?(\d{1,2})\s*[.):]?\s*(.*)$", re.I)
_PART = re.compile(r"^\s*\(([a-h])\)\s*(.*)$", re.I)
_SUBPART = re.compile(r"^\s*\(((?:i{1,3}|iv|vi{0,3}|ix|x))\)\s*(.*)$", re.I)
_MARKS = re.compile(r"[(\[]\s*(\d{1,2}(?:\.\d)?)\s*marks?\s*[)\]]|\b(\d{1,2})\s*marks\s*$", re.I)
_NOISE = re.compile(r"^\s*(?:question\s+no\.?\s*1\s+is\s+compulsory|answer\s+any\s+\w+|attempt\s+any|working\s+notes?\s+should|total\s+no\.?\s+of|time\s+allowed|maximum\s+marks|roll\s+no)", re.I)


@dataclass
class Part:
    label: str  # "a", "a.ii"
    text: str = ""
    marks: float | None = None


@dataclass
class DescQuestion:
    number: int
    text: str = ""  # anything before the first sub-part (a case study, an instruction)
    parts: list[Part] = field(default_factory=list)
    marks: float | None = None  # printed against the whole question, when there are no parts

    @property
    def total_marks(self) -> float | None:
        got = [p.marks for p in self.parts if p.marks is not None]
        if got:
            return float(sum(got))
        return self.marks

    def stem(self) -> str:
        """One readable block for Desk and the learner: the lead text, then each part with its marks."""
        out = [self.text.strip()] if self.text.strip() else []
        for p in self.parts:
            mark = f" ({_fmt(p.marks)} marks)" if p.marks is not None else ""
            out.append(f"({p.label}) {p.text.strip()}{mark}")
        return "\n".join(out).strip()


def _fmt(m: float | None) -> str:
    if m is None:
        return ""
    return str(int(m)) if float(m).is_integer() else str(m)


def is_descriptive(exam_code: str, title: str = "") -> bool:
    return exam_code.startswith(DESCRIPTIVE_PREFIXES) and not OBJECTIVE_HINT.search(title) and exam_code != "cs-foundation"


def _take_marks(text: str) -> tuple[str, float | None]:
    m = None
    for hit in _MARKS.finditer(text):
        m = float(hit.group(1) or hit.group(2))
    return (_MARKS.sub("", text).strip(), m) if m is not None else (text, None)


def _join(a: str, b: str) -> str:
    return f"{a} {b}".strip() if a else b.strip()


def split_questions(lines: list[str], answers: bool = False) -> list[DescQuestion]:
    """Questions in order. A new question starts only at the next expected number (1, 2, 3 ...), so a list item such
    as "2. Depreciation" inside an answer does not start a question. With answers=True, "Answer 3" style headings are
    accepted as well as plain numbers."""
    out: list[DescQuestion] = []
    cur: DescQuestion | None = None
    part: Part | None = None
    for raw in lines:
        line = raw.strip()
        if not line or (not answers and _NOISE.match(line)):
            continue
        expected = (cur.number + 1) if cur else 1
        m = (_ANS_START.match(line) if answers else None) or _Q_START.match(line)
        if m and int(m.group(1)) == expected and (answers or not re.match(r"^\d{1,2}\s*marks", line, re.I)):
            cur = DescQuestion(int(m.group(1)))
            out.append(cur)
            part = None
            line = m.group(2).strip()
            if not line:
                continue
        if cur is None:
            continue
        pm = _PART.match(line)
        sm = _SUBPART.match(line) if part is not None else None
        if pm:
            letter = pm.group(1).lower()
            if not cur.parts or cur.parts[-1].label.split(".")[0] != letter:
                part = Part(letter)
                cur.parts.append(part)
            line = pm.group(2)
        elif sm:
            base = part.label.split(".")[0] if part else "a"
            part = Part(f"{base}.{sm.group(1).lower()}")
            cur.parts.append(part)
            line = sm.group(2)
        text, marks = _take_marks(line)
        if part is not None:
            part.text = _join(part.text, text)
            if marks is not None:
                part.marks = marks
        else:
            cur.text = _join(cur.text, text)
            if marks is not None:
                cur.marks = marks
    return [q for q in out if q.text or q.parts]


def answers_by_number(lines: list[str]) -> dict[int, dict[str, str]]:
    """{question number: {part label or "": answer text}} from a suggested-answer file."""
    out: dict[int, dict[str, str]] = {}
    for q in split_questions(lines, answers=True):
        got: dict[str, str] = {}
        if q.text:
            got[""] = q.text
        for p in q.parts:
            got[p.label] = _join(got.get(p.label, ""), p.text)
        if got:
            out[q.number] = got
    return out


def answer_for(q: DescQuestion, answers: dict[int, dict[str, str]]) -> str | None:
    """The suggested answer for one question, laid out part by part like the question."""
    got = answers.get(q.number)
    if not got:
        return None
    blocks = [got[""]] if got.get("") else []
    for label in sorted(k for k in got if k):
        blocks.append(f"({label}) {got[label]}")
    return "\n".join(blocks).strip() or None


# ---------------------------------------------------------------- pairing an answer file with its paper

_MONTHS = {m[:3]: m for m in ("january", "february", "march", "april", "may", "june", "july", "august", "september", "october", "november", "december")}


def desc_key(title: str, url: str = "") -> dict:
    """Exam term, year and paper number read from a title and a file name: what a paper and its answers share."""
    t = f"{title} {url.rsplit('/', 1)[-1]}".lower().replace("_", " ").replace("-", " ")
    month = next((full for short, full in _MONTHS.items() if re.search(rf"\b{short}[a-z]*\b|{short}\d{{2,4}}", t)), None)
    year = None
    ym = re.search(r"\b(20\d{2})\b|(?<=[a-z])(20\d{2})\b", t)
    if ym:
        year = int(ym.group(1) or ym.group(2))
    paper = None
    pm = re.search(r"\bpaper\s*(\d{1,2})\b|\bp\s?(\d{1,2})\b|\bmodule\s*(\d)\b", t)
    if pm:
        paper = int(next(g for g in pm.groups() if g))
    group = None
    gm = re.search(r"\bgroup\s*(i{1,2}|\d)\b", t)
    if gm:
        group = gm.group(1)
    return {"month": month, "year": year, "paper": paper, "group": group}


def pair_score(paper: dict, answer: dict) -> float:
    """1.0 for the same term, year and paper number; 0 when any known value differs."""
    score = 0.0
    for k, w in (("paper", 0.5), ("year", 0.3), ("month", 0.2)):
        a, b = paper.get(k), answer.get(k)
        if a is None or b is None:
            continue
        if a != b:
            return 0.0
        score += w
    return score


def best_answer_file(paper: dict, answer_files: list[dict]) -> dict | None:
    """The one suggested-answer file that matches a paper (each dict has title and sourceUrl). None when no file
    scores at least 0.8 or two files tie, so Ops links it by hand instead of a wrong guess."""
    pk = desc_key(paper.get("title", ""), paper.get("sourceUrl", ""))
    scored = sorted(((pair_score(pk, desc_key(a.get("title", ""), a.get("sourceUrl", ""))), i, a) for i, a in enumerate(answer_files)), key=lambda t: (-t[0], t[1]))
    if not scored or scored[0][0] < 0.8:
        return None
    if len(scored) > 1 and scored[1][0] == scored[0][0]:
        return None
    return scored[0][2]
