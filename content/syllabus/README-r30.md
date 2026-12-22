# R30 official syllabus files (`r30-*.yaml`)

Built by `node scripts/content/build-syllabus-r30.mjs` from `scripts/content/syllabus-r30/data-r30.mjs` (shared helpers come
from `scripts/content/syllabus-r29/lib.mjs`). Edit the data module, never the YAML or `infra/supabase/sql/049_r30_official_syllabus.sql`.
`--check` fails when the generated files are stale. Naming pattern, subject codes and topic ids follow `README-r29.md`.

| File | Exams | Subjects |
| --- | --- | --- |
| `r30-tnpsc-1a.yaml`, `-1b`, `-1c`, `-5a` | `tnpsc-group-1a`, `1b`, `1c`, `5a` (one file per exam) | Mains papers of Groups 1A, 1B, 1C; Group 5A General English |
| `r30-cuet.yaml` | `cuet-ug` | General Test, English, Physics, Chemistry, Biology, Mathematics, Applied Mathematics |
| `r30-ugc-net.yaml` | `ugc-net` | Paper 1, and Paper 2 Commerce, Computer Science, Education, Economics |

21 subjects, 158 topics. Subject codes start `r30-`. Every subject carries `source_url`, `source_title` and `retrieved_at`; every topic is
`in_review`.

## Held on insert

Unlike R29, the SQL inserts these topics with `retiredAt` set. A syllabus topic has no review-status column; the Study Map shows
topics that are not retired and are tagged to the exam. Holding them keeps unreviewed syllabus off learners until a reviewer has
compared each paper with its `source_url`. Publish them in Desk (Ops, Content coverage, "Publish held topics", per exam, undoable
from the Automation log) or with `050_publish_syllabus_topics_optional.sql`.

## Extra tags for R29 topics

`r29-tn-common-pre-gs` and `r29-tn-common-pre-aptitude` are also tagged to Groups 1A, 1B and 1C. The prelims files for those groups
were diffed against the Group 1 file; only the title lines differ.
