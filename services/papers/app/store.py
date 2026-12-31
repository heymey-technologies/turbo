"""Postgres access for the pipeline (r22). One class, plain SQL, no ORM.

`DATABASE_URL` is the Supabase transaction pooler (port 6543). psycopg talks to it with server-side prepared statements
off, and Prisma-only query parameters (`pgbouncer`, `connection_limit`, `schema`) are removed. Every method is one
statement or one short transaction, so a crashed or restarted service loses nothing.
"""

from __future__ import annotations

import os
import socket
from dataclasses import dataclass
from datetime import datetime, timedelta, timezone
from typing import Any
from urllib.parse import parse_qsl, urlencode, urlparse, urlunparse

import psycopg
from psycopg.rows import dict_row
from psycopg.types.json import Jsonb

from .mapping import Topic
from .registry import Source

STALE_LOCK_MINUTES = 15
WORKER = f"{socket.gethostname()}:{os.getpid()}"


def clean_url(url: str) -> str:
    u = urlparse(url)
    q = [(k, v) for k, v in parse_qsl(u.query) if k not in {"pgbouncer", "connection_limit", "schema", "pool_timeout"}]
    return urlunparse(u._replace(query=urlencode(q)))


def utcnow() -> datetime:
    return datetime.now(timezone.utc)


@dataclass
class Job:
    id: str
    kind: str
    source_id: str | None
    ref: str
    payload: dict
    attempts: int
    max_attempts: int


