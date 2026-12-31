"""The pipeline's jobs: crawl -> download -> (ocr) -> parse -> map (r22).

Every job is idempotent and does one bounded chunk: a crawl reads at most PAPERS_PAGES_PER_CRAWL_JOB pages and queues a
continuation, OCR reads PAPERS_OCR_PAGES_PER_JOB pages and queues the next chunk, parsing and mapping work on one file.
State lives in Postgres (store.py), so a restart or a crash resumes from the queue. `tick` runs due jobs until its time
budget is used up and never runs two at once. Nothing here publishes anything: questions are DRAFTS sent through the
HeyMey API (which re-checks that every source is an official exam body) and wait for Desk review.
"""

from __future__ import annotations

import base64
import hashlib
import os
import re
import time
from collections import Counter
from collections.abc import Callable
from dataclasses import dataclass, field
from datetime import datetime, timezone
from urllib.parse import urlparse

import requests

from . import autocheck, bilingual, cleanup, descriptive, memory, pairing
from . import ocr as ocrmod
from .adapters import discover_source
from .assign import UNPLACED
from .assign import suggest as suggest_exam
from .crawler import PaperLink, PoliteSession, describe
from .dedupe import DupIndex, stem_hash
from .keyparse import PARSER_VERSION, merge_sections
from .llm import OpenRouterClient
from .mapping import METHOD, TopicMapper
from .questions import (
    REVIEW_BELOW,
    ParsedQuestion,
    extract_paper,
    key_text,
    lines_text,
    read_key,
)
from .registry import Source
from .store import Job, Store

KEY_KINDS = ("answer_key", "final_key")
REVIEW_FLAGS = {"few_options", "short_stem", "empty_option", "garbled"}
KEY_WORDS = re.compile(r"\b(key|answer|answers|final|tentative|fak|qp|question|questions|paper|papers|pdf|withkey|withoutkey|ans)\b")


def _int(name: str, default: int) -> int:
    return int(os.environ.get(name, str(default)))


def cfg() -> dict:
    return {
        "pages_per_crawl": _int("PAPERS_PAGES_PER_CRAWL_JOB", 40),
        "max_new_per_crawl": _int("PAPERS_MAX_NEW_PER_RUN", 150),
        "downloads_per_source_tick": _int("PAPERS_MAX_DOWNLOADS_PER_SOURCE_TICK", 8),
        "ocr_pages_per_job": _int("PAPERS_OCR_PAGES_PER_JOB", 4),
        "max_pages_per_file": _int("PAPERS_MAX_PAGES_PER_FILE", 150),
        "max_pdf_bytes": _int("PAPERS_MAX_PDF_MB", 40) * 1024 * 1024,
        "include_other": os.environ.get("PAPERS_INCLUDE_OTHER", "false").lower() == "true",
    }


@dataclass
class Env:
    """Everything a job needs from outside, so tests can replace the network and storage."""

    store: Store
    upload_pdf: Callable[[bytes, str, str, str, str], str]
    upload_figure: Callable[[bytes], str]
    fetch_stored: Callable[[str], bytes]
    report_files: Callable[[list[dict]], dict]
    report_questions: Callable[[list[dict]], dict]
    make_session: Callable[[Source], PoliteSession] = lambda src: PoliteSession(src.hosts)
    human_fetch: Callable[[str, frozenset, int], tuple[bytes | None, str]] = lambda url, hosts, cap: human_fetch(url, hosts, cap)
    log: Callable[[str], None] = print
    stats: Counter = field(default_factory=Counter)
    # D-2026-12-02-02: asks the API to publish auto-checked drafts (it does nothing while papers.auto_publish is 0).
    auto_publish: Callable[[], dict] | None = None
    # r30: runs the official-page watcher (watch.py) before the daily crawl; None in tests and local runs.
    watch: Callable[[str], dict] | None = None
    # Local runs (library.py): the PDF this address gave before, or None. Nothing is downloaded twice.
    saved: Callable[[str], bytes | None] = lambda url: None


class Skip(Exception):
    """The job has nothing to do and is finished (not an error)."""


# ---------------------------------------------------------------- helpers

def paper_key(name: str) -> str:
    """A normalised name that a paper and its answer key share (exam, year, shift, set), for pairing them."""
    base = name.lower().rsplit("/", 1)[-1].rsplit(".", 1)[0]
    base = re.sub(r"[^a-z0-9]+", " ", base)
    base = KEY_WORDS.sub(" ", base)
    return " ".join(sorted(set(base.split())))


def key_match(a: str, b: str) -> float:
    x, y = set(a.split()), set(b.split())
    return len(x & y) / len(x | y) if x and y else 0.0


def sha256_of(data: bytes) -> str:
    import hashlib

    return hashlib.sha256(data).hexdigest()


