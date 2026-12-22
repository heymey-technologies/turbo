# Content handoff: what the ops team must supply

Written for: the ops team. Some official sites refuse our crawler (UPSC answers 403, NEET and JEE answer 403, RRB and several state
commissions do not answer at all), some publish scans or old Tamil fonts that no program can read, and some publish nothing. For
those exams a person has to fetch the file in a normal browser. This page says which files, how to name them, and how each one gets
into the system. The list of exams and their gaps is in `docs/content/EXAM_STATUS.md`.

## The rules for every file

1. **Official files only.** The exam body's own question paper, answer key, syllabus or notification, downloaded from its own site
   (or a government portal). Never coaching notes, apps, YouTube, Telegram PDFs, paid books or "memory based" papers, even when the
   official paper is missing. A gap stays a gap; Desk shows it on Paper coverage.
2. **Do not edit the file.** No cropping, no re-typing, no removing a watermark or a credit line. Save it as downloaded.
3. **No official answer key, no auto-publish.** Send the key when the body published one. If it did not, say so in the checklist;
   the questions then wait for a person and never go live on their own.
4. **PDF only**, one file per paper and shift. Scans should be at least 150 dpi (300 dpi is better) and upright. Do not merge two
   papers into one file and do not zip files.
5. **Write down where each file came from**: the exact address of the page or PDF and the date you downloaded it. The system stores
   both with every question.

## How a file enters the system

| What | How it enters today | Who |
| --- | --- | --- |
| A paper or key that has a public address (even if a crawler is blocked) | Desk, Operations, **Paper coverage**, card **Add an official paper**. Enter: Source (for example `upsc`, `tnpsc`, `icai`, taken from Desk, **Paper sources**), the PDF address (https), the exam code, the year, a title, and the kind (Question paper, Answer key, Final answer key, Suggested answers). Press **Queue download**. The papers service fetches it once, with an ordinary browser identity, only because a person asked. It appears in **Question papers** as hidden, then it is read, and its questions arrive in Desk, Review, **Paper questions** as drafts. Nothing reaches learners without an approval. | Ops |
| A paper that only exists as a file you saved (no public address, or the site blocks even a single download) | **No path from the screen today.** See "If a file has no address" below. | Developer |
| A syllabus PDF or a notification PDF | Give the file to the founder, who passes it to the developer. It is saved in the git-ignored folder `content/raw/<exam-code>/` and the content team writes the syllabus topics from it (never copied word for word into lessons). Notifications also go through the Exam changes screen, where a person approves them. | Developer, content team |
| Typed text from a Tamil legacy-font PDF | A Word or text file in Unicode, one file per paper, same name pattern as below, `.docx` or `.txt`. | Tamil-reading staff member |

The address must be on one of the official hosts of the source you choose. If Desk answers "the address must be https on an official
host", the host is not in our list yet: tell the developer the host name (the papers service and the API both keep that list).

## File names

Use lower case and hyphens, with the exam code from `EXAM_STATUS.md`:

`<exam-code>_<stage>_<year>[_<shift>]_<kind>.pdf`

| Kind | Example |
| --- | --- |
| Question paper | `upsc-cse_prelims-gs1_2023_question-paper.pdf` |
| Question paper, two shifts | `ssc-cgl_tier1_2024_shift2_question-paper.pdf` |
| Official answer key | `tnpsc-group-4_written_2024_answer-key.pdf` |
| Final key (after objections) | `ctet_paper1_2024-07_final-key.pdf` |
| Suggested answers (ICAI, ICSI) | `ca-final_paper-5_2024-05_suggested-answers.pdf` |
| Syllabus | `upsc-cse_syllabus_2026.pdf` |
| Notification | `upsc-cse_notification_2026-no-05.pdf` |

Stage words to use: `prelims`, `mains`, `tier1`, `tier2`, `written`, `paper1`, `paper2`. If an exam has two languages in one file, keep
it as one file and add `_bilingual`.

## What to supply, by exam (tick when sent)

