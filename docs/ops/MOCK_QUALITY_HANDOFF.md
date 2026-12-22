# Mock quality: what Ops must provide

For Ops and Review. Companion to `docs/product/full-test-audit.md`. Rules still come from
`docs/content/MOCKS_AND_PYQ_POLICY.md`: official patterns only, original questions only, nothing copied.

A full test is only built (and only opens) when its paper has a time limit, the official question count and the
official sections. Desk > Mock tests lists what is wrong per exam under "Fix:". This page says what to put in.

## 1. What the code needs for each exam

For every exam that should have a Full Test, add the written objective paper in Tracks with:

1. Duration of the whole paper in minutes, from the official notification.
2. Sections in official order, each with: name, number of questions, marks per right answer, marks lost per wrong
   answer (0 if none), and the section's own minutes only if the notification gives one.
3. Topic prefixes per section (which topics may fill it).
4. The notification link and date, as the source.

Checks Desk runs, in plain words:

- No time limit is set for this paper.
- The sections add up to N questions, but the paper says M.
- The section times add up to more than the time for the whole paper.
- A live full test has the wrong number of questions in a section.

## 2. The 17 exams that already have an official pattern in the repo

These come from `infra/supabase/sql/025_exam_papers_and_patterns.sql`. `verifiedBy` is still empty, so Ops must check
each against the current notification and mark it verified. "Hard per test" is the number of hard questions one test
needs at the default 20 / 50 / 30 mix.

| Exam | Mode | Questions | Minutes | Sections (questions) | Hard per test |
| --- | --- | --- | --- | --- | --- |
| TNPSC Group 4 | OMR | 200 | 180 | Tamil 100; General studies 75; Aptitude 25 | 61 |
| TNPSC Group 2 and 2A | OMR | 200 | 180 | General studies 75; Aptitude 25; Language 100 | 61 |
| TNPSC Group 1 | OMR | 200 | 180 | General studies 175; Aptitude 25 | 61 |
| SSC CGL Tier 1 | CBT | 100 | 60 | Reasoning 25; General awareness 25; Quant 25; English 25 | 32 |
| SSC CHSL Tier 1 | CBT | 100 | 60 | English 25; Reasoning 25; Quant 25; General awareness 25 | 32 |
| IBPS PO, IBPS Clerk, SBI PO, SBI Clerk (prelims) | CBT | 100 | 60 | English 30; Quant 35; Reasoning 35 (20 minutes each) | 31 |
| UPSC CSE prelims GS 1 | OMR | 100 | 120 | General studies 100 | 30 |
| CTET Paper I | OMR | 150 | 150 | five sections of 30 | 45 |
| TN TET Paper I | OMR | 150 | 180 | five sections of 30 | 45 |
| RRB NTPC stage 1 | CBT | 100 | 90 | General awareness 40; Maths 30; Reasoning 30 | 30 |
| RRB Group D | CBT | 100 | 90 | General science 25; Maths 25; Reasoning 30; General awareness 20 | 31 |
| AFCAT | CBT | 100 | 120 | General awareness 25; English 30; Numerical 15; Reasoning 30 | 31 |
| CS Foundation (entrance test) | CBT | 140 | 120 | four sections of 35 | 44 |

## 3. The 39 exams with only a practice pattern

Each gets one section of 25 questions, 30 minutes, 1 mark and no negative marking. Learners see "practice test". Ops
must supply the official pattern for these, in this order of priority (CLAUDE.md section 6 priority exams first):

1. CA Foundation, CA Inter, CA Final, CS Executive, CS Professional, CMA Foundation, CMA Inter, CMA Final.
2. TN TRB PG, BT, Polytechnic; TNPSC Group 3, 1A, 1B, 1C, 5A, 7, 8, CTSE.
3. SSC MTS, SSC GD, RBI Grade B, RBI Assistant, RRB ALP, NDA, CDS, UGC NET, CSIR NET, Judicial services.
4. State PSC exams: KPSC KAS, Kerala PSC KAS, APPSC Group 1, TGPSC Group 1, MPSC Rajyaseva, UPPSC PCS, BPSC CCE, RPSC
   RAS, WBPSC WBCS, MPPSC SSE.

Descriptive papers (most CA, CS and CMA papers, UPSC Mains) are not timed phone mocks. Only the objective papers of
each exam get a Full Test. If an exam has no objective paper, say so and we keep it read-only.

For each exam, send this sheet (one row per exam and paper):

| Field | Example (do not copy) |
| --- | --- |
| Exam code | `ssc-cgl` |
| Paper name | Combined Graduate Level Tier 1 |
| Answer mode | CBT or OMR |
| Total questions | number from the notification |
| Duration (minutes) | number from the notification |
| Section list | name, questions, marks per right answer, marks lost per wrong answer, section minutes if any |
| Notification link and date | official page |
| Difficulty mix to use | default 20 / 50 / 30, or the exam's own |

## 4. Difficulty: what exists and what is missing

Difficulty tags exist (1 to 5 on every question). They are not a gap in the product, they are a gap in the content:

- In `content/questions/*.yaml` (15,746 questions): 21% are 1, 34% are 2, 36% are 3, 9% are 4, 0.3% are 5.
- 3 is the database default. We cannot tell a reviewed "3" from an untagged one.

Targets:

- Default mix for Full Tests: 20% easy (1 or 2), 50% medium (3), 30% hard (4 or 5). Change it in Desk Settings
  (`exam_hall.mock_mix_easy`, `exam_hall.mock_mix_medium`, `exam_hall.mock_mix_hard`; they must add up to 100).
- Per test, one section of N questions needs about 0.3 x N hard questions. To keep ten full tests from sharing hard
  questions, the pool needs about ten times the "Hard per test" number above, per exam. Desk Mock tests shows "Needs N
  more hard questions for one full test" while the pool is short.
- Until the hard pool grows, the builder fills the hard share with whatever hard questions exist and the rest with
  medium. It never relabels a question to hit the mix.

### How to mark a question hard (proposal, Ops to confirm)

Judge by what the learner must do, not by how obscure the fact is.

| Tag | Meaning | Typical shape |
| --- | --- | --- |
| 1 | One fact, read and recall | "Which article abolishes untouchability?" |
| 2 | One fact or rule, applied directly | A single-step sum, a direct definition match |
| 3 | Two steps, or recall with a close wrong option | Compare two statements, a two-step word problem |
| 4 | Three or more steps, several statements to check, or options that are all plausible | "Which of the statements are correct", multi-concept problem, data set with a catch |
| 5 | Needs a method or insight under time pressure, and most prepared learners miss it | Tricky puzzle sets, combined-concept problems |

Calibrate with data, not feel: after a question has been answered by at least 30 real learners, move it to 4 if fewer
than 40% answer right, to 2 if more than 85% answer right. Use official previous-year papers as a reference for how
hard a section feels (reference only, never copied, per the policy page). Record the reviewer on the change.

## 5. Order of work

1. Verify the 17 existing patterns against the notifications and mark them verified.
2. Send the sheet above for the priority exams in section 3.
3. Review and tag difficulty for the thinnest sections first. Desk Mock tests shows the hard shortfall per exam.
4. Run "Build mocks now" in Desk and read the "Fix:" lines.
5. Decide whether the 39 practice tests should stay under "Full tests" or move to their own list until official
   patterns arrive. This needs a founder call, because it changes what a free learner sees.

## 6. Still open on the product side

- Section locks and per-section clocks, as in IBPS and SBI prelims. HeyMey shows section times but runs one clock.
- A scheduled job to score abandoned attempts and to publish State Mock Sunday ranks (not in the HTTP job list).
