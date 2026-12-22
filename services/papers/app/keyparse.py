"""Reading an official answer key, from its text layer or from OCR text (see KEY_PARSING.md).

The rule that shapes everything here: an answer is only ever read, never guessed. A line is used only when the whole
line is made of key entries (number, then answer). Headers, footers, page numbers and notes are dropped. A number that
is given two different answers, a reading that two extraction methods disagree on, or a layout we do not know is left
out, and a key with too few clear answers is flagged `key_unreadable` for a person.

Layouts understood (all are plain text lines; PDFs are turned into text by `questions.key_text`):
  * pairs, any number per line, any separator:   "1 A 2 B", "1. (b)", "Q.3: C", "4-D", "5) (a)", "6D"
  * several columns per row (row-major):         "1 A  26 C  51 B  76 D"
  * a grid, numbers on one line, answers on the next:  "Q.No 1 2 3 4 5 6" / "Ans B A D C A B"
  * answers as digits 1-4 (or 1-5), mapped to A-D (E):  only when no letter answers exist, only with an even, regular
    run of question numbers, and only when the numbers cover most of 1..max
  * several series in columns:                   "Q.No A B C D" then "1 B C A D" (one section per series)
  * series, part and section headers:            "Series B", "Set-C", "Part II", "Paper 2" start a new section
  * numbering that restarts at 1 after five answers starts a new section
  * cancelled, dropped, grace or multi-answer entries ("Q", "*", "ANNULLED", "ALL", "BONUS", "A/B", "A,C") are counted
    as `cancelled` and never become an answer.
"""

from __future__ import annotations

import re
import unicodedata
from dataclasses import dataclass, field

# Bump when the reading or pairing rules change: the `rekey` job then re-opens every stuck key and paper once more.
PARSER_VERSION = "3"
MIN_ANSWERS = 5
MAX_NUMBER = 400
LETTERS = "ABCDE"

_LABELS = {"q", "qn", "qno", "ques", "question", "questions", "no", "sl", "slno", "s", "sno", "ans", "answer", "answers", "key", "correct", "option", "opt", "qs"}
_ANS_LABELS = {"ans", "answer", "key", "option", "opt", "correct", "is"}
_SPECIAL = {
    "q", "x", "*", "-", "--", "annulled", "annul", "cancelled", "canceled", "cancel", "deleted", "dropped", "drop", "discarded", "bonus", "grace",
    "all", "any", "na", "nil", "none", "withdrawn", "ignored", "ignore", "mta",
}
_MULTI = re.compile(r"^[A-Ea-e]([/,&+][A-Ea-e])+$")
_SERIES_HEAD = re.compile(r"^\W*(?:test\s+)?(?:booklet\s+)?(series|set|code|version|booklet)\s*[:\-–]?\s*([A-D])\b", re.I)
# Headers that end in the series ("SUBJECT : LIBRARY SCIENCE (071) PG -- A SERIES", "VERSION KEY - A"). Capitals only, so prose
# such as "a series of" is never a header.
_SERIES_TAIL = re.compile(r"\b([A-D])\s+SERIES\b|\bVERSION\s+KEY\s*[-:–]?\s*([A-D])\b|\bVERSION\s*[-:–]\s*([A-D])\b")
_SECTION_HEAD = re.compile(r"^\W*(part|section|paper|subject)\s*[-:–]?\s*([IVX]+|\d+|[A-D])\b", re.I)
_SERIES_COLS_LABELS = {"q", "qn", "qno", "no", "sl", "slno", "s", "question", "ques", "series", "set", "code", "version", "booklet", "answer", "answers", "ans", "key"}


@dataclass
class KeyParse:
    sections: list[dict[int, str]] = field(default_factory=list)
    series: list[str] = field(default_factory=list)  # one label per section, only when every section is a named series
    cancelled: int = 0  # entries given as cancelled, dropped, grace or multi-answer: kept out of the key on purpose
    conflicts: int = 0  # numbers given two different answers: left out
    digit_mode: bool = False
    flags: list[str] = field(default_factory=list)

    @property
    def answers(self) -> int:
        return sum(len(s) for s in self.sections)

    @property
    def readable(self) -> bool:
        return self.answers >= MIN_ANSWERS and "key_reason:conflicts" not in self.flags and "key_reason:low_coverage" not in self.flags


