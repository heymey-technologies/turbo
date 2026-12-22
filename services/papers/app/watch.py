"""Official-page watcher (r30): notice a new paper, answer key or syllabus file the day it appears.

`sources.yaml` lists index pages of exam bodies. Once a day each page is fetched politely (robots.txt first, the page's own
rate limit, never more than one request per second to a host), the list of document links on it is reduced to a
fingerprint, and the fingerprint is compared with the last one seen. A change does two things and nothing else:

    * queues a priority crawl of the crawler source that feeds the page (the normal job queue then downloads and parses);
    * raises one Desk notification, so staff look at it.

Nothing is published and nothing reaches learners: new files become drafts that a person approves in Desk. A page that
cannot be fetched (robots.txt, 403, timeout) is recorded as `unreachable` and is never worked around.
"""

from __future__ import annotations

import hashlib
import re
import time
from dataclasses import dataclass, field
from pathlib import Path
from typing import Callable, Protocol
from urllib.parse import urldefrag, urljoin, urlparse

import yaml
from bs4 import BeautifulSoup

from .crawler import MIN_GAP_SECONDS, PoliteSession
from .registry import _hosts

SOURCES_FILE = Path(__file__).resolve().parents[1] / "sources.yaml"
KINDS = {"papers", "keys", "syllabus", "notices"}
DOC_LINK = re.compile(r"\.(pdf|docx?|xlsx?|zip)(\?|$)|showPdf\.php|/download", re.I)
# Coaching sites, apps and mirrors are never sources (CLAUDE.md section 6).
FORBIDDEN = re.compile(r"byju|unacademy|testbook|adda247|gradeup|oliveboard|vedantu|toppr|youtube|youtu\.be|t\.me|telegram|drive\.google|pdfdrive|scribd|examveda|jagran|careers360|embibe", re.I)
MIN_RATE_SECONDS = 1.0


@dataclass(frozen=True)
class Page:
    id: str
    exams: tuple[str, ...]
    source: str
    url: str
    kind: str
    rate_limit_seconds: float
    last_seen_hash: str | None = None


@dataclass
class Result:
    id: str
    status: str  # first_seen | unchanged | changed | unreachable
    fingerprint: str | None = None
    previous: str | None = None
    links: int = 0
    added: list[str] = field(default_factory=list)
    reason: str = ""


class State(Protocol):
    def watch_get(self, page_id: str) -> dict | None: ...

    def watch_put(self, page_id: str, value: dict) -> None: ...


def load_pages(path: Path = SOURCES_FILE) -> list[Page]:
    """Read and validate sources.yaml. Raises ValueError with the first problem so CI fails loudly."""
    raw = yaml.safe_load(path.read_text(encoding="utf8")) or {}
    if raw.get("version") != 1 or not isinstance(raw.get("pages"), list):
        raise ValueError("sources.yaml needs version: 1 and a pages list")
    seen: set[str] = set()
    out: list[Page] = []
    for p in raw["pages"]:
        pid = str(p.get("id", ""))
        url = str(p.get("url", ""))
        if not re.fullmatch(r"[a-z0-9-]+", pid) or pid in seen:
            raise ValueError(f"bad or duplicate id: {pid!r}")
        seen.add(pid)
        parsed = urlparse(url)
        if parsed.scheme != "https" or not parsed.netloc:
            raise ValueError(f"{pid}: url must be https")
        if FORBIDDEN.search(url):
            raise ValueError(f"{pid}: not an allowed source")
        if p.get("kind") not in KINDS:
            raise ValueError(f"{pid}: kind must be one of {sorted(KINDS)}")
        rate = float(p.get("rate_limit_seconds", 0))
        if rate < MIN_RATE_SECONDS:
            raise ValueError(f"{pid}: rate_limit_seconds must be at least {MIN_RATE_SECONDS:g}")
        exams = tuple(p.get("exams") or ())
        if not exams:
            raise ValueError(f"{pid}: at least one exam code")
        out.append(Page(pid, exams, str(p.get("source") or ""), url, p["kind"], rate, p.get("last_seen_hash")))
    return out


