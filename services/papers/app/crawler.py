"""Fetch official question papers and answer keys from exam bodies' own websites (BOLT-0136, plan v2 Phase 3).

Rules (CLAUDE.md section 6): official sites only, robots.txt respected, one request per second or slower, a crawler
name that says who we are. Third-party mirrors (coaching sites, Google Drive copies) are never fetched. A site that
refuses automated access (403 on robots.txt, as UPSC and NTA's JEE/NEET sites do) is skipped and logged; Ops adds
those papers by hand.
"""

from __future__ import annotations

import hashlib
import re
import time
import urllib.robotparser
from dataclasses import dataclass, field
from urllib.parse import urlparse

import requests

from .registry import SEED, Source, rules_exam

USER_AGENT = "HeyMeyPapersBot/1.1 (+https://heymey.app/bot; official exam papers only)"


SOURCES = tuple(SEED)
ALLOWED_HOSTS = set().union(*(src.hosts for src in SOURCES if src.enabled))
SEED_PAGES = list(SOURCES[0].seeds)
MAX_PAGES = 200


def source_of(url: str) -> Source | None:
    """The official source whose website serves `url`, or None for any other host."""
    host = urlparse(url).netloc.lower()
    return next((src for src in SOURCES if host in src.hosts), None)

# Site-wide menu PDFs (rules, forms, departmental tests for serving staff) are not exam papers for aspirants.
SKIP_PATHS = re.compile(
    r"/static_pdf/(document|departmental|halfyearly|governmentusers|mvi_[^/]*|dptpreviousyearquestion)/|/deptl/",
    re.I,
)
MAX_PDF_BYTES = 60 * 1024 * 1024
MIN_GAP_SECONDS = 1.2


@dataclass
class PaperLink:
    url: str
    page: str
    text: str
    source: str = "tnpsc"


@dataclass
class Paper:
    exam_code: str
    title: str
    year: int | None
    kind: str
    language: str | None
    source_url: str
    source_page: str
    data: bytes = field(repr=False)
    sha256: str = ""


class PoliteSession:
    """requests.Session that obeys robots.txt and waits between requests."""

    def __init__(self, hosts: set | frozenset | None = None) -> None:
        self.s = requests.Session()
        self.s.headers["User-Agent"] = USER_AGENT
        self._last = 0.0
        self._robots: dict[str, urllib.robotparser.RobotFileParser] = {}
        self.hosts = set(hosts) if hosts is not None else set(ALLOWED_HOSTS)
        # host -> allowed | no_robots_file | refused | unreachable ; and every URL robots.txt kept us from.
        self.robots_status: dict[str, str] = {}
        self.robots_skipped: list[str] = []

    def allowed(self, url: str) -> bool:
        host = urlparse(url).netloc.lower()
        if host not in self.hosts:
            return False
        rp = self._robots.get(host)
        if rp is None:
            rp = urllib.robotparser.RobotFileParser()
            try:
                self._wait()
                r = self.s.get(f"https://{host}/robots.txt", timeout=20)
                # No robots.txt (404) means no restrictions; any other failure means we stay out to be safe.
                if r.status_code == 404:
                    rp.parse([])
                    self.robots_status[host] = "no_robots_file"
                elif r.ok:
                    rp.parse(r.text.splitlines())
                    self.robots_status[host] = "allowed"
                else:
                    rp.parse(["User-agent: *", "Disallow: /"])
                    self.robots_status[host] = f"refused_{r.status_code}"
            except requests.RequestException:
                rp.parse(["User-agent: *", "Disallow: /"])
                self.robots_status[host] = "unreachable"
            self._robots[host] = rp
        ok = rp.can_fetch(USER_AGENT, url)
        if not ok and url not in self.robots_skipped:
            self.robots_skipped.append(url)
        return ok

    def _wait(self) -> None:
        gap = time.monotonic() - self._last
        if gap < MIN_GAP_SECONDS:
            time.sleep(MIN_GAP_SECONDS - gap)
        self._last = time.monotonic()

    def get(self, url: str, **kw) -> requests.Response:
        self._wait()
        return self.s.get(url, timeout=kw.pop("timeout", 60), **kw)


def _clean(text: str) -> str:
    return re.sub(r"\s+", " ", text or "").strip()


