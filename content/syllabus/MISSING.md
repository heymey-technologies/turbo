# Missing or partial syllabus sources (R29, updated R30)

Checked on 2026-12-04 at 1 request per second with a generic crawler name (`HeyMeyResearchBot`, no personal details).
Nothing below was guessed or filled from coaching sites, apps or secondary write-ups. Retry owner: Thedal (search).
Where a human download unblocks it, say so. R30 added `r30-*.yaml` (see `README-r30.md`); the R29 table is kept below with what changed.

## Done in R30 (reached and written, `in_review`, held until a reviewer publishes)

| Exam | What | Source |
| --- | --- | --- |
| TNPSC Group 1A (Asst. Conservator of Forests) | Mains Papers II, III, IV unit level | `tnpsc.gov.in/static_pdf/syllabus/499_Group-1A mains.pdf` |
| TNPSC Group 1B (Asst. Commissioner HR and CE) | Mains Paper II General Studies (9 units), Paper III Hindu Religion (10), Paper IV Law (10) | `507_Group_1B mains.pdf` |
| TNPSC Group 1C (District Educational Officer) | Mains Paper II (4 units), Paper III (5 units) | `6_General Studies - Paper II_Comb.pdf`, `... Paper III_Comb.pdf` |
| TNPSC Group 1A, 1B, 1C | Prelims: the official text matches the Group 1 prelims file except for title lines, so the existing `r29-tn-common-pre-gs` and `-aptitude` topics are tagged to the three exams (049) | `497_forest.pdf`, `497_hrce.pdf`, `Group_IC_Preliminary_Syllabus 497.pdf` |
| TNPSC Group 5A (Asst. Section Officer, Secretariat) | General English, 8 units | `English Syllabus Group VA.pdf` |
| CUET UG 2026 | General Test, English, Physics, Chemistry, Biology, Mathematics, Applied Mathematics | NTA syllabus PDFs linked from `cuet.nta.nic.in/cuetug-2026-syllabus/` |
| UGC NET | Paper 1, and Paper 2 Commerce, Computer Science and Applications, Education, Economics (10 units each) | `ugcnet.nta.ac.in` points to `ugcnetonline.in/syllabus-new.php` for the syllabus; those PDFs |

The exam codes `tnpsc-group-1a`, `1b`, `1c` are not in the `Exam` catalogue yet: create the three tracks in Desk (Tracks), then run 049 again; it adds the tags.

## Not reachable (R30 re-check)

| Exam | What is missing | Why | To unblock |
| --- | --- | --- | --- |
| UPSC Civil Services, NDA, CDS (`upsc-cse`, `nda`, `cds`) | All syllabi | `upsc.gov.in` answered every automated request with HTTP 403 on 2026-12-04 (R29). It was not contacted again in R30 and is not worked around. The papers service reads Internet Archive copies of UPSC *papers*; syllabus notices are not in that list. | A person saves the current notice PDFs into `content/raw/` (git-ignored), or the founder approves another route. |
| AFCAT (`afcat`) | Syllabus | Not attempted. | Retry. |
| RRB NTPC, Group D, ALP | All syllabi | `rrbcdg.gov.in` failed to connect on 2026-12-04; `rrbchennai.gov.in` and `rrbahmedabad.gov.in` timed out in R29. | Another network, or a human saves the CEN notice PDFs. |
| SBI PO and Clerk, RBI Grade B and Assistant | Sections and topics | `sbi.co.in/web/careers` redirects (301) to a careers page with no handout found; `rbi.org.in` home page loads but no syllabus handout was located. | Someone supplies the handout URL. |
| NEET UG (`neet-ug`) | Syllabus | `neet.nta.nic.in` answers HTTP 403. The syllabus is published by NMC; the `nmc.org.in` home page loads but no syllabus link was found on it. Nothing was taken from the coaching and news pages that search returns. | A person downloads the NMC syllabus PDF, or gives its exact URL. |
| JEE Main, JEE Advanced | Syllabus | `jeemain.nta.nic.in` answers HTTP 403; `jeeadv.ac.in` not attempted. | Same. |
| CSIR NET (`csir-net`) | Syllabus | `csirnet.nta.ac.in` loads, but its syllabus link goes to `ntacsir2024.onlineapplicationform.org`, whose syllabus page returned 404. | Current syllabus URL. |
| GATE | Syllabus | `gate2027.iitr.ac.in` failed to connect. | Retry later or another year's site. |
| CAT | Syllabus | The IIMs publish a pattern, not a syllabus; `iimcat.ac.in` redirects (302) and no syllabus document was found. | None expected. |
| CLAT UG and PG | Syllabus | `consortiumofnlus.ac.in` loads (no robots.txt); no syllabus document found on it. The pattern is in the notification. | Notification PDF URL. |
| TNPSC Tamil Eligibility Tests, Group 5A General Tamil, Group 1 mains Paper 1 | Unit titles | Tamil-script PDFs in a legacy font; text is not machine readable. | A person types the headings from the PDFs. |
| TNPSC Group 3, 7, 8, CTSE | Syllabus | They are not on `tnpsc.gov.in/English/syllabus.html` (it lists Groups 1, 1A, 1B, 1C, 2, 2A, 4, 5A and the technical posts). | The Group notification, when published. |
| TRB PG Assistant, BT, SGT, Polytechnic | Syllabus | SGT and BT: legacy-font gazette. PG Assistant: 15 per-subject PDFs on `trb.tn.gov.in`, not fetched. | Fetch per subject (R31). |

