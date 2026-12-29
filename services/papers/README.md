# HeyMey papers service

Collects official previous-year question papers and answer keys from **exam bodies' own websites only** (CLAUDE.md
section 6), stores each PDF once, reads the questions out of it (text layer first, OCR for scans) and sends them to Desk
as **drafts**. Nothing here reaches learners: a person in Desk reviews every question first, and only `verified` items
are shown.

```
registry (PaperSource table)
   |  pg_cron: papersvc-enqueue-crawls (every 6 h)        papersvc-tick (every 10 min, evenings IST)
   v                                                            |
crawl --> download --> ocr (scans only, 4 pages per job) --> parse --> map
 pages      SHA-256       Tesseract eng+tam+hin               questions    key answers, duplicates,
 -> PDF     dedupe,       one page at a time                  as drafts    topic (high confidence only)
 candidates Cloudinary                                        via the API
```

Everything between the arrows is a row in the `PaperJob` queue: idempotent (a dedupe key per job), resumable (state is in
Postgres, so a restart picks up where it stopped), chunked (a crawl reads 40 pages, OCR reads 4 pages per job) and
backed off (failed jobs retry after 2, 4, 8 minutes, then are marked `dead` and stay visible).

## Files

| File | What it does |
| --- | --- |
| `app/registry.py` | The seed list of official sources, with exam rules. The `PaperSource` table is the live copy. |
| `app/adapters.py` | Per-source adapters plus the generic fallback: link discovery, PDF candidates, classification with a confidence score. |
| `app/crawler.py` | Polite HTTP session (robots.txt, 1.2 s gap, crawler name), exam, year, kind and language heuristics. |
| `app/ocr.py` | Text-layer check and Tesseract OCR, one page at a time. |
| `app/layout.py` | Words to lines in reading order: two columns, full-width headings, Tamil and Hindi script split. |
| `app/questions.py` | Question, option and number parsing, answer-key parsing, confidence scores, figure crops to WebP. |
| `app/dedupe.py`, `app/mapping.py` | Duplicate detection and syllabus topic mapping. |
| `app/jobs.py`, `app/store.py` | The five job handlers, the tick loop, and all SQL. |
| `app/main.py`, `app/cli.py` | HTTP endpoints and the command line. |
| `../../infra/supabase/sql/010_papers_pipeline.sql`, `020_seed_paper_sources.sql`, `013_jobs_cron.sql` | Tables, the seed of the registry, and the pg_cron schedules. |

## Run it locally

```bash
cd services/papers
python -m venv .venv && . .venv/bin/activate        # Windows: .venv\Scripts\activate
pip install -r requirements.txt -r requirements-dev.txt
# Tesseract is optional locally; without it, scanned papers are stored and marked needs_ocr_tool.
# Debian or Ubuntu: sudo apt-get install tesseract-ocr tesseract-ocr-eng tesseract-ocr-tam tesseract-ocr-hin

python -m app.cli sources                      # the registry
python -m app.cli crawl ctet --pages 5         # read one source, print the PDF candidates, write nothing
python -m app.cli parse-file paper.pdf --key key.pdf --no-figures    # a local PDF to draft questions as JSON
python -m app.cli parse-file scan.pdf --ocr                          # a scanned PDF through Tesseract

# With a database (staging Supabase, or a local Postgres):
DATABASE_URL=... python -m app.cli enqueue --force      # queue a crawl of every enabled source
DATABASE_URL=... CLOUDINARY_URL=... HEYMEY_API_URL=... PAPERS_SERVICE_SECRET=... python -m app.cli tick --seconds 300
DATABASE_URL=... python -m app.cli status
```

### Tests

```bash
ruff check . && mypy app && pytest
```

The job tests need a real Postgres (the queue uses `FOR UPDATE SKIP LOCKED`) and skip themselves without one:

```bash
docker run -d --name pgtest -e POSTGRES_PASSWORD=test -p 55432:5432 postgres:16
TEST_DATABASE_URL=postgresql://postgres:test@localhost:55432/postgres pytest
```

