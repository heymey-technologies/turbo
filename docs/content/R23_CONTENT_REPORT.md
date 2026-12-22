# R23 content report

Author: Ezhuthu. Reviewer: Thirutham. Date: 2026-12-01. Branch: `r23/content`.

All items are original HeyMey writing. Official syllabus pages are cited as the reference, and NCERT and TN State Board textbooks were used only as background. Nothing was copied from coaching material, apps, YouTube, Telegram PDFs or paid books, and no official paper was reproduced.

## Status label

The brief asked for `review_status: draft`. `content/pipeline/validate.mjs` accepts only `sample`, `in_review` or `verified`, so every R23 file uses `in_review`. Nothing is marked `verified`. Every item still needs Thirutham's review in Desk before it reaches learners, and until then it shows as "practice set, not official".

I could not run `pnpm content:validate` because this session had file tools only. The orchestrator should run it before committing. I checked the files against the validator rules by hand: topic ids come from `content/syllabus/*.yaml`, question ids are UUID-shaped and unique, each question has 4 distinct options with one correct answer and an explanation, and each lesson body is longer than 200 characters with one lesson per topic.

## Files

| File | Lessons | Questions |
| --- | --- | --- |
| `content/lessons/r23-ca-foundation.yaml` | 5 | |
| `content/questions/r23-ca-foundation.yaml` | | 50 |
| `content/lessons/r23-cs.yaml` | 6 | |
| `content/questions/r23-cs.yaml` | | 60 |
| `content/lessons/r23-upsc.yaml` | 5 | |
| `content/questions/r23-upsc.yaml` | | 50 |
| `content/lessons/r23-tet-trb.yaml` | 6 | |
| `content/questions/r23-tet-trb.yaml` | | 60 |
| Total | 22 | 220 |

Question id scheme: `5e230000-EETT-4000-8000-0000000000NN`, where EE is the exam block (01 CA Foundation, 02 CSEET, 03 CS Executive, 04 UPSC GS, 05 CSAT, 06 pedagogy, 07 TET teaching subjects), TT is the topic and NN is the question number. Each topic has 10 questions with difficulty 1 to 3.

## Coverage by exam

### CA Foundation (`full-ca-foundation.yaml`, the first 5 topics in map order)
1. Paper 1: Accounting basics and the accounting equation
2. Paper 1: Journal, ledger and trial balance
3. Paper 2: Law of contract (Indian Contract Act, 1872, sections 2, 10, 11 and 25)
4. Paper 3: Ratio, proportion, indices and logarithms
5. Paper 4: Nature and scope of business economics

### CS Foundation, CSEET (`full-cs-foundation.yaml`)
1. Business communication: communication basics
2. Legal aptitude: sources of law and the Indian legal system (Articles 13, 124, 141, 214, 231)
3. Economic and business environment: basic economic concepts

Not covered: topic 4, "Current affairs: staying updated with business news". It needs dated items from PIB or the Gazette, and those belong in the current affairs pipeline.

### CS Executive (`full-cs-executive.yaml`)
1. Module 1: Introduction to law (jurisprudence)
2. Module 1: The Companies Act, 2013 introduction (sections 2(20), 2(68), 3, 4, 5, 8)
4. Module 2: Accounting basics (AS 1 and accounting concepts)

Skipped on purpose: topic 3, "Tax laws: introduction to income-tax and GST". The Income-tax Act, 2025 replaced the 1961 Act from 1 April 2026, and which law and terms ("tax year" or "previous year/assessment year") apply depends on the ICSI exam session. This should be written only after someone checks the current ICSI syllabus notice.

### UPSC Prelims (`v2-general-studies.yaml`, `v2-csat.yaml`)
GS Paper I: Ancient India, Physical geography, Indian economy basics.
CSAT: Basic numeracy, Comprehension (with short original passages).

The three GS topics are shared ids, also tagged for TNPSC Group 1, SSC, banking, railways, CDS, NDA and others, so these lessons serve those tracks too.

### TET (CTET, TN TET Papers 1 and 2) and TN TRB (`v2-pedagogy.yaml`, `v2-ctet-subjects.yaml`)
TN TRB maps to the `ctet` track (see `infra/supabase/sql/36_papers_pipeline.sql`). No separate TRB syllabus file exists, so TRB learners get these topics.
- Child Development and Pedagogy: Concept of development and learning; Principles of child development; Influence of heredity and environment.
- Teaching subjects: Language I comprehension and pedagogy (English); Mathematics content and pedagogy; EVS content and pedagogy.

Not covered: TRB PG and BT subject papers (subject content per discipline). They need a TRB syllabus file with topic ids first, which is outside `content/` lessons. Flagged for Kural through the orchestrator.

### TNPSC Group 4 and Group 2
No new items were added. Every topic in `tnpsc-group-4.yaml` (shared with Group 2 and 2A) already has lessons and questions in `content/lessons/*.yaml` and `content/questions/*.yaml`, or ships in the catalogue seed (Preamble, Fundamental Rights, Harappan, Percentage). Tamil Language paper content (`full-tamil-language.yaml`) is deliberately left alone: CLAUDE.md requires Tamil experts to write it, not an English drafting pass.

## Points for the reviewer

- Companies Act: small company thresholds (section 2(85)) were left out because the limits have been changed by rules more than once. The private company minimum paid-up capital was also left out, since the 2015 amendment removed it.
- The founding fact "Megasthenes was the envoy of Seleucus Nicator" and the case dates (Salomon 1897, Mohori Bibee 1903) are standard but should be checked.
- Pedagogy: the age bands for developmental stages vary slightly between textbooks. The lesson says so and gives approximate ages. The question asks only about the order of stages.
- "Nature and nurture" is linked to Francis Galton as the person who popularised the phrase. Please confirm that wording is acceptable.
- NCF 2005 statements (EVS in Classes 3 to 5, the six NCERT EVS themes, "mathematisation of the child's thinking") come from NCF 2005 and the NCERT primary syllabus. If the TN TET syllabus follows NCF-SE 2023 for a session, these may need a note.
- RBI inflation target (4% CPI, band 2% to 6%) holds for the current framework period. Please check it against the latest RBI notification at review time.
- The GDP base year and current figures (policy rates, budget numbers) were left out on purpose because they change.
- CSAT comprehension passages are original and short. Longer, exam-length passages can follow.
