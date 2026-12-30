"""Command line for local runs: `python -m app.cli <command>`.

  sources                      list the source registry (from the database when DATABASE_URL is set, else the built-in seed)
  seed-sql                     print the INSERT statements for infra/supabase/sql/020_seed_paper_sources.sql
  hosts                        every host of every enabled source, one per line (for the API's official-host list)
  crawl <source> [--pages N]   read one source and print the PDF candidates it finds; writes nothing
  parse-file <pdf> [--key <pdf>] [--ocr] [--no-figures]
                               read a local PDF and print the draft questions as JSON; writes nothing
  enqueue [--force]            queue crawls for due sources (needs DATABASE_URL)
  tick [--seconds N]           work the queue for N seconds (needs DATABASE_URL, CLOUDINARY_URL, HEYMEY_API_URL, PAPERS_SERVICE_SECRET)
  status                       queue, file and draft counts (needs DATABASE_URL)
  daily [--exams a,b] [--budget-minutes N] [--trigger T]
                               one bounded daily run: revive, queue crawls, work the queue, log the run, notify Desk
  news [--dry-run]             read the official notice pages of the offered exams and send new notices to HeyMey. No PDF, database or
                               Cloudinary (needs HEYMEY_API_URL, PAPERS_SERVICE_SECRET). Runs about once a week in GitHub Actions
  local [--exams a,b] [--library DIR] [--budget-minutes N]
                               past papers, run by hand on your own computer: every file is downloaded once, kept in the library
                               folder, shrunk and uploaded (settings from services/papers/.env; see README)
  coverage [--markdown]        which official source feeds each catalogue exam, or why none can
  cleanup-drafts [--exam E] [--limit N] [--seconds S] [--dry-run]
                               model repair of OCR garble in pending drafts (needs DATABASE_URL, OPENROUTER_API_KEY, AI_MODEL_PRIMARY)
  cleanup-undo [--draft ID] [--exam E]
                               restore the stored original text of drafts the repair changed
  watch [--dry-run] [--only id]
                               hash the official index pages in sources.yaml; a change queues that source's crawl and tells Desk
"""

from __future__ import annotations

import argparse
import io
import json
import sys
from pathlib import Path

from . import jobs, ocr
from .adapters import discover_source
from .crawler import PoliteSession
from .questions import extract_paper, key_text, parse_key, read_key
from .registry import SEED, Source, seed_sql


def _sources() -> list[Source]:
    import os

    if os.environ.get("DATABASE_URL"):
        from .store import Store

        store = Store()
        try:
            return store.sources(enabled_only=False)
        finally:
            store.close()
    return list(SEED)


def cmd_sources(_a: argparse.Namespace) -> int:
    for s in _sources():
        print(f"{'on ' if s.enabled else 'off'} {s.name:<14} {s.adapter:<14} every {s.crawl_every_hours:>3}h  {', '.join(s.seeds)}")
    return 0


def cmd_hosts(_a: argparse.Namespace) -> int:
    hosts = sorted({h for s in _sources() if s.enabled for h in s.hosts})
    print("\n".join(hosts))
    return 0


def cmd_crawl(a: argparse.Namespace) -> int:
    src = next((s for s in _sources() if s.name == a.source), None)
    if src is None:
        print(f"unknown source {a.source}", file=sys.stderr)
        return 2
    session = PoliteSession(src.hosts)
    d = discover_source(session, src, lambda m: print(m, file=sys.stderr), lambda k, u, det: print(f"[{k}] {u} {det or ''}", file=sys.stderr), max_pages=a.pages)
    print(json.dumps({"status": d.status, "pagesRead": d.pages, "robots": session.robots_status, "candidates": [c.as_row() for c in d.candidates]}, indent=2))
    return 0


def cmd_parse_file(a: argparse.Namespace) -> int:
    data = Path(a.pdf).read_bytes()
    key = None
    if a.key:
        key = parse_key(key_text(Path(a.key).read_bytes()))
    ocr_lines = None
    if a.ocr:
        if not ocr.available():
            print("Tesseract is not installed", file=sys.stderr)
            return 2
        n = ocr.page_count(data)
        have = ocr.pages_with_text(data, list(range(n)))
        ocr_lines = {p.page: p.lines for p in ocr.ocr_pages(data, [i for i in range(n) if i not in have])}
    res = extract_paper(data, key, ocr_lines=ocr_lines, crop_figures=not a.no_figures)
    out = {
        "pages": res.pages, "expected": res.expected, "confidence": res.confidence, "sections": res.sections, "flags": res.flags,
        "questions": [
            {"number": q.number, "section": q.section, "stem": q.stem, "options": q.options, "answer": q.answer, "confidence": q.confidence,
             "needsReview": q.needs_review, "flags": q.flags, "figure": q.has_figure, "altStem": q.alt_stem}
            for q in res.questions
        ],
    }
    print(json.dumps(out, indent=2, ensure_ascii=False))
    return 0


