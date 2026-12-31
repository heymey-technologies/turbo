# run_2026_12_31_upsc_past_questions

Open **heymey-prod** in Supabase, then **SQL Editor**. For each file in this order: copy everything, paste, press **Run**. Each file either
runs completely or changes nothing, and running one twice is safe.

| File | Result to expect |
| --- | --- |
| `01_fx-upsc-gs1-2017_and_3_more.sql` | Success. No rows returned |
| `90_publish.sql` | `lessons_live` up to 0, `questions_live` up to 395, `topics_with_two_live_lessons 0` |

Learners see nothing until `90_publish.sql`. A number below the maximum means some items were already live, repeated or reported.
To take everything back, run `undo/UNDO_90.sql`.

Contents: 0 lessons, 395 questions. The answers were solved again by a second AI pass that did not see the key.
The answers are the exam body's own final key. The app labels them "Auto-checked from the official paper", because no person has read them.

| Exam | Questions (a shared topic counts for each exam) |
| --- | --- |
| rrb-ntpc | 349 |
| ssc-cgl | 349 |
| tn-trb-bt | 300 |
| tn-trb-pg | 300 |
| tnpsc-group-1 | 395 |
| tnpsc-group-2 | 49 |
| tnpsc-group-2a | 49 |
| tnpsc-group-4 | 49 |
| upsc-cse | 395 |
