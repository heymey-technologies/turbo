"""Postgres fixtures. The job tests need a real Postgres (the queue uses FOR UPDATE SKIP LOCKED):

  docker run -d --name pgtest -e POSTGRES_PASSWORD=test -p 55432:5432 postgres:16
  TEST_DATABASE_URL=postgresql://postgres:test@localhost:55432/postgres pytest

Without TEST_DATABASE_URL those tests are skipped (CI sets it from a service container).
"""

from __future__ import annotations

import os
from pathlib import Path

import psycopg
import pytest

SQL_DIR = Path(__file__).resolve().parents[3] / "infra" / "supabase" / "sql"

PREREQ = """
CREATE TABLE "Topic" ("id" uuid PRIMARY KEY, "code" text UNIQUE NOT NULL, "name" text NOT NULL, "retiredAt" timestamptz);
CREATE TABLE "TopicExamTag" ("topicId" uuid NOT NULL, "examCode" text NOT NULL);
CREATE TABLE "DeskNotification" ("id" uuid PRIMARY KEY, "dedupeKey" text UNIQUE NOT NULL, "type" text NOT NULL, "title" text NOT NULL,
  "body" text NOT NULL, "section" text NOT NULL, "count" int NOT NULL DEFAULT 0, "roles" text[], "createdAt" timestamp(3) NOT NULL,
  "updatedAt" timestamp(3) NOT NULL);
CREATE TABLE "Question" ("id" uuid PRIMARY KEY, "pyqExamCode" text, "status" text NOT NULL, "currentVersion" int NOT NULL DEFAULT 1);
CREATE TABLE "QuestionVersion" ("questionId" uuid NOT NULL, "version" int NOT NULL, "stem" text NOT NULL, "options" jsonb NOT NULL);
"""
TABLES = [
    "PaperDraftMeta", "PaperKeyEntry", "PaperPageText", "PaperJob", "PaperCandidate", "PaperFile", "PaperCrawlEvent",
    "PaperQuestionDraft", "Topic", "TopicExamTag", "PaperUpload", "PaperRun", "DeskNotification", "Question", "QuestionVersion",
]


def draft_sql() -> str:
    """PaperQuestionDraft and its indexes, as 003_tracks_content.sql (generated from Prisma) creates them."""
    stmts = (SQL_DIR / "003_tracks_content.sql").read_text(encoding="utf8").split(";\n")
    return ";\n".join(s for s in stmts if '"PaperQuestionDraft"' in s and "FOREIGN KEY" not in s) + ";\n"


def pipeline_sql() -> str:
    """The tables of 010_papers_pipeline.sql. Its views read Prisma tables this fixture does not create."""
    text = (SQL_DIR / "010_papers_pipeline.sql").read_text(encoding="utf8")
    return text.split("-- Views.", 1)[0] + "COMMIT;\n"


def seed_sql_file() -> str:
    """The registry seed, 020_seed_paper_sources.sql."""
    return (SQL_DIR / "020_seed_paper_sources.sql").read_text(encoding="utf8").split("-- Verify", 1)[0]


@pytest.fixture(scope="session")
def pg_url() -> str:
    url = os.environ.get("TEST_DATABASE_URL")
    if not url:
        pytest.skip("TEST_DATABASE_URL is not set")
    with psycopg.connect(url, autocommit=True) as c:
        c.execute("DROP SCHEMA public CASCADE")
        c.execute("CREATE SCHEMA public")
        c.execute(draft_sql())
        c.execute(PREREQ)
        c.execute(pipeline_sql())
        c.execute(pipeline_sql())  # running it twice must be harmless
        c.execute(seed_sql_file())
        c.execute(seed_sql_file())
        auto = (SQL_DIR / "022_papers_auto.sql").read_text(encoding="utf8")
        c.execute(auto)
        c.execute(auto)
    return url


@pytest.fixture()
def store(pg_url):
    from app.store import Store

    s = Store(pg_url)
    for t in TABLES:
        s.q(f'TRUNCATE "{t}" RESTART IDENTITY CASCADE')
    s.q('DELETE FROM "PaperSource"')
    yield s
    s.close()