def fetch_pdf(session: PoliteSession, url: str, max_bytes: int) -> tuple[bytes | None, str]:
    """(bytes, "") or (None, reason). Obeys robots.txt and the size cap; streams so a large file is never read twice."""
    if not session.allowed(url):
        return None, "robots_or_host_not_allowed"
    r = session.get(url, stream=True, timeout=120)
    if not r.ok:
        return None, f"http_{r.status_code}"
    declared = int(r.headers.get("content-length") or 0)
    if declared > max_bytes:
        return None, "too_large"
    buf = bytearray()
    for chunk in r.iter_content(64 * 1024):
        buf.extend(chunk)
        if len(buf) > max_bytes:
            return None, "too_large"
    raw = bytes(buf)
    return (raw, "") if raw.startswith(b"%PDF") else (None, "not_pdf")


# A person in Desk pasted this official address (UPSC and a few others answer 403 to any crawler). The file is fetched
# once, with an ordinary browser User-Agent, only because a human asked for it; the host must still be an official
# host of the source. Crawls never use this.
BROWSER_UA = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0 Safari/537.36"


def human_fetch(url: str, hosts: frozenset | set, max_bytes: int, get=requests.get) -> tuple[bytes | None, str]:
    if urlparse(url).netloc.lower() not in hosts or urlparse(url).scheme != "https":
        return None, "robots_or_host_not_allowed"
    r = get(url, headers={"User-Agent": BROWSER_UA, "Accept": "application/pdf,*/*"}, stream=True, timeout=120)
    if not r.ok:
        return None, f"http_{r.status_code}"
    buf = bytearray()
    for chunk in r.iter_content(64 * 1024):
        buf.extend(chunk)
        if len(buf) > max_bytes:
            return None, "too_large"
    raw = bytes(buf)
    return (raw, "") if raw.startswith(b"%PDF") else (None, "not_pdf")


def iso(dt: datetime) -> str:
    """UTC timestamp as the API expects it. A naive value (the draft table has no time zone) is taken as UTC."""
    dt = dt.replace(tzinfo=timezone.utc) if dt.tzinfo is None else dt.astimezone(timezone.utc)
    return dt.strftime("%Y-%m-%dT%H:%M:%S.000Z")


def _now() -> datetime:
    return datetime.now(timezone.utc)


def question_no(q: ParsedQuestion, sections: int) -> int:
    """The number printed in the paper, or the running order when numbering restarts in each section (numbers must be
    unique per paper in the draft table)."""
    return q.number if sections <= 1 else q.seq


def _item(file: dict, q: ParsedQuestion, no: int, urls: list[str], answer: str | None, key_url: str | None) -> dict:
    year = file["year"] if file["year"] and 1990 <= file["year"] <= 2100 else None
    return {
        "examCode": file["examCode"],
        "year": year,
        "questionNo": no,
        "stem": q.stem[:4000],
        "options": [{"id": k, "text": v[:1000]} for k, v in sorted(q.options.items())],
        "correctOptionId": answer,
        "answerKeySource": key_url if answer else None,
        "sourceUrl": file["sourceUrl"],
        "sourceTitle": file["title"][:300],
        "retrievedAt": iso(file["retrievedAt"]),
        "imageUrls": urls[:4],
    }


# ---------------------------------------------------------------- jobs

def enqueue_due_crawls(env: Env, force: bool = False) -> int:
    """Queue a crawl for every source whose schedule is due (or for every enabled source when `force` is set)."""
    n = 0
    stamp = _now().strftime("%Y%m%d%H")
    for sid in [s.name for s in env.store.sources(True)] if force else env.store.due_sources():
        if env.store.enqueue("crawl", sid, sid, {}, priority=2, key=f"crawl:{sid}:{stamp}"):
            n += 1
    return n


def run_crawl(env: Env, job: Job) -> None:
    c = cfg()
    src = env.store.source(job.ref)
    if src is None or not src.enabled:
        raise Skip("source is off")
    session = env.make_session(src)
    p = job.payload
    d = discover_source(
        session, src, env.log, lambda kind, url, detail: env.store.event(src.name, kind, url, detail),
        max_pages=min(c["pages_per_crawl"], max(1, src.max_pages - len(p.get("seen", [])))),
        queue=p.get("queue") or None, seen=p.get("seen") or None,
    )
    new = int(p.get("new", 0))
    found = int(p.get("found", 0)) + len(d.candidates)
    queued = int(p.get("queued", 0))
    for cand in d.candidates:
        row = cand.as_row()
        if env.store.upsert_candidate(row):
            new += 1
        existing = env.store.candidate(cand.url) or {}
        if existing.get("state") not in (None, "new", "failed"):
            continue
        if cand.exam in UNPLACED:
            hit = suggest_exam(f"{cand.title} {cand.text}")
            if hit:
                env.store.set_suggestion(cand.url, hit[0], hit[1])
        if cand.exam.endswith("-other") and not c["include_other"]:
            env.store.set_candidate(cand.url, "skipped", "exam not in the catalogue")
            continue
        if queued >= c["max_new_per_crawl"]:
            continue  # stays 'new'; the next crawl queues it
        if env.store.enqueue("download", cand.url, src.name, {}, priority=3 if cand.kind in KEY_KINDS else 4):
            env.store.set_candidate(cand.url, "queued")
            queued += 1
    more = bool(d.queue) and d.status == "ok" and len(d.seen) < src.max_pages
    if more:
        env.store.enqueue(
            "crawl", src.name, src.name,
            {"queue": d.queue, "seen": d.seen, "found": found, "new": new, "queued": queued},
            priority=2, key=f"crawl:{src.name}:{_now().strftime('%Y%m%d%H')}:{len(d.seen)}",
        )
        return
    status = d.status
    if status == "ok" and session.robots_status and any(not v.startswith(("allowed", "no_robots")) for v in session.robots_status.values()):
        status = "partial"
    env.store.finish_crawl(src.name, status, None if status == "ok" else status, found, new, session.robots_status, src.crawl_every_hours)
    env.store.event(src.name, "crawl_done", None, f"pages={len(d.seen)} found={found} new={new} queued={queued} status={status}")


