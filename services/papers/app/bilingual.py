"""Tamil and English versions of one paper (r23). TNPSC and TN TRB publish some papers and keys twice, once per medium,
as two PDFs. This module pairs the two files and then the questions inside them, so a reviewer sees the Tamil text
beside the English draft and the learner can switch language. A pair is made only when it is unambiguous; anything
else is left for Ops.
"""

from __future__ import annotations

import re
from dataclasses import dataclass

TAMIL = re.compile(r"[஀-௿]")
LATIN = re.compile(r"[A-Za-z]")
_LANG_WORDS = re.compile(r"\b(tamil|english|tam|eng|medium|version|tm|em)\b|தமிழ்|ஆங்கிலம்", re.I)
_STOP = re.compile(r"\b(question|paper|questions|answer|key|tentative|final|pdf|the|of|and)\b", re.I)


def script_of(text: str) -> str:
    """"ta" when Tamil letters outnumber Latin letters, else "en"."""
    ta = len(TAMIL.findall(text or ""))
    en = len(LATIN.findall(text or ""))
    return "ta" if ta > en else "en"


def file_language(title: str, url: str, sample_text: str = "") -> str | None:
    """The medium of one file from its name, then from its text. None when nothing says."""
    t = f"{title} {url.rsplit('/', 1)[-1]}".lower()
    if re.search(r"tamil|\btam\b|_tm\b|-tm\b|\btm\b|தமிழ்", t):
        return "ta"
    if re.search(r"english|\beng\b|_em\b|-em\b|\bem\b", t):
        return "en"
    if sample_text.strip():
        return script_of(sample_text)
    return None


def pair_name(title: str, url: str) -> str:
    """What two language versions share: the name without language and filler words."""
    base = f"{title} {url.rsplit('/', 1)[-1].rsplit('.', 1)[0]}".lower().replace("_", " ")
    base = _LANG_WORDS.sub(" ", base)
    base = re.sub(r"[^a-z0-9]+", " ", base)
    base = _STOP.sub(" ", base)
    return " ".join(sorted(set(base.split())))


def _similar(a: str, b: str) -> float:
    x, y = set(a.split()), set(b.split())
    return len(x & y) / len(x | y) if x and y else 0.0


@dataclass
class FilePair:
    english: dict
    tamil: dict
    score: float


def pair_files(files: list[dict], floor: float = 0.6) -> list[FilePair]:
    """English and Tamil files of the same exam, year and kind, matched by name. Each dict has id, examCode, year,
    kind, title, sourceUrl and language. A file pairs at most once; a tie leaves both files unpaired."""
    en = [f for f in files if (f.get("language") or file_language(f["title"], f["sourceUrl"])) == "en"]
    ta = [f for f in files if (f.get("language") or file_language(f["title"], f["sourceUrl"])) == "ta"]
    out: list[FilePair] = []
    used: set[str] = set()
    for e in en:
        same = [t for t in ta if t["examCode"] == e["examCode"] and t["year"] == e["year"] and t["kind"] == e["kind"] and str(t["id"]) not in used]
        scored = sorted(((_similar(pair_name(e["title"], e["sourceUrl"]), pair_name(t["title"], t["sourceUrl"])), t) for t in same), key=lambda x: -x[0])
        if not scored or scored[0][0] < floor or (len(scored) > 1 and scored[1][0] == scored[0][0]):
            continue
        used.add(str(scored[0][1]["id"]))
        out.append(FilePair(e, scored[0][1], round(scored[0][0], 2)))
    return out


@dataclass
class QuestionPair:
    number: int
    english_id: str
    tamil_stem: str
    tamil_options: dict[str, str]


def pair_questions(english: list[dict], tamil: list[dict]) -> tuple[list[QuestionPair], list[str]]:
    """Questions with the same number and the same option letters. Each dict has id (English drafts only), number,
    stem and options {letter: text}. Returns the pairs and the reasons some numbers were not paired."""
    ta_by_no = {q["number"]: q for q in tamil}
    pairs: list[QuestionPair] = []
    skipped: list[str] = []
    for q in english:
        t = ta_by_no.get(q["number"])
        if t is None:
            skipped.append(f"{q['number']}:no_tamil_question")
            continue
        if set(t["options"]) != set(q["options"]):
            skipped.append(f"{q['number']}:options_differ")
            continue
        if script_of(t["stem"]) != "ta":
            skipped.append(f"{q['number']}:not_tamil_text")
            continue
        pairs.append(QuestionPair(q["number"], str(q["id"]), t["stem"], dict(t["options"])))
    if len(english) != len(tamil):
        skipped.append(f"counts:{len(english)}:{len(tamil)}")
    return pairs, skipped
