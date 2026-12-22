# Priority exams: content readiness audit

Audit date: 2026-12-07. Scope: CA, CS, TNPSC, UPSC, TET, TRB (founder priority exams). Read-only: nothing was published or seeded.
Basis: `content/` at commit fd8621d6 (dev), `content/syllabus/MISSING.md`, `infra/supabase/sql/017` and `025`, `services/papers/sources.yaml`,
`docs/content/MOCKS_AND_PYQ_POLICY.md`. `content/raw/` does not exist in this checkout (it is git-ignored), so nothing there was counted.
`corepack pnpm install --frozen-lockfile --ignore-scripts` succeeded, then `corepack pnpm content:validate` printed:
`content: ok (2510 syllabus topics, 1809 lessons, 15746 questions)`.

## Headline

No item for any of the six exams is human-verified. Every lesson and question is `in_review` (or `sample`), every syllabus file is `draft` or
`in_review`, and every question is an original HeyMey draft (`source.kind: original`). Nothing may be described to users as verified.
Under CLAUDE.md section 6 the existing items can only reach learners labelled "practice set, not official" through the optional publish scripts.

## How the numbers were counted

A topic belongs to an exam when its syllabus file's `exam.code` or its `shared_with` list names that exam code. Lessons and questions are matched by
`topic_id`. Shared topics (Tamil, GS, aptitude, reasoning) count under every exam that tests them, so the rows overlap and must not be added together.
Exam families: CA = ca, ca-foundation, ca-inter, ca-final. CS = cs, cs-foundation, cs-executive, cs-professional. TNPSC = every `tnpsc-*` code.
TET = tn-tet and ctet. TRB = tn-trb-pg, tn-trb-bt, tn-trb-poly. Review status is read from the file header; no per-item status field exists in the YAML.

## Numbers per exam

| Measure | CA | CS | TNPSC | UPSC | TET | TRB |
| --- | --- | --- | --- | --- | --- | --- |
| Exam codes with topics | 4 (ca, foundation, inter, final) | 4 (cs, foundation, executive, professional) | 12 (1, 1A, 1B, 1C, 2, 2A, 3, 4, 5A, 7, 8, CTSE) | 1 (upsc-cse) | 2 (ctet, tn-tet) | 3 (pg, bt, poly) |
| Topics, total | 272 | 339 | 388 | 54 | 148 | 41 |
| basics | 65 | 53 | 105 | 14 | 28 | 10 |
| core | 111 | 163 | 217 | 26 | 109 | 21 |
| advanced | 92 | 118 | 32 | 10 | 8 | 7 |
| practice | 4 | 5 | 9 | 4 | 3 | 3 |
| level not set | 0 | 0 | 25 | 0 | 0 | 0 |
| Topics with a lesson | 255 | 323 | 380 | 54 | 148 | 41 |
| Lessons by status | 255 in_review | 323 in_review | 359 in_review, 21 sample | 54 in_review | 148 in_review | 41 in_review |
| Questions | 1,480 | 1,748 | 2,375 | 560 | 1,005 | 584 |
| Questions with a non-empty explanation | 1,480 | 1,748 | 2,375 | 560 | 1,005 | 584 |
| Topics with at least one question | 255 | 323 | 387 | 54 | 148 | 41 |
| Questions verified | 0 | 0 | 0 | 0 | 0 | 0 |
| Questions in_review / draft | 1,480 | 1,748 | 1,840 in_review | 560 | 1,005 | 584 |
| Questions marked `sample` | 0 | 0 | 535 | 0 | 0 | 0 |
| Syllabus topics by status | 182 in_review, 90 draft | 264 in_review, 75 draft | 186 in_review, 177 draft, 25 unset | 54 draft | 101 in_review, 47 draft | 41 draft |
| Official PYQ papers in repo | 0 | 0 | 0 | 0 | 0 | 0 |
| Question source | 100% original | 100% original | 100% original | 100% original | 100% original | 100% original |