def document_links(html: str, page_url: str) -> list[tuple[str, str]]:
    """(absolute url, link text) of every document link, sorted and de-duplicated. Page chrome is ignored."""
    soup = BeautifulSoup(html, "html.parser")
    seen: dict[str, str] = {}
    for a in soup.find_all("a", href=True):
        href = str(a["href"]).strip()
        if not href or href.startswith(("#", "javascript:", "mailto:")):
            continue
        url = urldefrag(urljoin(page_url, href))[0]
        if DOC_LINK.search(url):
            seen.setdefault(url, re.sub(r"\s+", " ", a.get_text(" ", strip=True)))
    return sorted(seen.items())


def fingerprint(links: list[tuple[str, str]]) -> str:
    body = "\n".join(f"{u}\t{t}" for u, t in links)
    return hashlib.sha256(body.encode("utf8")).hexdigest()


def check_page(page: Page, session: PoliteSession, state: State, *, sleep: Callable[[float], None] = time.sleep) -> Result:
    """Fetch one page and compare. The new fingerprint is saved only when the fetch worked."""
    if not session.allowed(page.url):
        host = urlparse(page.url).netloc.lower()
        return Result(page.id, "unreachable", reason=f"robots_or_host:{session.robots_status.get(host, 'blocked')}")
    try:
        r = session.get(page.url)
    except Exception as e:  # network errors are data, not crashes
        return Result(page.id, "unreachable", reason=e.__class__.__name__)
    if r.status_code != 200:
        return Result(page.id, "unreachable", reason=f"http_{r.status_code}")
    links = document_links(r.text, page.url)
    fp = fingerprint(links)
    prev = state.watch_get(page.id) or ({"hash": page.last_seen_hash, "urls": []} if page.last_seen_hash else None)
    old_urls = set(prev.get("urls", [])) if prev else set()
    urls = [u for u, _t in links]
    state.watch_put(page.id, {"hash": fp, "urls": urls[:2000], "seenAt": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime())})
    extra = page.rate_limit_seconds - MIN_GAP_SECONDS
    if extra > 0:
        sleep(extra)
    if prev is None or not prev.get("hash"):
        return Result(page.id, "first_seen", fp, None, len(urls))
    if prev["hash"] == fp:
        return Result(page.id, "unchanged", fp, fp, len(urls))
    return Result(page.id, "changed", fp, prev["hash"], len(urls), added=[u for u in urls if u not in old_urls][:25])


def run_watch(
    pages: list[Page],
    make_session: Callable[[Page], PoliteSession],
    state: State,
    *,
    queue_crawl: Callable[[str, str], bool],
    notify: Callable[[str, str, str, int], None],
    day: str,
    sleep: Callable[[float], None] = time.sleep,
) -> dict:
    """Check every page. Changed pages queue their source's crawl at priority 1 and raise one Desk notice per day."""
    results = [check_page(p, make_session(p), state, sleep=sleep) for p in pages]
    changed = [(p, r) for p, r in zip(pages, results) if r.status == "changed"]
    queued = 0
    for p, r in changed:
        if p.source and queue_crawl(p.source, f"crawl:{p.source}:watch:{(r.fingerprint or '')[:12]}"):
            queued += 1
    if changed:
        lines = [f"{p.id}: {len(r.added)} new document link(s)" for p, r in changed]
        notify(f"papers-watch:{day}", f"Official pages changed: {len(changed)}", "; ".join(lines)[:900], len(changed))
    tally: dict[str, int] = {}
    for r in results:
        tally[r.status] = tally.get(r.status, 0) + 1
    return {"pages": len(pages), "queued": queued, **tally, "unreachable_ids": [r.id for r in results if r.status == "unreachable"]}


def session_for(page: Page) -> PoliteSession:
    return PoliteSession(_hosts(page.url))
