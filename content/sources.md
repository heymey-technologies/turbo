# Content sources

Every official document the content pipeline reads, with the date it was retrieved. Only allowed sources (CLAUDE.md
section 6). Raw copies live in `content/raw/` (git-ignored), never in git.

| Source | Used for | Retrieved | Read how |
| --- | --- | --- | --- |
| https://tnpsc.gov.in/english/syllabus.html | Index of TNPSC syllabus PDFs | 2026-12-02 | Page read |
| https://tnpsc.gov.in/static_pdf/syllabus/496_Group%20IV%20Syllabus.pdf | Group 4 units and question counts (code 496, dated 12.12.2024) | 2026-12-02 | PDF text extracted |
| https://tnpsc.gov.in/static_pdf/syllabus/495_Group%20II%20and%20IIA%20prelims.pdf | Group 2 and 2A prelims units, counts and General English units (code 495, dated 12.12.2024) | 2026-12-02 | PDF text extracted |
| https://tnpsc.gov.in/static_pdf/syllabus/497_group%201%20preliminary%20syllabus.pdf | Group 1 prelims units and counts (code 497) | 2026-12-02 | PDF text extracted |
| https://www.trb.tn.gov.in/ | TN TET and TRB notices (revised TNTET syllabus listed 27 Oct 2026) | 2026-12-02 | Page read; syllabus PDF not yet extracted |
| https://ugcnet.nta.ac.in/ , https://csirnet.nta.ac.in/ | CBT mode; information bulletins listed | 2026-12-02 | Page read; bulletins not yet extracted |
| https://icmai.in/ (search result for the CMA Syllabus 2022 PDF) | CMA Foundation Paper 1 name and module weights | 2026-12-02 | Search summary only; PDF returned 404 |
| https://www.icai.org/post/syllabus-nset-fnd , /syllabus-nset-intermediate , /syllabus-nset-final | ICAI new-scheme syllabus index pages for Foundation, Intermediate, Final | 2026-12-04 | Page read; links to the per-paper PDFs below |
| https://resource.cdn.icai.org/92167bos-aps5079-fnd-p1.pdf to ...92170...-fnd-p4.pdf | CA Foundation Papers 1 to 4 | 2026-12-04 | PDF text extracted |
| https://resource.cdn.icai.org/92175bos-aps5086-int-p1.pdf to ...92182bos-aps5086-int-p6b.pdf (8 files) | CA Intermediate Papers 1 to 6 (3 and 6 in two sections) | 2026-12-04 | PDF text extracted |
| https://resource.cdn.icai.org/92183bos-aps5087-final-p1.pdf to ...92189bos-aps5087-final-p6.pdf (7 files) | CA Final Papers 1 to 6 (5 in two parts) | 2026-12-04 | PDF text extracted |
| https://icsis3-console.icsi.edu:9002/icsi-prod/media/cms_uploads/icsi-new-syllabus-2022-9a82f048.pdf | ICSI Syllabus 2022: Executive and Professional papers, groups, chapters | 2026-12-04 | PDF text extracted; found via https://www.icsi.edu/api/pages/new-syllabus-2022/ |
| https://icsis3-console.icsi.edu:9002/icsi-prod/media/cms_uploads/restructured-syllabus-cseet-with-cover-7018cfdc.pdf | Restructured CSEET syllabus (from June 2026), mapped to cs-foundation | 2026-12-04 | PDF text extracted |
| https://tnpsc.gov.in/English/syllabus.html and the PDFs 497, 498, 495, 469, CCSE_Gr_IIA_583, 496 under /static_pdf/syllabus/ | TNPSC Group 1, 2, 2A, 4 prelims and mains units | 2026-12-04 | Page and PDF text extracted |
| https://ssc.gov.in/api/attachment/uploads/masterData/NoticeBoards/Notice_of_adv_cgl_2025.pdf , Notice_of_adv_chsl_2025.pdf , Notice_of_adv_mts_2025.pdf , Notice_of_CTGD_2026.pdf | SSC CGL, CHSL, MTS, GD indicative syllabi and scheme | 2026-12-04 | PDF text extracted |
| https://www.ibps.in/wp-content/uploads/IBPS-POMT-XVI-IH-Eng-2026.pdf , IBPS-MAIN-PO-MT-XV-IH-Eng-2026.pdf , CRP-CSA-PRE-XVI-IH-Eng-2026.pdf | IBPS PO prelims and mains, Clerk prelims sections and question types | 2026-12-04 | PDF text extracted |
| https://cdnbbsr.s3waas.gov.in/s3443dec3062d0286986e21dc0631734c9/uploads/2026/05/202605111250310617.pdf | CTET September 2026 Information Bulletin, Appendix I syllabus | 2026-12-04 | PDF text extracted |
| https://trb.tn.gov.in/admin/pdf/3161601139TET%20PAPER-I%20Syllabus.pdf , .../2476896235TET%20PAPER-II%20SYLLABUS.pdf | TN TET Paper 1 and Paper 2 revised syllabus | 2026-12-04 | PDF text extracted (Tamil script parts not used) |