# scanned keys: "PG -- A SERIES", "UG / - - C SERIE S /", "A S E R I E S"
_SERIES_NOISY = re.compile(r"(?:\b(PG|UG)\b[^A-Za-z]*)?\b([A-D])\s*S\s*E\s*R\s*I\s*E\s*S\b", re.I)


def _clean(line: str) -> str:
    s = unicodedata.normalize("NFKC", line)
    s = "".join(ch for ch in s if unicodedata.category(ch) not in ("Cf", "Cc") or ch in "\t")
    s = s.replace("–", "-").replace("—", "-").replace("‑", "-")
    s = re.sub(r"\bN\s*/\s*A\b", "NA", s, flags=re.I)
    s = re.sub(r"(?<=\d)\s*-\s*(?=[A-Ea-e(\[])", " ", s)  # "1-B"
    s = re.sub(r"(?<=\d)(?=[A-Za-z(\[])", " ", s)  # "1B", "1(b)"
    s = re.sub(r"(?<=[A-Za-z)\]])(?=\d)", " ", s)  # "Q1", "B2"
    s = re.sub(r"[()\[\]{}|=:;.]+", " ", s)
    s = re.sub(r"(?<=\d)\s*[,]\s*(?=\d)", " ", s)
    return s


# Marks a scanned key leaves after an answer: tick strokes and specks read as punctuation ("D /", "B,-", "A..,,"). Never "*",
# which can mean a cancelled or footnoted entry.
_NOISE = frozenset("/\\,.~'\"`´‘’“”^_-·•¬!<>")


# On a ticked scan the tick stroke often merges with the answer and is read as one extra letter that is not an option
# ("DZ", "BY", "AS", "CK"). The answer is the first letter; the stray one is dropped. A second option letter ("BA") is
# never treated this way: two option letters cannot be told apart from a real "B" with an "A" next to it.
_TICK_LETTERS = frozenset("ZYSKVHJGFXWUTILNRPMQO")


def _tokens(line: str) -> list[str]:
    out: list[str] = []
    for t in _clean(line).split():
        if out and _is_letter(out[-1]) and all(c in _NOISE for c in t):
            continue  # a tick mark after an answer letter
        if len(t) >= 2 and t[0].upper() in LETTERS and all(c in _NOISE for c in t[1:]):
            t = t[0]  # "D/" or "B..-": the letter, then specks
        if len(t) == 2 and t[0].upper() in "ABCD" and t[1].upper() in _TICK_LETTERS:
            t = t[0]  # an answer with a tick read as a letter
        out.append(t)
    return out


def _is_num(t: str) -> bool:
    return t.isdigit() and 1 <= int(t) <= MAX_NUMBER and len(t) <= 3


def _is_letter(t: str) -> bool:
    return len(t) == 1 and t.upper() in LETTERS


def _is_special(t: str) -> bool:
    return t.lower() in _SPECIAL or bool(_MULTI.match(t))


def _strip_labels(toks: list[str]) -> list[str]:
    i = 0
    while i < len(toks) and toks[i].lower() in _LABELS:
        i += 1
    return toks[i:]


def _units(toks: list[str], digit_ok: bool) -> list[tuple[int, str | None]] | None:
    """Every unit of one line as (number, letter or None for cancelled), or None when the line is not wholly key entries."""
    out: list[tuple[int, str | None]] = []
    i, n = 0, len(toks)
    while i < n:
        while i < n and toks[i].lower() in _LABELS:
            i += 1
        if i >= n or not _is_num(toks[i]):
            return None
        num = int(toks[i])
        i += 1
        while i < n and toks[i].lower() in _ANS_LABELS:
            i += 1
        if i >= n:
            return None
        t = toks[i]
        if _is_letter(t):
            if digit_ok:  # a key read as digits has no letters: a stray letter is a glyph we cannot trust, so the line is dropped
                return None
            out.append((num, t.upper()))
        elif _is_special(t):
            out.append((num, None))
        elif digit_ok and t in {"1", "2", "3", "4", "5"}:
            out.append((num, LETTERS[int(t) - 1]))
        else:
            return None
        i += 1
    return out or None


_JUNK = re.compile(r"^[^A-Za-z0-9]+$|^[Il]$")