CI does the same with a Postgres service container and real Tesseract. The test PDFs are generated in the tests (text
papers, a two-column paper, scanned image-only papers). The HTML in `tests/fixtures/` is hand-written in the shape of the
official listing pages; it is not a download of a live page.

## Deploy on Render

The service is a Docker web service (`render.yaml`, `Dockerfile`) because OCR needs system packages:
`tesseract-ocr`, `tesseract-ocr-eng`, `tesseract-ocr-tam`, `tesseract-ocr-hin` and `poppler-utils`.

1. Render, New, Blueprint, pick this repository. Render reads `services/papers/render.yaml`.
2. In the service's Environment tab set these (names only, values never go in git):

   | Name | Purpose |
   | --- | --- |
   | `DATABASE_URL` | Supabase **transaction pooler** (port 6543) of the staging or production project. |
   | `JOBS_SECRET` | The same value as the `jobs_secret` Vault secret and the API's `JOBS_SECRET` (32 characters or more). pg_cron signs its calls with it. |
   | `PAPERS_SERVICE_SECRET` | Shared with the API (Desk's "Fetch new papers" and the API's file and question intake). |
   | `CLOUDINARY_URL` | Stores PDFs (raw) and figure crops (WebP). |
   | `HEYMEY_API_URL` | Preset to `https://api.heymey.app`; use the staging URL on staging. |

   Optional tuning, all preset sensibly: `PAPERS_OCR_LANGS` (default `eng+tam+hin`), `PAPERS_OCR_DPI` (200),
   `PAPERS_TICK_SECONDS` (420), `PAPERS_PAGES_PER_CRAWL_JOB` (40), `PAPERS_OCR_PAGES_PER_JOB` (4),
   `PAPERS_MAX_PAGES_PER_FILE` (150), `PAPERS_MAX_PDF_MB` (40), `PAPERS_MAX_NEW_PER_RUN` (150 downloads queued per crawl),
   `PAPERS_MAX_DOWNLOADS_PER_SOURCE_TICK` (8), `PAPERS_INCLUDE_OTHER` (false: papers of exams not in the catalogue are skipped).
3. The tables, registry seed and schedules are part of the ordered SQL in `infra/supabase/sql` (see its README). Before
   the cron part works: `select vault.create_secret('https://<the Render host>', 'papers_service_url');` (it reuses `jobs_secret`).
4. In the API's Vercel settings, `PAPERS_SERVICE_SECRET` and `PAPERS_SERVICE_URL` stay as before.
5. Check: `select kind, state, count(*) from "PaperJob" group by 1, 2;` or `GET /internal/pipeline/status` with either secret.

The free instance sleeps. pg_cron wakes it (the first call takes up to a minute), `tick` answers at once and works for
`PAPERS_TICK_SECONDS` in the background. The schedule keeps to roughly 19:30 to 03:20 IST so OCR never competes with
learners. If OCR runs are killed for memory, move `plan` to `starter` (512 MB is tight for 200 dpi pages).

### Endpoints

All need the header `x-heymey-jobs-secret` (pg_cron) or `x-heymey-papers-secret` (Desk and the API).

| Route | What it does |
| --- | --- |
| `POST /internal/jobs/enqueue-crawls` | Queues a crawl for every source whose schedule is due. |
| `POST /internal/jobs/tick` | Starts one bounded chunk of queue work in the background; answers `{started}` at once. |
| `GET /internal/pipeline/status` | Queue, file, draft and source counts, last tick, recent log lines. |
| `POST /run` | Desk's "Fetch new papers": with `DATABASE_URL` set it queues every enabled source and ticks; without it, the older one-shot run. |

## Rules it follows

- Official sites only (CLAUDE.md section 6): exam bodies, government boards and portals. Never coaching sites, apps,
  YouTube, Telegram PDFs or paid books. `tests/test_registry.py` fails if a seed URL looks like one of those.
- robots.txt is read first for every host. If it cannot be read, or refuses us, nothing is fetched from that host, and the
  refusal is written to `PaperCrawlEvent` (`robots_skip`, `blocked_host`) and to the source's `lastStatus`
  (`skipped_by_robots`).
