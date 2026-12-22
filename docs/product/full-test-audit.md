# Full test audit

Date: 2026-12-09. Trigger: a tester compared HeyMey with other mock-test apps and said the Full Test has no timer and
the questions are too basic. This page records what the code and the seeds actually do, with file and line evidence,
and what this bolt changed. Where the repo cannot answer (live database counts), the page says so.

Short answer:

- There is a timer. A full test has always had a server-set end time and a clock on screen. What was missing: warnings,
  a start screen that shows the pattern, and a clear split between Full and Sectional tests.
- The "basic" feeling has two real causes in the repo. 39 of the 56 seeded exams have no official pattern, so their
  "full" test is a 25-question, 30-minute practice test with no negative marking. And the builder's difficulty mix
  asked for 20% hard questions, but picked by least-used first, so the mix was a loose hint. The pool itself is also
  thin on hard questions (about 9%).

## 1. Is there a timer?

Yes, everywhere a mock can be taken. There is one attempt screen for every mock kind.

| Question | Answer | Evidence |
| --- | --- | --- |
| Is the end time set by the server? | Yes. `deadlineAt` is start plus the paper's duration, computed on the server. | `packages/domain/src/modules/exam-hall/application/attempts.ts:36` (`deadlineFor(now, durationForMock(...))`), `domain/rules.ts:79` |
| Does the server enforce it? | Yes, on every read and write. A save after deadline plus 120 s is ignored. An open attempt past that point is scored as `expired` the next time anything touches it. | `rules.ts:93` (`classifySave`), `application/shared.ts:122` (`settle`), `domain/config.ts` (`answerGraceSeconds: 120`) |
| Is there a visible countdown? | Yes, `attempt-clock` in the header of both CBT and OMR. It is measured against the server deadline with a server offset, not the phone clock alone. | `dart/hm_features/lib/src/exam_hall/presentation/attempt_view.dart:123`, `domain/exam_hall_models.dart` (`timeLeft`) |
| Does it survive an app kill or background? | Yes. The open attempt id is kept on the phone; resume reads the server deadline again. | `application/exam_hall_controller.dart` (`checkResume`, `resume`, `_open`) |
| Auto-submit at zero? | Yes, from the once-a-second tick on screen, then the server settles it on the next read. | `exam_hall_controller.dart` `tick()`, `exam_hall_screens.dart:170` |
| Can the clock be paused? | No. There is no pause route. | `apps/api/src/http/exam-hall/exam-hall.controller.ts` |
| What if a mock row has no duration? | `MarkingScheme.durationMinutes` is `NOT NULL` in the database, so a missing value cannot exist. A value of 0 could, and the old code would have started a test with a 0-minute clock. Fixed in this bolt. | `infra/supabase/sql/003_tracks_content.sql:289`, `application/shared.ts` (`assertTimed`) |
| Is the timer hidden on some path labelled "Full Test"? | No. The words "Full Test" are not in the app at all (the list said "Full mock" in a screen-reader label only). Expo Challenge is a separate 6-of-10 quiz with a per-question timer. Today and Play only link to Exam Hall. | `mock_list_body.dart` (before this bolt), `dart/hm_features/lib/src/expo/presentation/expo_challenge_screen.dart:236`, `home_shell_parts.dart:502` |

Gaps found in the timer experience (all fixed in code unless noted):

1. No 10-minute or 1-minute warning. Fixed: calm text line with a live region (no sound, colour or motion, because the
   Exam Hall has no game styling).
2. The start screen showed one line (`180 minutes`), not sections, section times or negative marking detail. The
   `GET /v1/mocks/{id}/brief` route existed and the app never called it. Fixed: the start screen reads it.
3. Real exams with section times (IBPS and SBI: 20 minutes per section) show them, but HeyMey runs one clock and does
   not lock sections. Not fixed, and shown honestly on the start screen. Enforcing section locks needs section
   deadlines on the attempt on the server. Recommended as the next bolt.
4. The exam-hall `expire` job (score abandoned attempts) exists in the old worker registry
   (`apps/worker/src/queues/registry.ts:31`) but not in the HTTP job list (`packages/contracts/src/http/jobs.ts:25`).
   Abandoned attempts are scored when the learner next opens them. Correctness holds (saves after the end are
   ignored), but State Mock Sunday rank publishing relies on the same missing job
   (`exam-hall.publish-ranks`). Needs a job and a cron line. Not in scope here, flagged for Kural.

## 2. What decides a full test's questions and difficulty?

The auto builder (`domain/mock-composer.ts`, run nightly and from Desk "Build mocks now"):

- A section is filled from published questions whose topic code starts with the section's `topicPrefixes`
  (`mock-composer.ts` `fitsSection`).
- Picks prefer the least-used questions, rotating over topics. Difficulty was a nudge applied only between questions
  with the same use count, and the target was **30% easy, 50% medium, 20% hard**
  (`mock-composer.ts:110`, old `BAND_SHARE`, with the comment above it saying the same). So hard questions were the smallest share, and rarely reached it.
- Difficulty tags exist: `Question.difficulty` is 1 to 5, default 3
  (`infra/supabase/sql/003_tracks_content.sql:57`, validated 1 to 5 in `content/application/studio.ts:88`).

What the content in the repo looks like (`content/questions/*.yaml`, 166 files, 15,746 questions):