def _lenient_units(toks: list[str]) -> list[tuple[int, str | None]] | None:
    """Second pass for scanned keys: skip stray marks, join split numbers ("1 4" -> 14), drop unreadable entries."""
    toks = [t for t in toks if not _JUNK.match(t) and t.lower() not in _ANS_LABELS]
    out: list[tuple[int, str | None]] = []
    i, n = 0, len(toks)
    while i < n:
        if not toks[i].isdigit():
            i += 1
            continue
        num_s = toks[i]
        i += 1
        while i < n and toks[i].isdigit() and len(num_s) < 3 and (len(num_s) == 1 or len(toks[i]) <= 2):
            nxt = toks[i + 1] if i + 1 < n else ""
            if not (_is_letter(nxt) or _is_special(nxt)):
                break
            num_s += toks[i]
            i += 1
        if i < n and (_is_letter(toks[i]) or _is_special(toks[i])) and _is_num(num_s):
            out.append((int(num_s), toks[i].upper() if _is_letter(toks[i]) else None))
            i += 1
    nums = [n for n, _ in out]
    if len(out) < 2 or nums != sorted(nums):
        return None
    return out


def _regular(nums: list[int]) -> bool:
    if len(nums) < 2:
        return True
    step = nums[1] - nums[0]
    return step >= 1 and all(b - a == step for a, b in zip(nums, nums[1:]))


def _column_runs(lines: list[str]) -> set[int]:
    """Indexes of lines that are rows of a multi-column key whose columns start at different numbers ("1 2 51 3 76 4"):
    the numbers rise along the line and every number is exactly one more than the same column of the neighbouring entry
    line. Such a line is as regular as a constant step, so digit answers on it can be trusted."""
    entries: list[tuple[int, list[int]]] = []
    for i, raw in enumerate(lines):
        units = _units(_strip_labels(_tokens(raw)), True)
        if units and len(units) >= 2:
            nums = [n for n, _ in units]
            if all(b > a for a, b in zip(nums, nums[1:])):
                entries.append((i, nums))
    def step(a: list[int], b: list[int]) -> bool:
        return len(a) == len(b) and all(y - x == 1 for x, y in zip(a, b))
    ok: set[int] = set()
    for k, (i, nums) in enumerate(entries):
        if (k > 0 and step(entries[k - 1][1], nums)) or (k + 1 < len(entries) and step(nums, entries[k + 1][1])):
            ok.add(i)
    return ok


def _consecutive(toks: list[str]) -> list[int] | None:
    if len(toks) >= 3 and all(_is_num(t) for t in toks):
        nums = [int(t) for t in toks]
        if all(b - a == 1 for a, b in zip(nums, nums[1:])):
            return nums
    return None


class _Builder:
    def __init__(self) -> None:
        self.sections: list[dict[int, str]] = [{}]
        self.labels: list[str | None] = [None]
        self.cancel: list[set[int]] = [set()]
        self.blocked: list[set[int]] = [set()]
        self.pending_label: str | None = None
        self.pending_split = False
        self.conflicts = 0
        self.cancelled = 0

    def _new(self, label: str | None) -> None:
        self.sections.append({})
        self.labels.append(label)
        self.cancel.append(set())
        self.blocked.append(set())

    def header(self, label: str | None) -> None:
        self.pending_split = True
        self.pending_label = label

    def add(self, num: int, ans: str | None) -> None:
        cur = self.sections[-1]
        seen = cur.keys() | self.cancel[-1]
        if self.pending_split:
            if cur or self.cancel[-1]:
                self._new(self.pending_label)
            else:
                self.labels[-1] = self.pending_label
            self.pending_split = False
            self.pending_label = None
        elif num == 1 and 1 in seen and len(cur) >= MIN_ANSWERS:
            self._new(None)
        self.put(len(self.sections) - 1, num, ans)

    def put(self, si: int, num: int, ans: str | None) -> None:
        cur, can, blk = self.sections[si], self.cancel[si], self.blocked[si]
        if num in blk:
            return
        if ans is None:
            if num in cur:  # answered once, cancelled once: not clear
                del cur[num]
                blk.add(num)
                self.conflicts += 1
            elif num not in can:
                can.add(num)
                self.cancelled += 1
            return
        if num in can:
            can.discard(num)
            blk.add(num)
            self.conflicts += 1
            return
        old = cur.get(num)
        if old is None:
            cur[num] = ans
        elif old != ans:
            del cur[num]
            blk.add(num)
            self.conflicts += 1