Notes on the table.
- "Explanations" are present on every question, but they were written by the same drafting pass as the answers. Presence is not correctness.
  `docs/content/EXPLANATION_REVIEW_NOTES.md` and `..._2.md` record earlier spot reviews; they are not a verification of the whole bank.
- TNPSC `sample` rows come from the old seed sets (`aptitude`, `economy`, `geography`, `history`, `polity`, `science`) and the unset-level topics from
  `tnpsc-group-4.yaml`. Per CLAUDE.md section 11 they must never be seeded as real.
- UPSC topics (54) are two draft outlines: `v2-general-studies`, `v2-csat` and the nine-topic `full-upsc-mains.yaml`, written without the official notice
  because `upsc.gov.in` returns 403 to crawlers. They are not official-syllabus data.
- TRB: `full-tn-trb.yaml` itself holds only 6 topics (an outline of "reading your subject syllabus", PG and UG standard and methodology).
  The 41 counted come from 29 TN TET/TRB unit topics and shared Tamil topics. No PG Assistant per-subject syllabus exists in the repo.
- PYQs: the repo holds no official previous-year paper content. PYQs live in the database and come from `services/papers` (sources for ICAI papers, TNPSC
  previous questions and answer keys, CTET archive; none for ICSI papers, TRB or TN TET). Whether any were fetched in staging or production cannot be seen
  from the repo; Desk "Paper coverage" is the place to read it.

## Mock tests with a real exam pattern (`infra/supabase/sql/017`, `025`)

Patterns exist as SQL seeds, `verifiedBy` NULL, so the API reports `verified=false` until staff check each against the current notification.
Only objective "written / paper-1" papers are seeded. 025 adds a 25-question, 30-minute, 1-mark, no-negative PRACTICE paper for exams without an official
pattern, and every mock built from it says it is not an official pattern.

| Exam | Pattern seeded | Time | Sections | Negative marking | Gap |
| --- | --- | --- | --- | --- | --- |
| TNPSC Group 4 | Yes | 180 min | Tamil 100, GS 75, aptitude 25 (1.5 marks each, 300) | None | Marks and time unverified |
| TNPSC Group 2, 2A prelims | Yes | 180 min | GS 75, aptitude 25, language 100 | None | Unverified |
| TNPSC Group 1 prelims | Yes | 180 min | GS 175, aptitude 25 | None | Unverified |
| TNPSC Groups 1A/1B/1C, 3, 5A, 7, 8, CTSE | No | none | none | none | Practice paper only, or none |
| UPSC CSE Prelims GS Paper I | Yes | 120 min | 100 questions, 2 marks each | One third of the marks | CSAT (Paper II) has no pattern; Mains is descriptive, shown read-only |
| CTET Paper I | Yes | 150 min | CDP, Language I, Language II, Maths, EVS (30 each, 150) | None | Paper II not seeded |
| TN TET Paper I | Yes | 180 min | Same five sections, 30 each | None | Paper II not seeded; time (180 min) must be checked |
| CS Foundation (CSEET) | Yes | 120 min | Four parts, 35 questions each, 200 marks | None | Executive and Professional are descriptive (read-only papers) |
| CA Foundation, Inter, Final | No official objective pattern | none | none | none | Descriptive papers (read-only); Foundation Papers 3 and 4 are objective and not modelled |
| TRB PG, BT, Polytechnic | No | none | none | none | Practice paper at best |

## Known gaps

- UPSC: syllabus missing (official notices unreachable); NDA and CDS also missing. Only outlines exist.
- TRB: 6 own topics; PG Assistant (15 subject PDFs) not fetched; SGT and BT in a legacy-font gazette; Polytechnic missing.
- TNPSC: Groups 3, 7, 8 and CTSE have no official syllabus (not published on tnpsc.gov.in); Group 7 and CTSE topics are unsourced outlines.
  Tamil Eligibility Tests, Group 5A General Tamil and Group 1 Mains Paper 1 unit titles need a person to type them from legacy-font PDFs.
  Group 1A, 1B, 1C tracks are not in the Exam catalogue yet (created in Desk, then rerun 049). Group 2 and 2A Part C Tamil titles not captured.
  Group 5A has English only.
