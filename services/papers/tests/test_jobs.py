"""The whole pipeline against a real Postgres, with the network and Cloudinary replaced by fakes."""

from __future__ import annotations

import json
import uuid

import pytest

from app import jobs
from app.ocr import OcrPage
from app.registry import seed_sql
from tests.helpers import key_pdf, pdf_from_pages, question_lines, scanned_paper, stack, text_paper

BASE = "https://ctet.nic.in"
LISTING = """
<a href="/docs/CTET_Paper-I_Jan2024_QP.pdf">CTET January 2024 Paper I question paper</a>
<a href="/docs/CTET_Paper-I_Jan2024_QP_copy.pdf">CTET January 2024 Paper I question paper (copy)</a>
<a href="/docs/CTET_Paper-I_Jan2024_Answer_Key.pdf">Answer key Paper I January 2024</a>
<a href="/docs/CTET_Paper-I_July2023_QP.pdf">CTET July 2023 Paper I question paper</a>
"""


class Resp:
    def __init__(self, body: bytes = b"", status: int = 200, ctype: str = "text/html"):
        self.content, self.status_code, self.ok = body, status, status < 400
        self.text = body.decode("utf8", "ignore")
        self.headers = {"content-type": ctype, "content-length": str(len(body))}

    def iter_content(self, n: int):
        for i in range(0, len(self.content), n):
            yield self.content[i : i + n]


class World:
    def __init__(self) -> None:
        # The r23 CTET seeds: the archive page lists the papers, the final-key page is empty here.
        self.html: dict[str, str] = {f"{BASE}/archive/": LISTING, f"{BASE}/previous-year-final-answer-key/": "<html></html>"}
        same = text_paper(inline=True)  # one byte string: the "_copy" link serves exactly the same file
        self.pdfs: dict[str, bytes] = {
            f"{BASE}/docs/CTET_Paper-I_Jan2024_QP.pdf": same,
            f"{BASE}/docs/CTET_Paper-I_Jan2024_QP_copy.pdf": same,
            f"{BASE}/docs/CTET_Paper-I_Jan2024_Answer_Key.pdf": key_pdf(),
            f"{BASE}/docs/CTET_Paper-I_July2023_QP.pdf": text_paper(inline=True, n=5),
        }
        self.errors: dict[str, int] = {}
        self.refuse = False
        self.stored: dict[str, bytes] = {}
        self.api_questions: list[dict] = []
        self.files_reported: list[dict] = []
        self.figures = 0


class Net:
    def __init__(self, world: World):
        self.w = world
        self.robots_status: dict[str, str] = {}
        self.robots_skipped: list[str] = []

    def allowed(self, url: str) -> bool:
        if self.w.refuse:
            self.robots_status["ctet.nic.in"] = "refused_403"
            self.robots_skipped.append(url)
            return False
        self.robots_status["ctet.nic.in"] = "allowed"
        return True

    def get(self, url: str, **_kw):
        if url in self.w.errors:
            return Resp(b"", self.w.errors[url])
        if url in self.w.html:
            return Resp(self.w.html[url].encode())
        if url in self.w.pdfs:
            return Resp(self.w.pdfs[url], ctype="application/pdf")
        return Resp(b"", 404)


INGEST_SQL = (
    'INSERT INTO "PaperQuestionDraft" ("id","examCode","year","questionNo","stem","options","correctOptionId","answerKeySource",'
    '"sourceUrl","sourceTitle","retrievedAt","imageUrls","updatedAt") VALUES (%s,%s,%s,%s,%s,%s::jsonb,%s,%s,%s,%s,%s,%s,now()) '
    'ON CONFLICT ("sourceUrl","questionNo") DO UPDATE SET "correctOptionId" = EXCLUDED."correctOptionId", '
    '"answerKeySource" = EXCLUDED."answerKeySource", "stem" = EXCLUDED."stem" WHERE "PaperQuestionDraft"."status" = \'pending\''
)


