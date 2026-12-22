# Focus exams: making five exams complete

Founder decision D-2026-12-14-01. The goal is depth, not breadth. HeyMey makes five exams complete, one at a time, so
that a serious aspirant could prepare for each using HeyMey alone. Other exams stay as they are until these five are
done. There is no timeline. An exam is finished when it meets the Definition of Done below, not on a date.

## The five exams, in order

| # | Exam | Why it is here | Shares work with |
| --- | --- | --- | --- |
| 1 | **TNPSC Group 4 (including VAO)** | Home market, the most content already, official papers on tnpsc.gov.in | Group 2 and 2A prelims (GS, aptitude) |
| 2 | **TNPSC Group 2 and 2A** | Most of the prelims GS and aptitude is shared with Group 4; adds degree-level depth and mains | Group 4, Group 1 prelims |
| 3 | **CA Foundation** | Priority tester exam; official ICAI syllabus in the repo | CA Inter later |
| 4 | **CS Executive** | Priority tester exam; official ICSI syllabus in the repo | CS Foundation, CS Professional |
| 5 | **TN TET (Paper 1 and 2)** | Priority exam (TET, TRB); its pedagogy is shared with CTET | CTET, TN TRB |

UPSC is not in the five. upsc.gov.in blocks automated requests, so there is no official syllabus to build from yet
(`content/syllabus/MISSING.md`). It is the next candidate once a person downloads the notice.

## Definition of Done for one exam

| Item | Done when |
| --- | --- |
| Syllabus | One clean topic map for the exam, built from the current official syllabus PDF line by line. Every topic cites the PDF. Old duplicate topics are mapped or retired, so no lamp appears twice. |
| Lessons | One lesson per topic, meeting the lesson standard below, with a named reviewer. |
| Questions | 25–40 per topic, meeting the question standard below, with a named reviewer. |
| Official PYQs | Every available official paper for the exam (from the papers service), approved in Desk, each question with a HeyMey explanation. |
| Mocks | At least 10 full mocks in the exact official pattern, built only from reviewed and official questions, plus sectional tests. |
| Current affairs | A daily set from official sources (PIB, TN government press releases) for exams that test it. |
| App | Lessons render tables, images, numbered steps and callouts; questions show statement and match-list layouts. |
| Check | A subject expert outside the team takes one full mock and reads 10 random lessons, and signs off. |

Content written with AI help is allowed as a first draft (CLAUDE.md §6). It reaches learners as verified only after a
named reviewer checks it in Desk. Until then it keeps the label "practice set, not official".

## Lesson standard

**Length.** 1,200–2,500 words for GS, Polity, History, Geography, Economy and Science. 1,000–1,800 words for an
aptitude or reasoning topic, plus at least 6 worked examples.

**Sections, in this order** (each an `##` heading):

1. **What this topic covers.** 2–4 sentences, and the official syllabus line it maps to.
2. **Core ideas.** One `###` per sub-idea. Explain in plain English at SSLC level for Group 4, degree level for
   Group 2. Define every term the first time it appears.
3. **At least one table**, wherever the topic has a set of comparable facts (articles and what they say, rivers and
   their origins, dynasties and their capitals, formulas and when to use them).
4. **Timeline or process**, as a numbered list, where the topic has an order (history, how a bill becomes law).
5. **Tamil Nadu angle**, where one exists (state schemes, TN geography, TN leaders and movements).
6. **Worked examples.** For aptitude: full working, a shortcut, and how long the question should take. For other
   subjects: 3 sample questions in the styles TNPSC uses, with answers explained.
7. **Common traps.** Mistakes and look-alike facts that cost marks.
8. **How it is asked.** The question styles seen for this topic in official papers, described in our own words.
   Do not state frequencies ("asked 8 times") unless they are counted from official papers in the database.
9. **Quick revision.** 8–12 one-line facts for the night before.
10. **Exam tip.** One line.

**Markdown the reader supports** (once the reader upgrade lands): `#`–`###` headings, paragraphs, `-` bullets,
`1.` numbered steps, `**bold**`, `*italic*`, tables (`| a | b |` with a `|---|` row), images (`![alt](url)`), and
callouts written as a blockquote that starts with a label: `> **Exam tip:** ...`, `> **Trap:** ...`,
`> **Remember:** ...`.

**Accuracy rules.** Every fact must be checkable against a government source: Samacheer Kalvi textbooks (state the
class and the book as the reference), NCERT, the Constitution of India text, the official sites of ministries and the
Tamil Nadu government, PIB. Write the lesson in your own words; never copy textbook sentences, coaching notes or
apps. Use only figures you are sure of, and give their year ("Census 2011"). If you are not sure of a figure, leave it
out. Put the references in the lesson's `references` list.

**Tamil.** The interface and GS lessons are in English. Part C Tamil (Tamil Eligibility-cum-Scoring Test) lessons are
written in Tamil by a Tamil expert, not translated and not drafted by AI.

## Question standard

**Count.** 25–40 per topic.

**Style mix** (per topic, roughly): direct fact 30%; statement-based ("Consider the following statements ... Which of
the statements given above is/are correct?") 25%; match the following 15%; assertion and reason 10%; chronology,
odd one out or "which is not" 10%; application or numerical 10%. For aptitude, almost all are numerical, with a
spread of question shapes.

**Difficulty spread.** 1: 15%, 2: 25%, 3: 30%, 4: 20%, 5: 10%.

**Format.** Exactly 4 options (validator rule). Statement and match-list stems put each statement or pair on its own
line in the YAML block string. Options for statement questions are the usual "1 only", "2 only", "Both 1 and 2",
"Neither 1 nor 2" forms. Options for assertion-reason use the four standard choices.

**Explanation.** 60–150 words. Say why the right answer is right and why each wrong option is wrong. For numericals,
show the working and the shortcut.

**Never.** Copy a previous-year question and present it as original. Official PYQs come only through the papers
service and Desk, with their source. Never invent a statistic.

## Exam 1: TNPSC Group 4, state of work

| Workstream | State |
| --- | --- |
| Official syllabus map | Started. The repo has the official structure (Part A GS 6 units, Part B aptitude 15 topics, Part C Tamil 7 units) at unit level. The detailed GS lines come from an unsourced outline (`full-tnpsc-gs.yaml`). Being rebuilt from the official PDF. |
| Lesson reader (tables, images, callouts, numbered steps) | Started. |
| Gold-standard lessons and questions | Started: 3 topics written to this standard, as the style examples for reviewers and later batches. |
| Official PYQs | Blocked: 16,622 paper drafts are in the manual queue, 0 auto-checked. Run `docs/reports/paper-drafts-blockers.sql` to find the failing check. |
| Reviewers | Founder: find subject reviewers for GS and aptitude, and a Tamil expert for Part C. |
| Lessons and questions for all topics | After the syllabus map and the gold standard are approved. |
