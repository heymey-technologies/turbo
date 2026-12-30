# Content intake: from the founder's material to live content

The way of working since 30 December 2026 (D-2026-12-30-02). The founder hands over curated material. The agent does everything up to a
folder of SQL files. The founder pastes them into Supabase, which puts the content live, and reads it in the app or in Desk afterwards.

## What the founder does

1. Put files in `content/inbox/` or paste text in the chat. Say which exam it is for and where it came from.
2. Run the SQL files the agent delivers, in the order of the folder's README, and paste back the result of `90_publish.sql`.
3. Read the content live. In Desk, **Questions**: select what you have read and press **Mark as checked**. Reject anything wrong.

## What the agent does

1. **Take stock.** List every file and what it holds. Note its source. Sort by the table below.
2. **Place it.** Match each item to a topic id in `content/syllabus/*.yaml` for one of the 11 offered exams. A shared topic serves every exam
   that is tagged on it, so write it once. Run `node scripts/content/focus-status.mjs <exam>` to see the gaps. If no topic fits, list it for
   the founder; do not force it into the nearest one.
3. **Write.** New files `content/lessons/fx-<batch>.yaml` and `content/questions/fx-<batch>.yaml`, to the standard in `FOCUS_EXAMS.md`. Copy the
   format of `fx-ssc-quant-1.yaml`. `review_status` stays `in_review`. To replace a lesson that is already in the database, edit it in its file and
   set or raise `revision: 2`, or the new text never arrives. A batch builds every file with its prefix, so move that lesson into the
   batch's file. Correct a live question in Desk, not here.
4. **Second pass.** `node tools/content-batch.mjs blind fx-<batch>`. Give the resulting file, and nothing else, to a fresh agent that has
   not seen the yaml. It solves every question and writes `<file>.answers.json`. Then `node tools/content-batch.mjs check fx-<batch>`. For each
   disagreement solve the question again and fix the side that is wrong. Never copy the key into the answers file. The same agent then reads
   the lessons and lists every fact it cannot support from the cited source; correct or remove those.
5. **Build.** `node tools/content-batch.mjs build fx-<batch> run_<yyyy>_<mm>_<dd>_<name>`. It refuses unchecked or edited files.
6. **Hand over.** Commit on a feature branch. Send the founder the list of files in order with the expected results, and say plainly what was left out
   and why. The agent never runs SQL and never reads `.env`.

## Sorting the material

| What arrives | What it becomes |
| --- | --- |
| Official question paper with its official answer key | Past questions, word for word. `source.kind: pyq` with `url`, `answer_key_source`, `retrieved_at`, `exam`, `year`, and `pyq_number` on each question. The official key decides the answer |
| Official paper, no official key | Not published as questions: nobody can say what the official answer was. The paper itself can be shown to read. Say so to the founder |
| Government textbook, syllabus, gazette, PIB | Reference for original lessons and questions, with the citation |
| The founder's own writing | Lessons and questions, edited to the standard |
| Coaching notes, apps, paid books, Telegram or YouTube material | Shows which topics matter and how hard they are. Never copied, translated or reworded line by line. Write original items instead (CLAUDE.md section 6) |
| Source unknown | Ask. Until answered, treat it like coaching material |
| Questions that need a picture | Not supported by the SQL tool yet. List them; add them in Desk, Studio |
| Tamil Language paper | Used only when a Tamil expert or an official source wrote it; `language: ta` on the file |

Large batches: at most 8 topics per file, and parallel agents only on different files. Many PDFs of official papers at once are better read by
`python -m app.cli local` in `services/papers`, which publishes what passes its checks.

## What stays true without a manual check

- Nothing is called verified, and no reviewer is named, until a person has read it. The app tells learners.
- Never invent a source, a statistic, an official answer or a year.
- Every batch can be taken back with its `undo/UNDO_90.sql`.
