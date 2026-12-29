"""Exam news for the offered exams: one official page per exam body, a few times a month (.github/workflows/exam-news.yml).

Only the page itself is read, never a PDF. A notice is sent when it names an exam learners can choose and is recent. Dates
printed next to a notice are passed on; the day it was put up is used for "recent" only and is never called an exam date.
The API drops notices it already has. A notice with dates may become an Exam Alert there; the others wait for a person in Desk.

Checked 2026-12-29: upsc.gov.in answers 403 to automated reading and the railway boards' sites did not answer, so UPSC and
RRB NTPC notices are added by a person in Desk. Never work around a refusal.
"""

from __future__ import annotations

import html as htmllib
import re
from collections.abc import Callable
from datetime import date, timedelta
from urllib.parse import urljoin, urlparse

import requests
from bs4 import BeautifulSoup

from .adapters import SscAdapter
from .crawler import PoliteSession, _clean, _row_text
from .notices import Notice, classify, parse_dates

RECENT_DAYS = 45
SSC_URL = SscAdapter().list_url("notice-boards", 1)
PAGES = (
    "https://www.tnpsc.gov.in/Home.aspx",
    "https://www.trb.tn.gov.in/",
    "https://ugcnet.nta.ac.in/",
    SSC_URL,
)
HOSTS = {
    "www.tnpsc.gov.in": {"www.tnpsc.gov.in", "tnpsc.gov.in"},
    "www.trb.tn.gov.in": {"www.trb.tn.gov.in", "trb.tn.gov.in"},
    "ugcnet.nta.ac.in": {"ugcnet.nta.ac.in"},
    "ssc.gov.in": {"ssc.gov.in"},
}
_DASH = r"[\s\-–—]*"
EXAMS: dict[str, tuple[tuple[str, str], ...]] = {
    "www.tnpsc.gov.in": (
        (rf"group{_DASH}(iv|4)\b", "tnpsc-group-4"),
        (rf"group{_DASH}(ii|2)\b(?!{_DASH}a\b)", "tnpsc-group-2"),
        (rf"group{_DASH}(ii|2){_DASH}a\b", "tnpsc-group-2a"),
        (rf"group{_DASH}(i|1)\b(?!{_DASH}[a-c]\b)", "tnpsc-group-1"),
    ),
    "www.trb.tn.gov.in": (
        (r"teacher eligibility test|\b(tn)?tet\b", "tn-tet"),
        (r"\bp\.?\s?g\.?\s*assistant|post\s*-?graduate assistant", "tn-trb-pg"),
        (r"\bb\.?\s?t\.?\s*assistant|graduate teacher", "tn-trb-bt"),
    ),
    "ugcnet.nta.ac.in": ((r"ugc\s*[-–]?\s*net", "ugc-net"),),
    "ssc.gov.in": ((r"combined graduate level|\bcgl", "ssc-cgl"),),
}
_LEADING_DATE = re.compile(r"^\s*\d{1,2}[./-]\d{1,2}[./-]20\d{2}\s*[-–:]?\s*")
_YEAR = re.compile(r"(?<!\d)20\d{2}(?!\d)")


def exam_of(text: str, host: str) -> str | None:
    return next((code for pattern, code in EXAMS[host] if re.search(pattern, text, re.I)), None)


def _notice(text: str, link: str, page: str, host: str, posted: str | None, row: str, today: date) -> Notice | None:
    """The notice, or None when it is about another exam or old."""
    title = _clean(_LEADING_DATE.sub("", text))[:300]
    code = exam_of(title, host)
    if code is None:
        return None
    dates = [d for d in parse_dates(row) if d != posted]
    known = [*dates, *([posted] if posted else [])]
    if known:
        recent = max(known) >= (today - timedelta(days=RECENT_DAYS)).isoformat()
    else:  # no date at all: the title must name this year or a later one
        recent = max((int(y) for y in _YEAR.findall(title)), default=0) >= today.year
    if not recent:
        return None
    pdf = link if urlparse(link).path.lower().endswith(".pdf") else None
    return Notice(classify(title) or "notification", code, title, page if pdf else link, pdf, dates)


def from_html(body: bytes, page: str, today: date) -> list[Notice]:
    host = urlparse(page).netloc
    out: dict[tuple[str, str], Notice] = {}
    # Bytes, not text: some of these servers do not name their encoding, and guessing it breaks dashes and Tamil.
    for a in BeautifulSoup(body, "html.parser").find_all("a", href=True):
        label = _clean(a.get_text(" "))
        href = str(a["href"]).strip()
        link = requests.utils.requote_uri(urljoin(page, href))
        if len(label) < 18 or href.startswith("#") or urlparse(link).netloc not in HOSTS[host]:
            continue
        lead = _LEADING_DATE.match(label)
        posted = next(iter(parse_dates(lead.group())), None) if lead else None
        n = _notice(label, link, page, host, posted, _row_text(a), today)
        if n:
            out.setdefault((link, n.title), n)
    return list(out.values())


def from_ssc(data: dict, today: date) -> list[Notice]:
    out: list[Notice] = []
    for rec in data.get("data") or []:
        title = _clean(htmllib.unescape(str(rec.get("headline") or "")).replace("\u200b", ""))
        paths = [str(x.get("path") or "").replace("\\", "/") for x in rec.get("attachments") or []]
        pdf = next((p for p in paths if p.lower().endswith(".pdf")), None)
        link = requests.utils.requote_uri(f"https://ssc.gov.in/api/attachment/{pdf.lstrip('/')}") if pdf else "https://ssc.gov.in/"
        n = _notice(title, link, "https://ssc.gov.in/", "ssc.gov.in", str(rec.get("createdAt") or "")[:10] or None, title, today)
        if n:
            out.append(n)
    return out


def collect(session: PoliteSession, log: Callable[[str], None], today: date) -> tuple[list[Notice], int]:
    """(notices, pages read). One page that fails never stops the others."""
    found: list[Notice] = []
    read = 0
    for page in PAGES:
        if not session.allowed(page):
            log(f"{page}: robots.txt refuses or the site does not answer; skipped")
            continue
        try:
            r = session.get(page)
            r.raise_for_status()
            found += from_ssc(r.json(), today) if page == SSC_URL else from_html(r.content, page, today)
            read += 1
        except (requests.RequestException, ValueError) as e:
            log(f"{page}: {e.__class__.__name__}")
    return found, read