def run_download(env: Env, job: Job) -> None:
    c = cfg()
    cand = env.store.candidate(job.ref)
    if cand is None:
        raise Skip("unknown candidate")
    src = env.store.source(cand["sourceId"])
    if src is None or not src.enabled:
        env.store.set_candidate(job.ref, "skipped", "source is off")
        return
    upload = job.payload.get("upload")
    data: bytes | None
    if upload:
        data, reason = env.store.upload_bytes(str(upload)), ""
        if data is None or not data.startswith(b"%PDF"):
            data, reason = None, "not_pdf"
    elif (data := env.saved(job.ref)) is not None:
        reason = ""
    elif job.payload.get("human"):
        data, reason = env.human_fetch(job.ref, src.hosts, c["max_pdf_bytes"])
    else:
        session = env.make_session(src)
        # An Internet Archive copy of an official file is read from its archive address; the official URL stays the source.
        data, reason = fetch_pdf(session, cand.get("fetchUrl") or job.ref, c["max_pdf_bytes"])
    if data is None:
        permanent = reason in {"robots_or_host_not_allowed", "too_large", "not_pdf", "http_404", "http_403", "http_410"}
        env.store.event(src.name, "too_large" if reason == "too_large" else "not_pdf" if reason == "not_pdf" else "fetch_failed", job.ref, reason)
        if permanent:
            env.store.set_candidate(job.ref, "skipped", reason)
            return
        raise RuntimeError(reason)
    want = cand.get("fetchSha1")
    # The Wayback CDX index publishes SHA-1 digests; this only matches the copy to its index entry (files are named by SHA-256).
    if want and base64.b32encode(hashlib.sha1(data, usedforsecurity=False).digest()).decode() != want:  # nosemgrep: python.lang.security.insecure-hash-algorithms.insecure-hash-algorithm-sha1
        # Not the exact bytes the archive indexed for the official address: never stored.
        env.store.event(src.name, "fetch_failed", job.ref, "archive_digest_mismatch")
        env.store.set_candidate(job.ref, "skipped", "archive_digest_mismatch")
        return
    sha = sha256_of(data)
    known = env.store.file_by_sha(sha)
    if known:
        env.store.add_alias(str(known["id"]), job.ref)
        env.store.set_candidate(job.ref, "downloaded", "same file already stored", str(known["id"]))
        return
    link = PaperLink(url=job.ref, page=cand["page"], text=cand["linkText"], source=src.name)
    d = describe(link)
    has_text = ocrmod.has_text_layer(data)
    pages = ocrmod.page_count(data)
    stored = env.upload_pdf(data, sha, job.ref, cand["examCode"], cand["kind"])
    fid = env.store.add_file({
        "sha256": sha, "source": src.name, "url": job.ref, "page": cand["page"], "title": cand["title"] or d["title"],
        "exam": cand["examCode"], "year": cand["year"], "kind": cand["kind"], "language": cand["language"],
        "paper_key": paper_key(job.ref), "bytes": len(data), "pages": pages, "text_layer": has_text,
        "storage_url": stored, "retrieved_at": _now(), "fetched_from": cand.get("fetchUrl"),
    })
    env.store.set_candidate(job.ref, "downloaded", None, fid)
    env.stats["downloaded"] += 1
    try:  # Desk's "Question papers" list; a failure here must not lose the stored file
        env.report_files([{
            "examCode": cand["examCode"], "title": (cand["title"] or d["title"])[:200], "year": cand["year"], "kind": cand["kind"],
            "language": cand["language"], "sourceUrl": job.ref, "sourcePage": cand["page"], "fileUrl": stored, "bytes": len(data), "sha256": sha,
        }])
    except Exception as e:
        env.log(f"report to API failed for {job.ref}: {e.__class__.__name__}")
    if has_text:
        env.store.enqueue("parse", fid, src.name, {}, priority=4)
    elif ocrmod.available():
        env.store.update_file(fid, status="ocr")
        env.store.enqueue("ocr", fid, src.name, {"from": 0}, priority=5, key=f"ocr:{fid}:0")
    else:
        env.store.update_file(fid, status="needs_ocr_tool", flags=["ocr_unavailable"])
        env.log(f"scanned PDF stored but Tesseract is not installed: {job.ref}")


