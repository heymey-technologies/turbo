"""Official notices, exam dates and syllabus links from the exam bodies' own sites (r21 bolt C).

Same rules as the paper crawler: official hosts only, robots.txt respected, one request per 1.2 seconds. This module only
reads the listing pages we already read for papers. It never decides anything: each item goes to the HeyMey API as a
pending Exam change and a person in Desk approves or rejects it. Dates are read from the listing text and are hints.
"""

from __future__ import annotations

import re
from dataclasses import dataclass
from datetime import date
from urllib.parse import urljoin, urlparse

import requests
from bs4 import BeautifulSoup

from .crawler import SOURCES, PoliteSession, Source, _clean, _row_text, guess_exam

MONTHS = {m: i for i, m in enumerate(
    ["january", "february", "march", "april", "may", "june", "july", "august", "september", "october", "november", "december"], 1)}
_NUM = re.compile(r"(?<!\d)(\d{1,2})[./-](\d{1,2})[./-](20\d{2})(?!\d)")
_WORD = re.compile(r"(?<!\d)(\d{1,2})(?:st|nd|rd|th)?\s+(" + "|".join(MONTHS) + r")[a-z]*[,.]?\s+(20\d{2})(?!\d)", re.I)

NOTICE_WORDS = re.compile(r"notification|notice|advertisement|recruitment|exam\s*(date|schedule|calendar)|schedule|calendar|admit card|result", re.I)
SYLLABUS_WORDS = re.compile(r"syllabus|scheme of (examination|exam)", re.I)
DATE_WORDS = re.compile(r"exam\s*(date|schedule|calendar)|tentative schedule|annual planner|calendar", re.I)


@dataclass
class Notice:
    kind: str  # notification | exam_date | syllabus
    exam_code: str | None
    title: str
    source_page: str
    pdf_url: str | None
    dates: list[str]

    def as_item(self) -> dict:
        return {
            "kind": self.kind,
            "examCode": self.exam_code,
            "title": self.title,
            "sourcePage": self.source_page,
            "pdfUrl": self.pdf_url,
            "dates": self.dates,
        }


def parse_dates(text: str) -> list[str]:
    """Valid calendar dates from `text` as YYYY-MM-DD, oldest first, no duplicates. Day-first, as Indian sites write them."""
    found: set[str] = set()
    for d, m, y in _NUM.findall(text):
        found.add(_iso(int(y), int(m), int(d)) or "")
    for d, m, y in _WORD.findall(text):
        found.add(_iso(int(y), MONTHS[m.lower()], int(d)) or "")
    found.discard("")
    return sorted(found)[:10]


def _iso(y: int, m: int, d: int) -> str | None:
    try:
        return date(y, m, d).isoformat()
    except ValueError:
        return None


def classify(text: str) -> str | None:
    """syllabus, exam_date or notification; None when the link is not a notice."""
    if SYLLABUS_WORDS.search(text):
        return "syllabus"
    if DATE_WORDS.search(text):
        return "exam_date"
    if NOTICE_WORDS.search(text):
        return "notification"
    return None


def notices_from_html(html: str, page: str, src: Source) -> list[Notice]:
    """Notices on one listing page. Only links that stay on the source's official host are kept."""
    out: list[Notice] = []
    seen: set[str] = set()
    for a in BeautifulSoup(html, "html.parser").find_all("a", href=True):
        href = urljoin(page, a["href"].strip())
        if urlparse(href).netloc.lower() not in src.hosts or href in seen:
            continue
        label = _clean(a.get_text(" "))
        row = _row_text(a)
        kind = classify(f"{label} {urlparse(href).path}")
        if kind is None or len(label) < 6:
            continue
        seen.add(href)
        is_pdf = urlparse(href).path.lower().endswith(".pdf")
        out.append(
            Notice(
                kind=kind,
                exam_code=_exam(f"{row} {href}", src),
                title=label[:300],
                # A PDF notice keeps the listing as its page; an HTML notice is its own official page.
                source_page=page if is_pdf else href,
                pdf_url=href if is_pdf else None,
                dates=parse_dates(row),
            )
        )
    return out


def _exam(text: str, src: Source) -> str | None:
    code = guess_exam(text, src.name)
    return None if code.endswith("-other") else code


def discover_notices(session: PoliteSession, log, sources: tuple = SOURCES, limit: int = 100) -> list[Notice]:
    """Read each source's seed pages once and collect notices. At most `limit` per run, newest listings first."""
    notices: list[Notice] = []
    for src in sources:
        for page in src.seeds[:3]:
            if not session.allowed(page):
                log(f"notices {src.name}: robots.txt refuses {page}; skipped")
                break
            try:
                r = session.get(page)
            except requests.RequestException as e:
                log(f"notices page failed: {page} ({e.__class__.__name__})")
                continue
            if r.ok and "html" in r.headers.get("content-type", "html"):
                notices.extend(notices_from_html(r.text, page, src))
    return notices[:limit]