def make_env(store, world: World) -> jobs.Env:
    def upload_pdf(data, sha, url, exam, kind):
        link = f"https://res.cloudinary.com/test/raw/upload/{sha}.pdf"
        world.stored[link] = data
        return link

    def figure(_webp):
        world.figures += 1
        return f"https://res.cloudinary.com/test/image/upload/f{world.figures}.webp"

    def ingest(items):
        """What the Nest API does: create drafts, update only pending ones."""
        world.api_questions.extend(items)
        for it in items:
            store.q(INGEST_SQL, (
                str(uuid.uuid4()), it["examCode"], it["year"], it["questionNo"], it["stem"], json.dumps(it["options"]),
                it["correctOptionId"], it["answerKeySource"], it["sourceUrl"], it["sourceTitle"], it["retrievedAt"][:-1], it["imageUrls"],
            ))
        return {"created": len(items), "updated": 0, "unchanged": 0, "refused": []}

    return jobs.Env(
        store=store, upload_pdf=upload_pdf, upload_figure=figure, fetch_stored=lambda url: world.stored[url],
        report_files=lambda items: world.files_reported.extend(items) or {}, report_questions=ingest,
        make_session=lambda src: Net(world), log=lambda m: None,
    )


@pytest.fixture()
def world(store):
    store.q(seed_sql())
    store.q("UPDATE \"PaperSource\" SET \"enabled\" = false WHERE \"id\" <> 'ctet'")
    return World()


def run_all(env, seconds: float = 60) -> dict:
    jobs.enqueue_due_crawls(env)
    return jobs.tick(env, seconds)


def count(store, table: str) -> int:
    return store.q(f'SELECT count(*)::int AS n FROM "{table}"')[0]["n"]


def test_full_chain_crawl_download_parse_map(store, world):
    env = make_env(store, world)
    out = run_all(env)
    assert out["failed"] == 0
    rows_f = store.q('SELECT * FROM "PaperFile"')
    # The "_copy" link serves the same bytes, so it is one file with two addresses (whichever was fetched first is the primary).
    assert len(rows_f) == 3
    files = {("QP" if "Jan2024_QP" in r["sourceUrl"] else r["sourceUrl"].rsplit("/", 1)[-1]): r for r in rows_f}
    assert set(files) == {"QP", "CTET_Paper-I_Jan2024_Answer_Key.pdf", "CTET_Paper-I_July2023_QP.pdf"}
    qp = files["QP"]
    assert qp["status"] == "mapped" and qp["questionCount"] == 6 and qp["expectedCount"] == 6 and qp["parseConfidence"] > 0.8
    assert qp["hasTextLayer"] is True and qp["storageUrl"].startswith("https://res.cloudinary.com/") and len(qp["sha256"]) == 64
    assert len(qp["alsoSeenAt"]) == 1 and "Jan2024_QP" in qp["alsoSeenAt"][0]
    assert files["CTET_Paper-I_Jan2024_Answer_Key.pdf"]["status"] == "mapped"
    # Drafts: provenance, answers from the official key, nothing approved.
    rows = store.q('SELECT * FROM "PaperQuestionDraft" WHERE "sourceUrl" = %s ORDER BY "questionNo"', (qp["sourceUrl"],))
    assert [r["correctOptionId"] for r in rows] == ["B", "A", "A", "B", "C", "A"]
    assert all(r["status"] == "pending" and r["reviewedBy"] is None and r["year"] == 2024 and r["examCode"] == "ctet" for r in rows)
    assert all(r["answerKeySource"].endswith("Answer_Key.pdf") for r in rows)
    meta = store.q('SELECT m.* FROM "PaperDraftMeta" m JOIN "PaperQuestionDraft" d ON d."id" = m."draftId" WHERE d."sourceUrl" = %s', (qp["sourceUrl"],))
    assert len(meta) == 6 and all(0 < m["confidence"] <= 1 and len(m["stemHash"]) == 40 for m in meta)
    # The July 2023 paper repeats five of the same questions: flagged for Desk, not deleted.
    older = store.q('SELECT m.* FROM "PaperDraftMeta" m JOIN "PaperFile" f ON f."id" = m."fileId" WHERE f."sourceUrl" LIKE %s', ("%July2023%",))
    assert len(older) == 5
    flagged = [m for m in [*older, *meta] if m["duplicateOfId"]]
    assert len(flagged) == 5 and all(m["needsReview"] for m in flagged)
    # The crawl is recorded and the next one scheduled.
    src = store.q('SELECT * FROM "PaperSource" WHERE "id" = \'ctet\'')[0]
    assert src["lastStatus"] == "ok" and src["lastFound"] >= 3 and src["nextCrawlAt"] > src["lastCrawlAt"]
    assert store.q('SELECT 1 FROM "PaperCrawlEvent" WHERE "event" = \'crawl_done\'')
    assert {c["state"] for c in store.q('SELECT "state" FROM "PaperCandidate"')} == {"downloaded"}
    assert store.q('SELECT count(*)::int AS n FROM "PaperJob" WHERE "state" <> \'done\'')[0]["n"] == 0
    assert len(world.files_reported) == 3 and all(f["sha256"] for f in world.files_reported)


