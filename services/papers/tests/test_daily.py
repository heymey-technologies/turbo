"""The daily run against a real Postgres: auto-check sorting, the run log, the Desk notice, next-day retries."""

from __future__ import annotations

from datetime import datetime, timezone

from app import daily
from tests.test_jobs import World, make_env, world  # noqa: F401  (fixture)

NOW = datetime(2026, 12, 3, 21, 30, tzinfo=timezone.utc)


def test_select_sources_by_exam():
    enabled = ["ctet", "icai", "tnpsc", "upsc-wayback"]
    assert daily.select_sources(enabled, []) == enabled
    assert daily.select_sources(enabled, ["tnpsc-group-4"]) == ["tnpsc"]
    assert daily.select_sources(enabled, ["ca-final", "nda"]) == ["icai", "upsc-wayback"]
    assert daily.select_sources(enabled, ["placements"]) == []


def test_daily_run_sorts_drafts_logs_the_run_and_tells_desk(store, world):  # noqa: F811
    env = make_env(store, world)
    out = daily.run_daily(env, trigger="schedule", exams=[], budget_seconds=60, now=NOW)
    assert out["status"] == "ok" and out["sources"] == 1 and out["crawlsQueued"] == 1
    assert out["newDrafts"] > 0 and out["autoChecked"] + out["manual"] == out["newDrafts"]
    # The keyed January paper passes; the July paper has no key, so it waits for a person.
    rows = store.q(
        'SELECT d."sourceUrl", d."status", m."reviewState", m."autoCheckReasons" FROM "PaperDraftMeta" m JOIN "PaperQuestionDraft" d ON d."id" = m."draftId"'
    )
    jan = [r for r in rows if "Jan2024" in r["sourceUrl"]]
    jul = [r for r in rows if "July2023" in r["sourceUrl"]]
    assert jan and all(r["reviewState"] == "auto_checked" and r["autoCheckReasons"] == [] for r in jan)
    assert jul and all(r["reviewState"] == "manual" and "answer_from_official_key" in r["autoCheckReasons"] for r in jul)
    # Auto-check never approves.
    assert all(r["status"] == "pending" for r in rows)
    run = store.q('SELECT * FROM "PaperRun"')[0]
    assert run["status"] == "ok" and run["trigger"] == "schedule" and run["finishedAt"] is not None
    assert run["summary"]["autoChecked"] == len(jan)
    note = store.q('SELECT * FROM "DeskNotification"')[0]
    assert note["section"] == "paperQuestions" and note["type"] == "papers_run" and str(len(jan)) in note["body"]


def test_running_twice_a_day_queues_nothing_new(store, world):  # noqa: F811
    env = make_env(store, world)
    daily.run_daily(env, trigger="schedule", exams=[], budget_seconds=60, now=NOW)
    again = daily.run_daily(env, trigger="workflow_dispatch", exams=[], budget_seconds=60, now=NOW)
    assert again["crawlsQueued"] == 0 and again["newDrafts"] == 0
    assert len(store.q('SELECT * FROM "PaperRun"')) == 2


def test_dead_jobs_are_retried_the_next_day_only(store, world):  # noqa: F811
    store.enqueue("download", "https://ctet.nic.in/docs/x.pdf", "ctet", {}, key="download:x")
    store.q('UPDATE "PaperJob" SET "state" = \'dead\', "attempts" = 5, "updatedAt" = now() - interval \'1 hour\'')
    assert store.revive_dead(20, 14) == 0  # died an hour ago: not yet
    store.q('UPDATE "PaperJob" SET "updatedAt" = now() - interval \'21 hours\'')
    assert store.revive_dead(20, 14) == 1
    row = store.q('SELECT "state", "attempts" FROM "PaperJob"')[0]
    assert row["state"] == "queued" and row["attempts"] == 0
    store.q('UPDATE "PaperJob" SET "state" = \'dead\', "updatedAt" = now() - interval \'2 days\', "createdAt" = now() - interval \'15 days\'')
    assert store.revive_dead(20, 14) == 0  # two weeks of retries is enough; it stays dead and visible


def test_exam_filter_with_no_source_still_logs_a_run(store, world):  # noqa: F811
    env = make_env(store, world)
    out = daily.run_daily(env, trigger="workflow_dispatch", exams=["placements"], budget_seconds=5, now=NOW)
    assert out["sources"] == 0 and out["crawlsQueued"] == 0 and out["status"] == "ok"
    assert store.q('SELECT "examFilter" FROM "PaperRun"')[0]["examFilter"] == ["placements"]


def test_daily_run_asks_the_api_to_auto_publish_and_logs_topic_tags(store, world):  # noqa: F811
    env = make_env(store, world)
    calls = []
    env.auto_publish = lambda: calls.append(1) or {"enabled": True, "published": 3}
    out = daily.run_daily(env, trigger="schedule", exams=[], budget_seconds=60, now=NOW)
    assert calls == [1] and out["autoPublished"] == 3
    assert "3 auto-checked questions were published" in store.q('SELECT "body" FROM "DeskNotification"')[0]["body"]


def test_auto_publish_failure_marks_the_run_partial(store, world):  # noqa: F811
    env = make_env(store, world)

    def boom():
        raise RuntimeError("api down")

    env.auto_publish = boom
    out = daily.run_daily(env, trigger="schedule", exams=[], budget_seconds=60, now=NOW)
    assert out["status"] == "partial" and out["autoPublished"] == 0
