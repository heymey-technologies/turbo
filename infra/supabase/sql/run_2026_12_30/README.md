# SQL to run in Supabase (prepared 30 December 2026)

Open **heymey-prod** in Supabase, then **SQL Editor**. Run the files in this order: open one, copy everything, paste, press
**Run** and compare the result. Each file is one transaction and can be run twice without harm.

| File | What it does | Result to expect |
| --- | --- | --- |
| `01_current_affairs.sql` | Adds the empty table for current affairs cards. No existing row is touched | `tables 1`, `indexes 2`, `tables_without_rls 0`, `client_grants 0`, `cards 0` |
| `02_correct_net_wording.sql` | Corrects the wording of 15 UGC NET questions. The right options stay the same | `corrected 15` (fewer if one was edited in Desk) |
| `03_ssc_cgl_content_1.sql` | SSC CGL lessons and questions, waiting for review. Learners see nothing yet | Success. No rows returned |
| `04_ssc_cgl_content_2.sql` | The rest of the SSC CGL questions, waiting for review | Success. No rows returned |
| `05_ugc_net_lessons.sql` | 140 UGC NET lessons, waiting for review | Success. No rows returned |
| `06_publish_ssc_and_net.sql` | **Your decision.** Puts files 03 to 05 in front of learners: 63 SSC CGL lessons, 732 questions and 140 UGC NET lessons | `topics_with_two_live_lessons 0` for both exams, and more SSC CGL `live_questions` than before |
| `07_publish_official_papers.sql` | Puts official past papers and their questions live when they pass the automatic checks, and lets new ones go live by themselves | One row for each of the 11 exams. `past_questions_live` and `papers_live` are what learners can open; the other columns say what was held and why |

**01 to 06 were run on 30 December 2026. Only 07 is left.**

01 can be run before or after the release. Until then learners see "No cards yet" and the Desk page **Current affairs** says the
file is needed.

**Before 06:** no person on staff has read this content. The 732 questions were solved again by a second checker that did not see the
answers, and every answer agreed. The facts and the lessons, above all the 140 UGC NET ones, were not checked against their sources
line by line. The app labels the questions as not yet verified.

**Undo:** `undo/UNDO_06.sql` takes the published content back, `undo/UNDO_02.sql` restores the old wording, `undo/UNDO_07.sql` hides the past papers of 07 again, and for 01, while there are
no cards, `DROP TABLE "CurrentAffairsCard";`. Rows from 03 to 05 stay in review, where learners do not see them.

Tested on a throwaway Postgres 17 database: every file twice, both undo files, then 02 and 06 again. 07 and its undo
are tested by `node tools/content-batch.test.mjs`.