## Reached, not written in R30 (ready to write when time allows)

| Exam | Status |
| --- | --- |
| UGC NET Paper 2, remaining subjects | Done in R35 for 55 subjects (`r35-ugc-net.yaml`, see `README-r35.md`). The ones not written are in the table below. |
| CUET UG domain subjects beyond the seven written | The 2026 PDFs exist for about 30 domain subjects (Accountancy, Business Studies, Economics, History, Geography, Political Science, Sociology, Psychology, Computer Science and others). |
| School boards (CBSE Classes 9 to 12, Samacheer Kalvi) | CBSE curriculum PDFs are reachable at `cbseacademic.nic.in/curriculum_2026.html`. Not written: the catalogue has no board exam codes yet (only `school-primary` and `school-middle` appear in the seed), and under-18 tracks wait for the guardian flow (CLAUDE.md section 5). |
| CMA (ICMAI) | `icmai.in` home page loads; no syllabus document followed. |
| Other state PSCs, judicial services, ACCA, study-abroad tests | Not started. They keep earlier unsourced outlines (`full-*.yaml`). |
| CA Study Guidelines note | ICAI changes inclusions and exclusions by attempt; not applied. Reviewers check the applicable attempt. |
| CS elective papers (4.1 to 4.6, 7.1 to 7.5) chapter level | Still paper and part level. The PDF is the same ICSI Syllabus 2022 file; not done in R30. |

## UGC NET Paper 2: not written in R35 (checked 2026-12-06)

The NTA page `ugcnetonline.in/syllabus-new.php` lists 86 Paper 2 subjects. All 87 PDFs (Paper 1 and 86 subjects) were fetched (1 request per second, `HeyMeyBot/1.0`; the
site has no `robots.txt`), 4 of the subjects were already in R30 (Economics, Commerce, Education, Computer Science and Applications), 55 are in R35.
The 27 below were not written, because their unit titles cannot be read reliably from the file and nothing was guessed. No OCR language
packs for these scripts are installed, and a person should type or check the headings.

| Subjects (NTA code) | Why |
| --- | --- |
| Hindi (20), Maithili (18), Dogri (33), Nepali (34), Manipuri (35), Rajasthani (43), Santali (95), Urdu (28), Sindhi (101), Chinese (32), Sanskrit traditional subjects (73) | Scanned images or no extractable text. |
| Tamil (26), Telugu (27), Kannada (21), Malayalam (22), Oriya/Odia (23), Punjabi (24), Assamese (36), Gujarati (37), Marathi (38), Bengali (19), Kashmiri (84), Konkani (85), Persian (42), Hindu Studies (102) | Text extracts as legacy-font or broken characters, so headings are not reliable. |
| Music (16), Performing Art, Dance/Drama/Theatre (65) | One file covers several streams (Hindustani, Karnatik, percussion; Dance and Drama) that share units 1 to 5 or I to IV and then split. Needs a decision on how to model the streams. |

Other notes:
- Mathematical Sciences is not on this page (it is a CSIR-UGC NET subject; see CSIR NET above), so there is no Mathematics paper to write.
- The Tourism row also links `Bodo_Hindi_Only.pdf`; Bodo has no row of its own on the page and was not fetched.
- Fixed typos only where the PDF is plainly wrong (for example "RESEAERCH", "Demographi"); no wording was added.

## Reached in R29, only partly captured (unchanged)

| Exam | Captured | Not captured |
| --- | --- | --- |
| CA (ICAI) | Foundation, Intermediate and Final, every paper, chapter level, from the ICAI syllabus PDFs. | Annual inclusions and exclusions (Study Guidelines, Finance Act notes). |
| CS (ICSI) | Restructured CSEET, Executive Groups 1 and 2, Professional Group 1 Papers 1 to 3 and Group 2 Papers 5 and 6, chapter level, from ICSI Syllabus 2022. Lessons the syllabus marks deleted are named in each subject's `notes`. | The 11 electives (paper and part level only). The older CSEET format is superseded from June 2026. The "Syllabus 2027" exposure draft is a draft and is not used. |
| TNPSC | Group 1 prelims and mains Papers 2 to 4, Group 2 and 2A, Group 4 General Studies, Aptitude, Tamil units. | Group 1 mains Paper 1 and the Tamil Eligibility Tests; Group 2 and 2A Part C General Tamil titles. VAO has no separate syllabus (it is Group 4). |
| SSC | CGL, CHSL, MTS, GD indicative syllabi from the notices. | CPO, JE, Stenographer, Selection Post, CAPF. |
| IBPS | PO prelims and mains, Clerk prelims, section level. | Clerk mains, RRB, SO. |
| CTET | Paper 1 and Paper 2, every subject. | Class-wise detail. |
| TN TET | Paper 1 and Paper 2 pedagogy units; subject blocks at subject level. | Class-wise detail inside the PDFs. |

## Review notes

- Everything written is `in_review`. R30 topics are also HELD (inserted retired by 049) until Desk, Ops, Content coverage publishes them.
- The older outlines (`full-*`, `v2-*`) remain and overlap; see `README-r29.md`.
- A syllabus topic has no review status column in the database; visibility is "not retired and tagged to the exam". That is why R30 uses
  the retired flag as the hold, and why 040 topics are already live.