def run_ocr(env: Env, job: Job) -> None:
    c = cfg()
    f = env.store.file(job.ref)
    if f is None:
        raise Skip("unknown file")
    if not ocrmod.available():
        env.store.update_file(job.ref, status="needs_ocr_tool", flags=["ocr_unavailable"])
        return
    start = int(job.payload.get("from", 0))
    again = {"rekey": job.payload["rekey"]} if job.payload.get("rekey") else {}  # a re-opened scan carries its tag to every job after it
    suffix = f":rekey:{again['rekey']}" if again else ""
    total = min(int(f["pages"] or 0), c["max_pages_per_file"])
    data = env.fetch_stored(f["storageUrl"])
    window = [p for p in range(start, min(total, start + c["ocr_pages_per_job"]))]
    done = env.store.ocr_pages_done(job.ref)
    todo = [p for p in window if p not in done]
    skip_text = ocrmod.pages_with_text(data, todo) if todo else set()
    for page in ocrmod.ocr_pages(data, [p for p in todo if p not in skip_text]) if todo else []:
        env.store.save_page_text(job.ref, page.page, page.lines, True, page.mean_conf)
    nxt = start + c["ocr_pages_per_job"]
    if nxt < total:
        env.store.enqueue("ocr", job.ref, f["sourceId"], {"from": nxt, **again}, priority=5, key=f"ocr:{job.ref}:{nxt}{suffix}")
    else:
        flags = [x for x in (f["flags"] or []) if x != "ocr_unavailable"]
        if int(f["pages"] or 0) > total:
            flags.append("truncated_pages")
        env.store.update_file(job.ref, status="ocr", flags=sorted(set(flags)))
        env.store.enqueue("parse", job.ref, f["sourceId"], dict(again), priority=4, key=f"parse:{job.ref}{suffix}")


def run_parse(env: Env, job: Job) -> None:
    c = cfg()
    f = env.store.file(job.ref)
    if f is None:
        raise Skip("unknown file")
    data = env.fetch_stored(f["storageUrl"])
    ocr_lines = env.store.page_text(job.ref)
    if f["kind"] in KEY_KINDS:
        kp = read_key(data, ocr_lines, c["max_pages_per_file"])
        usable = kp.readable
        n = env.store.save_key(job.ref, kp.sections if usable else [])
        kept_flags = {x for x in (f["flags"] or []) if not x.startswith("key_")}
        if not usable:
            env.store.update_file(job.ref, status="parsed", flags=sorted(kept_flags | set(kp.flags) | {"key_unreadable"}), question_count=n)
            return
        env.store.update_file(
            job.ref, status="mapped", question_count=n, flags=sorted(kept_flags | {x for x in kp.flags if not x.startswith("key_reason")}),
        )
        again = f":rekey:{job.payload['rekey']}" if job.payload.get("rekey") else ""  # a re-read key must re-map its papers
        for paper in env.store.papers_for_key(f["examCode"], f["year"]):
            env.store.enqueue("map", str(paper["id"]), f["sourceId"], {}, priority=6, key=f"map:{paper['id']}:{job.ref}{again}")
        return
    if f["kind"] != "question_paper":
        env.store.update_file(job.ref, status="parsed")
        if f["kind"] == "suggested_answer":
            for paper in env.store.sibling_files(f["examCode"], f["year"], ("question_paper",)):
                env.store.enqueue("map", str(paper["id"]), f["sourceId"], {}, priority=6, key=f"map:{paper['id']}:{job.ref}")
        return
    if descriptive.is_descriptive(f["examCode"], f["title"]):
        parse_descriptive(env, f, data, ocr_lines)
        return
    parsed = extract_paper(data, None, 300, ocr_lines or None, c["max_pages_per_file"])
    flags = set(f["flags"] or []) | set(parsed.flags)
    items: list[dict] = []
    keep: list[tuple[ParsedQuestion, int]] = []
    for q in parsed.questions:
        if autocheck.looks_legacy_font(q.stem + " ".join(q.options.values())):
            flags.add("legacy_font")
            continue
        urls = [env.upload_figure(q.figure_webp)] if q.figure_webp else []
        no = question_no(q, parsed.sections)
        items.append(_item(f, q, no, urls, None, None))
        keep.append((q, no))
    refused: list[str] = []
    for i in range(0, len(items), 50):
        res = env.report_questions(items[i : i + 50])
        refused.extend(res.get("refused", []))
    if refused:
        flags.add(f"api_refused:{len(refused)}")
        env.log(f"API refused {len(refused)} drafts of {f['sourceUrl']}: {refused[0][:160]}")
    ids = {r["questionNo"]: str(r["id"]) for r in env.store.draft_rows(f["sourceUrl"])}
    saved = 0
    for q, no in keep:
        did = ids.get(no)
        if not did:
            continue
        env.store.save_meta({
            "draft": did, "file": job.ref, "section": q.section, "number": q.number, "seq": q.seq, "confidence": q.confidence,
            "needs_review": q.needs_review, "flags": sorted(set(q.flags)), "ocr": "ocr" in q.flags, "alt_stem": q.alt_stem[:4000],
            "alt_options": q.alt_options, "alt_script": q.alt_script, "stem_hash": stem_hash(q.stem, q.options),
        })
        saved += 1
    env.stats["drafts"] += saved
    env.store.update_file(
        job.ref, status="parsed", pages=parsed.pages, parse_confidence=parsed.confidence, question_count=saved,
        expected_count=parsed.expected, flags=sorted(flags | ({"low_confidence"} if parsed.confidence < REVIEW_BELOW else set())),
    )
    env.store.enqueue("map", job.ref, f["sourceId"], {}, priority=6, key=f"map:{job.ref}:self")