class Store:
    def __init__(self, url: str | None = None) -> None:
        self.url = clean_url(url or os.environ["DATABASE_URL"])
        self._conn: psycopg.Connection | None = None

    # ------------------------------------------------------------ plumbing
    @property
    def conn(self) -> psycopg.Connection:
        if self._conn is None or self._conn.closed:
            self._conn = psycopg.connect(self.url, autocommit=True, prepare_threshold=None, row_factory=dict_row)  # type: ignore[arg-type]
        return self._conn

    def close(self) -> None:
        if self._conn is not None and not self._conn.closed:
            self._conn.close()

    def q(self, sql: str, args: tuple | dict = ()) -> list[dict]:
        try:
            with self.conn.cursor() as cur:
                cur.execute(sql, args or None)  # type: ignore[arg-type]
                return cur.fetchall() if cur.description else []  # type: ignore[return-value]
        except psycopg.OperationalError:
            self.close()  # a dropped pooler connection: the next call reconnects
            raise

    def one(self, sql: str, args: tuple | dict = ()) -> dict | None:
        rows = self.q(sql, args)
        return rows[0] if rows else None

    # ------------------------------------------------------------ sources
    @staticmethod
    def _source(r: dict) -> Source:
        cfg = r["config"] or {}
        return Source(
            name=r["id"],
            hosts=frozenset(r["hosts"]),
            seeds=tuple(r["seedUrls"]),
            exam=cfg.get("exam"),
            max_pages=r["maxPages"],
            exam_rules=tuple(tuple(x) for x in cfg.get("examRules", [])),
            adapter=r["adapter"],
            enabled=r["enabled"],
            crawl_every_hours=r["crawlEveryHours"],
            body=r["body"],
            notes=r["notes"],
        )

    def sources(self, enabled_only: bool = True) -> list[Source]:
        rows = self.q('SELECT * FROM "PaperSource"' + (' WHERE "enabled"' if enabled_only else "") + ' ORDER BY "id"')
        return [self._source(r) for r in rows]

    def source(self, source_id: str) -> Source | None:
        r = self.one('SELECT * FROM "PaperSource" WHERE "id" = %s', (source_id,))
        return self._source(r) if r else None

    def due_sources(self) -> list[str]:
        rows = self.q('SELECT "id" FROM "PaperSource" WHERE "enabled" AND coalesce("nextCrawlAt", now()) <= now() ORDER BY "nextCrawlAt" NULLS FIRST')
        return [r["id"] for r in rows]

    def finish_crawl(self, source_id: str, status: str, error: str | None, found: int, new: int, robots: dict, every_hours: int) -> None:
        # A source that failed or was refused is retried at the normal pace, never in a tight loop.
        self.q(
            'UPDATE "PaperSource" SET "lastCrawlAt" = now(), "nextCrawlAt" = now() + make_interval(hours => %s), "lastStatus" = %s, '
            '"lastError" = %s, "lastFound" = %s, "lastNew" = %s, "robotsStatus" = %s, "updatedAt" = now() WHERE "id" = %s',
            (every_hours, status, error, found, new, Jsonb(robots), source_id),
        )

    def event(self, source_id: str, event: str, url: str | None = None, detail: str | None = None) -> None:
        self.q('INSERT INTO "PaperCrawlEvent" ("sourceId", "url", "event", "detail") VALUES (%s, %s, %s, %s)', (source_id, url, event, (detail or "")[:500]))

    # ------------------------------------------------------------ candidates
    def upsert_candidate(self, c: dict) -> bool:
        """Returns True when the URL was not known before."""
        row = self.one(
            'INSERT INTO "PaperCandidate" ("url","sourceId","page","linkText","title","examCode","kind","year","language","confidence","fetchUrl","fetchSha1") '
            "VALUES (%(url)s,%(source)s,%(page)s,%(text)s,%(title)s,%(exam)s,%(kind)s,%(year)s,%(language)s,%(confidence)s,%(fetchUrl)s,%(fetchSha1)s) "
            'ON CONFLICT ("url") DO UPDATE SET "lastSeenAt" = now(), "fetchUrl" = coalesce(EXCLUDED."fetchUrl", "PaperCandidate"."fetchUrl"), "fetchSha1" = coalesce(EXCLUDED."fetchSha1", "PaperCandidate"."fetchSha1") '
            "RETURNING (xmax = 0) AS inserted",
            {"fetchUrl": None, "fetchSha1": None, **c},
        )
        return bool(row and row["inserted"])

    def set_suggestion(self, url: str, exam: str, confidence: float) -> None:
        """An exam suggested for an unplaced row; Ops confirms it in Desk."""
        self.q('UPDATE "PaperCandidate" SET "suggestedExam" = %s, "suggestedConfidence" = %s WHERE "url" = %s', (exam, confidence, url))

    def upload_bytes(self, sha: str) -> bytes | None:
        """A PDF a person uploaded in Desk (PaperUpload), by its SHA-256."""
        row = self.one('SELECT "data" FROM "PaperUpload" WHERE "sha256" = %s', (sha,))
        return bytes(row["data"]) if row else None

    def candidate(self, url: str) -> dict | None:
        return self.one('SELECT * FROM "PaperCandidate" WHERE "url" = %s', (url,))

    def set_candidate(self, url: str, state: str, reason: str | None = None, file_id: str | None = None) -> None:
        self.q('UPDATE "PaperCandidate" SET "state" = %s, "reason" = %s, "fileId" = coalesce(%s::uuid, "fileId") WHERE "url" = %s', (state, reason, file_id, url))

    # ------------------------------------------------------------ files
    def file_by_sha(self, sha: str) -> dict | None:
        return self.one('SELECT * FROM "PaperFile" WHERE "sha256" = %s', (sha,))

    def file(self, file_id: str) -> dict | None:
        return self.one('SELECT * FROM "PaperFile" WHERE "id" = %s', (file_id,))

    def add_file(self, f: dict) -> str:
        row = self.one(
            'INSERT INTO "PaperFile" ("sha256","sourceId","sourceUrl","sourcePage","title","examCode","year","kind","language","paperKey",'
            '"bytes","pages","hasTextLayer","storageUrl","retrievedAt","fetchedFrom") VALUES (%(sha256)s,%(source)s,%(url)s,%(page)s,%(title)s,%(exam)s,'
            '%(year)s,%(kind)s,%(language)s,%(paper_key)s,%(bytes)s,%(pages)s,%(text_layer)s,%(storage_url)s,%(retrieved_at)s,%(fetched_from)s) '
            'ON CONFLICT ("sha256") DO UPDATE SET "updatedAt" = now() RETURNING "id"',
            {"fetched_from": None, **f},
        )
        assert row
        return str(row["id"])

    def add_alias(self, file_id: str, url: str) -> None:
        self.q('UPDATE "PaperFile" SET "alsoSeenAt" = array_append("alsoSeenAt", %s) WHERE "id" = %s AND NOT (%s = ANY("alsoSeenAt")) AND "sourceUrl" <> %s', (url, file_id, url, url))

    def update_file(self, file_id: str, **fields: Any) -> None:
        cols = {"status": "status", "pages": "pages", "has_text_layer": "hasTextLayer", "parse_confidence": "parseConfidence",
                "question_count": "questionCount", "expected_count": "expectedCount", "flags": "flags"}
        sets, args = [], []
        for k, v in fields.items():
            sets.append(f'"{cols[k]}" = %s')
            args.append(v)
        self.q(f'UPDATE "PaperFile" SET {", ".join(sets)}, "updatedAt" = now() WHERE "id" = %s', (*args, file_id))

    def link_answer_file(self, paper_id: str, answer_id: str) -> None:
        self.q('UPDATE "PaperFile" SET "answerFileId" = %s, "updatedAt" = now() WHERE "id" = %s', (answer_id, paper_id))

    def link_language_pair(self, english_id: str, tamil_id: str) -> None:
        self.q(
            'UPDATE "PaperFile" SET "languagePairId" = CASE WHEN "id" = %s THEN %s::uuid ELSE %s::uuid END, "updatedAt" = now() WHERE "id" IN (%s, %s)',
            (english_id, tamil_id, english_id, english_id, tamil_id),
        )

    def sibling_files(self, exam: str, year: int | None, kind: tuple[str, ...]) -> list[dict]:
        return self.q('SELECT * FROM "PaperFile" WHERE "examCode" = %s AND "year" IS NOT DISTINCT FROM %s AND "kind" = ANY(%s)', (exam, year, list(kind)))

    def key_candidates(self, exam: str, year: int | None, kind: tuple[str, ...]) -> list[dict]:
        """Key files of this exam from the paper's year, plus keys whose year is unknown (pairing treats those with care)."""
        return self.q(
            'SELECT * FROM "PaperFile" WHERE "examCode" = %s AND "kind" = ANY(%s) AND ("year" IS NOT DISTINCT FROM %s OR "year" IS NULL)',
            (exam, list(kind), year),
        )

    def papers_for_key(self, exam: str, year: int | None) -> list[dict]:
        """Question papers a key may belong to: the same year, or every year when the key has none."""
        return self.q(
            'SELECT * FROM "PaperFile" WHERE "examCode" = %s AND "kind" = \'question_paper\' AND (%s::int IS NULL OR "year" IS NOT DISTINCT FROM %s)',
            (exam, year, year),
        )

    def files_with_flag(self, kinds: tuple[str, ...], flag: str, limit: int) -> list[dict]:
        return self.q('SELECT * FROM "PaperFile" WHERE "kind" = ANY(%s) AND %s = ANY("flags") ORDER BY "updatedAt" LIMIT %s', (list(kinds), flag, limit))

    def page_count_text(self, file_id: str) -> int:
        row = self.one('SELECT count(*)::int AS n FROM "PaperPageText" WHERE "fileId" = %s', (file_id,))
        return int(row["n"]) if row else 0

    # ------------------------------------------------------------ jobs
    def enqueue(self, kind: str, ref: str, source_id: str | None = None, payload: dict | None = None, priority: int = 5,
                key: str | None = None, delay_seconds: int = 0) -> bool:
        """Add a job unless one with the same key already exists. A finished job with that key is re-opened only by `requeue`."""
        row = self.one(
            'INSERT INTO "PaperJob" ("kind","sourceId","ref","payload","priority","dedupeKey","runAfter") VALUES (%s,%s,%s,%s,%s,%s, now() + make_interval(secs => %s)) '
            'ON CONFLICT ("dedupeKey") DO NOTHING RETURNING "id"',
            (kind, source_id, ref, Jsonb(payload or {}), priority, key or f"{kind}:{ref}", delay_seconds),
        )
        return row is not None

    def requeue(self, key: str, delay_seconds: int = 0) -> None:
        self.q('UPDATE "PaperJob" SET "state" = \'queued\', "attempts" = 0, "runAfter" = now() + make_interval(secs => %s), "finishedAt" = NULL, "updatedAt" = now() WHERE "dedupeKey" = %s', (delay_seconds, key))

    def claim(self, limit: int = 1, kinds: tuple[str, ...] | None = None, worker: str = WORKER) -> list[Job]:
        """Lock up to `limit` due jobs. A job locked by a worker that died (no heartbeat for 15 minutes) is taken over."""
        rows = self.q(
            'UPDATE "PaperJob" SET "state" = \'running\', "lockedAt" = now(), "lockedBy" = %s, "attempts" = "attempts" + 1, "updatedAt" = now() '
            'WHERE "id" IN (SELECT "id" FROM "PaperJob" WHERE ("state" IN (\'queued\',\'failed\') AND "runAfter" <= now() OR '
            '"state" = \'running\' AND "lockedAt" < now() - make_interval(mins => %s)) AND "attempts" < "maxAttempts" '
            'AND (%s::text[] IS NULL OR "kind" = ANY(%s::text[])) ORDER BY "priority", "runAfter" LIMIT %s FOR UPDATE SKIP LOCKED) RETURNING *',
            (worker, STALE_LOCK_MINUTES, list(kinds) if kinds else None, list(kinds) if kinds else None, limit),
        )
        return [Job(str(r["id"]), r["kind"], r["sourceId"], r["ref"], r["payload"] or {}, r["attempts"], r["maxAttempts"]) for r in rows]

    def done(self, job_id: str) -> None:
        self.q('UPDATE "PaperJob" SET "state" = \'done\', "finishedAt" = now(), "lockedAt" = NULL, "lastError" = NULL, "updatedAt" = now() WHERE "id" = %s', (job_id,))

    def defer(self, job_id: str, seconds: int) -> None:
        """Put a job back without counting an attempt (a rate limit, not a failure)."""
        self.q('UPDATE "PaperJob" SET "state" = \'queued\', "attempts" = greatest(0, "attempts" - 1), "lockedAt" = NULL, "runAfter" = now() + make_interval(secs => %s), "updatedAt" = now() WHERE "id" = %s', (seconds, job_id))

    def fail(self, job_id: str, error: str, attempts: int, max_attempts: int) -> str:
        """Retry with exponential backoff (2, 4, 8 ... minutes), then mark dead. Returns the new state."""
        dead = attempts >= max_attempts
        delay = min(240, 2 ** attempts) * 60
        self.q(
            'UPDATE "PaperJob" SET "state" = %s, "lastError" = %s, "lockedAt" = NULL, "runAfter" = now() + make_interval(secs => %s), '
            '"finishedAt" = CASE WHEN %s THEN now() END, "updatedAt" = now() WHERE "id" = %s',
            ("dead" if dead else "failed", error[:500], delay, dead, job_id),
        )
        return "dead" if dead else "failed"

    def counts(self) -> dict:
        jobs = self.q('SELECT "kind", "state", count(*)::int AS n FROM "PaperJob" GROUP BY 1, 2')
        files = self.q('SELECT "status", count(*)::int AS n FROM "PaperFile" GROUP BY 1')
        drafts = self.one('SELECT count(*)::int AS total, count(*) FILTER (WHERE "needsReview")::int AS needs_review, count(*) FILTER (WHERE "duplicateOfId" IS NOT NULL)::int AS duplicates, count(*) FILTER (WHERE "topicId" IS NOT NULL)::int AS mapped FROM "PaperDraftMeta"') or {}
        sources = self.q('SELECT "id", "enabled", "lastStatus", "lastCrawlAt", "lastFound", "lastNew", "lastError" FROM "PaperSource" ORDER BY "id"')
        return {"jobs": jobs, "files": files, "drafts": drafts, "sources": sources}

    # ------------------------------------------------------------ page text and keys
    def save_page_text(self, file_id: str, page: int, lines: list[dict], ocr: bool, mean_conf: float | None) -> None:
        self.q('INSERT INTO "PaperPageText" ("fileId","page","lines","ocr","meanConf") VALUES (%s,%s,%s,%s,%s) ON CONFLICT ("fileId","page") DO UPDATE SET "lines" = EXCLUDED."lines", "ocr" = EXCLUDED."ocr", "meanConf" = EXCLUDED."meanConf"', (file_id, page, Jsonb(lines), ocr, mean_conf))

    def page_text(self, file_id: str) -> dict[int, list[dict]]:
        return {r["page"]: r["lines"] for r in self.q('SELECT "page", "lines" FROM "PaperPageText" WHERE "fileId" = %s ORDER BY "page"', (file_id,))}

    def ocr_pages_done(self, file_id: str) -> set[int]:
        return {r["page"] for r in self.q('SELECT "page" FROM "PaperPageText" WHERE "fileId" = %s', (file_id,))}

    def save_key(self, file_id: str, sections: list[dict[int, str]]) -> int:
        self.q('DELETE FROM "PaperKeyEntry" WHERE "fileId" = %s', (file_id,))
        n = 0
        for si, sec in enumerate(sections):
            for number, answer in sec.items():
                self.q('INSERT INTO "PaperKeyEntry" ("fileId","section","number","answer") VALUES (%s,%s,%s,%s)', (file_id, si, number, answer))
                n += 1
        return n

    def key(self, file_id: str) -> list[dict[int, str]]:
        out: dict[int, dict[int, str]] = {}
        for r in self.q('SELECT "section","number","answer" FROM "PaperKeyEntry" WHERE "fileId" = %s', (file_id,)):
            out.setdefault(r["section"], {})[r["number"]] = r["answer"]
        return [out[k] for k in sorted(out)]

    # ------------------------------------------------------------ drafts
    def draft_rows(self, source_url: str) -> list[dict]:
        """Drafts the API created for one official PDF (the API owns PaperQuestionDraft; we only read it)."""
        return self.q(
            'SELECT "id", "examCode", "year", "questionNo", "stem", "options", "correctOptionId", "answerKeySource", "sourceUrl", '
            '"sourceTitle", "retrievedAt", "imageUrls", "status" FROM "PaperQuestionDraft" WHERE "sourceUrl" = %s ORDER BY "questionNo"',
            (source_url,),
        )

    def save_meta(self, m: dict) -> None:
        self.q(
            'INSERT INTO "PaperDraftMeta" ("draftId","fileId","section","number","seq","confidence","needsReview","flags","ocr","altStem","altOptions","altScript","stemHash") '
            "VALUES (%(draft)s,%(file)s,%(section)s,%(number)s,%(seq)s,%(confidence)s,%(needs_review)s,%(flags)s,%(ocr)s,%(alt_stem)s,%(alt_options)s,%(alt_script)s,%(stem_hash)s) "
            'ON CONFLICT ("draftId") DO UPDATE SET "confidence" = EXCLUDED."confidence", "needsReview" = EXCLUDED."needsReview", "flags" = EXCLUDED."flags", '
            '"ocr" = EXCLUDED."ocr", "altStem" = EXCLUDED."altStem", "altOptions" = EXCLUDED."altOptions", "altScript" = EXCLUDED."altScript", "stemHash" = EXCLUDED."stemHash", "updatedAt" = now()',
            {**m, "alt_options": Jsonb(m["alt_options"])},
        )

    def set_alt(self, draft_id: str, script: str, stem: str, options: dict[str, str]) -> None:
        """Other-language text of one draft (the Tamil version of an English question)."""
        self.q(
            'UPDATE "PaperDraftMeta" SET "altScript" = %s, "altStem" = %s, "altOptions" = %s, "updatedAt" = now() WHERE "draftId" = %s',
            (script, stem[:4000], Jsonb(options), draft_id),
        )

    def drafts_of_file(self, file_id: str) -> list[dict]:
        return self.q(
            'SELECT d."id", d."questionNo", d."stem", d."options", d."status", d."correctOptionId", d."kind", m."section", m."number", m."seq", m."confidence", m."flags", m."stemHash" '
            'FROM "PaperDraftMeta" m JOIN "PaperQuestionDraft" d ON d."id" = m."draftId" WHERE m."fileId" = %s ORDER BY m."seq"',
            (file_id,),
        )

    def set_dup_and_topic(self, draft_id: str, dup_of: str | None, dup_score: float | None, topic_id: str | None, map_conf: float | None, method: str | None, needs_review: bool) -> None:
        self.q(
            'UPDATE "PaperDraftMeta" SET "duplicateOfId" = %s, "duplicateScore" = %s, "topicId" = %s, "mapConfidence" = %s, "mapMethod" = %s, "needsReview" = %s, "updatedAt" = now() WHERE "draftId" = %s',
            (dup_of, dup_score, topic_id, map_conf, method, needs_review, draft_id),
        )

    def set_review_state(self, draft_id: str, state: str, reasons: list[str]) -> None:
        """auto_checked or manual (sql 022). A hint for Desk only: the draft's own status stays pending until a person decides."""
        self.q(
            'UPDATE "PaperDraftMeta" SET "reviewState" = %s, "autoCheckReasons" = %s, "updatedAt" = now() WHERE "draftId" = %s',
            (state, reasons, draft_id),
        )

    # ------------------------------------------------------------ question clean-up (sql 036)
    def update_draft_text(self, draft_id: str, stem: str, options: list[dict]) -> None:
        self.q('UPDATE "PaperQuestionDraft" SET "stem" = %s, "options" = %s, "updatedAt" = now() WHERE "id" = %s AND "status" = %s', (stem, Jsonb(options), draft_id, "pending"))

    def reject_draft(self, draft_id: str, note: str) -> None:
        """Soft reject of a pending draft; a person can still reopen it in Desk."""
        self.q('UPDATE "PaperQuestionDraft" SET "status" = %s, "reviewNote" = %s, "updatedAt" = now() WHERE "id" = %s AND "status" = %s', ("rejected", note, draft_id, "pending"))

    # ------------------------------------------------------------ model repair of pending drafts (sql 070, see rewrite.py)
    def cleanup_candidates(self, limit: int, exam: str | None) -> list[dict]:
        """Pending drafts that no repair pass has handled yet (no PaperDraftCleanup row)."""
        return self.q(
            'SELECT d."id", d."stem", d."options", d."status", d."kind", m."flags" FROM "PaperQuestionDraft" d '
            'LEFT JOIN "PaperDraftMeta" m ON m."draftId" = d."id" LEFT JOIN "PaperDraftCleanup" c ON c."draftId" = d."id" '
            'WHERE d."status" = %s AND c."draftId" IS NULL AND (%s::text IS NULL OR d."examCode" = %s) ORDER BY d."createdAt", d."id" LIMIT %s',
            ("pending", exam, exam, limit),
        )

    def cleanup_record(self, row: dict) -> bool:
        """Store the original first; change the draft only for `applied`, and only while it is still pending."""
        made = self.q(
            'INSERT INTO "PaperDraftCleanup" ("draftId","status","model","note","originalStem","originalOptions","newStem","newOptions") '
            "VALUES (%s,%s,%s,%s,%s,%s,%s,%s) "
            'ON CONFLICT ("draftId") DO NOTHING RETURNING "draftId"',
            (row["draft_id"], row["status"], row["model"], row["note"], row["original_stem"], Jsonb(row["original_options"]), row["new_stem"], Jsonb(row["new_options"])),
        )
        if made and row["status"] == "applied":
            self.update_draft_text(row["draft_id"], row["new_stem"], row["new_options"])
        return bool(made)

    def cleanup_flag_staff(self, draft_id: str, flag: str) -> None:
        self.q(
            'UPDATE "PaperDraftMeta" SET "flags" = CASE WHEN %s = ANY("flags") THEN "flags" ELSE array_append("flags", %s) END, '
            '"needsReview" = true, "reviewState" = %s, "updatedAt" = now() WHERE "draftId" = %s',
            (flag, flag, "manual", draft_id),
        )

    def cleanup_undo(self, draft_id: str | None, exam: str | None) -> int:
        """Put the stored original text back on pending drafts the repair changed. Returns how many were restored."""
        rows = self.q(
            'SELECT c."draftId" FROM "PaperDraftCleanup" c JOIN "PaperQuestionDraft" d ON d."id" = c."draftId" '
            'WHERE c."status" = %s AND d."status" = %s AND (%s::uuid IS NULL OR c."draftId" = %s::uuid) AND (%s::text IS NULL OR d."examCode" = %s)',
            ("applied", "pending", draft_id, draft_id, exam, exam),
        )
        for r in rows:
            self.q(
                'UPDATE "PaperQuestionDraft" d SET "stem" = c."originalStem", "options" = c."originalOptions", "updatedAt" = now() '
                'FROM "PaperDraftCleanup" c WHERE c."draftId" = d."id" AND d."id" = %s',
                (r["draftId"],),
            )
            self.q('UPDATE "PaperDraftCleanup" SET "status" = %s, "updatedAt" = now() WHERE "draftId" = %s', ("undone", r["draftId"]))
        return len(rows)

    def get_verdicts(self, keys: list[str]) -> dict[str, dict]:
        if not keys:
            return {}
        return {r["key"]: r["verdict"] for r in self.q('SELECT "key", "verdict" FROM "AiVerdictCache" WHERE "key" = ANY(%s)', (keys,))}

    def put_verdicts(self, rows: dict[str, dict], model: str) -> None:
        for k, v in rows.items():
            self.q('INSERT INTO "AiVerdictCache" ("key", "verdict", "model") VALUES (%s, %s, %s) ON CONFLICT ("key") DO NOTHING', (k, Jsonb(v), model))

    def tokens_today(self) -> int:
        r = self.one("""SELECT COALESCE(SUM("promptTokens" + "completionTokens"), 0)::bigint AS n FROM "AiUsageDay" WHERE "day" = (now() AT TIME ZONE 'utc')::date""")
        return int(r["n"]) if r else 0

    def add_tokens(self, model: str, prompt: int, completion: int) -> None:
        self.q(
            "INSERT INTO \"AiUsageDay\" (\"day\", \"model\", \"promptTokens\", \"completionTokens\", \"calls\") VALUES ((now() AT TIME ZONE 'utc')::date, %s, %s, %s, 1) "
            'ON CONFLICT ("day", "model") DO UPDATE SET "promptTokens" = "AiUsageDay"."promptTokens" + EXCLUDED."promptTokens", '
            '"completionTokens" = "AiUsageDay"."completionTokens" + EXCLUDED."completionTokens", "calls" = "AiUsageDay"."calls" + 1',
            (model, prompt, completion),
        )

    # ------------------------------------------------------------ page watcher (sources.yaml, see watch.py)
    def watch_get(self, page_id: str) -> dict | None:
        r = self.one('SELECT "value" FROM "Setting" WHERE "key" = %s', (f"papers.watch.{page_id}",))
        return dict(r["value"]) if r and isinstance(r["value"], dict) else None

    def watch_put(self, page_id: str, value: dict) -> None:
        self.q(
            'INSERT INTO "Setting" ("key","value","updatedAt") VALUES (%s, %s, now()) '
            'ON CONFLICT ("key") DO UPDATE SET "value" = EXCLUDED."value", "updatedAt" = now()',
            (f"papers.watch.{page_id}", Jsonb(value)),
        )

    def daily_budget(self) -> int | None:
        r = self.one('SELECT "value" FROM "Setting" WHERE "key" = %s', ("ai.daily_token_budget",))
        try:
            return int(r["value"]) if r else None
        except (TypeError, ValueError):
            return None

    def known_drafts(self, exam: str, file_id: str) -> list[dict]:
        """Drafts of one exam from files stored BEFORE this one, for duplicate detection (so A is never a copy of a later B,
        and a re-run gives the same answer). Capped so memory stays small."""
        return self.q(
            'SELECT d."id", d."stem", d."options" FROM "PaperDraftMeta" m JOIN "PaperQuestionDraft" d ON d."id" = m."draftId" '
            'JOIN "PaperFile" pf ON pf."id" = m."fileId" WHERE d."examCode" = %s AND m."fileId" <> %s '
            'AND (pf."createdAt", pf."id") < (SELECT "createdAt", "id" FROM "PaperFile" WHERE "id" = %s) ORDER BY pf."createdAt" LIMIT 30000',
            (exam, file_id, file_id),
        )

    def live_past_questions(self, exam: str) -> list[dict]:
        """Past questions of one exam that learners already see and that did not come from a draft (typed content batches)."""
        return self.q(
            'SELECT q."id", v."stem", v."options" FROM "Question" q JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion" '
            'WHERE q."pyqExamCode" = %s AND q."status" = \'published\' AND NOT EXISTS (SELECT 1 FROM "PaperQuestionDraft" d WHERE d."questionId" = q."id")',
            (exam,),
        )

    def topics_for_exam(self, exam: str) -> list[Topic]:
        rows = self.q(
            'SELECT t."id", t."code", t."name" FROM "Topic" t JOIN "TopicExamTag" x ON x."topicId" = t."id" WHERE x."examCode" = %s AND t."retiredAt" IS NULL',
            (exam,),
        )
        return [Topic(str(r["id"]), r["code"], r["name"]) for r in rows]

    def log_automation(self, kind: str, ref: str, exam: str | None, summary: str, payload: dict) -> None:
        """One row in Desk's Automation log (sql 022). A topic tag is logged once per draft and topic."""
        self.q(
            'INSERT INTO "AutomationLog" ("kind","ref","examCode","summary","payload") SELECT %s, %s, %s, %s, %s '
            'WHERE NOT EXISTS (SELECT 1 FROM "AutomationLog" WHERE "kind" = %s AND "ref" = %s AND "payload" = %s AND "undoneAt" IS NULL)',
            (kind, ref, exam, summary[:300], Jsonb(payload), kind, ref, Jsonb(payload)),
        )

    # ------------------------------------------------------------ daily runs (sql 022)
    def start_run(self, trigger: str, exams: list[str], sources: list[str]) -> int:
        row = self.one('INSERT INTO "PaperRun" ("trigger", "examFilter", "sources") VALUES (%s, %s, %s) RETURNING "id"', (trigger, exams, sources))
        assert row is not None
        return int(row["id"])

    def finish_run(self, run_id: int, status: str, summary: dict, error: str | None) -> None:
        self.q('UPDATE "PaperRun" SET "status" = %s, "summary" = %s, "error" = %s, "finishedAt" = now() WHERE "id" = %s', (status, Jsonb(summary), error, run_id))

    def revive_dead(self, after_hours: int, within_days: int) -> int:
        """Dead jobs get one fresh set of attempts a day, for two weeks; after that they stay dead and visible."""
        rows = self.q(
            "UPDATE \"PaperJob\" SET \"state\" = 'queued', \"attempts\" = 0, \"runAfter\" = now(), \"finishedAt\" = NULL, \"updatedAt\" = now() "
            "WHERE \"state\" = 'dead' AND \"updatedAt\" < now() - make_interval(hours => %s) AND \"createdAt\" > now() - make_interval(days => %s) RETURNING \"id\"",
            (after_hours, within_days),
        )
        return len(rows)

    def reopen_downloads(self, source_ids: list[str]) -> int:
        """Downloads of these sources that gave up (for example a file over Cloudinary's size limit) get a fresh set of attempts."""
        rows = self.q(
            "UPDATE \"PaperJob\" SET \"state\" = 'queued', \"attempts\" = 0, \"runAfter\" = now(), \"finishedAt\" = NULL, \"updatedAt\" = now() "
            "WHERE \"state\" = 'dead' AND \"kind\" = 'download' AND \"sourceId\" = ANY(%s) RETURNING \"id\"",
            (source_ids,),
        )
        return len(rows)

    def due_jobs(self) -> int:
        row = self.one("SELECT count(*)::int AS n FROM \"PaperJob\" WHERE \"state\" IN ('queued', 'failed', 'running') AND \"attempts\" < \"maxAttempts\"")
        return int(row["n"]) if row else 0

    def review_counts(self) -> dict:
        row = self.one(
            'SELECT count(*)::int AS drafts, '
            "count(*) FILTER (WHERE d.\"status\" = 'pending' AND m.\"reviewState\" = 'auto_checked')::int AS auto, "
            "count(*) FILTER (WHERE d.\"status\" = 'pending' AND m.\"reviewState\" <> 'auto_checked')::int AS manual "
            'FROM "PaperDraftMeta" m JOIN "PaperQuestionDraft" d ON d."id" = m."draftId"'
        ) or {}
        return {"drafts": int(row.get("drafts") or 0), "autoChecked": int(row.get("auto") or 0), "manual": int(row.get("manual") or 0)}

    def notify_desk(self, dedupe_key: str, title: str, body: str, count: int, roles: list[str] | None = None) -> None:
        """One Desk notification (sql 34), opening Paper questions. Same key twice updates it instead of adding another."""
        self.q(
            'INSERT INTO "DeskNotification" ("id","dedupeKey","type","title","body","section","count","roles","createdAt","updatedAt") '
            "VALUES (gen_random_uuid(), %s, 'papers_run', %s, %s, 'paperQuestions', %s, %s, now(), now()) "
            'ON CONFLICT ("dedupeKey") DO UPDATE SET "title" = EXCLUDED."title", "body" = EXCLUDED."body", "count" = EXCLUDED."count", "updatedAt" = now()',
            (dedupe_key, title[:200], body[:1000], count, roles or ["REVIEWER", "OPS", "ADMIN"]),
        )


def retry_at(seconds: int) -> datetime:
    return utcnow() + timedelta(seconds=seconds)