def _parse(lines: list[str], digit_ok: bool) -> tuple[_Builder, list[tuple[str, dict[int, str]]]]:
    b = _Builder()
    grid_numbers: list[int] | None = None
    series_cols: list[str] = []
    cols: dict[str, dict[int, str]] = {}
    col_blocked: set[tuple[str, int]] = set()
    column_rows = _column_runs(lines) if digit_ok else set()
    for li, raw in enumerate(lines):
        raw = raw.strip()
        if not raw:
            continue
        noisy = _SERIES_NOISY.search(raw)
        if noisy and not re.match(r"^\s*\d", raw):
            grp = (noisy.group(1) or "").upper()
            b.header(f"{grp}-{noisy.group(2).upper()}" if grp else noisy.group(2).upper())
            series_cols, grid_numbers = [], None
            continue
        m = _SERIES_HEAD.match(raw) or _SECTION_HEAD.match(raw)
        toks = _strip_labels(_tokens(raw))
        tail = None if m else _SERIES_TAIL.search(raw)
        if (m or tail) and _units(toks, digit_ok) is None and not _consecutive(toks):
            if m:
                kind, label = m.group(1).lower(), m.group(2).upper()
                b.header(label if kind in ("series", "set", "code", "version", "booklet") and len(label) == 1 else None)
            else:
                assert tail is not None
                b.header(next(g for g in tail.groups() if g))
            series_cols, grid_numbers = [], None
            continue
        if not toks:
            continue
        # a grid: the row of numbers, then the row of answers
        if grid_numbers is not None:
            row = toks[1:] if toks and toks[0].lower() in _ANS_LABELS else toks
            row = [t for t in row if t.lower() not in _ANS_LABELS]
            if len(row) == len(grid_numbers) and all(_is_letter(t) or _is_special(t) or (digit_ok and t in "12345" and len(t) == 1) for t in row):
                for num, t in zip(grid_numbers, row):
                    b.add(num, None if _is_special(t) and not _is_letter(t) else (LETTERS[int(t) - 1] if t.isdigit() else t.upper()))
                grid_numbers = None
                continue
            grid_numbers = None
        nums = _consecutive(toks)
        if nums:
            grid_numbers = nums
            continue
        # series in columns: a header of 2-5 distinct letters, then "N a b c d"
        head = [t for t in _tokens(raw) if t.lower() not in _SERIES_COLS_LABELS]
        if 2 <= len(head) <= 5 and all(_is_letter(t) for t in head) and len({t.upper() for t in head}) == len(head) and not _units(toks, digit_ok):
            series_cols = [t.upper() for t in head]
            continue
        if series_cols and _is_num(toks[0]) and len(toks) == 1 + len(series_cols) and all(_is_letter(t) or _is_special(t) for t in toks[1:]):
            num = int(toks[0])
            for lab, t in zip(series_cols, toks[1:]):
                if not _is_letter(t) or (lab, num) in col_blocked:
                    continue
                d = cols.setdefault(lab, {})
                if d.get(num, t.upper()) != t.upper():
                    del d[num]
                    col_blocked.add((lab, num))
                    b.conflicts += 1
                else:
                    d[num] = t.upper()
            continue
        units = _units(toks, digit_ok)
        if units is None:
            units = _lenient_units(toks)
            if units is None:
                continue
        elif digit_ok and any(a is not None for _, a in units) and not _regular([n for n, _ in units]) and li not in column_rows:
            continue
        for num, ans in units:
            b.add(num, ans)
    return b, [(k, v) for k, v in cols.items()]


def _coverage(sections: list[dict[int, str]]) -> float:
    """The smallest share of 1..max that a long section answers (sections under 20 answers are not judged)."""
    worst = 1.0
    for s in sections:
        if len(s) >= 20:
            worst = min(worst, len(s) / max(s))
    return worst