Priority exams for testers are CA, CS, TNPSC, UPSC, TET and TRB. Exams that already have a working paper source need only the
files named; check **Paper coverage** first so you do not send what the crawler already has.

### Priority exams

| Exam | Syllabus PDF | Notification | Question papers (by year and stage) | Answer keys | Why |
| --- | --- | --- | --- | --- | --- |
| UPSC CSE (`upsc-cse`) | [ ] current notice with the Prelims, CSAT and Mains syllabus and the optional subjects | [ ] latest | [ ] years missing in Paper coverage. Archive copies already supply many Prelims, CSAT and Mains papers. Mains papers are shown read-only | [ ] Prelims keys of the years missing | `upsc.gov.in` answers 403; no syllabus could be fetched |
| NDA (`nda`), CDS (`cds`) | [ ] NDA and CDS syllabus pages as PDF | [ ] latest of each | [ ] years missing in Paper coverage | [ ] if missing | Same site, same 403 |
| TN TRB PG (`tn-trb-pg`) | [ ] the 15 subject syllabus PDFs of PG Assistant, one file per subject | [ ] latest notification | [ ] subject papers if published | [ ] keys, named by post | Subject PDFs not fetched; rows do not name the post |
| TN TRB BT (`tn-trb-bt`), Polytechnic (`tn-trb-poly`) | [ ] BT notification and syllabus; Polytechnic syllabus | [ ] latest | [ ] if published | [ ] keys | BT gazette is in a legacy Tamil font; Polytechnic syllabus missing |
| TN TET (`tn-tet`) | [ ] Paper II syllabus and class-wise detail | [ ] latest | [ ] Paper I and II, 2013 onward | [ ] keys 2013 to 2022 exist; send later years | Paper II pattern and class-wise detail not captured |
| CTET (`ctet`) | [ ] information bulletin with the Paper II syllabus | [ ] latest | [ ] any session missing | [ ] final keys | Paper II not seeded |
| TNPSC Group 1A, 1B, 1C | [ ] confirm the three mains PDFs are the current ones | [ ] latest of each | [ ] if published | [ ] keys | Tracks not in the catalogue yet; Desk, Tracks first |
| TNPSC Group 1, 2, 2A, 5A | [ ] typed Unicode text of the Tamil unit titles: Group 1 Mains Paper 1, Group 2 and 2A Part C, Group 5A General Tamil | | | | Legacy-font PDFs cannot be read |
| TNPSC Group 3, 7, 8, CTSE | [ ] the official syllabus if TNPSC has published one (it was not on the syllabus page) | [ ] latest | [ ] papers | [ ] keys | No official syllabus found |
| CA Foundation, Inter, Final | [ ] ICAI Study Guidelines for the current attempt (inclusions and exclusions) | | [ ] sessions missing in Paper coverage | [ ] ICAI suggested answers | Attempt-specific changes not applied |
| CS Executive, Professional | [ ] ICSI syllabus 2022 PDF with the elective papers (4.1 to 4.6, 7.1 to 7.5) | | [ ] sessions missing | [ ] ICSI suggested answers | Electives are paper-level only |
| CS Foundation (`cs-foundation`) | [ ] current CSEET scheme (older format superseded June 2026) | [ ] latest | [ ] sessions missing | [ ] if any | Pattern must be checked against the current scheme |

### Other exams that cannot be fetched