def test_a_question_learners_already_see_is_not_published_again(store, world):
    """A paper typed by hand is live without a draft; the machine-read copy of the same question must wait."""
    env = make_env(store, world)
    run_all(env)
    states = 'SELECT d."id", d."stem", d."options", m."reviewState", m."autoCheckReasons" FROM "PaperQuestionDraft" d JOIN "PaperDraftMeta" m ON m."draftId" = d."id" WHERE d."sourceUrl" LIKE %s ORDER BY d."questionNo"'
    before = store.q(states, ("%Jan2024%",))
    assert [r["reviewState"] for r in before] == ["auto_checked"] * 6
    qid = str(uuid.uuid4())
    store.q('INSERT INTO "Question" ("id", "pyqExamCode", "status") VALUES (%s, %s, %s)', (qid, "ctet", "published"))
    store.q('INSERT INTO "QuestionVersion" ("questionId", "version", "stem", "options") VALUES (%s, 1, %s, %s::jsonb)', (qid, before[0]["stem"], json.dumps(before[0]["options"])))
    store.q('UPDATE "PaperJob" SET "state" = \'queued\', "attempts" = 0 WHERE "kind" = \'map\'')
    jobs.tick(env, 60)
    after = store.q(states, ("%Jan2024%",))
    assert after[0]["reviewState"] == "manual" and "not_duplicate" in after[0]["autoCheckReasons"]
    assert [r["reviewState"] for r in after[1:]] == ["auto_checked"] * 5


def test_running_it_again_changes_nothing(store, world):
    env = make_env(store, world)
    run_all(env)
    before = [count(store, t) for t in ("PaperFile", "PaperQuestionDraft", "PaperDraftMeta")]
    store.q('UPDATE "PaperSource" SET "nextCrawlAt" = now() - interval \'1 minute\'')
    store.q('DELETE FROM "PaperJob"')
    run_all(env)
    assert [count(store, t) for t in ("PaperFile", "PaperQuestionDraft", "PaperDraftMeta")] == before


def test_a_reviewed_draft_is_not_given_an_answer_again(store, world):
    env = make_env(store, world)
    run_all(env)
    store.q('UPDATE "PaperQuestionDraft" SET "status" = \'approved\', "reviewedBy" = gen_random_uuid(), "correctOptionId" = NULL WHERE "questionNo" = 1 AND "year" = 2024')
    world.api_questions.clear()
    fid = store.q("SELECT \"id\" FROM \"PaperFile\" WHERE \"sourceUrl\" LIKE '%Jan2024_QP%'")[0]["id"]
    store.enqueue("map", str(fid), "ctet", {}, key="map:again")
    jobs.tick(env, 30)
    assert world.api_questions and 1 not in [q["questionNo"] for q in world.api_questions]


def test_topic_is_set_only_for_a_confident_match(store, world):
    store.q("INSERT INTO \"Topic\" (\"id\",\"code\",\"name\") VALUES (gen_random_uuid(),'polity.preamble','Preamble of the Constitution'),(gen_random_uuid(),'geo.x','Monsoon winds and ocean currents')")
    store.q("INSERT INTO \"TopicExamTag\" SELECT \"id\", 'ctet' FROM \"Topic\"")
    run_all(make_env(store, world))
    rows = store.q('SELECT d."questionNo", m."topicId", m."mapMethod" FROM "PaperDraftMeta" m JOIN "PaperQuestionDraft" d ON d."id" = m."draftId" WHERE d."year" = 2024 ORDER BY 1')
    assert [bool(r["topicId"]) for r in rows] == [False, False, True, False, False, False]
    assert rows[2]["mapMethod"] == "keyword-overlap-v1"


def test_robots_refusal_is_recorded_and_nothing_is_downloaded(store, world):
    world.refuse = True
    run_all(make_env(store, world))
    src = store.q('SELECT * FROM "PaperSource" WHERE "id" = \'ctet\'')[0]
    assert src["lastStatus"] == "skipped_by_robots" and src["robotsStatus"]["ctet.nic.in"] == "refused_403"
    assert store.q('SELECT 1 FROM "PaperCrawlEvent" WHERE "event" = \'robots_skip\'')
    assert count(store, "PaperFile") == 0
    assert src["nextCrawlAt"] is not None  # retried at the normal pace, not in a loop