| Difficulty | Questions | Share |
| --- | --- | --- |
| 1 | 3,336 | 21% |
| 2 | 5,332 | 34% |
| 3 | 5,679 | 36% |
| 4 | 1,344 | 9% |
| 5 | 55 | 0.3% |

So 55% easy, 36% medium, 9% hard. Even a perfect 30% hard mix cannot be filled without repeating the same hard
questions across tests. This is a content gap, not a code bug. We cannot tell from the repo whether a "3" was set by a
reviewer or left at the default, so "medium" may hide untagged questions. Ops must confirm (see
`docs/ops/MOCK_QUALITY_HANDOFF.md`).

Pattern per exam (from `infra/supabase/sql/025_exam_papers_and_patterns.sql`, `verifiedBy` still NULL there):

- 17 exams have an official-pattern paper: TNPSC Group 1, 2, 2A, 4; SSC CGL and CHSL; IBPS PO and Clerk; SBI PO and
  Clerk; UPSC prelims GS 1; CTET; TN TET; RRB NTPC and Group D; AFCAT; CS Foundation. Duration is 60 to 180 minutes and
  100 to 200 questions. Negative marking is set per section.
- 39 exams get a generated **practice** paper: one section, 25 questions, 30 minutes, 1 mark, no negative marking
  (`025_...sql`, "Practice patterns for the rest"). These include CA Foundation, Inter and Final, CS Executive and
  Professional, TN TRB (three), TNPSC Group 3, 1A, 1B, 1C, 5A, 7 and 8, NDA, CDS, UGC NET and more. The builder titles
  them "practice test", but they list as kind `full`, so a tester sees a 25-question "Full" test with a 30-minute
  clock. That matches the feedback.

What we cannot count from the repo: how many full tests are live per exam in the production database, and whether the
pool for each official section is big enough to fill it (TNPSC Group 4 needs 100 Tamil questions in one test). The Desk
Mock tests screen already shows "needed vs available" per section; this bolt adds band counts there.

## 3. Is there a mix-up between Full, Sectional and practice?

Yes, in presentation, not in data.

- The list drew every non-State mock in one flat list. The words "Full" and "Sectional" appeared only in a
  screen-reader label (`mock_list_body.dart`, old `_MockTile`). A sectional test (one section, a shorter clock) looked
  like a small full test. Fixed: two headings, "Full tests" and "Sectional tests", and the kind on every tile.
- Practice-pattern tests are `kind = full` with "practice test" only in the title. Not changed in data. The Desk screen
  now shows a note on those exams, and the ops handoff asks for the official patterns.
- Sectional duration is derived from the full paper (`rules.ts:41`, `durationForMock`): a section's own minutes if it
  has them, else a share of the paper time. Correct, and now labelled as its own clock.

## 4. What this bolt changed

Server and Desk:

- `domain/mock-quality.ts`: pure checks. A pattern needs a duration of at least 1 minute, at least one section, and
  section question counts that add up to the paper total. A built full test must carry every section with the exact
  official count, no repeats and no extra sections.
- The builder never creates a full test that fails these checks. Sectional tests only need a time limit.
- Starting or opening the brief of a test with no time limit fails with `MOCK_NOT_READY` and a plain message. The list
  hides such tests. A 0-minute test can no longer start.
- Desk Mock tests: per exam, shows the paper time and question count, the pattern problems ("Fix: ..."), live full
  tests that do not match the pattern, the difficulty counts of the pool, and how many hard questions are missing for
  one full test. A new "Exams to fix" stat. Practice patterns get a note.
- Difficulty mix is now a Desk setting: `exam_hall.mock_mix_easy`, `exam_hall.mock_mix_medium`,
  `exam_hall.mock_mix_hard`, default **20 / 50 / 30**. The builder takes hard questions first, then medium, then easy,
  and a band the pool cannot fill hands its shortfall to the easier band. It never invents difficulty. Numbers that do
  not add up to 100 fall back to the default and Desk says so.

App:

- Start screen: kind, questions, time, negative marking, each section with its question count and minutes, a note that
  the clock cannot be paused, and a note about section times.
- Attempt screen: a labelled "Time left" clock, one calm warning in the last 10 minutes, another in the last minute
  (skipped when the test is too short for it to make sense).
- List: separate "Full tests" and "Sectional tests" groups.

Not done, on purpose: section-by-section locks (needs a server model), HTTP job for expiring abandoned attempts,
changing the data kind of practice papers, and any new question content.

## 5. Tests

- `packages/domain/test/modules/exam-hall.mock-quality.spec.ts`: pattern and mock checks, band maths, mix validation.
- `packages/domain/test/modules/exam-hall.mock-builder.spec.ts`: blocked pattern, quality gate, mix steering with a short
  hard pool, invalid mix, live-mock mismatch listing.
- `packages/domain/test/modules/exam-hall.spec.ts`: no-duration test never lists, briefs or starts; deadline plus grace
  expiry on read.
- `dart/hm_features/test/full_test_timer_test.dart`: fake clock countdown, warnings, auto-submit at zero, no answers
  after time is up, restart restore from the server deadline, start screen pattern, list grouping.
- `dart/hm_desk/test/mocks_desk_test.dart`: Desk issue list, difficulty line, mix line.