def guess_exam(text: str, source: str = "tnpsc") -> str:
    t = re.sub(r"[_]+", " ", text.lower())
    if source == "ssc":
        for key, code in (("cgl", "ssc-cgl"), ("chsl", "ssc-chsl"), ("mts", "ssc-mts"), (r"\bgd\b|constable", "ssc-gd")):
            if re.search(key, t):
                return code
        return "ssc-other"
    if source == "ibps":
        if re.search(r"\bpo\b|probationary", t):
            return "ibps-po"
        if re.search(r"clerk", t):
            return "ibps-clerk"
        return "ibps-other"
    src = next((x for x in SOURCES if x.name == source), None)
    if src is not None and src.exam_rules:
        hit = rules_exam(t, src.exam_rules)
        if hit:
            return hit
    if src is not None and src.exam:
        return src.exam
    if src is not None and (src.adapter == "generic" or src.exam_rules):
        return f"{src.name}-other"
    t = re.sub(r"\bgr\b", "group", t)
    if re.search(r"combined technical services|\bctse\b", t):
        return "tnpsc-ctse"
    # R24 tracks: Groups 3, 5A, 7 and 8 (checked before the shorter group patterns they would otherwise match).
    if re.search(r"group[\s-]*(viii|8)\b", t):
        return "tnpsc-group-8"
    if re.search(r"group[\s-]*(vii|7)[\s-]*[ab]?\b", t):
        return "tnpsc-group-7"
    if re.search(r"group[\s-]*(v|5)[\s-]*a\b|ccse[\s-]*(v|5)\s*a\b", t):
        return "tnpsc-group-5a"
    if re.search(r"group[\s-]*(iii|3)[\s-]*a?\b|ccse[\s-]*(iii|3)\b", t):
        return "tnpsc-group-3"
    if re.search(r"group[\s-]*(iv|4)\b|ccse[\s-]*(iv|4)|\bvao\b", t):
        return "tnpsc-group-4"
    if re.search(r"group[\s-]*(ii|2)\s*a\b|group[\s-]*iia\b|group[\s-]*2a\b", t):
        return "tnpsc-group-2a"
    if re.search(r"group[\s-]*(ii|2)\b|ccse[\s-]*(ii|2)\b", t):
        return "tnpsc-group-2"
    if re.search(r"group[\s-]*(i|1)\b", t):
        return "tnpsc-group-1"
    return "tnpsc-other"


def guess_year(text: str, filename: str = "") -> int | None:
    """The year in the file name (e.g. 07_2025_CCSE_IV) wins; otherwise the first year in the listing row."""
    named = re.findall(r"(?<!\d)(19[89]\d|20[0-4]\d)(?!\d)", filename.replace("_", " "))
    if named:
        return int(named[0])
    # Rows list notification, exam, key and result dates; the earliest is the exam's own year.
    years = [int(y) for y in re.findall(r"(?<!\d)(19[89]\d|20[0-4]\d)(?!\d)", text)]
    return min(years) if years else None


def _folder(url: str) -> str:
    parts = urlparse(url).path.rsplit("/", 2)
    return parts[-2] if len(parts) == 3 else ""


def guess_kind(text: str, page: str = "", filename: str = "") -> str:
    """File name first (FINAL_KEY, FAK, KEY, QP), then the listing row, then which official page listed it."""
    name = filename.lower().replace("_", " ").replace("-", " ")
    row = text.lower().replace("_", " ")
    if re.search(r"\bfak\b|final.*(key|answer)", name) or re.search(r"final\s+answer\s+key", row):
        return "final_key"
    if re.search(r"\bkey\b|answer|marking scheme|scheme of evaluation", name):
        return "answer_key"
    if re.search(r"\bqp\b|question", name):
        return "question_paper"
    if re.search(r"final\s+(answer\s+)?key", row):
        return "final_key"
    if re.search(r"(tentative|answer)\s+key|marking\s+scheme|scheme\s+of\s+evaluation", row):
        return "answer_key"
    p = page.lower()
    if "withoutkey" in p or "question" in p:
        return "question_paper"
    if "answerkey" in p or "tentative" in p:
        return "answer_key"
    return "question_paper"


