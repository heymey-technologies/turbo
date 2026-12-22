# Go-live runbook: putting the checked content in front of learners

## One-click version (r35, 2026-12-09)

The ops team has checked everything in Desk and the founder wants it all live. `r35_publish_everything_now.sql` does it in one
paste: no preview switch, no settings, nothing to edit. It publishes the held syllabus topics, the lessons, the practice questions,
the previous-year questions that already exist, and it turns the official-paper drafts that have a topic into live questions.

1. **Backup.** GitHub, Actions, `db-backup`, Run workflow, wait for the green tick (`docs/BACKUP.md`). Needed before production.
2. **Staging first.** Supabase, staging project, SQL editor. Open `infra/supabase/sql/manual/r35_publish_everything_now.sql`, copy the
   whole file, paste, press Run once. Never paste a part of it.
3. **Read the result table** (the editor shows only the last result). Columns: `section`, `exam`, `item`, `before_n`, `after_n`.
   - `1 run`: the batch id. Copy it somewhere; it is how you undo.
   - `2 per exam`: for every exam, what is live before and after (topics, lessons, practice questions, PYQ questions) and what is
     still waiting. The first rows (`ALL EXAMS`) are the totals.
   - `3 changed`: what this run changed.
   - `4 excluded`: every skipped row, by reason. These are the only rows the file refuses; the reasons are listed in the file header.
   - `5 paper drafts left`: official-paper drafts SQL could not turn into questions, per exam. `no_topic` is the big one: those need a
     topic chosen in Desk (Review, Paper questions) first.
   - `7 check`: every value must be 0. If not, stop and send the table to the team; undo if you want (step 6).
4. **Look at the staging app** with a test learner (the checklist in step 6 of "Step by step" below).
5. **Production:** fresh backup, then repeat steps 2 and 3 on the production project. Run it a second time if you like: it changes
   nothing and the `3 changed` rows are 0.
6. **Undo:** paste `r35_publish_everything_undo.sql` whole and Run. With no edit it reverses the latest r35 batch (hidden again,
   nothing deleted, learner history untouched). Rows somebody changed after the batch are skipped and counted. If an attestation was
   made, the first run removes it and a second run undoes the publish.

What stays true after the run: the questions keep "Practice set, not official" (and "Auto-checked from the official paper" for paper
questions) because nobody is recorded as the reviewer. If you decide the team's Desk check is enough to record, the optional
attestation block in PART C of the same file (a comment, off by default) sets one named staff member as the reviewer for this batch.
It says "the team reviewed these"; use it only if that is true. The older `r34_*` files below still work and are kept for exam-by-exam
runs and the preview.

## What the r35 file refuses, in one list

No correct option or no answer; an open learner report; taken down by the automation; rejected, duplicate, retired and superseded rows;
empty lessons (no body, under 40 characters, or no source); a reviewer's "needs changes" note; topics Desk retired on purpose; the
old "(sample content, under review)" seed sets and the Expo Challenge set; official-paper questions without their official source and
answer-key address; papers the crawler could not place on an exam. A paper draft with no topic is mapped only when its exam has
exactly one live topic; otherwise it stays a draft and is counted per exam. Authors' own unsubmitted drafts are published, and the
`6 notes` rows count them.

---

Written for: the founder. Decision of 2026-12-08: the ops team has checked the content in Desk, Desk cannot approve all of it
from the screen, so one SQL file does it. Files, all in `infra/supabase/sql/manual/`:

| File | What it does | Changes data |
| --- | --- | --- |
| `r35_publish_everything_now.sql` | **The one-click version above.** Publishes everything that passes the minimum safety rules, converts official-paper drafts that have a topic. | Yes, when pasted whole |
| `r35_publish_everything_undo.sql` | Reverses the latest (or a named) r35 batch. | Yes |
| `r34_coverage_report.sql` | One row per exam: what is live, what is waiting, which PYQ years are live. | No |
| `r34_go_live_everything.sql` | Previews, then publishes eligible topics, lessons, practice questions and previous-year questions (PYQ), exam by exam. | Only when you set `apply` to true |
| `r34_go_live_undo.sql` | Reverses one batch of the file above. | Only when you give it a batch id |

The r35 file is tested locally by `node scripts/content/test-r35-publish-sql.mjs` (in-memory PostgreSQL with invented rows).

The same exam-by-exam list and what each exam still lacks is in `docs/content/EXAM_STATUS.md`.

## Before you start

1. **Backup.** CLAUDE.md section 11 forbids production changes without a fresh backup. Open GitHub, Actions, `db-backup`, Run
   workflow, and wait for the green tick. Check that the dump appears as an artifact (see `docs/BACKUP.md`). The undo file
   restores only what this script changed, so the backup is the safety net for everything else.