def cmd_key(a: argparse.Namespace) -> int:
    kp = read_key(Path(a.pdf).read_bytes())
    print(json.dumps({"readable": kp.readable, "answers": kp.answers, "flags": kp.flags, "series": kp.series, "sections": kp.sections}, indent=2))
    return 0


def _with_env():
    from . import main

    return main._env()


def cmd_enqueue(a: argparse.Namespace) -> int:
    env = _with_env()
    try:
        print(json.dumps({"enqueued": jobs.enqueue_due_crawls(env, force=a.force)}))
    finally:
        env.store.close()
    return 0


def cmd_tick(a: argparse.Namespace) -> int:
    env = _with_env()
    try:
        print(json.dumps(jobs.tick(env, a.seconds)))
    finally:
        env.store.close()
    return 0


def cmd_status(_a: argparse.Namespace) -> int:
    from fastapi.encoders import jsonable_encoder

    from .store import Store

    store = Store()
    try:
        print(json.dumps(jsonable_encoder(store.counts()), indent=2))
    finally:
        store.close()
    return 0


def cmd_daily(a: argparse.Namespace) -> int:
    from . import daily

    exams = [e.strip() for e in (a.exams or "").split(",") if e.strip()]
    env = _with_env()
    try:
        out = daily.run_daily(env, trigger=a.trigger, exams=exams, budget_seconds=a.budget_minutes * 60)
    finally:
        env.store.close()
    print(json.dumps(out))
    # A partial run is normal (the rest waits for tomorrow); only a crash fails the workflow.
    return 0


def cmd_news(a: argparse.Namespace) -> int:
    from datetime import date

    from . import news, storage

    problems: list[str] = []
    found, read = news.collect(PoliteSession(set(news.HOSTS)), problems.append, date.today())
    items = [n.as_item() for n in found]
    out: dict = {"pagesRead": read, "pages": len(news.PAGES), "notices": len(items), "problems": problems}
    if a.dry_run:
        print(json.dumps({**out, "items": items}, indent=2, ensure_ascii=False))
        return 0
    created = published = 0
    for i in range(0, len(items), 100):
        res = storage.report_notices(items[i : i + 100])
        created += int(res.get("created", 0))
        published += int(res.get("published", 0))
        problems += [f"the API refused {link}" for link in res.get("refused") or []]
    print(json.dumps({**out, "new": created, "publishedAsAlerts": published}))
    return 0 if read else 1  # no page answered: the job is broken, not "no news"


def _load_env(path: Path) -> None:
    """KEY=value lines of a git-ignored file. A value already set in the shell wins."""
    import os

    if not path.exists():
        return
    for line in path.read_text(encoding="utf-8-sig").splitlines():
        name, eq, value = line.strip().partition("=")
        if eq and name and not name.startswith("#"):
            os.environ.setdefault(name.strip(), value.strip().strip("\"'"))


def cmd_local(a: argparse.Namespace) -> int:
    import os

    from . import coverage, daily
    from .library import Library

    here = Path(__file__).resolve().parents[1]
    _load_env(here / ".env")
    missing = [n for n in ("DATABASE_URL", "CLOUDINARY_URL", "HEYMEY_API_URL", "PAPERS_SERVICE_SECRET") if not os.environ.get(n)]
    if missing:
        print(f"Not set: {', '.join(missing)}. Add them to {here / '.env'} (see README, 'Past papers on your own computer').", file=sys.stderr)
        return 2
    os.environ.setdefault("PAPERS_MAX_PDF_MB", "80")
    if os.name == "nt":  # the Windows installer does not put Tesseract on PATH
        os.environ["PATH"] += os.pathsep + str(Path(os.environ.get("ProgramFiles", "C:/Program Files")) / "Tesseract-OCR")
    if not ocr.available():
        print("Tesseract is not installed: scanned papers are saved and uploaded, but their questions are not read.", file=sys.stderr)
    exams = [e.strip() for e in (a.exams or "").split(",") if e.strip()] or list(coverage.OFFERED)
    env = _with_env()
    try:
        lib = Library(Path(a.library), env.upload_pdf, env.fetch_stored)
        env.upload_pdf, env.fetch_stored, env.saved, env.watch = lib.upload_pdf, lib.fetch_stored, lib.saved, None
        chosen = daily.select_sources([s.name for s in env.store.sources(True)], exams)
        reopened = env.store.reopen_downloads(chosen)
        out = daily.run_daily(env, trigger="cli", exams=exams, budget_seconds=a.budget_minutes * 60)
    finally:
        env.store.close()
    print(json.dumps({**out, "reopenedDownloads": reopened, "library": str(Path(a.library).resolve())}))
    return 0