def is_group_exam(exam_code: str) -> bool:
    """An exam learners can pick. Departmental and unrecognised papers ("...-other") are skipped by default."""
    return not exam_code.endswith("-other")


def guess_language(text: str) -> str | None:
    t = text.lower()
    if "tamil" in t and "english" in t:
        return "both"
    if "tamil" in t:
        return "ta"
    if "english" in t:
        return "en"
    return None


def _row_text(a) -> str:
    """The link text plus its table row or list item, which usually names the exam and the date."""
    parts = [a.get_text(" ")]
    row = a.find_parent("tr") or a.find_parent(["li", "p"])
    if row is not None:
        parts.append(row.get_text(" "))
    return _clean(" ".join(parts))[:400]


def discover(session: PoliteSession, log, sources: tuple = SOURCES) -> list[PaperLink]:
    """Every enabled official source in turn, each with its own page budget. Returns PDF links of papers and keys."""
    from .adapters import discover_source

    links: dict[str, PaperLink] = {}
    for src in sources:
        if not src.enabled:
            continue
        d = discover_source(session, src, log)
        for c in d.candidates:
            links.setdefault(c.url, PaperLink(url=c.url, page=c.page, text=c.text, source=src.name))
        log(f"{src.name}: pages read {d.pages}, PDF links so far {len(links)}")
    return list(links.values())


def download(session: PoliteSession, link: PaperLink) -> Paper | None:
    if not session.allowed(link.url):
        return None
    r = session.get(link.url, stream=True, timeout=120)
    if not r.ok:
        return None
    data = bytearray()
    for chunk in r.iter_content(64 * 1024):
        data.extend(chunk)
        if len(data) > MAX_PDF_BYTES:
            return None
    raw = bytes(data)
    if not raw.startswith(b"%PDF"):
        return None
    d = describe(link)
    return Paper(
        exam_code=d['exam'],
        title=d['title'],
        year=d['year'],
        kind=d['kind'],
        language=d['language'],
        source_url=link.url,
        source_page=link.page,
        data=raw,
        sha256=hashlib.sha256(raw).hexdigest(),
    )


def _filename(url: str) -> str:
    return _clean(urlparse(url).path.rsplit("/", 1)[-1].rsplit(".", 1)[0])


def describe(link: PaperLink) -> dict:
    """Exam, kind, year, language and a readable title, from the listing row and the file name only."""
    name = _filename(link.url)
    row = re.sub(r"\b(view|click here|download)\b", " ", link.text, flags=re.I)
    row = _clean(row)
    context = f"{row} {name}"
    # Title: the exam name from the row, without dates, serial numbers or time slots.
    words = re.sub(r"\b\d{1,2}[./-]\d{1,2}[./-]\d{2,4}\b|\b(FN|AN)\b|^\s*\d+\s+|\s\d+\s", " ", row)
    words = _clean(re.sub(r"[,&/]\s*(?=[,&/]|$)", " ", words)).strip(" ,&/-")
    title = words if 8 <= len(words) <= 200 else name.replace("_", " ")
    return {
        "exam": guess_exam(context, link.source),
        # The folder counts too: NTA files subject keys as .../UGC_JUNE_2025_FINALKEY/046.pdf.
        "kind": guess_kind(row, link.page, f"{_folder(link.url)} {name}"),
        "year": guess_year(row, name) or guess_year(_folder(link.url)),
        "language": guess_language(context),
        "title": (title or "TNPSC paper")[:200],
    }


PRIORITY = {"tnpsc-group-4": 0, "tnpsc-group-2": 1, "tnpsc-group-2a": 1, "ssc-cgl": 1, "ibps-po": 1, "tnpsc-group-1": 2, "tnpsc-other": 3}


def prioritise(links: list[PaperLink], include_other: bool = False) -> list[PaperLink]:
    """Group 4 first, then Group 2/2A, then Group 1; question papers and final keys before tentative keys.
    Other exams (technical, departmental) only when include_other is set."""
    def key(l: PaperLink):
        d = describe(l)
        return (PRIORITY.get(d["exam"], 2), {"question_paper": 0, "final_key": 1}.get(d["kind"], 2))
    chosen = [l for l in links if include_other or is_group_exam(describe(l)["exam"])]
    return sorted(chosen, key=key)