- One request every 1.2 seconds, with the crawler name `HeyMeyPapersBot/1.1 (+https://heymey.app/bot; official exam papers only)`.
  At most 8 downloads per source per tick; the rest wait for a later one.
- PDFs over `PAPERS_MAX_PDF_MB` and files that are not PDFs are skipped and logged. Each file is stored once, named by its SHA-256.
- Every draft keeps `sourceUrl`, `sourceTitle`, `retrievedAt`, `examCode`, `year`, `questionNo` and, when a key was found,
  `answerKeySource`. Drafts start `pending`; a draft a reviewer has touched is never overwritten.
- Answers come only from an official key file, matched by exam, year and name, and never guessed. If there are several
  keys and none clearly fits, the paper is flagged `ambiguous_key` and left for a person.
- Every question gets a confidence score (options found, stem length, numbering, OCR quality). Below 0.7, or with flags such
  as `few_options`, `garbled`, `number_gap`, it is marked `needsReview`. Each paper gets one too, which also drops when the
  numbering says there should be more questions than were read.
- Topic mapping uses keyword overlap with the exam's own syllabus topics and only fires above 0.6 with a clear margin.
  Otherwise the question stays unmapped for Desk.
- Duplicates (same question in another year or paper) are flagged against files stored earlier, never deleted.

## How to add a source

1. **In the database (no deploy):** insert a row into `"PaperSource"` with `id`, `body`, `seedUrls`, `hosts` (every host
   that may be fetched, with and without `www.`), `adapter` (`generic`), and `config`:
   `{"exam": "<catalogue code>"}` for a single-exam site, or `{"examRules": [["<regex>", "<catalogue code>"]]}` to pick the
   exam from the link text and file name. Set `enabled` to true. The next due crawl picks it up.
2. **In code (so the seed stays complete):** add a `_src(...)` line to `SEED` in `app/registry.py`, run
   `python -m app.cli seed-sql`, and paste the output between the SEED markers in `infra/supabase/sql/020_seed_paper_sources.sql`
   (`tests/test_registry.py` fails if they differ).
3. **A site that needs its own behaviour:** subclass `GenericAdapter` in `app/adapters.py` (`accept_pdf`, `follow_page`,
   `classify`), register it in `ADAPTERS` under the source name, and add a test with recorded HTML in `tests/fixtures/`.
4. Try it without writing anything: `python -m app.cli crawl <source> --pages 10`.
5. Add the new hosts to the API's official-host list (`python -m app.cli hosts`), or the API will refuse the drafts.

## Coverage by exam (what is real and what is not)

"Specific" means the adapter or exam-detection rules were written for that site and have tests. "Generic" means link
discovery plus heuristics with the seed URL as a starting point; it has **not** been run against the live site and may
find nothing until its seed URL is tuned. Robots.txt answers below are from one request per host on 2026-12-01 from a
developer machine; hosts not listed were not checked.