| Exam | Syllabus PDF | Notification | Question papers | Answer keys | Why |
| --- | --- | --- | --- | --- | --- |
| RRB NTPC, Group D, ALP | [ ] the CEN notice PDF with the syllabus, one per exam | [ ] latest CEN | [ ] CBT papers if the board publishes them | [ ] | `rrbcdg.gov.in` did not connect |
| SBI PO, SBI Clerk, RBI Grade B, RBI Assistant | [ ] the exam handout or notification with the syllabus | [ ] latest | [ ] only if officially published | [ ] | Handout URL not located |
| IBPS PO, IBPS Clerk | [ ] syllabus from the CRP notification | [ ] latest | [ ] only if officially published | [ ] | `ibps.in` links no papers |
| SSC CGL, CHSL, MTS, GD | [ ] latest notice with the scheme and syllabus | [ ] latest | [ ] model or past papers if officially published | [ ] keys that are public | Keys mostly behind candidate login |
| NEET UG (`neet-ug`) | [ ] NMC syllabus PDF (the NTA host answers 403) | [ ] latest bulletin | [ ] past papers from the NTA site | [ ] | NTA host answers 403 |
| JEE Main and Advanced | [ ] syllabus PDF from the NTA and IIT sites | [ ] latest | [ ] past papers | [ ] | NTA host answers 403 |
| CUET UG (`cuet-ug`) | [ ] the roughly 23 domain subjects not yet written | [ ] latest | [ ] past papers | [ ] | Generic adapter not tried live |
| CLAT, CAT, GATE | [ ] syllabus or pattern document of the current cycle | [ ] latest | [ ] sample or past papers | [ ] | No syllabus document found; GATE host changes yearly |
| AFCAT (`afcat`) | [ ] syllabus | [ ] latest | [ ] past papers | [ ] | Site did not answer |
| CSIR NET (`csir-net`) | [ ] syllabus (the page returned 404) | [ ] latest | [ ] | [ ] | Page missing |
| UGC NET (`ugc-net`) | [ ] typed Unicode unit titles for the 27 Paper 2 subjects whose NTA files are scans or legacy fonts (Hindi, Tamil, Telugu and the other language papers, Music, Dance and Drama; list in `content/syllabus/MISSING.md`) | | | | Paper 1 and 59 Paper 2 subjects are written; these 27 could not be read reliably |
| CMA Foundation, Inter, Final | [ ] ICMAI syllabus PDFs | | [ ] sessions missing | [ ] | Syllabus is an outline only |
| NEET-PG (`neet-pg`) | [ ] NBEMS syllabus | [ ] latest | [ ] past papers | [ ] | natboard refused the crawler |
| State commissions: KPSC, Kerala PSC, APPSC, TGPSC, MPSC, UPPSC, BPSC, RPSC, WBPSC, MPPSC | [ ] the official syllabus of the state civil services exam, one PDF per commission | [ ] latest | [ ] papers (many sites are JavaScript or blocked) | [ ] keys | No official syllabus; most sites answered nothing usable |
| Judicial services (`judicial-services`) | [ ] the Madras High Court and state notifications with the syllabus | [ ] latest | [ ] | [ ] | Site did not answer |

Not needed now: school boards and Class 10 and 12 tracks (under 18; open only after the guardian flow), and tracks with no official
body such as placements, self-study, language learning and college tracks (staff write those).

## If a file has no address

Today only an address can be queued from Desk. The API already accepts the PDF itself (`pdfBase64`, up to 4 MB, checked to start with
`%PDF`) but the Add an official paper card has no file picker, so ops cannot use it. Nothing was built for this task. The smallest
change, for the developer to schedule:

1. Add a file picker to the Add an official paper card in `dart/hm_desk` that reads the file and sends it as `pdfBase64`, with the
   address of the page where it was found in the address field. About 40 lines of Dart; no API or database change.
2. A PDF over 4 MB (many scanned papers) still fails because of the serverless body limit. Either split or compress it, or add a small
   signed-upload route to Supabase Storage that the papers service reads. That is a separate bolt.

Until then, a file with no address goes to the founder and the developer, who place it in `content/raw/<exam-code>/`.

## After you send a file

1. Desk, Operations, **Paper coverage**: the exam's counts move (found, downloaded, parsed, drafted).
2. Desk, Review, **Paper questions**: check each question against its PDF, fix what the reader got wrong, set the topic, then
   approve. Approving a question that has no topic leaves it not live, so set the topic first.
3. Questions with an official key and every automatic check can be approved in one click (**Approve all**). Nothing is live before
   that click.
4. Reported mistakes go to the Correction Log.
