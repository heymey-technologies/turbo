# Mocks and previous-year questions: what learners see and where it comes from

Founder decision, 2026-12-02 (recorded in `aidlc/decisions.md` as D-2026-12-02-03), changed on 2026-12-30 by D-2026-12-30-02: content goes
live after automatic checks and the founder reads it afterwards. This page is the working rule
for everyone who writes, generates, reviews or publishes questions. CLAUDE.md section 6 still governs where this page
is silent.

## 1. Previous-year questions (PYQs) are official only

- A question shown to learners as a previous-year question comes only from the exam body's own published paper and
  its official answer key, collected by `services/papers` from official sites (or from Internet Archive copies of an
  official address when the body refuses crawlers, as UPSC does). Each one keeps `source_url`, the official key
  address and `retrieved_at`.
- No previous-year question is taken from coaching institutes, apps, YouTube, Telegram PDFs, paid books or "memory
  based" papers, even when the official paper is missing. A gap stays a gap; Desk shows it on Paper coverage.
- Auto-checked official questions may go live without a click (D-2026-12-02-02) and carry the label "Auto-checked
  from the official paper" until staff verify them.

## 2. Original questions for mocks and practice

- Questions that are not official PYQs are ORIGINAL: written by staff or drafted by AI, then
  checked by a second AI pass that solves them without the answer key. Learners see them as "Practice set, not official" until a person
  has read them.
- Third-party and academic material (textbooks, coaching books, websites, papers) may be used only as a reference
  for which topics are asked, how hard they are and what style they take. It is never copied, paraphrased line by
  line, translated as a copy, or fed to the AI gateway as text to rewrite. Watermarks and credits are never removed
  from anything, and such material is never stored in our repositories or buckets.
- Prompts to the AI gateway describe the topic, difficulty and pattern in our own words, carry no personal data, and
  stay within the gateway's budgets. The output is checked for factual accuracy and originality before review.
- Every original question records how it was made (`source` = HeyMey original, the syllabus topic, the reviewer) and
  is never labelled as a previous-year question.

## 3. Mocks follow the official pattern

- Objective exams: a mock has the official sections, number of questions, marks, time and negative marking of the
  track (from the official notification stored on the exam pattern). A "real-paper mock" is one complete official
  paper in its official order; other mocks mix official PYQs and original questions within that pattern.
- Descriptive exams (UPSC Mains, CA and CS descriptive papers): no timed mock on the phone. The app shows the official
  question papers of every sub-paper read-only (`GET /v1/papers/sets`).

## 4. Who checks what

- Before publishing: the validator, the automatic checks and the second AI pass (`docs/content/INTAKE.md`). No click is needed.
- After publishing: the founder reads questions in Desk (Questions, Mark as checked; Automation log for official papers).
- A "Report a mistake" on any question feeds the Correction Log, and two reports take an unverified auto-published question down.