| Catalogue exam | Source id | Adapter | Notes |
| --- | --- | --- | --- |
| TNPSC (Group 1, 2, 2A, 4, others) | `tnpsc` | **Specific** | Exam, kind, year and language read from the row and file name; departmental material skipped. robots.txt: none (404). |
| SSC CGL, CHSL, MTS, GD | `ssc` | **Specific** (exam rules) | robots.txt: none (404). |
| IBPS PO and Clerk | `ibps` | **Specific** (exam rules) | robots.txt: none (404). |
| CBSE Class 10, 12 (science, commerce, arts) | `cbse-academic` | Specific (keyword rules), untested on the live site | robots.txt: none (404). |
| Tamil Nadu board | `dge-tn` | Generic | |
| CTET and State TET | `ctet`, `trb-tn` | Generic | `ctet.nic.in` robots.txt: 200. |
| UGC NET, CSIR NET | `ugcnet`, `csirnet` | Generic | |
| CUET UG | `cuet` | Generic | robots.txt: 200. |
| JEE Main, JEE Advanced (and repeater) | `jee-main`, `jee-advanced` | Generic | jeeadv robots.txt: none (404). |
| NEET UG (and repeater) | `neet-ug` | Generic | NTA's NEET host answered 403 to robots.txt, so it will be skipped and recorded; Ops adds those papers by hand. |
| CLAT | `clat` | Generic | robots.txt: none (404). |
| NDA, CDS, UPSC Civil Services | `upsc`, `afcat` | Generic (exam rules for NDA, CDS, CSE) | upsc.gov.in redirected (301) for robots.txt; the service follows redirects and records what it finds. |
| GATE | `gate` | Generic | The site moves each year; update the seed URL. |
| CAT | `cat` | Generic | IIMs publish samples, rarely full papers. |
| SBI, RBI | `sbi`, `rbi` | Generic | |
| RRB NTPC, Group D, ALP | `rrb` | Generic (exam rules) | `rrbcdg.gov.in` did not answer from the test machine. |
| State PSCs: KPSC, MPSC, Kerala, Telangana, AP, UP, Bihar, Rajasthan, Gujarat, MP, West Bengal, Haryana, Punjab, Odisha, Jharkhand | `kpsc`, `mpsc`, `keralapsc`, `tspsc`, `appsc`, `uppsc`, `bpsc`, `rpsc`, `gpsc`, `mppsc`, `wbpsc`, `hpsc`, `ppsc`, `opsc`, `jpsc` | Generic | mpsc and keralapsc robots.txt: 200; kpsc: 301. These exam codes are not in the track catalogue yet; add the tracks in Desk. |
| Judicial services | `madras-hc` (plus the PSC sources) | Generic | |
| CA, CS, CMA | `icai`, `icsi`, `icmai` | Generic | icai robots.txt: none (404). |
| NEET-PG, INI-CET, FMGE | `natboard`, `aiims` | Generic | natboard answered 403 to robots.txt: skipped and recorded. |
| IELTS, GRE, GMAT, ACCA | `ielts`, `ets`, `gmac`, `acca` | Seeded **off** | Their terms usually forbid copying; off until the lawyer confirms what may be stored. |
| Placements, Language Learning, Self-study, UG and PG college | none | none | No official previous-paper source exists. |

## Known limits

- **Options A to E.** The API contract and Desk accept up to five options, so banking papers with an option E are sent whole.
- **The API's official-host list** (`OFFICIAL_PAPER_HOSTS` in `packages/domain`) must include every new host, or the API
  refuses the files and drafts (the paper gets an `api_refused:N` flag). Print the hosts with `python -m app.cli hosts`.
- **Review facts are in side tables.** Confidence, duplicate, topic and the other-language text live in `PaperDraftMeta`; Desk shows them in Paper questions, and Paper sources lists and runs the sources.
- **Storage is Cloudinary** (raw files), as before. Cloudflare R2 or Supabase Storage are not wired in; the PDF volume of
  every exam is large, so watch the Cloudinary quota or move `storage.py` to R2.
- **OCR is Tesseract only.** ocrmypdf, PaddleOCR and EasyOCR were left out: they need hundreds of MB of models or system
  tools that do not fit a small Render instance. Scans below roughly 150 dpi, handwriting and heavy two-script layouts
  give low confidence; those drafts are flagged for review, never published.
- **Figures in scans** are guessed from large vertical gaps (`figure_guess`); a reviewer confirms them.
- **Prisma:** the new tables belong to this Python service only, so there is no Prisma model. The Nest API does not read them.

## Legal note

CLAUDE.md section 6 requires the founder's lawyer to confirm, **per exam body**, how much of its published papers may be
reproduced before they are shown to learners. Until then the service only stores the official PDFs and creates review
drafts; `papers.publish_figures` stays off. Each body's terms of use are not machine-checked here: the crawler checks
robots.txt, which is not the same thing as permission to republish.

## Notices, exam dates and syllabus links (r21)

Each legacy run also reads the seed pages of every official source and reports notifications, exam-date or calendar pages
and syllabus PDFs to `POST /v1/internal/papers/notices`. They arrive in Desk, Exam changes, as pending items; a person
approves or rejects each one. Nothing reaches learners before that.