- CS: the 11 elective papers (4.1 to 4.6, 7.1 to 7.5) are paper and part level only; the older CSEET format is superseded from June 2026.
- CA: ICAI inclusions and exclusions by attempt (Study Guidelines) are not applied; reviewers must check the applicable attempt.
- TET: class-wise detail inside the CTET and TN TET PDFs is not captured; subject blocks stay at subject level; only Paper I patterns exist.
- Everything: no human has verified any item; no official PYQs are in the repo; mock patterns are unverified.

## Verdict

| Exam | Verdict | Reason |
| --- | --- | --- |
| CA | PARTIAL | Broadest chapter-level syllabus from ICAI PDFs, 1,480 questions with explanations, but 0 verified, no PYQs, no objective mock pattern, attempt-specific changes not applied. Usable only as "practice set, not official". |
| CS | PARTIAL | Executive and Professional syllabus at chapter level, 1,748 questions, one CSEET pattern. Electives paper-level only, 0 verified. |
| TNPSC | PARTIAL | Largest bank (2,375 questions) and Group 1, 2, 2A, 4 patterns. 535 questions and 21 lessons are `sample`, Groups 3, 7, 8 and CTSE lack syllabi, Tamil units incomplete, 0 verified. |
| UPSC | NOT READY | No official syllabus, 54 draft outline topics, one pattern (GS Paper I) unverified, no PYQs, 0 verified. |
| TET | PARTIAL | 148 topics, all with lessons, 1,005 questions, patterns for CTET and TN TET Paper I. No class-wise detail, no Paper II, 0 verified. |
| TRB | NOT READY | 6 own topics, no PG Assistant, BT, SGT or Polytechnic syllabus, no pattern, 0 verified. |

No exam is READY. A track goes live only with its syllabus and one full verified mock (CLAUDE.md section 6), and none meets that.

## Next steps and owners

1. Human review of 100% of eligibility and notification data and 100% of practice questions in the first two weeks. Owner: reviewer staff in Desk Review; Thirutham reports pass, fail or needs-human, and the founder spot-checks a sample before production. Start with TNPSC Group 4 and Group 2, CA Foundation, CSEET, CTET, TN TET Paper I.
2. Verify the seeded patterns (017 and 025) against current notifications and set `verifiedBy`. Owner: staff in Desk (Tracks).
3. Remove or relabel `sample` content (535 TNPSC questions, 21 lessons, the old seed sets) so it is never seeded as real. Owner: Ezhuthu (content-writer) with Thirutham.
4. UPSC: a person saves the current syllabus notices into `content/raw/`, or the founder approves another route; then Ezhuthu writes the syllabus. Owners: founder or ops (download), Ezhuthu (write), Thedal (retry search).
5. TRB: fetch the 15 PG Assistant subject PDFs on trb.tn.gov.in, find BT and SGT notifications, add Polytechnic. Owners: Thedal (fetch), Ezhuthu (write), a person for legacy-font text.
6. TNPSC: type Tamil headings from the legacy-font PDFs; create the Group 1A, 1B, 1C tracks in Desk and rerun 049; add Groups 3, 7, 8 and CTSE when notifications publish. Owners: a Tamil-reading staff member, Tracks admin, Thedal.
7. CS: write chapter-level topics for the 11 electives from the ICSI Syllabus 2022 PDF. Owner: Ezhuthu.
8. CA: apply the Study Guidelines for the applicable attempt. Owner: Ezhuthu, checked by a CA-qualified reviewer.
9. TET: capture class-wise detail; add Paper II patterns for CTET and TN TET. Owner: Ezhuthu and Tracks admin.
10. PYQs: run the papers service for ICAI, TNPSC, CTET sources and confirm in Desk Paper coverage; add ICSI, TRB, TN TET and UPSC (Internet Archive) sources where the policy allows. Owner: the papers agent and ops.
11. Seeding order once reviewed: `pnpm content:validate`, then `pnpm db:seed:content` to staging, then production after Paalam confirms a fresh backup. Owner: Thirutham, Paalam.
