# SQL to run in Supabase, in order (prepared 29 December 2026)

Open **heymey-prod** in Supabase, then **SQL Editor**. For each file: open it, copy everything, paste, press **Run**, wait for the result, go to
the next number. Every file can be run twice without harm. If one shows an error, stop there and keep the message.

## Before you start

1. There is no database backup (founder decision). Nothing here deletes learner data, and 23 to 25 have an undo file.
2. Run `00a_what_has_been_run.sql`. It changes nothing and lists each file as DONE, PARTLY or NOT RUN.
3. Run `00b_learners_per_exam.sql` and save the result. It shows how many learners will see the notice after 24.

## Run order

| File | What it does | Learners notice |
| --- | --- | --- |
| `00a` to `00e` | Read-only reports: what has run, learners per exam, biggest reads, what uses space, PDFs kept only in Supabase | Nothing |
| `01` | Missing small tables and settings (files 052 to 083) | Nothing |
| `02` to `05` | Older lessons and check questions for CS Executive, TN TET and others, waiting | Nothing |
| `06` to `09` | Official topic lists: Group 4, Group 2 and 2A, CA Foundation, CS Executive | Nothing |
| `10` to `14` | Group 4 lessons and questions, waiting | Nothing |
| `15` to `20` | Group 2 and 2A lessons and questions, waiting | Nothing |
| `21` to `22` | CA Foundation lessons and questions. They stay waiting: CA Foundation is hidden for now | Nothing |
| **`23`** | **Publishes** the waiting content of the priority exams | New lessons and questions |
| **`24`** | Hides every exam except the 11 priority exams (D-2026-12-29-03). **Only after the release with the "not available right now" notice is live** | Learners of a hidden exam see the notice and choose another exam |
| **`25`** | Stops giving out old questions that the new sets replace | Newer questions in practice |
| `26` | Stops the timed calls to the papers service on Render, which is switched off. Run it at any time | Nothing |
| `undo/UNDO_23_24_25.sql` | Puts back exactly what 23, 24 and 25 changed | |

Skip files that `00a` marks DONE. `02` may stay PARTLY after you run it: a topic that already had a lesson keeps it.
Do the first three rows at any time. Run 23 to 25 at a quiet hour, and check the app after 23 before going on.
The app can take 5 minutes to show changes to topics and exams.

## What to know about 23

- **Nobody on staff has checked the new lessons and questions.** The app marks the questions as not yet verified.
- The exams are not equally full. After 23 ran on production (29 December 2026), every topic has a lesson except in SSC CGL (91 of 154) and UGC NET
  (484 of 624). TN TET (403) and UPSC (581) have the fewest questions. RRB NTPC, TRB and UPSC topics come from an outline, not yet from an official
  syllabus document (see `docs/content/EXAM_STATUS.md`).
- Never run `051` after these files. It publishes everything waiting without the checks that 23 makes.

## Why nothing is deleted

Learners' lamps, answers, mistakes and mocks point at the old topics and questions. Deleting those rows would wipe their progress, so 23 and 25 take old
content out of use instead. Learners who chose a hidden exam keep that choice and their progress in the database until they pick another exam.

## Tested

The whole folder was run in order, then again, then undone, on Postgres 17 with 1,500 made-up learners: no errors, learners' lamps, answers and
exam choices identical, and the undo restored the earlier state. That database was built from this repository, not copied from production.
