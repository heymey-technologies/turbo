"""The daily run (r24): one bounded pass of the whole pipeline, started by GitHub Actions at 03:00 IST.

    watch   hash the official index pages in sources.yaml; a changed page queues its source first (watch.py)
    revive  dead jobs from earlier days get one fresh set of attempts (failures are retried the next day, not in a loop)
    queue   one crawl per enabled source, optionally only the sources that feed the chosen exams
    work    the job queue (crawl, download, OCR, parse, map with auto-check) until it is empty or the budget is spent
    record  a PaperRun row with the summary, and one Desk notification for reviewers

Every step is idempotent: the crawl keys carry the date, so running the workflow twice in a day queues nothing new, and
a run that is cut off simply leaves the rest of the queue for the next run (or for pg_cron ticks on Render).
Nothing here approves or publishes: drafts stay pending until a person decides in Desk.
"""

from __future__ import annotations

import time
from collections import Counter
from datetime import datetime, timezone

from . import coverage, jobs

REVIEW_ROLES = ["REVIEWER", "OPS", "ADMIN"]
REVIVE_AFTER_HOURS = 20
REVIVE_WITHIN_DAYS = 14


def select_sources(enabled: list[str], exams: list[str]) -> list[str]:
    """Enabled sources, or only those that feed one of `exams` (catalogue codes)."""
    if not exams:
        return sorted(enabled)
    wanted = {s for e in exams for s in coverage.sources_for(e)}
    return sorted(s for s in enabled if s in wanted)


def _merge(total: dict, part: dict) -> None:
    for k, v in (part.get("ran") or {}).items():
        total["ran"][k] += v
    total["failed"] += int(part.get("failed", 0))
    total["deferred"] += int(part.get("deferred", 0))


def run_daily(env: jobs.Env, *, trigger: str, exams: list[str], budget_seconds: float, tick_seconds: float = 300,
              now: datetime | None = None, clock=time.monotonic) -> dict:
    store = env.store
    day = (now or datetime.now(timezone.utc)).strftime("%Y%m%d")
    enabled = [s.name for s in store.sources(True)]
    chosen = select_sources(enabled, exams)
    before = store.review_counts()
    run_id = store.start_run(trigger, exams, chosen)
    total: dict = {"ran": Counter(), "failed": 0, "deferred": 0}
    status, error = "ok", None
    revived = queued = remaining = published = 0
    try:
        revived = store.revive_dead(REVIVE_AFTER_HOURS, REVIVE_WITHIN_DAYS)
        if env.watch is not None:
            try:  # a watcher failure never stops the crawl: the pages are read again tomorrow
                env.watch(day)
            except Exception as e:
                env.log(f"page watcher failed: {e.__class__.__name__}")
                status = "partial"
        queued = sum(1 for sid in chosen if store.enqueue("crawl", sid, sid, {}, priority=2, key=f"crawl:{sid}:daily:{day}"))
        t0 = clock()
        while clock() - t0 < budget_seconds:
            part = jobs.tick(env, min(tick_seconds, budget_seconds - (clock() - t0)))
            _merge(total, part)
            if not part.get("ran") and not part.get("deferred"):
                break  # nothing due: the queue is empty or only holds back-off retries
        remaining = store.due_jobs()
        if env.auto_publish is not None:
            try:  # the API decides (setting papers.auto_publish); a failure here never loses the run's work
                published = int(env.auto_publish().get("published", 0))
            except Exception as e:
                env.log(f"auto-publish call failed: {e.__class__.__name__}")
                status = "partial"
        if total["failed"] or remaining:
            status = "partial"
    except Exception as e:  # recorded, then re-raised so the workflow run is red
        status, error = "failed", f"{e.__class__.__name__}: {str(e)[:400]}"
        raise
    finally:
        after = store.review_counts()
        summary = {
            "sources": len(chosen),
            "crawlsQueued": queued,
            "revived": revived,
            "ran": dict(total["ran"]),
            "failed": total["failed"],
            "deferred": total["deferred"],
            "left": remaining,
            "newDrafts": max(0, after["drafts"] - before["drafts"]),
            "autoChecked": after["autoChecked"],
            "autoPublished": published,
            "manual": after["manual"],
        }
        store.finish_run(run_id, status, summary, error)
        store.notify_desk(
            dedupe_key=f"papers-run:{run_id}",
            title=_title(summary, status),
            body=_body(summary, status, error),
            count=summary["autoChecked"] + summary["manual"],
        )
    return {"runId": run_id, "status": status, **summary}


def _title(s: dict, status: str) -> str:
    if status == "failed":
        return "Papers run stopped with an error"
    if s["newDrafts"] == 0:
        return "Papers run: no new questions"
    return f"Papers run: {s['newDrafts']} new questions to review"


def _body(s: dict, status: str, error: str | None) -> str:
    parts = [
        *([f"{s['autoPublished']} auto-checked questions were published with the learner label."] if s.get("autoPublished") else []),
        f"{s['autoChecked']} pending questions passed every automatic check and can be approved together;",
        f"{s['manual']} need a closer look.",
        f"Sources read: {s['sources']}. Jobs failed: {s['failed']}, still queued: {s['left']}.",
    ]
    if status == "failed" and error:
        parts.append(f"Error: {error[:200]}")
    return " ".join(parts)