## Daily automation (r24)

`.github/workflows/papers-daily.yml` runs `python -m app.cli daily` on the Actions runner at 03:00 IST (21:30 UTC): dead jobs from earlier days are revived (once a day, for two weeks), one crawl per enabled source is queued (date-keyed, so a second run the same day queues nothing), the queue is worked for up to 300 minutes, a `PaperRun` row is written and one Desk notification goes to reviewers. Manual runs take an exam filter. A `render` mode wakes the Render service instead.

**Auto-check** (`app/autocheck.py`, sql 022): after mapping, each pending draft is `auto_checked` only if the answer came from an official key and is an option, it has 4 or 5 non-empty options, no OCR damage, a picture when the stem mentions a figure, no duplicate, confidence at least 0.85, no warning flags and an unambiguous key. Otherwise it stays `manual` with the failed checks in `autoCheckReasons`. Auto-check never approves: Desk shows an "Approve all N" card that a reviewer confirms; each approval is audited.

**Archive (off by default):** with `PAPERS_ARCHIVE_TO_SUPABASE=1`, `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` set, each PDF is also stored in the private Storage bucket `papers` (create it first).

### Exam coverage (`python -m app.cli coverage --markdown`, checked against the track seed by `tests/test_coverage.py`)

Statuses come from one live crawl per source on 2026-12-02 (robots.txt first, one request per 1.2 s). `manual` means the official source cannot be crawled and Ops adds papers in Desk.