2. **Staging first.** Do every step below on the staging Supabase project, open the staging app and look (step 6), and only then
   repeat on production.
3. **Prerequisites.** The papers tables (`010`, `022`), the syllabus topics (`016`, `049`, `071`) and the content files
   (`024_content`, `067`, `072`, `074`, `075`) must already be in the database. The script stops with a plain message if a table is
   missing, before it changes anything.
4. **Who can run it.** You, with the SQL editor on the Supabase project. The Desk screen "Content coverage" (Admin) does a smaller
   version of the same thing per exam, with an Undo in the Automation log.

## Step by step

1. **Coverage first (optional but useful).** Paste `r34_coverage_report.sql`, Run, and send the result back to the team. It is
   read only.
2. **Preview.** Open `r34_go_live_everything.sql`, paste the whole file, Run. Do not edit anything. `apply` is `false`, so nothing
   changes. The last result is the report. Read it by block:
   - `run`: says PREVIEW ONLY.
   - `before`: per exam, topics held, lessons and questions waiting, and how many of them pass every rule (`..._publishable`).
   - `excluded`: what will not be published and why, per exam. Read this one. Every reason is explained at the top of the file.
   - `paper_drafts`: drafts the papers pipeline has not turned into questions yet (see "What the script will not do").
   - `not_touched`: mocks, content packs and past-paper PDFs that still wait, and the draft exams.
3. **Pick the exams.** To go exam by exam, change `ARRAY['ALL']` in the settings block to a list such as
   `ARRAY['tnpsc-group-4','ctet']` (codes are in `EXAM_STATUS.md`). Start with the exams marked Ready there. `ALL` does every exam.
4. **Run it for real.** In the settings block change `false AS apply` to `true AS apply`. Paste the whole file again and Run. One
   run changes at most 5,000 lessons and 5,000 questions (`batch_limit`). If the report shows `waiting_ok` above 0 in the
   `waiting_ok` block, Run it again until it shows 0. If a run times out, lower `batch_limit` to 1,000.
   Always paste the whole file, never a part of it: the settings exist only for the length of one run.
5. **Read the verify block.** In the last result:
   - `check` rows must all be 0. Any other number: stop, do not go to production, send the result to the team.
   - `changed` shows what this run changed, per exam. `live_now` shows what learners can see now.
   - Note the batch id in the `run` row (also in the audit log as `content.go_live_sql`). It is how you undo.
6. **Look at it in the staging app.** Sign in as a test learner for an exam you just published. Check:
   - Study Map shows the topics and opens a lesson.
   - Practice shows questions with the label "Practice set, not official".
   - PYQ Vault shows the years for that exam, each with the official source and, for auto-checked ones, the label "Auto-checked from
     the official paper".
   - "Report a mistake" works on a question and on a lesson.
   - A learner of another exam sees none of this exam's content (CLAUDE.md section 10a, item 1).
7. **Production.** Fresh backup, then repeat steps 2 to 6 with the production project.

## Undo

1. Paste `r34_go_live_undo.sql`, Run. It changes nothing and shows the list of batches.
2. Copy the batch id into the settings line (`NULL::uuid` becomes `'the-id'::uuid`), paste the whole file, Run.
3. The result shows `restored` and `skipped_or_not_undone` per kind. Skipped rows are rows somebody changed after the batch
   (for example Desk edited or retired a lesson); the script leaves those alone, so look at them in Desk.
4. Several batches: undo the newest first. Learner progress is never touched.
5. Alternatives in Desk: Content coverage and Automation log undo only work for Desk's own bulk publishes, not for this file.

## What the script will not do

It publishes rows that already exist. It does not create anything and does not approve anything on a person's behalf. It skips,
and counts by reason: open learner reports; questions taken down by the automation; rejected or duplicate paper drafts; questions
with no correct option or no answer; empty lessons; anything with a reviewer's "needs changes" note; authors' unsubmitted drafts;
retired and superseded rows; topics Desk retired on purpose; the old seed sets marked "(sample content, under review)"; the Expo
Challenge set; PYQ questions without an official source and answer-key source.

It also leaves these alone, because each needs a person:

- **Paper drafts that are still pending.** Official papers arrive as drafts (`PaperQuestionDraft`). A draft becomes a question
  only when a person approves it. Desk, Review, **Paper questions**: use the card "N questions passed every automatic check" and
  press **Approve all N**. This repeats until none is left, and each batch is one undoable entry in the Automation log.