def _file_lines(data: bytes, ocr_lines: dict, max_pages: int) -> list[str]:
    text = key_text(data, max_pages) + "\n" + lines_text([ln for ls in ocr_lines.values() for ln in ls])
    return text.splitlines()


def _desc_item(file: dict, q: descriptive.DescQuestion, answer: str | None, answer_url: str | None) -> dict:
    year = file["year"] if file["year"] and 1990 <= file["year"] <= 2100 else None
    return {
        "examCode": file["examCode"], "year": year, "questionNo": q.number, "kind": "descriptive",
        "stem": q.stem()[:8000], "options": [], "correctOptionId": None, "answerKeySource": None,
        "marks": q.total_marks, "parts": [{"label": p.label, "text": p.text[:4000], "marks": p.marks} for p in q.parts][:20],
        "suggestedAnswer": answer[:20000] if answer else None, "suggestedAnswerSource": answer_url if answer else None,
        "sourceUrl": file["sourceUrl"], "sourceTitle": file["title"][:300], "retrievedAt": iso(file["retrievedAt"]), "imageUrls": [],
    }


def parse_descriptive(env: Env, f: dict, data: bytes, ocr_lines: dict) -> None:
    """A CA or CS paper: questions with sub-parts and marks, no options. Answers come later, in the map step, from the
    official suggested-answer file."""
    c = cfg()
    qs = [q for q in descriptive.split_questions(_file_lines(data, ocr_lines, c["max_pages_per_file"])) if len(q.stem()) >= 8]
    flags = set(f["flags"] or []) | {"descriptive"}
    if not qs:
        env.store.update_file(str(f["id"]), status="parsed", flags=sorted(flags | {"no_questions_found"}), question_count=0)
        return
    items = [_desc_item(f, q, None, None) for q in qs]
    for i in range(0, len(items), 50):
        res = env.report_questions(items[i : i + 50])
        if res.get("refused"):
            flags.add(f"api_refused:{len(res['refused'])}")
    ids = {r["questionNo"]: str(r["id"]) for r in env.store.draft_rows(f["sourceUrl"])}
    saved = 0
    for q in qs:
        did = ids.get(q.number)
        if not did:
            continue
        env.store.save_meta({
            "draft": did, "file": str(f["id"]), "section": 0, "number": q.number, "seq": q.number, "confidence": 0.7,
            "needs_review": True, "flags": ["descriptive"], "ocr": bool(ocr_lines), "alt_stem": "", "alt_options": {}, "alt_script": "",
            "stem_hash": stem_hash(q.stem(), {}),
        })
        saved += 1
    env.stats["drafts"] += saved
    env.store.update_file(str(f["id"]), status="parsed", question_count=saved, expected_count=len(qs), flags=sorted(flags))
    env.store.enqueue("map", str(f["id"]), f["sourceId"], {}, priority=6, key=f"map:{f['id']}:self")


def map_descriptive(env: Env, f: dict) -> None:
    """Link the official suggested-answer file to this paper and put each answer on its question number."""
    c = cfg()
    flags = set(f["flags"] or [])
    answer_files = env.store.sibling_files(f["examCode"], f["year"], ("suggested_answer",))
    best = descriptive.best_answer_file(f, answer_files)
    if best is None:
        flags.add("no_suggested_answer" if not answer_files else "ambiguous_suggested_answer")
        env.store.update_file(str(f["id"]), status="mapped", flags=sorted(flags))
        return
    env.store.link_answer_file(str(f["id"]), str(best["id"]))
    ans_lines = _file_lines(env.fetch_stored(best["storageUrl"]), env.store.page_text(str(best["id"])), c["max_pages_per_file"])
    answers = descriptive.answers_by_number(ans_lines)
    qs = descriptive.split_questions(_file_lines(env.fetch_stored(f["storageUrl"]), env.store.page_text(str(f["id"])), c["max_pages_per_file"]))
    rows = {r["questionNo"]: r for r in env.store.draft_rows(f["sourceUrl"])}
    batch = []
    for q in qs:
        row = rows.get(q.number)
        ans = descriptive.answer_for(q, answers)
        if row is None or row["status"] != "pending" or not ans:
            continue
        batch.append(_desc_item(f, q, ans, best["sourceUrl"]))
    for i in range(0, len(batch), 50):
        env.report_questions(batch[i : i + 50])
    flags.discard("no_suggested_answer")
    flags.discard("ambiguous_suggested_answer")
    flags = {x for x in flags if not x.startswith("answers_missing:")}
    if len(batch) < len(rows):
        flags.add(f"answers_missing:{len(rows) - len(batch)}")
    env.store.update_file(str(f["id"]), status="mapped", flags=sorted(flags))
    env.log(f"map {f['sourceUrl']}: suggested answers {len(batch)} of {len(rows)}")


