# R35 official syllabus files (`r35-*.yaml`)

Built by `node scripts/content/build-syllabus-r35.mjs` from `scripts/content/syllabus-r35/data-r35.mjs` (shared helpers come from
`scripts/content/syllabus-r29/lib.mjs`). Edit the data module, never the YAML or `infra/supabase/sql/071_r35_ugc_net_syllabus.sql`.
`--check` fails when the generated files are stale. Same pattern as `README-r30.md`; the R30 files are untouched.

| File | Exam | Subjects |
| --- | --- | --- |
| `r35-ugc-net.yaml` | `ugc-net` | 55 Paper 2 subjects, ten units each, 550 topics |

Subject codes start `r35-ugc-net-`; topic codes are `<subject code>.uNN-<slug>`. Every subject carries `source_url`, `source_title` and
`retrieved_at` (the NTA PDF behind `ugcnetonline.in/syllabus-new.php`, fetched 2026-12-06) and every topic is `in_review`.
R30 already holds Paper 1, Commerce, Computer Science and Applications, Education and Economics, so they are not repeated.

## Where the topic names come from

Units are named from the heading the NTA file prints. Some files print only a unit number. For those the data module records the
heading that opens the unit text (History, Public Administration, Management, Indian Culture, Labour Welfare, Archaeology, Russian,
International and Area Studies) or, where the text is a plain list with no heading at all, the opening words of the unit, quoted
(Anthropology, Physical Education, Library Science, Buddhist and Jaina studies, Criminology, Visual Art, Forensic Science, Pali,
Electronic Science, Tourism). Each subject's `notes` says which case applies. A reviewer should read those subjects against the PDF first.

## Held on insert

Same as R30: 071 inserts the topics with `retiredAt` set and tags them to `ugc-net`, so nothing reaches a Study Map until a reviewer
publishes them in Desk (Ops, Content coverage, Publish held topics, exam `ugc-net`) or with `050_publish_syllabus_topics_optional.sql`.
Publishing `ugc-net` publishes the R30 UGC NET topics and these together; check both sets first.