Not reachable on 2026-12-02 (to retry, or fetch through the papers service): upsc.gov.in notification PDFs (HTTP 403 to
automated clients), the ICAI Foundation scheme page (404), ICSI Syllabus 2022 page (empty body), icmai.in syllabus PDFs
(404 or empty), and the Wayback Machine (blocked for this client). Syllabus outlines and exam patterns for those bodies
stay `draft` with `verifiedBy` NULL until staff check them against the current official notification in Desk.

Update 2026-12-04 (R29): the ICAI Foundation scheme page is reachable under `/post/syllabus-nset-fnd`; the ICSI syllabus PDFs are on
`icsis3-console.icsi.edu:9002` (old `icsi.edu/media/...` links return 404); `upsc.gov.in` still returns 403 and the RRB sites time
out. Full list of gaps: `content/syllabus/MISSING.md`.

R30 additions (retrieved 2026-12-04, 1 request per second, generic crawler name; syllabus text extracted with pdftotext, headings only; held until a reviewer publishes):

| Source URL | Title | Retrieved | Notes |
| --- | --- | --- | --- |
| https://tnpsc.gov.in/static_pdf/syllabus/499_Group-1A%20mains.pdf , 507_Group_1B%20mains.pdf , 6_General%20Studies%20-%20Paper%20II_Comb.pdf , ...Paper%20%20III_Comb.pdf , English%20Syllabus%20Group%20VA.pdf | TNPSC Group 1A, 1B, 1C mains and Group 5A General English syllabi | 2026-12-04 | unit titles; 1A/1B/1C prelims compared with the Group 1 file (title lines differ only) |
| https://cdnbbsr.s3waas.gov.in/s3d1a21da7bca4abff8b0b61b87597de73/uploads/2025/12/ (7 PDFs listed on https://cuet.nta.nic.in/cuetug-2026-syllabus/) | NTA CUET (UG) 2026 syllabus: General Test, English, Physics, Chemistry, Biology, Mathematics | 2026-12-04 | unit and chapter headings |
| https://www.ugcnetonline.in/syllabus-new.php (showPdf.php?p1=NTA_All_R_Syllabus/...) | UGC NET Paper 1, Commerce, Computer Science, Education, Economics | 2026-12-04 | named in the NTA information bulletin (June 2025, section 2.3) as the place to download syllabi |

Not reachable or not located in R30: see content/syllabus/MISSING.md (NEET UG and JEE Main answer 403; NMC, GATE, CSIR NET, CAT, CLAT syllabus documents not found; UPSC not contacted again).

TNPSC Group 4 official map (retrieved 2026-12-14, about 1 request per second, `HeyMeyResearchBot/1.0`; `tnpsc.gov.in/robots.txt` returns 404; raw copies in `content/raw/tnpsc-g4/`; output `content/syllabus/g4-official.yaml`, details in `content/syllabus/README-g4.md`):

| Source URL | Title | Retrieved | Notes |
| --- | --- | --- | --- |
| https://tnpsc.gov.in/English/syllabus.html | TNPSC syllabus index | 2026-12-14 | Group IV row links the 496 PDF |
| https://tnpsc.gov.in/static_pdf/syllabus/496_Group%20IV%20Syllabus.pdf | Combined Civil Services Examination IV (Group IV Services), code 496, dated 12.12.2024 | 2026-12-14T08:18:45Z | Every English line of Parts A, B and C General English extracted with pdftotext; Part C Tamil is legacy font (unit counts only) |
| https://tnpsc.gov.in/static_pdf/syllabus/495_Group%20II%20and%20IIA%20prelims.pdf | Combined Civil Services (Preliminary) Examination II, Group II and IIA, code 495, dated 12.12.2024 | 2026-12-14 | Compared line by line for `shared_with` |
| https://www.tnpsc.gov.in/English/previous-questions.html | TNPSC previous question papers index | 2026-12-14 | Group IV and VAO: 2011 papers only |
| https://www.tnpsc.gov.in/english/answerkeys.aspx and 12 `Tentativesubjects.aspx?key=...` pages | TNPSC tentative and final answer keys | 2026-12-14 | Group IV and VAO key PDF URLs listed in README-g4.md (d); PDFs checked with 1 KB range GETs, not downloaded |