def test_failed_downloads_back_off_then_die_without_stopping_others(store, world):
    world.errors[f"{BASE}/docs/CTET_Paper-I_July2023_QP.pdf"] = 503
    env = make_env(store, world)
    run_all(env)
    bad = store.q("SELECT * FROM \"PaperJob\" WHERE \"ref\" LIKE '%July2023%'")[0]
    assert bad["state"] == "failed" and bad["attempts"] == 1 and "503" in bad["lastError"] and bad["runAfter"] > bad["updatedAt"]
    assert count(store, "PaperFile") == 2  # the others went through
    for _ in range(3):
        store.q('UPDATE "PaperJob" SET "runAfter" = now() WHERE "id" = %s', (bad["id"],))
        jobs.tick(env, 10)
    assert store.q('SELECT "state", "attempts" FROM "PaperJob" WHERE "id" = %s', (bad["id"],))[0] == {"state": "dead", "attempts": 4}


def test_a_404_is_final_not_retried(store, world):
    world.errors[f"{BASE}/docs/CTET_Paper-I_July2023_QP.pdf"] = 404
    run_all(make_env(store, world))
    row = store.q("SELECT \"state\", \"reason\" FROM \"PaperCandidate\" WHERE \"url\" LIKE '%July2023%'")[0]
    assert row == {"state": "skipped", "reason": "http_404"}


def test_per_source_download_cap_defers_the_rest(store, world, monkeypatch):
    monkeypatch.setenv("PAPERS_MAX_DOWNLOADS_PER_SOURCE_TICK", "1")
    out = run_all(make_env(store, world))
    assert out["deferred"] >= 1
    assert count(store, "PaperFile") == 1
    assert store.q('SELECT count(*)::int AS n FROM "PaperJob" WHERE "kind" = \'download\' AND "state" = \'queued\' AND "runAfter" > now()')[0]["n"] >= 1


def test_enqueue_is_idempotent_and_a_dead_worker_lock_is_taken_over(store, world):
    assert store.enqueue("crawl", "ctet", "ctet", key="k1") is True
    assert store.enqueue("crawl", "ctet", "ctet", key="k1") is False
    job = store.claim(1)[0]
    assert store.claim(1) == []  # locked by a live worker
    store.q('UPDATE "PaperJob" SET "lockedAt" = now() - interval \'20 minutes\' WHERE "id" = %s', (job.id,))
    again = store.claim(1)
    assert again and again[0].id == job.id and again[0].attempts == 2


def test_scanned_pdf_is_read_in_chunks_then_parsed(store, world, monkeypatch):
    url = f"{BASE}/docs/CTET_Paper-II_Jan2025_QP.pdf"
    world.pdfs = {url: scanned_paper(pages=3)}
    world.html[f"{BASE}/archive/"] = f'<a href="{url}">CTET January 2025 Paper II question paper</a>'
    monkeypatch.setenv("PAPERS_OCR_PAGES_PER_JOB", "2")
    monkeypatch.setattr(jobs.ocrmod, "available", lambda: True)
    requested: list[list[int]] = []
    q = question_lines(1, n=2)

    def fake_ocr(data, pages, langs=None):
        requested.append(list(pages))
        out = []
        for p in pages:
            texts = q[:5] if p == 0 else q[5:] if p == 1 else []
            lines = [{"text": t, "top": 100.0 + i * 14, "bottom": 110.0 + i * 14, "page": p, "h": 842.0, "conf": 85.0} for i, t in enumerate(texts)]
            out.append(OcrPage(p, lines, 85.0))
        return out

    monkeypatch.setattr(jobs.ocrmod, "ocr_pages", fake_ocr)
    run_all(make_env(store, world))
    assert requested == [[0, 1], [2]]  # two chunks, each page read once
    f = store.q('SELECT * FROM "PaperFile"')[0]
    assert f["hasTextLayer"] is False and f["status"] == "mapped" and f["questionCount"] == 2
    assert count(store, "PaperPageText") == 3
    assert all(m["ocr"] and "ocr" in m["flags"] for m in store.q('SELECT * FROM "PaperDraftMeta"'))


