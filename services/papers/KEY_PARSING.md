# Answer keys: reading and pairing

Answers are only ever read from an official key and never guessed. If a key or a pairing is not clear, the file is flagged
and left for a person. Code: `app/keyparse.py` (reading), `app/pairing.py` (which key belongs to which paper),
`app/jobs.py` (`run_parse`, `run_map`, `rekey`).

## Layouts read

A key PDF is turned into text (text layer, ruled tables, and OCR lines for scanned pages). A line counts only when the
whole line is key entries; headers, footers, page numbers, dates and notes are dropped.

| Layout | Example text |
| --- | --- |
| pairs, any separator, any number per line | `1 A`, `2. (b)`, `3) C`, `Q.4: d`, `Question 5 - (a)`, `6D`, `8-C` |
| several columns per row (row-major) | `1 A 26 C 51 B 76 D` |
| grid: numbers on one line, answers on the next | `Q.No 1 2 3 4 5 6` then `Ans B A D C A B` |
| digit answers 1-4 (5 = E) mapped to A-D | `12. 3` (only when the key has no letter answers, the question numbers run in a regular order, and they cover at least 70% of 1..max) |
| series in columns | `Q.No A B C D` then `1 B C A D` (one section per series) |
| series, part, section, paper headers | `Series B`, `Set-C`, `Part II`, `Paper 2` start a new section |
| numbering that restarts at 1 after five answers | starts a new section |
| digit answers in columns that start at different numbers | `1 2 51 3 76 4 101 3` (one subject per column); read only when every number is exactly one more than the same column of the next or previous row |
| series named at the end of a line | `SUBJECT : ... -- A SERIES`, `VERSION KEY - B` (capitals only) |
| tick marks on a scanned key | `1. D /`, `2. C/`, `3 B ~`, `4 A ..,,`: punctuation after the answer letter is dropped (never `*`) |
| tick read as one extra letter | `DZ`, `BY`, `AS`, `CK`: the first option letter is the answer; a second option letter (`BA`) is not split |
| cancelled, dropped, grace, multi-answer | `Q`, `*`, `ANNULLED`, `CANCELLED`, `DELETED`, `BONUS`, `ALL`, `A/B`, `A,C` are counted and never stored as an answer |

A number that gets two different answers inside one section is left out (and a third mention does not bring it back).
Two readings of the same PDF (text layer vs OCR vs tables) that disagree on more than 5% of shared numbers are not trusted.

The first layouts were modelled on formats official bodies use. In r35 the parser was run on 32 real key PDFs (23 from
tnpsc.gov.in answer-key pages, 9 NTA notices) and extended only for the shapes seen there; the table at the end of this
section says what each file gave. The tests use short synthetic excerpts of question numbers and letters only.

## OCR letter confusions (r35 note)

Scanned TNPSC keys carry a checker's tick next to every answer. Tesseract reads the stroke as `/`, `,-`, `..,,`, or as
a letter (`BY`, `AZ`, `DS`). The only rules that are safe, because they never change which option letter was printed:

* case: `c` is `C`;
* punctuation after the letter is dropped, except `*`;
* one trailing letter that is not an option (A to E) after an option letter A to D is dropped. A trailing option letter
  (`BA`, `AA`) is not dropped: it cannot be told from a real answer, so the entry stays unreadable.

Not safe, so not done: mapping look-alike glyphs to letters (`8` to B, `0` to D, `4` to A, `s` to S), because digits are real
answers in digit keys and there is no second source to confirm the change. A reading with several options in one cell
(`7 - ABCD`, `1 - AB`) and a row that has any unreadable cell stay out of the key. When a text layer and OCR both exist and
disagree on more than 5% of shared numbers, the key is still refused (`key_readings_disagree`).

A spot check of one scanned page (1..200) against the page image found no misread among the entries read; this is a
sample, not a proof, so scanned keys should still be approved by Ops before papers publish.

## Flags on a key file (`PaperFile.flags`, set by the `parse` job)

| Flag | Meaning |
| --- | --- |
| `key_unreadable` | fewer than 5 clear answers, too many conflicts, digit answers with poor coverage, or two readings disagree. Nothing is stored for the key. |
| `key_reason:few_answers`, `key_reason:conflicts`, `key_reason:low_coverage` | why (shown together with `key_unreadable`) |
| `key_readings_disagree` | text layer, tables or OCR gave different answers |
| `key_has_cancelled` | some entries were cancelled/grace/multi and have no answer on purpose |
| `key_partial` | a long section answers under 90% of 1..max: some numbers are missing |
| `key_digits` | answers were digits mapped to letters |
| `key_series:AB..`, `key_series_columns` | the key has several series; the sections are in that order |
| `key_from_tables` | read from ruled tables because the plain text gave nothing |

## Pairing a paper with its key (`pairing.choose_key`)

Candidates are keys of the same exam code, the paper's year or no year at all, that have parsed answers. Then:

1. A key that states a different series, paper number, shift or date than the paper is dropped.
2. A key with no year needs a strong name match (score 0.5) and sets `key_year_unconfirmed`.
3. One key left and one paper (a Tamil and an English copy count once): paired, `key_paired_by_exam_and_year_only`.
4. One clear best key (lead of 0.15, or the only `final_key` among close ones, and a real name or attribute match): paired.
5. Several close keys that give identical answers where they overlap: paired with the fullest one, `key_paired_equivalent_keys`.
6. Anything else: `ambiguous_key`. No keys: `no_key`. Never paired when two keys could give different answers.

