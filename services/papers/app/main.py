"""HeyMey papers service (BOLT-0136), deployed on Render's free plan.

POST /run     start a fetch in the background (secret header required); Desk calls this through the API.
GET  /status  last run, counts and recent log lines (secret header required).
GET  /        health check for Render.

Each run: read the official exam websites listed in crawler.SOURCES (crawler.py), upload new PDFs to Cloudinary (raw files, named by their SHA-256 so the
same file is never stored twice), then report them to the HeyMey API, where they start hidden until Ops publishes.

Environment (set in Render, never in git): CLOUDINARY_URL, HEYMEY_API_URL, PAPERS_SERVICE_SECRET.
"""

from __future__ import annotations

import hashlib
import hmac
import os
import threading
import time
from collections import deque
from datetime import datetime, timezone

import cloudinary
import cloudinary.api
import cloudinary.uploader
import requests
from fastapi import FastAPI, Header, HTTPException
from fastapi.encoders import jsonable_encoder

from . import jobs, storage
from .crawler import Paper, PoliteSession, describe, discover, download, prioritise
from .notices import discover_notices
from .questions import extract, key_text, parse_key

MAX_NEW_PER_RUN = int(os.environ.get("PAPERS_MAX_NEW_PER_RUN", "150"))

SECRET_HEADER = "x-heymey-papers-secret"
FOLDER = "heymey/papers"

app = FastAPI(title="HeyMey papers service", docs_url=None, redoc_url=None, openapi_url=None)

_lock = threading.Lock()
_state: dict = {
    "running": False,
    "startedAt": None,
    "finishedAt": None,
    "found": 0,
    "uploaded": 0,
    "reported": {"created": 0, "updated": 0, "unchanged": 0, "refused": 0},
    "errors": 0,
    "questions": 0,
    "figures": 0,
    "notices": 0,
    "noticesQueued": 0,
}
_log: deque[str] = deque(maxlen=60)


def _now() -> str:
    return datetime.now(timezone.utc).isoformat()


def log(msg: str) -> None:
    _log.append(f"{_now()} {msg}")


def _secret() -> str:
    s = os.environ.get("PAPERS_SERVICE_SECRET", "")
    if len(s) < 32:
        raise HTTPException(status_code=503, detail="PAPERS_SERVICE_SECRET is not set")
    return s


def _check(provided: str | None) -> None:
    if not provided or not hmac.compare_digest(provided, _secret()):
        raise HTTPException(status_code=401, detail="Not allowed")


def upload(p: Paper) -> str:
    """Upload once per file content. Returns the Cloudinary https URL."""
    public_id = f"{FOLDER}/{p.sha256}"
    try:
        existing = cloudinary.api.resource(public_id, resource_type="raw")
        return existing["secure_url"]
    except cloudinary.exceptions.NotFound:
        pass
    r = cloudinary.uploader.upload(
        p.data,
        resource_type="raw",
        public_id=public_id,
        overwrite=False,
        context={"source": p.source_url[:250], "exam": p.exam_code, "kind": p.kind},
        tags=["heymey-papers", p.exam_code, p.kind],
    )
    return r["secure_url"]


def known_urls() -> set[str]:
    """Official URLs the API already stores, so a run spends its time only on new papers."""
    api = os.environ["HEYMEY_API_URL"].rstrip("/")
    r = requests.get(f"{api}/v1/internal/papers/known", headers={SECRET_HEADER: _secret()}, timeout=60)
    r.raise_for_status()
    return set(r.json().get("urls", []))


def report(items: list[dict]) -> dict:
    api = os.environ["HEYMEY_API_URL"].rstrip("/")
    r = requests.post(
        f"{api}/v1/internal/papers",
        json={"items": items},
        headers={SECRET_HEADER: _secret(), "content-type": "application/json"},
        timeout=60,
    )
    r.raise_for_status()
    return r.json()


FIGURE_FOLDER = "heymey/paper-figures"
KEY_KINDS = ("answer_key", "final_key")