def cmd_watch(a: argparse.Namespace) -> int:
    from datetime import datetime, timezone

    from . import watch

    pages = [p for p in watch.load_pages() if not a.only or p.id == a.only]
    if a.dry_run:  # prints what would be fetched, touches nothing (no network, no database)
        print(json.dumps([{"id": p.id, "url": p.url, "rate_limit_seconds": p.rate_limit_seconds, "source": p.source} for p in pages], indent=2))
        return 0
    from .store import Store

    store = Store()
    try:
        day = datetime.now(timezone.utc).strftime("%Y%m%d")
        out = watch.run_watch(
            pages,
            watch.session_for,
            store,
            queue_crawl=lambda sid, key: bool(store.enqueue("crawl", sid, sid, {}, priority=1, key=key)),
            notify=lambda key, title, body, count: store.notify_desk(key, title, body, count),
            day=day,
        )
    finally:
        store.close()
    print(json.dumps(out))
    return 0


def cmd_cleanup_drafts(a: argparse.Namespace) -> int:
    from dataclasses import asdict

    from . import rewrite
    from .llm import OpenRouterClient
    from .store import Store

    store = Store()
    try:
        client = OpenRouterClient(ledger=store)
        rep = rewrite.run(store, client, limit=a.limit, seconds=a.seconds, exam=a.exam or None, dry_run=a.dry_run)
    finally:
        store.close()
    print(json.dumps(asdict(rep)))
    return 0


def cmd_cleanup_undo(a: argparse.Namespace) -> int:
    from .store import Store

    store = Store()
    try:
        print(json.dumps({"restored": store.cleanup_undo(a.draft or None, a.exam or None)}))
    finally:
        store.close()
    return 0


def cmd_coverage(a: argparse.Namespace) -> int:
    from .coverage import table

    rows = table()
    if a.markdown:
        print("| Exam | Sources | Status | Note |")
        print("| --- | --- | --- | --- |")
        for r in rows:
            print("| " + " | ".join(r) + " |")
    else:
        for code, src, status, note in rows:
            print(f"{code:<20} {status:<9} {src:<28} {note}")
    return 0


def main(argv: list[str] | None = None) -> int:
    for stream in (sys.stdout, sys.stderr):  # a Windows console is not UTF-8 by default and stops at the first Tamil letter
        if isinstance(stream, io.TextIOWrapper):
            stream.reconfigure(encoding="utf-8")
    p = argparse.ArgumentParser(prog="python -m app.cli", description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = p.add_subparsers(dest="cmd", required=True)
    sub.add_parser("sources").set_defaults(fn=cmd_sources)
    sub.add_parser("hosts").set_defaults(fn=cmd_hosts)
    sub.add_parser("seed-sql").set_defaults(fn=lambda _a: print(seed_sql(), end="") or 0)
    c = sub.add_parser("crawl")
    c.add_argument("source")
    c.add_argument("--pages", type=int, default=15)
    c.set_defaults(fn=cmd_crawl)
    pf = sub.add_parser("parse-file")
    pf.add_argument("pdf")
    pf.add_argument("--key")
    pf.add_argument("--ocr", action="store_true")
    pf.add_argument("--no-figures", action="store_true")
    pf.set_defaults(fn=cmd_parse_file)
    k = sub.add_parser("parse-key")
    k.add_argument("pdf")
    k.set_defaults(fn=cmd_key)
    e = sub.add_parser("enqueue")
    e.add_argument("--force", action="store_true")
    e.set_defaults(fn=cmd_enqueue)
    t = sub.add_parser("tick")
    t.add_argument("--seconds", type=float, default=300)
    t.set_defaults(fn=cmd_tick)
    sub.add_parser("status").set_defaults(fn=cmd_status)
    dl = sub.add_parser("daily")
    dl.add_argument("--exams", default="")
    dl.add_argument("--budget-minutes", type=float, default=300)
    dl.add_argument("--trigger", default="cli", choices=["schedule", "workflow_dispatch", "desk", "cli"])
    dl.set_defaults(fn=cmd_daily)
    n = sub.add_parser("news")
    n.add_argument("--dry-run", action="store_true")
    n.set_defaults(fn=cmd_news)
    lo = sub.add_parser("local")
    lo.add_argument("--exams", default="")
    lo.add_argument("--library", default=str(Path(__file__).resolve().parents[1] / "library"))
    lo.add_argument("--budget-minutes", type=float, default=120)
    lo.set_defaults(fn=cmd_local)
    w = sub.add_parser("watch")
    w.add_argument("--dry-run", action="store_true")
    w.add_argument("--only", default="")
    w.set_defaults(fn=cmd_watch)
    cd = sub.add_parser("cleanup-drafts")
    cd.add_argument("--exam", default="")
    cd.add_argument("--limit", type=int, default=60)
    cd.add_argument("--seconds", type=float, default=240)
    cd.add_argument("--dry-run", action="store_true")
    cd.set_defaults(fn=cmd_cleanup_drafts)
    cu = sub.add_parser("cleanup-undo")
    cu.add_argument("--draft", default="")
    cu.add_argument("--exam", default="")
    cu.set_defaults(fn=cmd_cleanup_undo)
    cv = sub.add_parser("coverage")
    cv.add_argument("--markdown", action="store_true")
    cv.set_defaults(fn=cmd_coverage)
    args = p.parse_args(argv)
    return int(args.fn(args))


if __name__ == "__main__":
    raise SystemExit(main())