def _finish(kp: KeyParse, digit_ok: bool) -> KeyParse:
    if digit_ok:
        kp.flags.append("key_digits")
    if kp.cancelled:
        kp.flags.append("key_has_cancelled")
    if kp.series:
        kp.flags.append("key_series:" + ",".join(kp.series))
    if kp.conflicts > max(2, kp.answers // 10):
        kp.flags.append("key_reason:conflicts")
    cov = _coverage(kp.sections)
    if kp.answers >= MIN_ANSWERS and digit_ok and cov < 0.7:
        kp.flags.append("key_reason:low_coverage")  # digit answers are only trusted when the numbers are nearly complete
    elif cov < 0.9:
        kp.flags.append("key_partial")
    if kp.answers < MIN_ANSWERS and "key_reason:conflicts" not in kp.flags:
        kp.flags.append("key_reason:few_answers")
    return kp


def parse_key_detail(text: str) -> KeyParse:
    """Read one key reading (the text of a PDF, or its OCR text). Never raises; an unreadable key just has too few answers."""
    lines = text.splitlines()
    best: KeyParse | None = None
    for digit_ok in (False, True):
        b, cols = _parse(lines, digit_ok)
        secs = [s for s in b.sections if s]
        labels = [lab for s, lab in zip(b.sections, b.labels) if s]
        groups = {lab.split("-")[0] for lab in labels if lab and "-" in lab and len(lab) > 2}
        if len(groups) == 1:  # one paper group only: the series letter alone is the label
            labels = [lab.split("-")[-1] if lab else lab for lab in labels]
        kp = KeyParse(secs, [], b.cancelled, b.conflicts, digit_ok)
        col_total = sum(len(v) for _, v in cols)
        if col_total >= MIN_ANSWERS and col_total > kp.answers:
            kp = KeyParse([v for _, v in cols], [k for k, _ in cols], b.cancelled, b.conflicts, digit_ok)
            kp.flags.append("key_series_columns")
        elif len(secs) > 1 and all(labels) and len(set(labels)) == len(labels):
            kp.series = [str(x) for x in labels]
        kp = _finish(kp, digit_ok)
        if best is None or (kp.readable and not best.readable) or (not best.readable and kp.answers > best.answers):
            best = kp
        if best.readable:
            break
    assert best is not None
    return best


def parse_key_readings(texts: list[str]) -> KeyParse:
    """Several readings of the same PDF (text layer, tables, OCR). The best clear one wins; if two clear readings give
    different answers for the same question, none is trusted."""
    parsed = [parse_key_detail(t) for t in texts if t and t.strip()]
    if not parsed:
        return KeyParse(flags=["key_reason:few_answers"])
    ok = sorted((p for p in parsed if p.readable), key=lambda p: (-p.answers, p.conflicts))
    if not ok:
        return max(parsed, key=lambda p: p.answers)
    best = ok[0]
    for other in ok[1:]:
        shared = diff = 0
        if len(best.sections) == len(other.sections):
            pairs = list(zip(best.sections, other.sections))
        else:
            # A reading that covers only some pages (OCR of the scanned pages next to a text layer) has fewer sections, so
            # each of its sections is compared with the section of the fuller reading it agrees with best.
            pairs = []
            for sb in other.sections:
                scored = []
                for sa in best.sections:
                    sh = [n for n in sb if n in sa]
                    if sh:
                        scored.append((sum(1 for n in sh if sa[n] != sb[n]) / len(sh), len(sh), sa))
                if scored:
                    pairs.append((min(scored, key=lambda t: (t[0], -t[1]))[2], sb))
        for sa, sb in pairs:
            for n, a in sa.items():
                if n in sb:
                    shared += 1
                    diff += 1 if sb[n] != a else 0
        if shared and diff / shared > 0.05:
            return KeyParse(best.sections, [], best.cancelled, best.conflicts, best.digit_mode, best.flags + ["key_readings_disagree", "key_reason:conflicts"])
    return best


def merge_sections(sections: list[dict[int, str]]) -> tuple[dict[int, str], int]:
    """Fold sections into one {number: letter} for a paper with a single section. A number whose sections disagree gets no
    answer (never the first one). Returns (answers, how many numbers were left out because of disagreement)."""
    merged: dict[int, str] = {}
    bad: set[int] = set()
    for s in sections:
        for n, a in s.items():
            if n in bad:
                continue
            if n in merged and merged[n] != a:
                del merged[n]
                bad.add(n)
            else:
                merged[n] = a
    return merged, len(bad)