def upload_figure(webp: bytes) -> str:
    """A cropped figure as WebP on Cloudinary, named by its content so the same picture is stored once."""
    public_id = f"{FIGURE_FOLDER}/{hashlib.sha256(webp).hexdigest()}"
    r = cloudinary.uploader.upload(
        webp, resource_type="image", public_id=public_id, overwrite=False, tags=["heymey-paper-figures"]
    )
    return r["secure_url"]


def report_questions(items: list[dict]) -> dict:
    api = os.environ["HEYMEY_API_URL"].rstrip("/")
    r = requests.post(
        f"{api}/v1/internal/papers/questions",
        json={"items": items},
        headers={SECRET_HEADER: _secret(), "content-type": "application/json"},
        timeout=120,
    )
    r.raise_for_status()
    return r.json()


def report_notices(items: list[dict]) -> dict:
    api = os.environ["HEYMEY_API_URL"].rstrip("/")
    r = requests.post(
        f"{api}/v1/internal/papers/notices",
        json={"items": items},
        headers={SECRET_HEADER: _secret(), "content-type": "application/json"},
        timeout=60,
    )
    r.raise_for_status()
    return r.json()


def process_questions(p: Paper, keys: dict) -> None:
    """Questions, answers (from the matching official key) and figure pictures from one official paper, as drafts for Desk."""
    if p.kind in KEY_KINDS:
        try:
            parsed = parse_key(key_text(p.data))
        except Exception as e:  # a scanned or odd key is skipped, never fatal
            log(f"key unreadable: {p.source_url} ({e.__class__.__name__})")
            return
        if len(parsed) >= 5:
            # A final key replaces a tentative one for the same exam and year.
            if (p.exam_code, p.year) not in keys or p.kind == "final_key":
                keys[(p.exam_code, p.year)] = (parsed, p.source_url)
        return
    if p.kind != "question_paper":
        return
    key, key_url = keys.get((p.exam_code, p.year), ({}, None))
    questions = extract(p.data, key)
    retrieved = _now()
    items: list[dict] = []
    for q in questions:
        urls = []
        if q.figure_webp:
            urls.append(upload_figure(q.figure_webp))
            _state["figures"] += 1
        has_answer = q.answer is not None and key_url is not None
        items.append(
            {
                "examCode": p.exam_code,
                "year": p.year,
                "questionNo": q.number,
                "stem": q.stem[:4000],
                "options": [{"id": k, "text": v[:1000]} for k, v in sorted(q.options.items())],
                "correctOptionId": q.answer if has_answer else None,
                "answerKeySource": key_url if has_answer else None,
                "sourceUrl": p.source_url,
                "sourceTitle": p.title,
                "retrievedAt": retrieved,
                "imageUrls": urls,
            }
        )
    for i in range(0, len(items), 50):
        report_questions(items[i : i + 50])
    _state["questions"] += len(items)
    log(f"questions: {len(items)} drafts from {p.source_url}")


def run_notices(session: PoliteSession) -> None:
    """Official notices, exam dates and syllabus links go to Desk as pending Exam changes. A failure here never stops papers."""
    try:
        items = [n.as_item() for n in discover_notices(session, log)]
        _state["notices"] = len(items)
        for i in range(0, len(items), 100):
            res = report_notices(items[i : i + 100])
            _state["noticesQueued"] += int(res.get("created", 0))
        log(f"notices: found {len(items)}, queued for Desk {_state['noticesQueued']}")
    except Exception as e:
        _state["errors"] += 1
        log(f"notices stopped: {e.__class__.__name__}: {str(e)[:160]}")


