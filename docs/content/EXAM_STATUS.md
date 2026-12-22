# Exam status: what each track has, from the repository

Audit date: 2026-12-08, branch `feat/go-live-sql` off `dev`. Read only: nothing was published, seeded or changed in any database.

## Read this first

1. **This page shows what the repository holds, not what the database holds.** No database could be reached. Lessons and questions
   that were seeded earlier (SQL `024_content`, `067`, `072`, `074`, `075`) and anything the papers service has drafted live only in
   Supabase. To see the real numbers per exam, run `infra/supabase/sql/manual/r34_coverage_report.sql` (read only) in the Supabase
   SQL editor, staging and then production, and paste the result back. It returns one row per exam with live and waiting topics,
   lessons, practice questions, official previous-year questions (PYQ) with their years, paper drafts, mocks and past-paper PDFs.
2. **"Ready" does not mean verified.** Nothing in the repository is human-verified: every lesson and question is `in_review` or
   `sample`, and every mock pattern has no `verifiedBy`. Under CLAUDE.md section 6 a track goes live only with its syllabus and
   one full verified mock. "Ready" here means: the track could go live today as a labelled practice set ("Practice set, not
   official") because it has an official-document syllabus, own lessons, at least 300 own questions, an official mock pattern and a
   working paper source. A person still has to verify the content.
3. **PYQ years cannot be listed from the repo.** The repo holds no official previous-year questions. The PYQ column shows the paper
   source and what the live crawl found on the official site on 2026-12-02 (from `services/papers/README.md`). Those are files on the
   exam body's site, not questions in our database. "Missing" years are therefore unknown until the coverage SQL is run.

## How the numbers were counted

- **Topics, lessons, questions** come from `content/syllabus`, `content/lessons` and `content/questions`. A topic belongs to an exam
  when its subject's `exam`, its `shared_with` list or the syllabus file's `exam.code` names that exam, so shared topics (aptitude,
  reasoning, English, general studies, Tamil) count under every exam that tests them. Rows overlap; do not add them up.
  Lessons and questions are matched to those topics by `topic_id`. The Expo Challenge set is not counted.
- **Document / outline** splits topics by their recorded `source`: a link that points at a document or a page below the site root
  counts as "document" (read from the exam body's own file), and a bare site address counts as "outline" (written from the exam's
  general scheme, no document behind each topic). "Syllabus from official documents" is Yes when at least half the topics and at
  least 20 topics are document-sourced, Partial when some are, and No when none are. This is a count of recorded sources, not a
  check that a reviewer read each document.
- **Sample** marks lessons and questions whose source says "(sample content, under review)": the old seed sets for aptitude, economy,
  geography, history, polity and science. They are SEED data (CLAUDE.md section 11). `r34_go_live_everything.sql` skips them.
- **Mock**: 17 exams have an official objective pattern seeded by SQL `025` (unverified). Other published exams with topics get a
  clearly named practice paper there. Descriptive exams (CA, CS Executive and Professional, CMA, UPSC Mains, judicial services) are
  shown as read-only question papers.
- Tracks `tnpsc-group-1a`, `1b`, `1c` get their shared prelims topics from SQL `049` tags, which the repo count cannot see, so their
  topic counts are low here.

## Status rules

- **Ready**: syllabus Yes, lessons on at least half the topics, at least 300 own questions, an official mock pattern, and a paper
  source that works (not manual or off).
- **Partial**: content exists (100 or more own questions) but one of the Ready conditions is missing.
- **Not ready**: no official syllabus, fewer than 100 own questions, or lessons on under half the topics. Without a syllabus a track
  cannot go live, whatever else it has.

## Summary

56 catalogue entries: **3 Ready**, **17 Partial**, **36 Not ready**.
25 other exam codes in `content/`: 0 Ready, 0 Partial, 25 Not ready.

What most often blocks a track: 33 of the 56 catalogue exams have no document-sourced syllabus, because the exam body's site
refused the crawler or publishes none (UPSC answers 403, RRB did not connect, SBI and RBI handouts were not located, state PSCs were
not attempted). 22 of the 56 have a paper source that needs a person (IBPS, SBI, RBI, RRB and most state PSCs are manual).

## Catalogue exams (56)

| Exam | Syllabus from official documents | Topics in content/ | Own lessons | Own questions | PYQ source and what the 2026-12-02 crawl found | Mock | Status | Reason |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| TNPSC Group 4 (including VAO) (`tnpsc-group-4`) | Yes | 184 (131 document / 53 outline) | 184 (184 topics) | 1347 (475 sample) | tnpsc, specific: 4 papers + 12 keys, 10 years (2011-2025) | Official pattern seeded (unverified) | **Ready** | Official syllabus, own lessons, 300 or more own questions, an official mock pattern and a working paper source. 21 lessons and 475 questions on its topics are SEED/sample sets (aptitude, economy, geography, history, polity, science); SQL r34 skips them. |
| TNPSC Group 2 (`tnpsc-group-2`) | Yes | 233 (180 document / 53 outline) | 233 (233 topics) | 1481 (475 sample) | tnpsc, specific: 9 papers + 4 keys | Official pattern seeded (unverified) | **Partial** | Part C Tamil unit titles not captured; sample seed sets as for Group 4. |
| TNPSC Group 2A (`tnpsc-group-2a`) | Yes | 258 (205 document / 53 outline) | 258 (258 topics) | 1552 (475 sample) | tnpsc, specific: 4 keys, no papers | Official pattern seeded (unverified) | **Partial** | Part C Tamil unit titles not captured; sample seed sets as for Group 4. |
| SSC CHSL (`ssc-chsl`) | Partial | 142 (51 document / 91 outline) | 91 (91 topics) | 1234 | ssc, partial: same family crawl as SSC CGL | Official pattern seeded (unverified) | **Partial** | syllabus only partly from official documents. Under half document-sourced. |
| SSC MTS (`ssc-mts`) | Partial | 119 (28 document / 91 outline) | 91 (91 topics) | 1234 | ssc, partial: same family crawl as SSC CGL | Practice paper only (SQL 025) | **Partial** | syllabus only partly from official documents; no official mock pattern. Under half document-sourced. |
| UPSC Civil Services (CSE, including CSAT) (`upsc-cse`) | No (outline only) | 54 (0 document / 54 outline) | 54 (54 topics) | 560 | upsc-wayback, specific: Internet Archive copies of official files: 22 prelims and CSAT papers, 434 mains papers, 24 keys (upsc.gov.in itself answers 403) | Official pattern seeded (unverified) | **Not ready** | no official syllabus. upsc.gov.in answers 403 and is not contacted; syllabus is a draft outline. Mains is descriptive: read-only papers, never a phone mock. |
| SSC CGL (`ssc-cgl`) | Partial | 154 (63 document / 91 outline) | 91 (91 topics) | 1234 | ssc, partial: 42 key notices + 1 model paper for the SSC family; keys mostly behind login | Official pattern seeded (unverified) | **Partial** | syllabus only partly from official documents. Under half the topics are document-sourced (r29-ssc); the rest is an outline. |
| SSC GD Constable (`ssc-gd`) | Partial | 111 (20 document / 91 outline) | 91 (91 topics) | 1234 | ssc, partial: same family crawl as SSC CGL | Practice paper only (SQL 025) | **Partial** | syllabus only partly from official documents; no official mock pattern. Under half document-sourced. |
| Banking: IBPS PO (`ibps-po`) | Partial | 128 (20 document / 108 outline) | 108 (108 topics) | 1479 | ibps, manual: ibps.in links no papers or keys; Ops adds by hand | Official pattern seeded (unverified) | **Partial** | syllabus only partly from official documents; PYQ source blocked or manual. Only part of the syllabus is document-sourced (r29-banking); the rest is an outline. |
| Banking: IBPS Clerk (`ibps-clerk`) | Partial | 114 (11 document / 103 outline) | 103 (103 topics) | 1419 | ibps, manual: as IBPS PO | Official pattern seeded (unverified) | **Partial** | syllabus only partly from official documents; PYQ source blocked or manual. Only part of the syllabus is document-sourced; the rest is an outline. |
| Banking: SBI PO (`sbi-po`) | No (outline only) | 108 (0 document / 108 outline) | 108 (108 topics) | 1479 | sbi, manual: careers pages link notices only | Official pattern seeded (unverified) | **Not ready** | no official syllabus; PYQ source blocked or manual. Handout URL not located. |
| Banking: SBI Clerk (Junior Associate) (`sbi-clerk`) | No (outline only) | 98 (0 document / 98 outline) | 98 (98 topics) | 1339 | sbi, manual: as SBI PO | Official pattern seeded (unverified) | **Not ready** | no official syllabus; PYQ source blocked or manual. Handout URL not located. |
| Banking: RBI Grade B (`rbi-grade-b`) | No (outline only) | 108 (0 document / 108 outline) | 108 (108 topics) | 1479 | rbi, manual: links recruitments only | Practice paper only (SQL 025) | **Not ready** | no official syllabus; no official mock pattern; PYQ source blocked or manual. Handout URL not located. |
| Banking: RBI Assistant (`rbi-assistant`) | No (outline only) | 98 (0 document / 98 outline) | 98 (98 topics) | 1339 | rbi, manual: links recruitments only | Practice paper only (SQL 025) | **Not ready** | no official syllabus; no official mock pattern; PYQ source blocked or manual. Handout URL not located. |
| Railway: RRB NTPC (`rrb-ntpc`) | No (outline only) | 96 (0 document / 96 outline) | 96 (96 topics) | 1314 | rrb, manual: rrbcdg.gov.in and rrbchennai.gov.in did not answer | Official pattern seeded (unverified) | **Not ready** | no official syllabus; PYQ source blocked or manual. rrbcdg.gov.in did not connect; syllabus missing. |
| Railway: RRB Group D (`rrb-group-d`) | No (outline only) | 91 (0 document / 91 outline) | 91 (91 topics) | 1234 | rrb, manual: as RRB NTPC | Official pattern seeded (unverified) | **Not ready** | no official syllabus; PYQ source blocked or manual. RRB site did not connect; syllabus missing. |
| Railway: RRB ALP (`rrb-alp`) | No (outline only) | 97 (0 document / 97 outline) | 97 (97 topics) | 1323 | rrb, manual: as RRB NTPC | Practice paper only (SQL 025) | **Not ready** | no official syllabus; no official mock pattern; PYQ source blocked or manual. RRB site did not connect; syllabus missing. |
| TNPSC Group 1 (`tnpsc-group-1`) | Yes | 218 (153 document / 65 outline) | 218 (218 topics) | 1240 | tnpsc, specific: 42 papers + 9 keys, 11 years (2011-2025) | Official pattern seeded (unverified) | **Partial** | Mains Paper 1 unit titles need typing from legacy-font PDFs. |
| TNPSC Group 3 (`tnpsc-group-3`) | No (not published) | 108 (81 document / 27 outline) | 108 (108 topics) | 614 | tnpsc, specific: 2 keys, no papers | Practice paper only (SQL 025) | **Not ready** | no official syllabus; no official mock pattern. TNPSC has not published a Group 3 syllabus; topics are shared from Group 4/2 units. |
| TNPSC Group 1A (`tnpsc-group-1a`) | Partial | 9 (9 document / 0 outline) | 9 (9 topics) | 26 | none configured | Practice paper only (SQL 025) | **Not ready** | only 26 own questions; syllabus only partly from official documents; no official mock pattern; no PYQ source. Mains only in the repo (shared prelims topics are tagged by SQL 049); only 26 questions; the track is not in the Exam catalogue until created in Desk, then rerun 049. |
| TNPSC Group 1B (`tnpsc-group-1b`) | Yes | 29 (29 document / 0 outline) | 29 (29 topics) | 84 | none configured | Practice paper only (SQL 025) | **Not ready** | only 84 own questions; no official mock pattern; no PYQ source. Mains only in the repo (prelims tagged by SQL 049); the track must be created in Desk first. |
| TNPSC Group 1C (`tnpsc-group-1c`) | Partial | 9 (9 document / 0 outline) | 9 (9 topics) | 24 | none configured | Practice paper only (SQL 025) | **Not ready** | only 24 own questions; syllabus only partly from official documents; no official mock pattern; no PYQ source. Mains only in the repo (prelims tagged by SQL 049); the track must be created in Desk first. |
| TNPSC Group 5A (`tnpsc-group-5a`) | Yes | 44 (30 document / 14 outline) | 36 (36 topics) | 232 | tnpsc, specific: 8 papers + 1 key | Practice paper only (SQL 025) | **Partial** | no official mock pattern. English only; General Tamil needs a person to type it from a legacy-font PDF. |
| TNPSC Group 7 (`tnpsc-group-7`) | No (not published) | 113 (86 document / 27 outline) | 113 (113 topics) | 674 | tnpsc, specific: 4 keys, no papers | Practice paper only (SQL 025) | **Not ready** | no official syllabus; no official mock pattern. TNPSC has not published a syllabus; topics shared from other groups, outline unsourced. |
| TNPSC Group 8 (`tnpsc-group-8`) | No (not published) | 113 (86 document / 27 outline) | 113 (113 topics) | 674 | tnpsc, specific: 3 keys, no papers | Practice paper only (SQL 025) | **Not ready** | no official syllabus; no official mock pattern. TNPSC has not published a syllabus; topics shared from other groups, outline unsourced. |
| TNPSC Combined Technical Services (`tnpsc-ctse`) | No (not published) | 112 (85 document / 27 outline) | 112 (112 topics) | 661 | none configured | Practice paper only (SQL 025) | **Not ready** | no official syllabus; no official mock pattern; no PYQ source. TNPSC syllabus not published; own outline file unsourced. |
| Karnataka PSC (KAS) (`kpsc-kas`) | No (outline only) | 55 (0 document / 55 outline) | 55 (55 topics) | 490 | kpsc, manual: site did not answer | Practice paper only (SQL 025) | **Not ready** | no official syllabus; no official mock pattern; PYQ source blocked or manual. State PSC outline built from the UPSC-style template; no official syllabus. |
| Kerala PSC (KAS) (`kerala-psc-kas`) | No (outline only) | 55 (0 document / 55 outline) | 55 (55 topics) | 489 | keralapsc, specific: 55 keys on 3 pages (KAS and LDC kept) | Practice paper only (SQL 025) | **Not ready** | no official syllabus; no official mock pattern. No official syllabus. |
| APPSC Group 1 (`appsc-group-1`) | No (outline only) | 63 (0 document / 63 outline) | 63 (63 topics) | 605 | appsc, manual: JavaScript page, no links in HTML | Practice paper only (SQL 025) | **Not ready** | no official syllabus; no official mock pattern; PYQ source blocked or manual. No official syllabus. |
| TGPSC Group 1 (`tgpsc-group-1`) | No (outline only) | 55 (0 document / 55 outline) | 55 (55 topics) | 490 | tspsc, manual: keys served through postback links, not PDF addresses | Practice paper only (SQL 025) | **Not ready** | no official syllabus; no official mock pattern; PYQ source blocked or manual. No official syllabus. |
| MPSC Rajyaseva (`mpsc-rajyaseva`) | No (outline only) | 63 (0 document / 63 outline) | 63 (63 topics) | 605 | mpsc, manual: no paper links found | Practice paper only (SQL 025) | **Not ready** | no official syllabus; no official mock pattern; PYQ source blocked or manual. No official syllabus. |
| UPPSC PCS (`uppsc-pcs`) | No (outline only) | 63 (0 document / 63 outline) | 63 (63 topics) | 605 | uppsc, partial: 49 files, none PCS on page 1; later pages are postbacks | Practice paper only (SQL 025) | **Not ready** | no official syllabus; no official mock pattern. No official syllabus. |
| BPSC Combined Competitive Exam (`bpsc-cce`) | No (outline only) | 55 (0 document / 55 outline) | 55 (55 topics) | 489 | bpsc, manual: no PDF addresses in HTML | Practice paper only (SQL 025) | **Not ready** | no official syllabus; no official mock pattern; PYQ source blocked or manual. No official syllabus. |
| RPSC RAS (`rpsc-ras`) | No (outline only) | 55 (0 document / 55 outline) | 55 (55 topics) | 490 | rpsc, specific: 275 RAS papers and keys | Practice paper only (SQL 025) | **Not ready** | no official syllabus; no official mock pattern. No official syllabus. |
| WBPSC WBCS (`wbpsc-wbcs`) | No (outline only) | 55 (0 document / 55 outline) | 55 (55 topics) | 490 | wbpsc, manual: site did not answer | Practice paper only (SQL 025) | **Not ready** | no official syllabus; no official mock pattern; PYQ source blocked or manual. No official syllabus. |
| MPPSC State Service Exam (`mppsc-sse`) | No (outline only) | 63 (0 document / 63 outline) | 63 (63 topics) | 605 | mppsc, manual: site did not answer | Practice paper only (SQL 025) | **Not ready** | no official syllabus; no official mock pattern; PYQ source blocked or manual. No official syllabus. |
| CDS (Combined Defence Services) (`cds`) | No (outline only) | 101 (0 document / 101 outline) | 101 (101 topics) | 1388 | upsc-wayback, specific: 48 papers + 41 keys (archive copies) | Practice paper only (SQL 025) | **Not ready** | no official syllabus; no official mock pattern. Syllabus not reachable (upsc.gov.in 403). |
| AFCAT (`afcat`) | No (outline only) | 96 (0 document / 96 outline) | 96 (96 topics) | 1308 | afcat, manual: afcat.cdac.in did not answer | Official pattern seeded (unverified) | **Not ready** | no official syllabus; PYQ source blocked or manual. Syllabus not attempted; site did not answer. |
| NDA (National Defence Academy) (`nda`) | No (outline only) | 69 (0 document / 69 outline) | 69 (69 topics) | 892 | upsc-wayback, specific: 40 papers + 35 keys (archive copies) | Practice paper only (SQL 025) | **Not ready** | no official syllabus; no official mock pattern. Syllabus not reachable (upsc.gov.in 403). |
| CTET (`ctet`) | Yes | 114 (72 document / 42 outline) | 114 (114 topics) | 905 | ctet, specific: 27 final keys and papers | Official pattern seeded (unverified) | **Ready** | Official syllabus, own lessons, 300 or more own questions, an official mock pattern and a working paper source. Paper I pattern only; class-wise detail inside the PDFs not captured; Paper II not seeded. |
| TN TET (`tn-tet`) | Yes | 48 (29 document / 19 outline) | 48 (48 topics) | 402 | trb-tn, specific: TN TET keys 2013-2022 | Official pattern seeded (unverified) | **Partial** | Paper I pattern only (time 180 min to be checked); Paper II not seeded; class-wise detail missing. |
| TN TRB PG Assistant (`tn-trb-pg`) | No (outline only) | 41 (0 document / 41 outline) | 41 (41 topics) | 584 | trb-tn, partial: rows do not name the post; wait in Desk for Ops to assign | Practice paper only (SQL 025) | **Not ready** | no official syllabus; no official mock pattern. No PG Assistant subject syllabus (15 PDFs not fetched). |
| TN TRB BT Assistant (`tn-trb-bt`) | No (outline only) | 41 (0 document / 41 outline) | 41 (41 topics) | 584 | trb-tn, partial: as TRB PG | Practice paper only (SQL 025) | **Not ready** | no official syllabus; no official mock pattern. BT notification not found; legacy-font gazette. |
| TN TRB Polytechnic Lecturer (`tn-trb-poly`) | No (outline only) | 34 (0 document / 34 outline) | 34 (34 topics) | 414 | trb-tn, partial: as TRB PG | Practice paper only (SQL 025) | **Not ready** | no official syllabus; no official mock pattern. Polytechnic syllabus missing. |
| Judicial Services (PCS-J) (`judicial-services`) | No (outline only) | 44 (0 document / 44 outline) | 44 (44 topics) | 515 | madras-hc, manual: mhc.tn.gov.in did not answer | Descriptive: read-only papers, no phone mock | **Not ready** | no official syllabus; descriptive exam, no timed mock; PYQ source blocked or manual. Outline only; descriptive papers. |
| CA Foundation (`ca-foundation`) | Yes | 76 (46 document / 30 outline) | 76 (76 topics) | 485 | icai, specific: 25 files on 4 pages across the three CA levels | Descriptive: read-only papers, no phone mock | **Partial** | descriptive exam, no timed mock. Descriptive papers (read-only); Papers 3 and 4 are objective but not modelled as a mock; attempt-specific inclusions not applied. |
| CA Intermediate (`ca-inter`) | Yes | 85 (60 document / 25 outline) | 85 (85 topics) | 466 | icai, specific: as CA Foundation | Descriptive: read-only papers, no phone mock | **Partial** | descriptive exam, no timed mock. Descriptive papers (read-only); attempt-specific inclusions not applied. |
| CA Final (`ca-final`) | Yes | 94 (76 document / 18 outline) | 94 (94 topics) | 529 | icai, specific: as CA Foundation | Descriptive: read-only papers, no phone mock | **Partial** | descriptive exam, no timed mock. Descriptive papers (read-only); attempt-specific inclusions not applied. |
| CS Foundation (CSEET) (`cs-foundation`) | Yes | 59 (34 document / 25 outline) | 59 (59 topics) | 449 | icsi, specific: CSEET: 8 papers | Official pattern seeded (unverified) | **Ready** | Official syllabus, own lessons, 300 or more own questions, an official mock pattern and a working paper source. The older CSEET format is superseded from June 2026, check the pattern against the current notice. |
| CS Executive (`cs-executive`) | Yes | 140 (122 document / 18 outline) | 140 (140 topics) | 677 | icsi, specific: 18 papers | Descriptive: read-only papers, no phone mock | **Partial** | descriptive exam, no timed mock. Descriptive papers (read-only); electives at paper level only. |
| CS Professional (`cs-professional`) | Yes | 124 (108 document / 16 outline) | 124 (124 topics) | 622 | icsi, specific: 31 papers | Descriptive: read-only papers, no phone mock | **Partial** | descriptive exam, no timed mock. Descriptive papers (read-only); electives at paper level only. |
| CMA Foundation (`cma-foundation`) | No (outline only) | 17 (0 document / 17 outline) | 17 (17 topics) | 301 | icmai, specific: 59 question papers across Foundation, Inter, Final | Descriptive: read-only papers, no phone mock | **Not ready** | no official syllabus; descriptive exam, no timed mock. Syllabus is an outline (icmai.in not read for the syllabus). |
| CMA Intermediate (`cma-inter`) | No (outline only) | 9 (0 document / 9 outline) | 9 (9 topics) | 296 | icmai, specific: as CMA Foundation | Descriptive: read-only papers, no phone mock | **Not ready** | no official syllabus; descriptive exam, no timed mock. Syllabus is an outline. |
| CMA Final (`cma-final`) | No (outline only) | 9 (0 document / 9 outline) | 9 (9 topics) | 296 | icmai, specific: as CMA Foundation | Descriptive: read-only papers, no phone mock | **Not ready** | no official syllabus; descriptive exam, no timed mock. Syllabus is an outline. |
| UGC NET (`ugc-net`) | Yes | 624 (600 document / 24 outline) | 484 (484 topics) | 6353 | ugcnet, specific: 179 UGC NET papers and keys live | Practice paper only (SQL 025) | **Partial** | no official mock pattern. Paper 1 and 59 Paper 2 subjects are written from NTA files; 27 Paper 2 subjects (scans, legacy fonts, music and dance streams) are not; no official mock pattern seeded. |
| CSIR NET (JRF) (`csir-net`) | No (outline only) | 11 (0 document / 11 outline) | 11 (11 topics) | 133 | csirnet, specific: 7 CSIR NET papers and keys live | Practice paper only (SQL 025) | **Not ready** | no official syllabus; no official mock pattern. Syllabus page returned 404. |

## Other exam codes found in content/

These codes have topics in `content/` but are not in the 56-entry marketing catalogue. Some are umbrella tracks (`ca`, `cs`, `cma`)
whose topics are shared down to the levels above.

| Exam | Syllabus from official documents | Topics in content/ | Own lessons | Own questions | PYQ source and what the 2026-12-02 crawl found | Mock | Status | Reason |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| acca (`acca`) | No (outline only) | 13 (0 document / 13 outline) | 0 (0 topics) | 0 | acca, OFF: seeded off: terms restrict copying; founder decision | Practice paper only (SQL 025) | **Not ready** | only 0 own questions; lessons on 0 of 13 topics; no official syllabus; no official mock pattern; PYQ source blocked or manual. |
| ca (`ca`) | No (outline only) | 17 (0 document / 17 outline) | 0 (0 topics) | 0 | icai, specific: umbrella track | Practice paper only (SQL 025) | **Not ready** | only 0 own questions; lessons on 0 of 17 topics; no official syllabus; no official mock pattern. |
| cat (`cat`) | No (outline only) | 67 (0 document / 67 outline) | 59 (59 topics) | 896 | cat, partial: IIMs publish samples, rarely full papers | Practice paper only (SQL 025) | **Not ready** | no official syllabus; no official mock pattern. |
| clat (`clat`) | No (outline only) | 75 (0 document / 75 outline) | 75 (75 topics) | 989 | clat, partial: generic adapter, not run on the live site | Practice paper only (SQL 025) | **Not ready** | no official syllabus; no official mock pattern. |
| cma (`cma`) | No (outline only) | 19 (0 document / 19 outline) | 0 (0 topics) | 54 | icmai, specific: umbrella track | Practice paper only (SQL 025) | **Not ready** | only 54 own questions; lessons on 0 of 19 topics; no official syllabus; no official mock pattern. |
| cs (`cs`) | No (outline only) | 16 (0 document / 16 outline) | 0 (0 topics) | 0 | icsi, specific: umbrella track | Practice paper only (SQL 025) | **Not ready** | only 0 own questions; lessons on 0 of 16 topics; no official syllabus; no official mock pattern. |
| cuet-ug (`cuet-ug`) | Partial | 234 (53 document / 181 outline) | 87 (87 topics) | 1111 | cuet, partial: generic adapter, not run on the live site | Practice paper only (SQL 025) | **Not ready** | lessons on 87 of 234 topics; syllabus only partly from official documents; no official mock pattern. |
| gate (`gate`) | No (outline only) | 78 (0 document / 78 outline) | 59 (59 topics) | 896 | gate, partial: organising IIT changes yearly; update the seed URL | Practice paper only (SQL 025) | **Not ready** | no official syllabus; no official mock pattern. |
| ielts (`ielts`) | No (outline only) | 26 (0 document / 26 outline) | 13 (13 topics) | 291 | ielts, ets, gmac, OFF: seeded off: terms restrict copying | Practice paper only (SQL 025) | **Not ready** | no official syllabus; no official mock pattern; PYQ source blocked or manual. |
| jee (`jee`) | No (outline only) | 61 (0 document / 61 outline) | 19 (19 topics) | 189 | jee-main, jee-advanced, partial: generic adapter, not run on the live site; jeemain answers 403 | Practice paper only (SQL 025) | **Not ready** | lessons on 19 of 61 topics; no official syllabus; no official mock pattern. |
| jee-repeater (`jee-repeater`) | No (outline only) | 61 (0 document / 61 outline) | 19 (19 topics) | 189 | as JEE: same papers as JEE | Practice paper only (SQL 025) | **Not ready** | lessons on 19 of 61 topics; no official syllabus; no official mock pattern. |
| language-learning (`language-learning`) | No (outline only) | 22 (0 document / 22 outline) | 13 (13 topics) | 291 | No official source exists | Practice paper only (SQL 025) | **Not ready** | no official syllabus; no official mock pattern. |
| neet-pg (`neet-pg`) | No (outline only) | 20 (0 document / 20 outline) | 0 (0 topics) | 0 | natboard, aiims, manual: natboard refused robots.txt | Practice paper only (SQL 025) | **Not ready** | only 0 own questions; lessons on 0 of 20 topics; no official syllabus; no official mock pattern; PYQ source blocked or manual. |
| neet-repeater (`neet-repeater`) | No (outline only) | 60 (0 document / 60 outline) | 0 (0 topics) | 0 | neet-ug, manual: as NEET UG | Practice paper only (SQL 025) | **Not ready** | only 0 own questions; lessons on 0 of 60 topics; no official syllabus; no official mock pattern; PYQ source blocked or manual. |
| neet-ug (`neet-ug`) | No (outline only) | 60 (0 document / 60 outline) | 0 (0 topics) | 0 | neet-ug, manual: NTA host answers 403 | Practice paper only (SQL 025) | **Not ready** | only 0 own questions; lessons on 0 of 60 topics; no official syllabus; no official mock pattern; PYQ source blocked or manual. |
| pg-masters (`pg-masters`) | No (outline only) | 9 (0 document / 9 outline) | 9 (9 topics) | 116 | No official source exists | Practice paper only (SQL 025) | **Not ready** | no official syllabus; no official mock pattern. |
| placements (`placements`) | No (outline only) | 67 (0 document / 67 outline) | 51 (51 topics) | 685 | No official source exists | Practice paper only (SQL 025) | **Not ready** | no official syllabus; no official mock pattern. |
| school-12-arts (`school-12-arts`) | No (outline only) | 22 (0 document / 22 outline) | 0 (0 topics) | 0 | cbse-academic, dge-tn, partial: not run on the live sites | Practice paper only (SQL 025) | **Not ready** | only 0 own questions; lessons on 0 of 22 topics; no official syllabus; no official mock pattern. |
| school-12-commerce (`school-12-commerce`) | No (outline only) | 23 (0 document / 23 outline) | 0 (0 topics) | 0 | cbse-academic, dge-tn, partial: not run on the live sites | Practice paper only (SQL 025) | **Not ready** | only 0 own questions; lessons on 0 of 23 topics; no official syllabus; no official mock pattern. |
| school-12-science (`school-12-science`) | No (outline only) | 79 (0 document / 79 outline) | 19 (19 topics) | 189 | cbse-academic, dge-tn, partial: not run on the live sites | Practice paper only (SQL 025) | **Not ready** | lessons on 19 of 79 topics; no official syllabus; no official mock pattern. |
| school-board-10 (`school-board-10`) | No (outline only) | 47 (0 document / 47 outline) | 0 (0 topics) | 0 | cbse-academic, dge-tn, partial: not run on the live sites | Practice paper only (SQL 025) | **Not ready** | only 0 own questions; lessons on 0 of 47 topics; no official syllabus; no official mock pattern. |
| school-middle (`school-middle`) | No (outline only) | 37 (0 document / 37 outline) | 0 (0 topics) | 0 | No official source exists | Practice paper only (SQL 025) | **Not ready** | only 0 own questions; lessons on 0 of 37 topics; no official syllabus; no official mock pattern. |
| school-primary (`school-primary`) | No (outline only) | 25 (0 document / 25 outline) | 0 (0 topics) | 0 | No official source exists | Practice paper only (SQL 025) | **Not ready** | only 0 own questions; lessons on 0 of 25 topics; no official syllabus; no official mock pattern. |
| self-study (`self-study`) | No (outline only) | 14 (0 document / 14 outline) | 5 (5 topics) | 80 | No official source exists | Practice paper only (SQL 025) | **Not ready** | only 80 own questions; lessons on 5 of 14 topics; no official syllabus; no official mock pattern. |
| ug-college (`ug-college`) | No (outline only) | 20 (0 document / 20 outline) | 13 (13 topics) | 291 | No official source exists | Practice paper only (SQL 025) | **Not ready** | no official syllabus; no official mock pattern. |

## Where the sources for these numbers are

- `content/syllabus/MISSING.md`: what could not be reached and why.
- `docs/content/PRIORITY_EXAMS_READINESS.md`: the audit of 2026-12-07 for CA, CS, TNPSC, UPSC, TET and TRB.
- `services/papers/README.md`: paper sources and the 2026-12-02 crawl results; `services/papers/sources.yaml`: pages watched daily.
- `infra/supabase/sql/025_exam_papers_and_patterns.sql`: the 17 official mock patterns and the practice papers.
- `packages/db/prisma/seed/tracks.ts` and `apps/marketing/lib/exams.generated.json`: the catalogue.
- What the ops team must supply for the Not ready rows: `docs/ops/CONTENT_HANDOFF.md`.