- **Drafts with no topic.** Approving a draft that has no topic leaves it approved but not live, and Desk cannot approve it a
  second time. Check the report row `pending_auto_checked_without_topic` first. For those, open the question in Paper questions,
  accept or choose its topic, and only then approve. The daily papers job also maps topics on its own. Approved drafts that are
  already stuck without a topic (`approved_without_topic` in the report) cannot be fixed from Desk today. The smallest fix is a
  code change that makes "confirm topic" create the question when the draft is already approved; it is not built. Tell the team
  the count and they will schedule it.
- **Papers that do not know their exam.** Desk, Operations, **Paper coverage**, card "Papers to place": accept the suggestion
  or choose the exam. (The brief called this "Content coverage, Unplaced"; in the code it is on Paper coverage.)
- **Official past-paper PDFs.** Desk, **Question papers**: publish the papers that pass the readiness check.
- **Mocks, content packs, exam records.** Mocks are built daily from published questions and stay draft until Ops publishes them
  (Desk, Mock tests). A track goes live only with one full verified mock (CLAUDE.md section 6).
- **Books.** No book or library feature has a publish status. `TextbookRef` (State Board textbook map) and `GlossaryTerm` have no
  status column, so there is nothing to publish; they show as soon as they exist. They are not in the script.

## The honest note about labels

Bulk-published items keep their unreviewed label. `reviewedBy` stays empty, so the app shows "Practice set, not official" on practice
questions and "Auto-checked from the official paper" on official-paper questions. Lessons have no such label in the app. A wrong answer
key teaches a wrong fact, so two different learners reporting an auto-published official question take it down by itself; reports on
other questions go to the Correction Log.

### Optional: the attestation (default off)

Section 4 of the script can set `reviewedBy` to one named staff member for the rows of one batch. In the app that means verified, and
the label disappears. It records a statement: "the team reviewed these in Desk". It does not review anything.

- Use it only if that statement is true for every row of that batch. The ops check you described is the basis; the script cannot
  see it.
- Set `attest` to `true` and `attest_email` to the staff member's email. The person must be active Desk staff with the role Admin,
  Reviewer or Publisher, or the script stops before changing anything.
- To attest an earlier batch without publishing more, set `attest_batch_id` to that batch id and `batch_limit` to 0.
- It is written to the audit log and to `GoLiveSnapshot`; the undo file removes it.
- If you are unsure, leave it off. Content labelled "Practice set, not official" is allowed to be live. Content labelled verified
  that nobody verified is not.

## Risks

1. **Draft questions publish.** The brief asked for draft and in_review. A draft that a person has not submitted for review (authored in
   Studio) is skipped, but a seeded draft goes live. Everything is still labelled and reportable.
2. **Wrong answer keys.** Practice questions were written by a drafting pass and their keys had no independent check. The label and
   "Report a mistake" are the protection. Spot-check a sample per exam in the staging app before production.
3. **Exam by exam is not exact for shared topics.** A topic shared by several exams publishes for all of them as soon as one is in
   the list, because the topic is one lamp. Lessons and questions follow the topic.
4. **Official-paper questions with a wrong topic** show under the wrong lamp. The topic mapping is automatic above 0.6 confidence.
5. **Lessons have no report table in the data.** Only questions do, so the script cannot skip a lesson because of a
   learner report.
6. **Not tested against your database.** The files were run only against a local copy built from the repo schema with invented rows.
   Run on staging first, and read the `check` block.
7. **Time limits.** Large databases may time out in the editor. Lower `batch_limit` and run again.

## r36: publish official-paper drafts (PYQ Vault)

The r34 report on 2026-12-09 showed `pyq_live = 0` for every exam and about 16,300 paper drafts pending (tnpsc-ctse 14,625, ctet 803,
school-12-science 276, upsc-cse 221, school-12-arts 185, school-12-commerce 109, cds 48, nda 26, tnpsc-group-5a 2), none marked
auto-checked. `infra/supabase/sql/manual/r36_publish_paper_drafts.sql` publishes the drafts that pass the same rules as the papers
service auto-check (official-key answer, 4-5 options, no OCR damage, figure attached, not a duplicate, confidence 0.85 or more, clean
flags, a live topic). Its first query shows per exam what will publish and why the rest is held. Drafts without a topic are counted
as `needs_a_topic` and never guessed. Undo: `r36_publish_paper_drafts_undo.sql`. Block 3 (hidden official PDFs) is commented out.
Still open and not fixable by SQL: school-12-* need catalogue exams (board name and syllabus), full mocks for tnpsc-group-4, ctet
and tn-tet, lessons for SSC topics without one, and state-specific content for the state PSC exams (they share a general-studies bank).