def run_once() -> None:
    try:
        session = PoliteSession()
        run_notices(session)
        links = discover(session, log)
        _state["found"] = len(links)
        known = known_urls()
        include_other = os.environ.get("PAPERS_INCLUDE_OTHER", "false").lower() == "true"
        todo = [l for l in prioritise(links, include_other) if l.url not in known][:MAX_NEW_PER_RUN]
        extract_on = os.environ.get("PAPERS_EXTRACT_QUESTIONS", "true").lower() != "false"
        keys: dict = {}
        if extract_on:
            # Official keys first, so each paper that follows finds its answers.
            todo.sort(key=lambda l: 0 if describe(l)["kind"] in KEY_KINDS else 1)
        _state["new"] = len(todo)
        log(f"already stored: {len(known)}, fetching now: {len(todo)}")
        batch: list[dict] = []

        def flush() -> None:
            if not batch:
                return
            res = report(batch)
            for k in ("created", "updated", "unchanged"):
                _state["reported"][k] += int(res.get(k, 0))
            _state["reported"]["refused"] += len(res.get("refused", []))
            batch.clear()

        for link in todo:
            try:
                p = download(session, link)
                if p is None:
                    continue
                url = upload(p)
                _state["uploaded"] += 1
                if extract_on:
                    try:
                        process_questions(p, keys)
                    except Exception as e:  # questions are a bonus: the paper itself is already stored
                        _state["errors"] += 1
                        log(f"questions failed: {p.source_url} ({e.__class__.__name__}: {str(e)[:120]})")
                batch.append(
                    {
                        "examCode": p.exam_code,
                        "title": p.title,
                        "year": p.year,
                        "kind": p.kind,
                        "language": p.language,
                        "sourceUrl": p.source_url,
                        "sourcePage": p.source_page,
                        "fileUrl": url,
                        "bytes": len(p.data),
                        "sha256": p.sha256,
                    }
                )
                if len(batch) >= 25:
                    flush()
            except Exception as e:  # one bad file must not stop the run
                _state["errors"] += 1
                log(f"failed: {link.url} ({e.__class__.__name__}: {str(e)[:120]})")
        flush()
        log(f"done: {_state['uploaded']} files, reported {_state['reported']}")
    except Exception as e:
        _state["errors"] += 1
        log(f"run stopped: {e.__class__.__name__}: {str(e)[:200]}")
    finally:
        _state["running"] = False
        _state["finishedAt"] = _now()


# ---------------------------------------------------------------- r22 pipeline (jobs, status)

JOBS_HEADER = "x-heymey-jobs-secret"
_tick_lock = threading.Lock()
_tick_state: dict = {"running": False, "startedAt": None, "finishedAt": None, "last": None}


def _check_jobs(jobs_secret: str | None, papers_secret: str | None) -> None:
    """The pg_cron jobs send JOBS_SECRET (as the API's jobs do); Desk sends PAPERS_SERVICE_SECRET. Either opens these routes."""
    expected = os.environ.get("JOBS_SECRET", "")
    if len(expected) >= 32 and jobs_secret and hmac.compare_digest(jobs_secret, expected):
        return
    _check(papers_secret)


def _env() -> jobs.Env:
    from .store import Store

    storage.configure()
    store = Store()

    def run_page_watch(day: str) -> dict:
        from . import watch

        return watch.run_watch(
            watch.load_pages(),
            watch.session_for,
            store,
            queue_crawl=lambda sid, key: bool(store.enqueue("crawl", sid, sid, {}, priority=1, key=key)),
            notify=lambda key, title, body, count: store.notify_desk(key, title, body, count),
            day=day,
        )

    return jobs.Env(
        store=store,
        upload_pdf=storage.upload_pdf,
        upload_figure=storage.upload_figure,
        fetch_stored=storage.fetch_stored,
        report_files=storage.report_files,
        report_questions=storage.report_questions,
        log=log,
        auto_publish=storage.auto_publish,
        watch=run_page_watch,
    )


def _need_db() -> None:
    for name in ("DATABASE_URL", "CLOUDINARY_URL", "HEYMEY_API_URL"):
        if not os.environ.get(name):
            raise HTTPException(status_code=503, detail=f"{name} is not set")


def _tick_thread(budget: float) -> None:
    env = _env()
    try:
        _tick_state["last"] = jobs.tick(env, budget)
    except Exception as e:
        log(f"tick stopped: {e.__class__.__name__}: {str(e)[:200]}")
        _tick_state["last"] = {"error": e.__class__.__name__}
    finally:
        env.store.close()
        _tick_state.update(running=False, finishedAt=_now())
        _tick_lock.release()