def pair_languages(env: Env, f: dict) -> int:
    """When this paper has a Tamil twin (a separate PDF), put the Tamil text beside each English draft."""
    files = env.store.sibling_files(f["examCode"], f["year"], ("question_paper",))
    mine = str(f["id"])
    pairs = [p for p in bilingual.pair_files(files) if mine in (str(p.english["id"]), str(p.tamil["id"]))]
    if not pairs:
        return 0
    p = pairs[0]
    env.store.link_language_pair(str(p.english["id"]), str(p.tamil["id"]))

    def shape(m: dict) -> dict:
        return {"id": m["id"], "number": m["number"], "stem": m["stem"], "options": {o["id"]: o["text"] for o in (m["options"] or [])}}

    english = [shape(m) for m in env.store.drafts_of_file(str(p.english["id"]))]
    tamil = [shape(m) for m in env.store.drafts_of_file(str(p.tamil["id"]))]
    if not english or not tamil:
        return 0  # the twin is not parsed yet; its own map job pairs them
    got, skipped = bilingual.pair_questions(english, tamil)
    for q in got:
        env.store.set_alt(q.english_id, "ta", q.tamil_stem, q.tamil_options)
    if skipped:
        env.store.event(f["sourceId"], "language_pair_partial", f["sourceUrl"], ",".join(skipped)[:500])
    return len(got)


def _best_key(store: Store, paper: dict) -> tuple[dict | None, str]:
    """The key file for this paper and why, or (None, "no_key" | "ambiguous_key"). See pairing.choose_key."""
    keys = store.key_candidates(paper["examCode"], paper["year"], KEY_KINDS)
    papers = store.sibling_files(paper["examCode"], paper["year"], ("question_paper",))
    cache: dict[str, list[dict[int, str]]] = {}

    def entries_of(k: dict) -> list[dict[int, str]]:
        kid = str(k["id"])
        if kid not in cache:
            cache[kid] = store.key(kid)
        return cache[kid]

    return pairing.choose_key(paper, keys, papers, entries_of)


KEY_PAIRING_FLAGS = ("no_key", "ambiguous_key", "key_paired_by_exam_and_year_only", "key_year_unconfirmed", "key_paired_equivalent_keys", "key_series_unresolved")


def cleanup_drafts(env: Env, metas: list[dict], exam: str | None = None) -> None:
    """Tidy pending drafts (markup, headers, numbering) and soft-reject garbage. The model step runs only when
    OPENROUTER_API_KEY and AI_MODEL_PRIMARY are set, and only for borderline items; a person still approves everything."""
    todo = [m for m in metas if m["status"] == "pending" and (m.get("kind") or "single_choice") == "single_choice"]
    if not todo:
        return
    client = OpenRouterClient(ledger=env.store)
    use = client if client.configured else None
    outcomes, st = cleanup.process([cleanup.Item(m["stem"], list(m["options"] or [])) for m in todo], use, env.store if use else None)
    for m, o in zip(todo, outcomes, strict=True):
        if o.decision == "reject":
            env.store.reject_draft(str(m["id"]), f"auto-cleanup: {o.reason}")
            env.store.log_automation("cleanup_rejected", str(m["id"]), exam, f"Rejected by the clean-up step ({o.reason}).", {})
            m["status"] = "rejected"
        elif o.stem != m["stem"] or o.options != list(m["options"] or []):
            env.store.update_draft_text(str(m["id"]), o.stem, o.options)
            m["stem"], m["options"] = o.stem, o.options
    env.log(f"cleanup: {st}")