TNPSC Group 2 and 2A official map (retrieved 2026-12-14 between 15:10 and 15:21 UTC, one request per second or slower, `HeyMeyResearchBot/1.0`; `tnpsc.gov.in/robots.txt` returns 404; raw copies in `content/raw/tnpsc-g2/`; output `content/syllabus/g2-official.yaml`, details in `content/syllabus/README-g2.md`):

| Source URL | Title | Retrieved | Notes |
| --- | --- | --- | --- |
| https://tnpsc.gov.in/English/syllabus.html | TNPSC syllabus index | 2026-12-14T15:21:03Z | Rows for the Group II and IIA prelims, Group II mains and Group IIA mains |
| https://tnpsc.gov.in/static_pdf/syllabus/495_Group%20II%20and%20IIA%20prelims.pdf | Combined Civil Services (Preliminary) Examination II, Group II and IIA, code 495, dated 12.12.2024 | 2026-12-14T15:10:27Z | English lines mapped; Part C Tamil is legacy font, compared with code 496 and identical |
| https://tnpsc.gov.in/static_pdf/syllabus/469_Group%20II%20mains.pdf | Combined Civil Services (Main) Examination II, Group II Services, General Studies, code 469 | 2026-12-14T15:10:19Z | English lines of Units I to VII mapped |
| https://tnpsc.gov.in/static_pdf/syllabus/CCSE_Gr_IIA_583_Mains_Syllabus.pdf | Combined Civil Services (Main) Examination II, Group IIA Services, code 583, dated 04.07.2025 | 2026-12-14T15:10:22Z | English lines of Part A Units I to V and Part B mapped |
| https://tnpsc.gov.in/static_pdf/syllabus/Question%20Pattern-%20Group%20-%20II%20-MWE.pdf | Group II mains Paper II question paper pattern (descriptive) | 2026-12-14T15:10:25Z | Totals only (per-unit counts do not extract) |
| https://tnpsc.gov.in/static_pdf/syllabus/8_Tamil%20Eligibility%20Test%20-%20Paper-I.pdf | Tamil Eligibility Test, Paper I (Group II and IIA mains) | 2026-12-14T15:10:23Z | Tamil legacy font; downloaded, not mapped (needs a person to type it) |

CA Foundation (ICAI) official map (retrieved 2026-12-14, about 1 request per second, `HeyMeyResearchBot/1.0`; `icai.org/robots.txt` returns 404; raw copies in `content/raw/ca-foundation/`; output `content/syllabus/ca-foundation-official.yaml`, details in `content/syllabus/README-ca-foundation.md`):

| Source URL | Title | Retrieved | Notes |
| --- | --- | --- | --- |
| https://www.icai.org/post/syllabus-nset-fnd | ICAI, Foundation Course syllabus page (new scheme) | 2026-12-14T15:10:37Z | Lists Papers 1 to 4 and links the four PDFs |
| https://resource.cdn.icai.org/92167bos-aps5079-fnd-p1.pdf , 92168...-p2.pdf , 92169...-p3.pdf , 92170...-p4.pdf | ICAI Prospectus extracts: Foundation Paper 1 Accounting, 2 Business Laws, 3 Quantitative Aptitude, 4 Business Economics (100 marks each) | 2026-12-14T15:10:39Z to 15:10:50Z | 46 chapters, 92 official lines, all extracted with pdftotext; no Business and Commercial Knowledge in the current scheme |
| https://resource.cdn.icai.org/75086bos60514-icai-prospectus-new.pdf | ICAI Prospectus, updated edition February 2026 | 2026-12-14T15:11:18Z | Foundation syllabus is word for word the same as the four PDFs; passing rule and objective-paper note on PDF page 31 |
| https://www.icai.org/post/new-scheme-of-education-and-training | ICAI, New scheme of education and training | 2026-12-14T15:11:11Z | Links the prospectus |
