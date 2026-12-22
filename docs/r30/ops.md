# R30 Ops: content coverage, official syllabus and the papers watcher

Owner: Thedal (search). Branch `feat/r30-ops`. Everything here keeps CLAUDE.md section 6: official sources only, nothing reaches
learners without the rule that applies to it.

## What shipped

1. **Syllabus** (`content/syllabus/r30-*.yaml`, `README-r30.md`, SQL `049`): TNPSC Groups 1A, 1B, 1C (mains) and 5A (English), CUET UG 2026
   (7 subjects), UGC NET (Paper 1 and four Paper 2 subjects). 21 subjects, 158 topics, all `in_review` and **held** (inserted retired).
   R29's Group 1 prelims topics are also tagged to 1A, 1B and 1C.
2. **Papers service** (`services/papers`): `sources.yaml` registry of official index pages with rate limits, and a page watcher
   (`python -m app.cli watch`, also run first in the daily job). A changed page queues its source and tells Desk. Tests use saved
   fixtures. The rest of the pipeline (daily run, revive, auto-check, AI cleanup, dedupe, cold-start tolerant chunked jobs) already existed
   and was left as it is.
3. **Desk, Operations, Content coverage** (`GET /v1/desk/ops/content-coverage`, `POST /v1/desk/ops/content-publish`): per exam topics,
   topics with lessons, topics with three or more published questions, lessons and questions in review, paper drafts (pending,
   auto-checked, approved), live previous-year questions, sorted by gap. Bulk publish per exam, in chunks, with a dry-run count first and
   a confirmation checkbox. The changed ids are written to the Automation log (new kinds `bulk_topics_published`,
   `bulk_lessons_published`, `bulk_questions_published`, `bulk_papers_approved`), and Undo works there and as a snackbar action.
   "Approve all auto-checked" on Paper questions now repeats the 100-item request until none is left, shows progress, and each request is
   one undoable Automation log entry.
4. **Optional SQL for the founder**: `050_publish_syllabus_topics_optional.sql`, `051_publish_lessons_questions_labelled_optional.sql`.
   Each file says at the top what is unverified, has a preview, an exam LIST to edit, a verify query and an UNDO block.

## Rules enforced on the server

- Roles: staff only through the existing Desk guard (TOTP unchanged). Coverage and topic publishing: OPS or ADMIN. Lessons and questions: ADMIN.
- A real publish needs `confirmReviewed: true`; a dry run changes nothing.
- Only items still waiting change, so repeating a chunk is safe; `Idempotency-Key` is required like every write route.
- Questions published here keep `reviewedBy` empty, so the app keeps the label "Practice set, not official". Lessons published here have
  no such label (the lesson screen has no unverified flag); they are marked `reviewNote = bulk-desk-...` so they can be found and undone.
- Every chunk is audited (`content.bulk_published.<kind>`).

## What the founder or staff must do, by exam (approval order)

Do these in Desk unless a SQL file is named. For each exam the order is: syllabus, then lessons, then questions, then papers.

1. **Run 049** (SQL editor, staging first). Then in Desk, Tracks, create the three missing tracks `tnpsc-group-1a`, `tnpsc-group-1b`,
   `tnpsc-group-1c`, and run 049 again so their tags attach.
2. **Syllabus review, per exam**: open each subject's `source_url` (see `content/syllabus/r30-*.yaml`), compare the unit list, then
   Content coverage, "Publish held topics". Suggested order: CUET UG, UGC NET, TNPSC Group 1B, 1C, 1A, 5A.
3. **Papers**: Paper questions, "Approve all auto-checked" (the exams in priority order: CA Foundation, Inter, Final; CS Executive,
   Professional, CSEET; TNPSC Groups 4, 2, 2A, 1; CTET; TN TET; SSC; IBPS). Spot-check a few with the "Auto-checked" filter first.
   This is what fills the PYQ Vault. Drafts with no official key answer are never auto-approved and wait for a person.
4. **Lessons and practice questions**: either review in Review, or (founder decision) use Content coverage "Publish lessons" and
   "Publish questions" per exam, or `051` for several exams at once. Questions stay labelled "Practice set, not official".
5. **Watch the Automation log** after any bulk step. Undo a whole chunk there.
6. **Papers service**: set the Render or Actions secrets as before; `watch` needs only `DATABASE_URL`. The first run records a baseline
   per page (`first_seen`); only later changes raise a Desk notification.

## Unreachable or not located (never guessed)

See `content/syllabus/MISSING.md` for the full table. In short: UPSC CSE, NDA, CDS (403, not contacted again), NEET UG and JEE Main
(403 on the NTA portals; NMC syllabus link not found), RRB (connection fails), SBI and RBI handouts (not located), CSIR NET (syllabus
page 404), GATE (connection fails), CAT and CLAT (no syllabus document found), Tamil-script PDFs (legacy font), TNPSC Groups 3, 7, 8
(not published on the syllabus page), TRB PG, BT, SGT. Not written although reachable: school boards (no board exam codes, guardian
flow), about 80 UGC NET subjects, about 23 more CUET domain subjects, CMA, CS electives at chapter level, CA Study Guidelines.

## Learner-facing check (CLAUDE.md 10a item 1)

Read from code, not from a live account:

- Study Map: `topicsForExam` returns topics that are not retired and are tagged to the exam. No other exam's topics.
- Practice and Pick: question candidates are chosen from the exam's topic ids; previous-year questions by `pyqExamCode`.
- Papers: `GET /v1/papers` and `/v1/papers/questions` filter by `examCode` when it is sent, and the app always sends the learner's main
  exam. The API itself still accepts a call without `examCode` for `/v1/papers` and returns published papers of every exam. This is
  not a leak from the app, but a client that omits the code sees other exams. Recommendation: make `examCode` required on the learner
  route in the next contract change. Not done here, to avoid breaking older app builds.
- No hard-coded TNPSC default exists in the API or domain code outside Desk and the paper review mapping.
- Questions in review are never returned to learners (practice reads `published` only).

## Not built

- **Request this paper** in the PYQ Vault empty state. It needs either a new table (a SQL number beyond 051) or the support ticket route
  with a fixed subject. The empty state lives in `dart/hm_features` (another agent's area). Recommended design: an `openTicket` call with
  category `other`, subject `Paper request: <exam> <year>`, which Desk Support already counts; add a small counter card in Content coverage.
- A second reviewer for lessons published in bulk.

## Tests and new goldens

- Added: `packages/domain/test/modules/content-ops.spec.ts` (passes), `services/papers/tests/test_watch.py` (11 pass),
  `dart/hm_desk/test/content_coverage_test.dart` (widget test, runs in CI only).
- Existing `dart/hm_desk/test/paper_auto_batch_test.dart` still matches the new loop (a chunk that leaves only failed drafts ends the run).
- New goldens: none added. The new Content coverage screen has no golden yet; add `content_coverage_golden_test.dart` at 100% and 200%
  text, light and dark, in a follow-up (CI generates them).
- Could not run locally: `dart analyze` and `flutter test` (packages not resolved in the worktree), `mypy` (blocked by the local
  application-control policy), and `tsc` for `packages/domain` (stale generated Prisma client in the shared `node_modules`).