def run_map(env: Env, job: Job) -> None:
    f = env.store.file(job.ref)
    if f is None:
        raise Skip("unknown file")
    if f["kind"] != "question_paper":
        return
    if descriptive.is_descriptive(f["examCode"], f["title"]):
        map_descriptive(env, f)
        return
    metas = env.store.drafts_of_file(job.ref)
    if not metas:
        env.store.update_file(job.ref, status="mapped")
        return
    cleanup_drafts(env, metas, f["examCode"])
    rows = {r["questionNo"]: r for r in env.store.draft_rows(f["sourceUrl"])}
    flags = set(f["flags"] or [])
    answers: dict[str, str] = {}
    key_file, why = _best_key(env.store, f)
    unresolved_series = False
    if key_file is not None:
        sections = env.store.key(str(key_file["id"]))
        series = next((x.split(":", 1)[1] for x in (key_file["flags"] or []) if x.startswith("key_series:")), "")
        series = [x for x in series.split(",") if x] if "," in series else list(series)
        mine = pairing.signature(f)["series"]
        own = [i for i, lab in enumerate(series) if mine and (lab == mine.upper() or lab.endswith("-" + mine.upper()))] if len(series) == len(sections) else []
        if len(own) == 1:
            sections = [sections[own[0]]]  # the paper's own series: nothing to guess
        elif series and len(series) == len(sections):
            unresolved_series = True  # a key with several series and a paper that does not say which one it is
        paper_sections = {m["section"] for m in metas}
        merged, _bad = merge_sections(sections) if len(paper_sections) == 1 else ({}, 0)
        for m in metas:
            row = rows.get(m["questionNo"])
            if not row or row["status"] != "pending":
                continue
            if len(sections) == len(paper_sections) and not unresolved_series:
                ans = sections[m["section"]].get(m["number"])
            elif len(paper_sections) == 1:
                ans = merged.get(m["number"])  # a number the sections disagree on has no answer
            else:
                ans = None
            if ans and any(o["id"] == ans for o in row["options"]):
                answers[str(row["id"])] = ans
        if answers:
            batch = []
            for m in metas:
                row = rows.get(m["questionNo"])
                if row and str(row["id"]) in answers:
                    batch.append({
                        "examCode": row["examCode"], "year": row["year"], "questionNo": row["questionNo"], "stem": row["stem"],
                        "options": row["options"], "correctOptionId": answers[str(row["id"])], "answerKeySource": key_file["sourceUrl"],
                        "sourceUrl": row["sourceUrl"], "sourceTitle": row["sourceTitle"],
                        "retrievedAt": iso(row["retrievedAt"]),
                        "imageUrls": row["imageUrls"],
                    })
            for i in range(0, len(batch), 50):
                env.report_questions(batch[i : i + 50])
        flags -= set(KEY_PAIRING_FLAGS)
        reasons = why.split(",")
        if "only_pair" in reasons:
            flags.add("key_paired_by_exam_and_year_only")
        if "year_unconfirmed" in reasons:
            flags.add("key_year_unconfirmed")
        if "equivalent_keys" in reasons:
            flags.add("key_paired_equivalent_keys")
        if unresolved_series:
            flags.add("key_series_unresolved")
    else:
        flags -= set(KEY_PAIRING_FLAGS)
        flags.add(why)
    # Duplicates and topics.
    index = DupIndex()
    for k in env.store.known_drafts(f["examCode"], job.ref):
        opts = {o["id"]: o["text"] for o in (k["options"] or [])}
        index.add(str(k["id"]), k["stem"], opts)
    live = DupIndex()
    for k in env.store.live_past_questions(f["examCode"]):
        live.add(str(k["id"]), k["stem"], {o["id"]: o["text"] for o in (k["options"] or [])})
    mapper = TopicMapper(env.store.topics_for_exam(f["examCode"]))
    dup_count = topic_count = auto_count = 0
    for m in metas:
        did = str(m["id"])
        opts = {o["id"]: o["text"] for o in (m["options"] or [])}
        hit = index.find(m["stem"], opts, skip=did)
        index.add(did, m["stem"], opts)
        topic, tconf = mapper.map(m["stem"], opts)
        answered = did in answers or bool(m["correctOptionId"])
        conf = min(1.0, float(m["confidence"]) + (0.1 if answered else 0.0))
        needs = conf < REVIEW_BELOW or bool(REVIEW_FLAGS & set(m["flags"] or [])) or hit is not None
        env.store.set_dup_and_topic(did, hit[0] if hit else None, hit[1] if hit else None, topic.id if topic else None, tconf if topic else None, METHOD if topic else None, needs)
        if topic is not None and m["status"] == "pending":
            env.store.log_automation("topic_tagged", did, f["examCode"], f"Tagged with the syllabus topic {topic.name} by keyword match ({tconf:.2f}).", {"topicId": topic.id})
        row = rows.get(m["questionNo"]) or {}
        verdict = autocheck.check(
            stem=m["stem"], options=list(m["options"] or []),
            correct=answers.get(did) or m["correctOptionId"],
            answer_key_source=key_file["sourceUrl"] if did in answers and key_file is not None else row.get("answerKeySource"),
            image_urls=row.get("imageUrls") or [], confidence=conf, flags=list(m["flags"] or []),
            duplicate=hit is not None or live.find(m["stem"], opts) is not None,
            file_flags=sorted(flags), kind=m.get("kind") or "single_choice",
        )
        if m["status"] == "pending":
            env.store.set_review_state(did, verdict.state, verdict.reasons)
        auto_count += 1 if verdict.passed and m["status"] == "pending" else 0
        dup_count += 1 if hit else 0
        topic_count += 1 if topic else 0
    paired = pair_languages(env, f)
    env.store.update_file(job.ref, status="mapped", flags=sorted(flags))
    env.log(f"map {f['sourceUrl']}: answers {len(answers)}, auto-checked {auto_count}, duplicates {dup_count}, topics {topic_count}, tamil pairs {paired}")