| Exam | Sources | Status | Note |
| --- | --- | --- | --- |
| ca | icai | specific | Umbrella track; papers land under the three CA levels. icai live: 25 files on 4 pages. |
| ca-final | icai | specific |  |
| ca-foundation | icai | specific |  |
| ca-inter | icai | specific |  |
| cs | icsi | specific | Umbrella track; papers land under the three CS levels. icsi live: 57 files. |
| cs-executive | icsi | specific | 18 live. |
| cs-foundation | icsi | specific | CSEET papers (8 live). |
| cs-professional | icsi | specific | 31 live. |
| ctet | ctet, trb-tn | specific | ctet.nic.in live: 27 final keys and papers. |
| tn-tet | trb-tn | specific | trb.tn.gov.in, all 6 listing pages read 2026-12-02: TN TET keys 2013-2022 (notification 01/2022 now recognised by its pedagogy paper). PG, BT and Poly rows do not name the post, so they wait in Desk for Ops to assign. |
| tnpsc-group-1 | tnpsc | specific | tnpsc.gov.in, all 181 listing pages read 2026-12-02: Group 1 42 papers + 9 keys (11 years, 2011-2025), Group 2 9 + 4, Group 2A 4 keys, Group 3 2 keys, Group 4 4 papers + 12 keys (10 years, 2011-2025), Group 5A 8 + 1, Group 7 4 keys, Group 8 3 keys. |
| tnpsc-group-2 | tnpsc | specific |  |
| tnpsc-group-2a | tnpsc | specific |  |
| tnpsc-group-4 | tnpsc | specific |  |
| trb-bt | trb-tn | partial | trb.tn.gov.in, all 6 listing pages read 2026-12-02: TN TET keys 2013-2022 (notification 01/2022 now recognised by its pedagogy paper). PG, BT and Poly rows do not name the post, so they wait in Desk for Ops to assign. |
| trb-pg | trb-tn | partial | trb.tn.gov.in, all 6 listing pages read 2026-12-02: TN TET keys 2013-2022 (notification 01/2022 now recognised by its pedagogy paper). PG, BT and Poly rows do not name the post, so they wait in Desk for Ops to assign. |
| trb-poly | trb-tn | partial | trb.tn.gov.in, all 6 listing pages read 2026-12-02: TN TET keys 2013-2022 (notification 01/2022 now recognised by its pedagogy paper). PG, BT and Poly rows do not name the post, so they wait in Desk for Ops to assign. |
| upsc-cse | upsc-wayback | specific | Read from Internet Archive copies of upsc.gov.in (upsc.gov.in itself answers 403, never contacted); each copy must match the archive's SHA-1. CDX of 2026-12-02: 22 prelims and CSAT papers, 434 mains papers, 24 keys. CSAT files under upsc-cse. |
| acca | acca | off | Seeded off: ACCA's terms restrict copying. Founder decision before enabling. |
| appsc | appsc | manual | psc.ap.gov.in home page: the page is built by JavaScript and its HTML holds no paper links; Ops adds papers by hand. |
| bpsc | bpsc | manual | Moved to bpsc.bihar.gov.in; its question-booklets page holds no PDF addresses in HTML. |
| cat | cat | partial | IIMs publish sample papers, rarely full papers. |
| cds | upsc-wayback, afcat | specific | Read from Internet Archive copies of upsc.gov.in (upsc.gov.in itself answers 403, never contacted); each copy must match the archive's SHA-1. CDX of 2026-12-02: 48 papers, 41 keys. afcat.cdac.in did not answer from the test machine on 2026-12-02 (connection failed); retried daily, Ops adds papers by hand meanwhile. |
| clat | clat | partial | Generic adapter, not yet run against the live site. |
| cma | icmai | specific | icmai.in live: 59 question papers (Foundation, Intermediate, Final) on 3 list pages. |
| cuet-ug | cuet | partial | Generic adapter, not yet run against the live site. |
| gate | gate | partial | The organising IIT changes yearly; update the seed URL each cycle. |
| ibps-clerk | ibps | manual | As ibps-po. |
| ibps-po | ibps | manual | ibps.in home page lists call letters and scores; no question papers or keys were linked. |
| ielts | ielts, ets, gmac | off | Seeded off: test makers' terms restrict copying. Founder decision before enabling. |
| jee | jee-main, jee-advanced | partial | Generic adapter, not yet run against the live site. |
| jee-repeater | jee-main, jee-advanced | partial | Same papers as jee. |
| judicial-services | madras-hc | manual | mhc.tn.gov.in did not answer from the test machine on 2026-12-02 (connection failed); retried daily, Ops adds papers by hand meanwhile. |
| keralapsc | keralapsc | specific | keralapsc.gov.in live: 55 keys on 3 pages; rules keep KAS and LDC (3), other posts are skipped. |
| kpsc | kpsc | manual | kpsc.kar.nic.in and kpsc.karnataka.gov.in did not answer from the test machine on 2026-12-02 (connection failed); retried daily, Ops adds papers by hand meanwhile. |
| language-learning | - | none | Self-paced track with no conducting body, so there are no official papers. Content is written by staff. |
| mppsc | mppsc | manual | mppsc.mp.gov.in did not answer from the test machine on 2026-12-02 (connection failed); retried daily, Ops adds papers by hand meanwhile. |
| mpsc | mpsc | manual | mpsc.gov.in home page held no paper links in its HTML; its papers page was not found from it. |
| nda | upsc-wayback | specific | Read from Internet Archive copies of upsc.gov.in (upsc.gov.in itself answers 403, never contacted); each copy must match the archive's SHA-1. CDX of 2026-12-02: 40 papers, 35 keys. |
| neet-pg | natboard, aiims | manual | natboard refused robots.txt on 2026-12-01. |
| neet-repeater | neet-ug | manual | Same papers as neet-ug. |
| neet-ug | neet-ug | manual | NTA's NEET host refused robots.txt on 2026-12-01. |
| pg-masters | - | none | Each university sets its own papers; there is no single official source. Content is written by staff. |
| placements | - | none | Company tests are private; no official source. Content is written by staff. |
| rbi-grade-b | rbi | manual | opportunities.rbi.org.in links recruitments only, no papers. |
| rpsc | rpsc | specific | rpsc.rajasthan.gov.in live: 275 RAS papers and keys of 2,907 files; other posts are skipped. |
| rrb-alp | rrb | manual | As rrb-ntpc. |
| rrb-group-d | rrb | manual | As rrb-ntpc. |
| rrb-ntpc | rrb | manual | rrbcdg.gov.in and rrbchennai.gov.in did not answer from the test machine on 2026-12-02 (connection failed); retried daily, Ops adds papers by hand meanwhile. |
| sbi-po | sbi | manual | SBI careers pages (4 read live) link notifications only, no papers. |
| school-12-arts | cbse-academic, dge-tn | partial | Not yet run against the live sites. |
| school-12-commerce | cbse-academic, dge-tn | partial | Not yet run against the live sites. |
| school-12-science | cbse-academic, dge-tn | partial | Not yet run against the live sites. |
| school-board-10 | cbse-academic, dge-tn | partial | Not yet run against the live sites. |
| school-middle | - | none | No board exam below Class 10, so no official papers. Write from NCERT and Samacheer Kalvi. |
| school-primary | - | none | No board exam below Class 10, so no official papers. Write from NCERT and Samacheer Kalvi. |
| self-study | - | none | Self-paced track with no conducting body, so there are no official papers. Content is written by staff. |
| ssc-cgl | ssc | partial | ssc.gov.in JSON API (the page itself is JavaScript): 42 answer-key notices and 1 model paper on 2026-12-02 (CGL 2024, CHSL 2023-24, MTS 2024, GD 2024-26). SSC publishes keys mostly behind candidate login, so few question papers. |
| ssc-chsl | ssc | partial | ssc.gov.in JSON API (the page itself is JavaScript): 42 answer-key notices and 1 model paper on 2026-12-02 (CGL 2024, CHSL 2023-24, MTS 2024, GD 2024-26). SSC publishes keys mostly behind candidate login, so few question papers. |
| ssc-gd | ssc | partial | ssc.gov.in JSON API (the page itself is JavaScript): 42 answer-key notices and 1 model paper on 2026-12-02 (CGL 2024, CHSL 2023-24, MTS 2024, GD 2024-26). SSC publishes keys mostly behind candidate login, so few question papers. |
| ssc-mts | ssc | partial | ssc.gov.in JSON API (the page itself is JavaScript): 42 answer-key notices and 1 model paper on 2026-12-02 (CGL 2024, CHSL 2023-24, MTS 2024, GD 2024-26). SSC publishes keys mostly behind candidate login, so few question papers. |
| tnpsc-group-3 | tnpsc | specific |  |
| tnpsc-group-5a | tnpsc | specific |  |
| tnpsc-group-7 | tnpsc | specific |  |
| tnpsc-group-8 | tnpsc | specific |  |
| tspsc | tspsc | manual | tgpsc.gov.in serves keys through downloadresponcesheet?accessId= links, not PDF addresses. |
| ug-college | - | none | Each university sets its own papers; there is no single official source. Content is written by staff. |
| ugc-net | ugcnet, csirnet | specific | Live: 179 UGC NET and 7 CSIR NET keys and papers. |
| uppsc | uppsc | partial | uppsc.up.nic.in previous-papers page live: 49 files, none PCS on page 1; later pages are ASP.NET postbacks the crawler cannot follow. |
| wbpsc | wbpsc | manual | wbpsc.gov.in did not answer from the test machine on 2026-12-02 (connection failed); retried daily, Ops adds papers by hand meanwhile. |

## Page watcher (r30)

`sources.yaml` lists the official index pages (paper lists, answer-key lists, syllabus pages) per exam, each with its own rate limit
(at least 1 s, robots.txt first). `python -m app.cli watch` hashes the list of document links on each page (page chrome and visitor
counters are ignored) and compares it with the last value, kept in the `Setting` table under `papers.watch.<id>`. A changed page queues
a priority crawl of its source and raises one Desk notification; nothing is published. The daily run does this before it queues the
crawls, and a watcher failure never stops the run. `python -m app.cli watch --dry-run` prints the pages without any network or database.
Pages that refuse crawlers (upsc.gov.in, neet.nta.nic.in, jeemain.nta.nic.in answer 403) are not listed and never contacted.
Tests use saved HTML fixtures (`tests/fixtures/watch_index_v*.html`), no live network.