def test_scanned_pdf_without_tesseract_is_stored_and_flagged_not_lost(store, world, monkeypatch):
    url = f"{BASE}/docs/CTET_Paper-II_Jan2025_QP.pdf"
    world.pdfs = {url: scanned_paper()}
    world.html[f"{BASE}/archive/"] = f'<a href="{url}">CTET January 2025 Paper II question paper</a>'
    monkeypatch.setattr(jobs.ocrmod, "available", lambda: False)
    run_all(make_env(store, world))
    f = store.q('SELECT * FROM "PaperFile"')[0]
    assert f["status"] == "needs_ocr_tool" and "ocr_unavailable" in f["flags"]


def test_five_option_questions_are_sent_with_all_options(store, world):
    lines = ["1. Which bank is the central bank of India?", "(A) RBI", "(B) SBI", "(C) PNB", "(D) BOB", "(E) None of these"]
    url = f"{BASE}/docs/CTET_Paper-I_Jan2025_QP.pdf"
    world.pdfs = {url: pdf_from_pages([stack(lines)])}
    world.html[f"{BASE}/archive/"] = f'<a href="{url}">CTET January 2025 question paper</a>'
    run_all(make_env(store, world))
    f = store.q('SELECT * FROM "PaperFile"')[0]
    assert not any(x.startswith("five_option") for x in f["flags"]) and f["questionCount"] == 1
    assert count(store, "PaperQuestionDraft") == 1


def test_rekey_reads_a_stuck_key_again_and_maps_its_paper_once(store, world):
    env = make_env(store, world)
    run_all(env)
    key_row = store.q("SELECT * FROM \"PaperFile\" WHERE \"kind\" = 'answer_key'")[0]
    paper = store.q("SELECT * FROM \"PaperFile\" WHERE \"kind\" = 'question_paper' AND \"sourceUrl\" LIKE '%Jan2024_QP.pdf'")[0]
    # Put it back into the state production is in: unreadable key, paper without a key, drafts without answers.
    store.q('DELETE FROM "PaperKeyEntry"')
    store.q('UPDATE "PaperFile" SET "flags" = %s WHERE "id" = %s', (["key_unreadable"], key_row["id"]))
    store.q('UPDATE "PaperFile" SET "flags" = %s WHERE "id" = %s', (["no_key"], paper["id"]))
    store.q('UPDATE "PaperQuestionDraft" SET "correctOptionId" = NULL, "answerKeySource" = NULL')
    first = jobs.rekey(env)
    assert first["parse"] == 1 and first["map"] == 2  # the July 2023 paper has no key anywhere and is re-checked too
    assert jobs.rekey(env) == {}  # same parser version: nothing new to queue
    assert jobs.tick(env, 60)["failed"] == 0
    rows = store.q('SELECT "correctOptionId" FROM "PaperQuestionDraft" WHERE "sourceUrl" = %s ORDER BY "questionNo"', (paper["sourceUrl"],))
    assert [r["correctOptionId"] for r in rows] == ["B", "A", "A", "B", "C", "A"]
    flags = store.q('SELECT "flags" FROM "PaperFile" WHERE "id" = %s', (key_row["id"],))[0]["flags"]
    assert "key_unreadable" not in flags
    pflags = store.q('SELECT "flags" FROM "PaperFile" WHERE "id" = %s', (paper["id"],))[0]["flags"]
    assert "no_key" not in pflags and "key_paired_by_exam_and_year_only" in pflags
    assert "parse" not in jobs.rekey(env, force=True)  # no key is flagged any more


def test_local_library_retries_a_failed_upload_without_downloading_again(store, world, tmp_path):
    from app.library import Library

    env = make_env(store, world)
    good = env.upload_pdf

    def refuses(*_a):
        raise RuntimeError("file too large")

    def use(upload):
        lib = Library(tmp_path, upload, env.fetch_stored, log=lambda _m: None)
        env.upload_pdf, env.fetch_stored, env.saved = lib.upload_pdf, lib.fetch_stored, lib.saved

    use(refuses)
    run_all(env)
    store.q("UPDATE \"PaperJob\" SET \"state\" = 'dead' WHERE \"kind\" = 'download' AND \"state\" <> 'done'")
    assert count(store, "PaperFile") == 0
    assert store.reopen_downloads(["another-source"]) == 0
    assert store.reopen_downloads(["ctet"]) == 4

    world.pdfs.clear()  # the official site has nothing to give now: every file must come from this computer
    use(good)
    jobs.tick(env, 60)
    assert count(store, "PaperFile") == 3
    assert {r["state"] for r in store.q('SELECT "state" FROM "PaperCandidate"')} == {"downloaded"}