ALL_KINDS = ("question_paper", "answer_key", "final_key", "suggested_answer")


def rekey(env: Env, limit: int = 300, force: bool = False) -> dict:
    """Re-open files stuck on keys, safely and idempotently (KEY_PARSING.md). Does no parsing itself: it queues jobs that the
    normal tick runs. Each job has a dedupe key that carries PARSER_VERSION, so calling this again does nothing until the reading
    rules change (or `force`, which adds today's date to the key). It queues
      * OCR for scanned files stored while Tesseract was missing (flag ocr_unavailable),
      * a new parse for key files flagged key_unreadable (OCR first when the file is a scan without OCR text),
      * a new map for papers flagged no_key or ambiguous_key.
    Reading and pairing only ever add answers that an official key gives; nothing is published by this."""
    tag = f"{PARSER_VERSION}:{_now().strftime('%Y%m%d')}" if force else PARSER_VERSION
    n: Counter = Counter()
    can_ocr = ocrmod.available()
    for f in env.store.files_with_flag(ALL_KINDS, "ocr_unavailable", limit):
        if can_ocr and env.store.enqueue("ocr", str(f["id"]), f["sourceId"], {"from": 0, "rekey": tag}, priority=5, key=f"ocr:{f['id']}:rekey:{tag}"):
            env.store.update_file(str(f["id"]), status="ocr")
            n["ocr"] += 1
    for f in env.store.files_with_flag(KEY_KINDS, "key_unreadable", limit):
        fid = str(f["id"])
        scan_without_ocr = not f["hasTextLayer"] and env.store.page_count_text(fid) == 0
        if scan_without_ocr and can_ocr:
            if env.store.enqueue("ocr", fid, f["sourceId"], {"from": 0, "rekey": tag}, priority=5, key=f"ocr:{fid}:rekey:{tag}"):
                n["ocr"] += 1
        elif env.store.enqueue("parse", fid, f["sourceId"], {"rekey": tag}, priority=4, key=f"parse:{fid}:rekey:{tag}"):
            n["parse"] += 1
    for flag in ("no_key", "ambiguous_key"):
        for f in env.store.files_with_flag(("question_paper",), flag, limit):
            if env.store.enqueue("map", str(f["id"]), f["sourceId"], {}, priority=6, key=f"map:{f['id']}:rekey:{tag}"):
                n["map"] += 1
    return dict(n)


HANDLERS: dict[str, Callable[[Env, Job], None]] = {
    "crawl": run_crawl,
    "download": run_download,
    "ocr": run_ocr,
    "parse": run_parse,
    "map": run_map,
}


def tick(env: Env, budget_seconds: float, max_jobs: int = 500) -> dict:
    """Run due jobs one at a time until the time budget is spent. Safe to call from several places: the queue locks rows."""
    c = cfg()
    t0 = time.monotonic()
    ran: Counter = Counter()
    failed = deferred = 0
    paused_for_memory = False
    per_source: Counter = Counter()
    while time.monotonic() - t0 < budget_seconds and sum(ran.values()) < max_jobs:
        memory.release()
        if sum(ran.values()) > 0 and memory.over_limit():  # always run one job per tick, so the queue cannot stall
            # Close to the instance's memory limit: stop here. Unclaimed jobs stay queued for the next tick, which runs
            # with whatever memory the system gave back; this is better than being killed in the middle of a job.
            paused_for_memory = True
            env.log(f"tick paused: memory {memory.rss_mb() or 0:.0f} MB is over the {memory.soft_limit_mb()} MB soft limit")
            break
        claimed = env.store.claim(1)
        if not claimed:
            break
        job = claimed[0]
        if job.kind == "download" and per_source[job.source_id] >= c["downloads_per_source_tick"]:
            env.store.defer(job.id, 600)  # a polite pace per site: the rest wait for a later tick
            deferred += 1
            continue
        try:
            HANDLERS[job.kind](env, job)
            env.store.done(job.id)
            ran[job.kind] += 1
            if job.kind == "download":
                per_source[job.source_id] += 1
        except Skip as e:
            env.log(f"{job.kind} {job.ref[:80]}: nothing to do ({e})")
            env.store.done(job.id)
        except Exception as e:
            state = env.store.fail(job.id, f"{e.__class__.__name__}: {str(e)[:300]}", job.attempts, job.max_attempts)
            failed += 1
            env.log(f"{job.kind} {job.ref[:80]} {state}: {e.__class__.__name__}: {str(e)[:160]}")
    return {
        "ran": dict(ran), "failed": failed, "deferred": deferred, "pausedForMemory": paused_for_memory,
        "seconds": round(time.monotonic() - t0, 1),
    }