Series: when the key has several series and the paper's title names one of them, that series is used. If the paper does
not name a series, only numbers on which every series agrees get an answer (`key_series_unresolved` on the paper).

Why papers were stuck (found by reading the code, not yet re-measured on production): the old pairing needed the same
year on both files and a name match of 0.5 on file names only, so a key with no year or a different spelling gave
`no_key`; Tamil and English copies of one paper counted as two papers, which turned a single key into `ambiguous_key`; and
every unreadable key made its papers `no_key`.

## Re-queueing stuck files (`rekey`)

`POST /internal/jobs/rekey?limit=300&force=false` (same secrets as the other jobs: `x-heymey-jobs-secret` or
`x-heymey-papers-secret`). It parses nothing itself; it queues jobs the normal tick runs:

* scanned files stored while Tesseract was missing (`ocr_unavailable`): OCR, then parse;
* key files flagged `key_unreadable`: parse again (OCR first if the file is a scan with no OCR text yet), then map their papers;
* papers flagged `no_key` or `ambiguous_key`: map again.

Idempotent: job keys carry `PARSER_VERSION` (`app/keyparse.py`), so a second call queues nothing until the rules change.
Bump `PARSER_VERSION` after changing the reading or pairing rules and call it once. `force=true` adds today's date to
the keys to re-run anyway. Only drafts still `pending` get answers; reviewed drafts are not touched.

Trigger: run it once after deploying this change, with `curl -X POST -H "x-heymey-papers-secret: $SECRET"
"$URL/internal/jobs/rekey"`, then let the usual tick (pg_cron every 10 minutes, or the daily Action) work the queue.
To make it automatic, add one line before the tick loop in `.github/workflows/papers-daily.yml` (owned outside this
service, not changed here): `curl -fsS --max-time 60 -X POST -H "x-heymey-papers-secret: $SECRET" "$URL/internal/jobs/rekey"`.
It is cheap and does nothing when nothing is stuck. A Desk button only needs to call the same route with the service secret.

Check with `GET /internal/pipeline/status` (job and file counts) or the `PaperFile` flags above.

## What is not done

* Checked on real PDFs only from tnpsc.gov.in and nta.ac.in (r35). SSC (its site is a script-driven page with no static key
  links), IBPS (keys sit behind candidate log-ins) and UPSC (blocks automated access, not attempted) were not checked.
  Run `python -m app.cli parse-key FILE.pdf` on a few real keys from each other source before relying on a new layout.
  Note that `parse-key` reads the text layer only; scanned keys need OCR (`read_key(data, ocr_lines)`), as the `parse` job does.
* NTA tables of `Question ID` and `Correct Option ID` (EPFO, patent examiner, PhD entrance keys): the option id is a long
  number, not a position, and the position is only in the question paper. Not read.
* Scanned TNPSC keys at 150 dpi: rows that hold any unreadable cell (`7 - ABCD`, `s`, `IV"`) are dropped whole, so a scanned
  key often reads 40 to 80% of 1..200 and is flagged `key_partial`. Pairing then leaves the other numbers without an answer.
  A second OCR pass at higher resolution would read more; that lives in `app/ocr.py`, not in the key reader.
* Hindi-only answer letters, keys that are images with no OCR text, and keys where answers sit in a column apart from numbers
  (numbers and answers extracted as two separate blocks) are not read: they stay `key_unreadable`.
* A key for several series with a paper that does not say its series gets answers only where all series agree.
* A key year that is wrong by one (a 2022 exam with a key dated 2023) is not paired.

## Real keys tried in r35 (answers read, before then after)

Short names; every file is from tnpsc.gov.in (`static_pdf/anskeys`, `Document/Answerkeyfinalresult`) or nta.ac.in
(`Download/Notice`). Text layer plus Tesseract OCR of pages without text, 40 pages at most.

| File | Layout | Before | After |
| --- | --- | --- | --- |
| NTA school entrance, class VI (52 p) | digit columns 1/26/76/101, many mediums | 998 | 4850 (rows with a stray letter dropped) |
| NTA school entrance, class IX | digit columns 1/51/76/101/126 | 0 | 600 |
| NTA NEET re-exam, NEET revised, NCET | digit columns, constant step | 800, 8000, 382 | unchanged |
| NTA PhD, EPFO (2), patent examiner | question id / option id | 0 | 0 (not readable, see above) |
| TNPSC librarian 2012 (series A-D, PG and UG) | ticked scan with text layer | 40 | 597 |
| TNPSC forest apprentice 2011 | ticked scan with text layer | 20 | 3417 |
| TNPSC assistant statistical investigator 2015 | ticked scan | 0 | 386 |
| TNPSC forest apprentice 2018 | scan | 61 | 1075 |
| TNPSC technical services 2025 | scan | 57 | 1067 |
| TNPSC AE agri 2017, Group 1 2017, Group 1 2019, fisheries 2021, voc. commerce 2022 | scans | 23, 69, 17, 6, 62 | 456, 223, 110, 76, 199 |
| TNPSC agriculture officer 2012, hostel supt 2023, hostel supt, court manager 2016 | scans | 5, 0, 2, 20 | 94, 55, 197, 80 |
| TNPSC road inspector 2023, junior tech, 2011 GK, 2011 AC | scans | 2, 7, 6, 18 | 16, 16, 90, 31 |
| TNPSC unani 2013, asst surgeon 2013, ASO 2019, Group 1 2015 | poor scans | 4, 27, 0, 1 | 90, 75, 2, 2 (still `key_unreadable` or partial) |

