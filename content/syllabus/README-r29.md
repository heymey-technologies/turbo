# R29 official syllabus files (`r29-*.yaml`)

Built by `node scripts/content/build-syllabus-r29.mjs` from `scripts/content/syllabus-r29/`. Edit the data modules, never
the YAML or `infra/supabase/sql/040_r29_official_syllabus.sql`. `--check` fails when the generated files are stale.

## What one subject is

One subject is one verifiable unit: a single paper (or one shared topic block). It carries `source_url`, `source_title`
and `retrieved_at` (plus a `sources` list when a paper is built from more than one official file). Topic ids are stable
hashes of the topic code, so seeding is idempotent. All topics are `in_review`: a reviewer checks each paper against the
official document in Desk before learners see it.

## Subject name pattern (the schema has no group or paper field, so it is encoded in the name)

```
<Level> · Group <N> · Paper <N> <Title>            CA Inter · Group 1 · Paper 3 Taxation
<Level> · Paper <N> <Title>                         CA Foundation · Paper 1 Accounting   (no groups at this level)
<Level> · Group <N> · Paper <N.M> <Title> (Elective <1|2>)
                                                    CS Professional · Group 1 · Paper 4.1 CSR and Social Governance (Elective 1)
```

Levels, exactly: `CA Foundation`, `CA Inter`, `CA Final`, `CS Foundation (CSEET)`, `CS Executive`, `CS Professional`.

Parser (for CA and CS only):

```
^(?<level>CA Foundation|CA Inter|CA Final|CS Foundation \(CSEET\)|CS Executive|CS Professional)
 (?: · Group (?<group>\d))? · Paper (?<paper>\d+(?:\.\d+)?) (?<title>.+?)(?: \((?<elective>Elective [12])\))?$
```

Subject codes follow the same structure and sort correctly: `r29-ca-int-g1-p3`, `r29-cs-exe-g2-p5`, `r29-cs-pro-g1-p4-1`.

## Topic name pattern

`[<Part or Section label>] · <Chapter|Topic|Unit|Subject> <n> · <title>`, for example
`Section B Goods and Services Tax · Chapter 2 · Levy and Collection of CGST and IGST`, or
`Part II Company Administration and Meetings · Chapter 13 · General Meetings`. The label before the first ` · ` is a `Part ...`
or `Section ...` heading when the paper has parts; group by it when you want part headings inside a paper. Chapter numbers
are the official numbers (some are skipped where the official syllabus deletes a lesson; see the subject `notes`).

## Other families (not CA or CS)

- `TNPSC Group <N> · <Stage> · ...` (`Group N` here is the exam, not a paper group; the parser above does not match it).
  Shared topic blocks are `TNPSC Common · ...`, `SSC Common · ...`, `IBPS Common · ...`, `CTET Common · ...`: one subject,
  tagged to every exam that tests it through `exam` plus `shared_with`.
- `SSC <CGL|MTS|GD> · ...`, `IBPS PO · ...`, `CTET Paper <1|2> · ...`, `TN TET · Paper <1|2> · ...`.

## Exam mapping

Each subject lists `exam` (owner) and `shared_with`; every topic repeats `shared_with`. SQL 035 writes one `TopicExamTag` per
exam code that exists in `Exam`.

| Exam code | Subjects |
| --- | --- |
| ca-foundation, ca-inter, ca-final | their own levels only |
| cs-foundation (restructured CSEET), cs-executive, cs-professional | their own levels only |
| tnpsc-group-1 | Common prelims GS, Common prelims aptitude, Group 1 mains Papers 2 to 4 |
| tnpsc-group-2 | Common prelims GS, aptitude, General English; Group 2 mains GS |
| tnpsc-group-2a | Common prelims GS, aptitude, General English; Group 2A mains Part A and Part B |
| tnpsc-group-4 | Common prelims aptitude; Group 4 Part A GS and Part C Tamil (VAO is recruited through Group 4) |
| ssc-cgl, ssc-chsl | SSC Common quant, reasoning, English, general awareness, computer; ssc-cgl also Tier 2 Statistics |
| ssc-mts, ssc-gd | their own four subjects each |
| ibps-po | Common English, quant, reasoning; PO mains awareness, DI, descriptive |
| ibps-clerk | Common English, quant, reasoning |
| ctet | Common CDP and language; Paper 1 Maths, EVS; Paper 2 Maths and Science, Social Studies |
| tn-tet | Paper 1 and Paper 2 CDP and subjects |

## Older outlines

`v2-*.yaml`, `full-*.yaml` and `tnpsc-group-4.yaml` are earlier unsourced outlines. They overlap these files for the same
exams. SQL 035 ends with a commented, founder-approved statement that retires the old CA and CS outline topics once the
official ones are reviewed. Nothing is retired by default.