def _start_tick() -> bool:
    if not _tick_lock.acquire(blocking=False):
        return False
    _tick_state.update(running=True, startedAt=_now(), finishedAt=None)
    threading.Thread(target=_tick_thread, args=(float(os.environ.get("PAPERS_TICK_SECONDS", "420")),), daemon=True).start()
    return True


@app.post("/internal/jobs/enqueue-crawls")
def enqueue_crawls(x_heymey_jobs_secret: str | None = Header(default=None), x_heymey_papers_secret: str | None = Header(default=None)) -> dict:
    _check_jobs(x_heymey_jobs_secret, x_heymey_papers_secret)
    _need_db()
    env = _env()
    try:
        return {"enqueued": jobs.enqueue_due_crawls(env)}
    finally:
        env.store.close()


@app.post("/internal/jobs/rekey")
def rekey(limit: int = 300, force: bool = False, x_heymey_jobs_secret: str | None = Header(default=None), x_heymey_papers_secret: str | None = Header(default=None)) -> dict:
    """Queue a fresh read of stuck answer keys and a fresh pairing of papers without a key (idempotent; see KEY_PARSING.md)."""
    _check_jobs(x_heymey_jobs_secret, x_heymey_papers_secret)
    _need_db()
    env = _env()
    try:
        return {"queued": jobs.rekey(env, max(1, min(limit, 1000)), force)}
    finally:
        env.store.close()


@app.post("/internal/jobs/tick")
def tick(x_heymey_jobs_secret: str | None = Header(default=None), x_heymey_papers_secret: str | None = Header(default=None)) -> dict:
    """Start one bounded chunk of queue work in the background (at most PAPERS_TICK_SECONDS) and answer at once."""
    _check_jobs(x_heymey_jobs_secret, x_heymey_papers_secret)
    _need_db()
    return {"started": _start_tick()}


@app.get("/internal/pipeline/status")
def pipeline_status(x_heymey_jobs_secret: str | None = Header(default=None), x_heymey_papers_secret: str | None = Header(default=None)) -> dict:
    """Queue, file, draft and source counts for Desk."""
    _check_jobs(x_heymey_jobs_secret, x_heymey_papers_secret)
    from .store import Store

    if not os.environ.get("DATABASE_URL"):
        raise HTTPException(status_code=503, detail="DATABASE_URL is not set")
    store = Store()
    try:
        return jsonable_encoder({**store.counts(), "tick": _tick_state, "log": list(_log)[-20:]})
    finally:
        store.close()


@app.get("/")
def health() -> dict:
    return {"ok": True, "service": "heymey-papers"}


@app.post("/run")
def run(x_heymey_papers_secret: str | None = Header(default=None)) -> dict:
    _check(x_heymey_papers_secret)
    for name in ("CLOUDINARY_URL", "HEYMEY_API_URL"):
        if not os.environ.get(name):
            raise HTTPException(status_code=503, detail=f"{name} is not set")
    if os.environ.get("DATABASE_URL"):
        # The queue-based pipeline: queue a crawl of every enabled source, then work the queue.
        env = _env()
        try:
            queued = jobs.enqueue_due_crawls(env, force=True)
        finally:
            env.store.close()
        started = _start_tick()
        return {"started": started, "message": f"Queued {queued} source crawls. New papers appear in Desk as hidden within a few minutes."}
    with _lock:
        if _state["running"]:
            return {"started": False, "message": "A fetch is already running. Check back in a few minutes."}
        _state.update(
            running=True,
            startedAt=_now(),
            finishedAt=None,
            found=0,
            uploaded=0,
            errors=0,
            questions=0,
            figures=0,
            notices=0,
            noticesQueued=0,
            reported={"created": 0, "updated": 0, "unchanged": 0, "refused": 0},
        )
    cloudinary.config(secure=True)  # reads CLOUDINARY_URL
    threading.Thread(target=run_once, daemon=True).start()
    return {"started": True, "message": "Started. New papers appear in Desk as hidden within a few minutes."}


@app.get("/status")
def status(x_heymey_papers_secret: str | None = Header(default=None)) -> dict:
    _check(x_heymey_papers_secret)
    return {**_state, "log": list(_log)[-20:], "time": time.time()}
