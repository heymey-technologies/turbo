# Handoff: focus-exam content work

**New material from the founder? Follow `docs/content/INTAKE.md`.** It is the current way of working since D-2026-12-30-02 (AI checks, the
founder's SQL puts it live, the founder reads it afterwards) and wins over older steps below, including the Desk review step.

Read this first in every new chat, on any account. It is the standing instructions for the focus-exam content
programme (`docs/content/FOCUS_EXAMS.md`). `CLAUDE.md` still wins if the two disagree. Nothing in the chat history
is needed: the repo holds the state.

## 1. Hard rules (the founder's, do not relax)

1. **Never push.** No `git push`, no PR, no force push, until the founder says "push" in that chat. Commit on
   a feature branch. Never commit to `main`. (Settings also deny `git push origin main` and force pushes.)
2. **Never touch a database.** SQL is generated into `infra/supabase/sql/` for the founder to run by hand in Supabase.
   Do not run it, and do not read `.env` files or anything under `infra/secrets/`.
3. **Nothing is verified.** Everything written is `review_status: in_review`. Only a named human reviewer in Desk marks
   content verified. Never write `verified`, never invent a reviewer, a source or a statistic.
4. **Additive SQL only.** Never move, retire or delete an existing topic. Retire candidates are listed in READMEs
   for the founder to decide.
5. **Do not edit `dart/hm_api/**`** (generated client, denied by settings).
6. **Allowed sources only** (CLAUDE.md section 6). Original wording. Leave out any fact you are unsure of.
   No `pnpm` in the Bash shell on this machine: run node directly (see section 3).
7. Do not turn the Razorpay IP whitelist on, do not weaken `pnpm firewall:check`, do not commit secrets.
8. **One repo, one folder.** Agents work in `d:\hellomey\heymey-technologies\turbo` on the current branch. Never create git worktrees, clones or copies of the repo (no `isolation: worktree`, no `git worktree add`, no `wt-*` folders, nothing under `.claude/worktrees/`), and never put scratch repos inside it. Scratch files go in the session scratchpad. Parallel agents are kept apart by writing to different files, not different checkouts.
9. Commit messages end with the attribution line the harness gives; never add `--no-verify`.

## 2. Where things stand: run the script, do not trust this file

```
node scripts/content/focus-status.mjs                 # all exams
node scripts/content/focus-status.mjs ca-foundation   # one exam
node content/pipeline/validate.mjs                    # must say "content: ok"
git log --oneline -15                                 # what is committed
git status --short                                    # what is not (ignore graphify-out/)
```

The five exams, in order: TNPSC Group 4, TNPSC Group 2 and 2A, CA Foundation, CS Executive, TN TET.

| Exam | Syllabus map | Lessons and questions | Notes |
| --- | --- | --- | --- |
| Group 4 (`tnpsc-group-4`) | done, `g4-official.yaml`, SQL 084, 085 | written except the 7 Tamil topics (held for a Tamil expert) and 2 Unit III topics missed in wave 2 (Indian culture and unity in diversity; India as a secular state) | SQL in `086_g4_content/` |
| Group 2 and 2A | done, `g2-official.yaml`, SQL 087 | written: 200 of 213 topics (lesson + about 30 questions), in review. Held: 7 Tamil topics and 5 figural reasoning topics (need images). Explanations in several files are short, see section 6 | SQL in `090_g2_content/`; run 087 after 084 |
| CA Foundation | done, `ca-foundation-official.yaml`, SQL 088 (tag only) | written, all 46 topics (lesson + about 30 questions), in review | SQL in `089_caf_content/`; content in `fx-caf-*` files |
| CS Executive | not started | not started | |
| TN TET Paper 1 and 2 | not started | not started | |

Open founder decisions (do not decide them): keep the Justice Party topic under Group 4 Unit VI; confirm CA
Foundation drops Business and Commercial Knowledge; Part C Tamil-or-English choice in onboarding; the Tamil
Eligibility Test paper needs typing by hand; exam marks, duration and negative marking come from notifications.

## 3. How to do a step

**New exam syllabus map** (copy what Group 4, Group 2 and CA Foundation did): `scripts/content/build-syllabus-<x>.mjs`
builds `content/syllabus/<x>-official.yaml` and an additive SQL file in `infra/supabase/sql/` from the official PDF,
read line by line (1 request per second, crawler name `HeyMeyResearchBot/1.0`, raw copies in `content/raw/`, which is
git-ignored). Reuse existing topic ids; new topics start hidden. Add a db test like `syllabus-g4-order.spec.ts`.
Record sources in `content/sources.md` and a README row in `infra/supabase/sql/README.md`. Numbers used so far:
084 Group 4, 085 optional publish, 086 content, 087 Group 2/2A, 088 CA Foundation. Take the next free number.

**Writing lessons and questions.** One lesson and exactly 30 questions per topic, to the standards in
`docs/content/FOCUS_EXAMS.md`. Put them in new files named `fx-<exam>-<part>.yaml` under `content/lessons/` and
`content/questions/` (`g4-` for Group 4). Copy the format of `content/lessons/g4-u6.yaml` and
`content/questions/g4-u6.yaml`. Files with an `fx-` or `g4-` prefix may supersede an older lesson for the same topic;
the generator writes it as the next version, in review. Question ids look like `6a140000-<batch><topic>-4000-8000-0000000000NN`;
pick a batch code nobody has used (`grep -rl 6a140000-NN content/questions`). Subagents often have no shell: the
orchestrator runs the validator after them. Rate limits (HTTP 429, "5-hour limit") kill agents mid-way; partial files
stay on disk, so run the status script and relaunch only the missing topics.

**Validate and fix.** `node content/pipeline/validate.mjs`. The usual problems are duplicate stems (reword, or drop the
newer question; do not append silly suffixes), stems under the length limit, and two lessons for one topic.

**Generate SQL** (from the repo root; the output folder name matters, otherwise it overwrites `024_content`):

```
ONLY_QUESTIONS_PREFIX=g4 OUT_NAME=086_g4_content node tools/gen-content-sql.mjs
ONLY_QUESTIONS_PREFIX=fx-caf OUT_NAME=089_caf_content node tools/gen-content-sql.mjs
```

If you ever run it without those variables, run `git checkout -- infra/supabase/sql/024_content content/pipeline/last-sql-report.json`
and `git clean -fdq infra/supabase/sql/024_content` straight away.

**DB tests:** `cd packages/db && node ../../node_modules/.pnpm/vitest@*/node_modules/vitest/vitest.mjs run`
(find the exact path with `ls ../../node_modules/.pnpm | grep ^vitest`).

**Commit** (local only): stage content, SQL, tests and scripts by path; leave `graphify-out/` alone. One commit per
step. Update the table in section 2 of this file in the same commit when an exam changes state.

## 4. Order the founder runs SQL in Supabase

Done through `run_2026_12_30/07` (30 and 31 December). Waiting: `run_2026_12_31_upsc_past_questions` (395 official UPSC Prelims GS Paper I
questions: 2017, 2018, 2020, 2024). Past questions of the other ten exams wait for official booklets with their official keys: the exam
bodies' sites have the keys but not the matching papers. UPSC 2019, 2022 and 2023 have a key but no paper, 2025 a paper but no final key,
and the only copy found of the 2021 paper is cut off. New batches come as their own `run_<date>_<name>` folder with a README. The text below is history.

`084` Group 4 map, then `086_g4_content/` files in order, then `99_verify.sql`; reviewers publish in Desk (or the
optional `085`, which needs a topic id list). `087` after `084`. `088` any time after `040`. Later content folders
the same way. Never re-run the old bulk publish script `051` after loading new in-review lessons.

## 5. Working with multiple agents

Launch writer agents in parallel only on different files. Agents must not edit shared files (`catalog.ts`, README
tables, `validate.mjs`); the orchestrator does that. Brief each one with the topic ids, the file prefix, the batch code
and the standard. An agent's report is not proof: run the validator and the status script yourself.

## 6. Known gaps in written content

- Explanations: the Group 2 files `fx-g2-01`, `fx-g2-08`, `fx-g2-09`, `fx-g2r-01`, `fx-g2r-07` were expanded to the 60 to 150 word standard. About 2,500 other questions still have explanations under 50 words (most of Group 4 wave 2: `g4-eng-*`, `g4-geo-*`, `g4-hist`, `g4-rea`, `g4-sci-a`; most of CA Foundation `fx-caf-p1a`, `p2`, `p3bc1`; parts of `fx-g2r-03` to `06`). Run the word-count check in section 3 style: parse each questions file and count words in `explanation`. Expand before review.
- One English topic (synonyms, antonyms, homonyms and homophones) has 21 questions; 12 were lost to duplicate stems.
- Held, no content yet: Tamil Part C (7 topics, needs a Tamil expert); Group 2A figural reasoning (5 topics, needs images in questions).
