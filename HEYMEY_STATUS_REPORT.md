# HeyMey: status report and plan

Written 14 Dec 2026 from the repository (branch `feat/expo-first`, 894 commits). Diagram: [heymey-flow-diagram.png](heymey-flow-diagram.png).

**Where the numbers come from.** Section 3 gives the live production numbers, from
[docs/reports/live-counts-summary.sql](docs/reports/live-counts-summary.sql) as run by the founder on 14 Dec 2026.
Section 4 counts what is in the repo's `content/` folder. For the per-exam breakdown and the paper-draft blockers, run
[live-counts-per-exam.sql](docs/reports/live-counts-per-exam.sql) and
[paper-drafts-blockers.sql](docs/reports/paper-drafts-blockers.sql). All three are read-only and return counts only.

---

## 1. The short version

- **The engineering is broad and solid.** There are 29 backend domain modules, about 40 Flutter feature areas, a Desk
  with 11 staff areas, a Python service that collects official papers, Razorpay billing, about 350 test files, daily
  backups and row-level security on every table. For a team this small, that is a lot of working product.
- **The content is wide but shallow, and little of it has been checked by a person.** That is what the Compliance
  Consultant meant by "no stuff inside". All 53 exams are live, but in production:
  - the median published lesson is **190 words**, which is a one-page note, not a lesson. **1** of 1,612 lessons has a named reviewer;
  - **773 topics have no lesson at all**;
  - **0 official previous-year questions are published**, even though **1,468 official papers** have been downloaded and
    **16,622 questions from them** are waiting in Desk. This is the biggest and fastest win available;
  - 8,930 of the 14,966 live questions were bulk-published without review. **0 questions have an image or diagram**;
  - 735 mocks are live, built entirely from these practice questions.
- **The business numbers:** the database has **128 accounts, all created in the last 30 days**, not 1,000+ (see section
  3). There is 1 active Pro. 4 more people started a Razorpay subscription but never finished paying, and 1 cancelled.
  The interest exists, but people stop at checkout, and the content does not give them a reason to finish.
- **What to do:** stop adding features. Pick **one exam** and make it complete and verified, so that a serious aspirant
  could prepare for it using HeyMey alone. Take that one exam back to the consultant. Then repeat the process exam by exam.

---

## 2. What is built (product)

| Area | State | Notes |
| --- | --- | --- |
| Sign-up and accounts | Built | Email OTP at sign-up only, then password, passkeys or Google. Name and DiceBear avatar are required. |
| Expo Challenge | Built (latest commits) | Runs before onboarding. Screenshots are blocked on Android. Leaving the app is counted. A sticker code is given out after sign-up. |
| Onboarding, eligibility | Built | Eligibility rules for 27 exams, each linked to its official notification. |
| Study Map and lamps | Built | Topics never lock. Lamps dim as memory fades. Lit, Relight and Gold checks. |
| Lessons and Listen | Built, content thin | The screens work. The lessons themselves are short (see section 4). |
| Practice, Mistakes | Built | Free limits: 30 a day early on, then 15 a day; 20 saved mistakes. |
| PYQ Vault | Built | Free users see the last 2 years. Only as good as the number of approved papers. |
| Exam Hall mocks | Built | OMR and CBT. A mock builder job runs daily. 17 exams have official patterns; the others use practice patterns. Free: 1 full mock per exam per month. |
| Readiness and Sunday Report | Built | A simple score you can explain. |
| Plan, calendar, focus timer, app blocking, stats | Built | |
| Exam Alerts | Built | Official notices. A notice can auto-publish when it has a known exam code and an official link. |
| Feed, follows, squads, chat | Built, the largest code area | Squad code (8,000 lines) is about 10 times the size of the lessons code (760 lines). |
| Play tab and games | Built | Points, XP and cosmetics only. The money/game firewall is in place. |
| Store, cosmetics, Season Pass | Built | |
| Billing (Razorpay), Pro, receipts | Built | ₹129 a month, ₹339 for 3 months, ₹849 a year. No GST (HeyMey has no GSTIN). |
| AI doubt help | Built | Free: 3 a day. Pro: 30 a day. Daily token budget. |
| Guardian (under-18) | Partly built | Under-18 learners are on the waitlist only. |
| Desk | Built | Studio, Review, Tracks, Papers, Ops (content coverage), Support, Moderation, Finance, Growth, Institutions, Admin. |
| Not built or stubs | | `current_affairs` (38 lines), `library` (200), `wellbeing` (147), `staff_quick_actions` (48), `marketplace` (retired). |

**Technology:** Flutter app (Android APK and web), Next.js marketing site, NestJS API on Vercel (Mumbai), Supabase
Postgres with staging and production, pg_cron jobs, Supabase Realtime, Python papers service on Render (OCR in
English, Tamil and Hindi), Cloudinary, Firebase push, Brevo and Gmail email, OpenRouter and Gemini through
`packages/ai-gateway`, Sentry and PostHog. See section 2 of the diagram.

---

## 3. Live in production (14 Dec 2026)

| Area | Live | Read it as |
| --- | --- | --- |
| Exams | 53 published, 3 marked full prep, 27 with eligibility rules | Every exam is open to learners, though only 3 were meant to be complete |
| Syllabus | 237 subjects, 2,385 topics, 5,239 topic-to-exam links | Shared topics work as designed |
| Lessons | 1,612 published, 172 in review | Median 190 words. 1 has a named reviewer. **773 topics have no lesson** |
| Questions | 14,966 published, 875 in review | All original practice questions. 8,930 bulk-published without review; 6,016 carry a reviewer's name (check in Desk who that is). 0 with images |
| Official PYQs | **0 published** | 1,468 official PDFs downloaded, **16,622 drafts in the manual queue, 0 auto-checked** |
| Mocks | 500 full and 235 sectional, all published | Built from unverified practice questions, not from real papers |
| Accounts | **128** (all created in the last 30 days) | The "1,000+" figure is not in the accounts table (see below) |
| Pro | 1 active entitlement. Subscriptions: 4 `created` (never paid), 1 `cancelled` | 5 of 128 people (4%) tried to buy Pro. 1 finished |

**About "1,000+ users".** The query counts non-deleted rows in `User`. If 1,000+ came from installs, APK downloads,
Expo Challenge plays or the waitlist, those are different numbers and are not accounts. If deleted accounts are the
gap, run `SELECT count(*) FROM "User" WHERE "deletedAt" IS NOT NULL`. Use 128 when you talk to the consultant or to
investors until you know where the other figure comes from.

**The 16,622 stuck paper drafts.** The auto-check passes a draft only if its answer came from the official key file, it
has 4 or 5 clean options, it has no OCR damage, it includes the figure when the question mentions one, it is not a
duplicate, and it has no parser warnings (`services/papers/app/autocheck.py`). None of the 16,622 passed. Most likely a
single check fails for nearly all of them, for example "no official key matched". Run
[paper-drafts-blockers.sql](docs/reports/paper-drafts-blockers.sql) to see which one. Fixing that one cause could put
thousands of real TNPSC, UPSC and SSC questions in front of learners, which is exactly the "stuff inside" the consultant
missed.

**The 4 unpaid subscriptions.** Learners who got as far as Razorpay and stopped. Look at the Razorpay dashboard for
those 4 (failed UPI mandate, card declined, closed the window) and walk through the checkout on a budget Android phone
yourself.

## 4. Exams covered (repo seed)

| Measure | Count | What it means |
| --- | --- | --- |
| Exams in the seed catalogue (`015_seed_tracks.sql`) | **56** (45 government, 11 professional; 1 school track, for under-18 learners) | Exams a learner can pick, once each is published in Desk |
| Exams marked "full prep" in the seed | **6** | Exams originally meant to have complete content |
| Exam codes named in the syllabus files (including shared topics) | **81** | Includes TNPSC 1A, 1B and 1C, CUET and 55 UGC NET subjects, added later |
| Exams with an official exam pattern for mocks | **17** | The others get mocks built on "practice patterns" |
| Exams with official eligibility rules | **27** | |
| Exams whose official syllabus could not be fetched | UPSC CSE, NDA, CDS, RRB (all), SBI and RBI, NEET, JEE, GATE, CLAT, CSIR NET and others | See `content/syllabus/MISSING.md`. Most need a person to download the PDF. |

**How many are "live"?** In production all 53 exams are published and each has at least one question and a marking
scheme (section 3). Having at least one question is a low bar, though. Run the per-exam query to see how deep each
exam really is. In the R33 question load, only **TNPSC (Groups 1, 2, 2A and 4), CA, CS
and CTET** got more than 100 questions each. **About 25 exams got only 27 to 57 questions each**, including all of SSC,
banking, railways, defence, CLAT and CUET. A learner of one of those exams opens the app and finds very little.

---

## 5. Content in the repository (ready to load, not necessarily live)

| Content | In repo | Status | Depth |
| --- | --- | --- | --- |
| Syllabus files | 96 files, 243 subjects, **2,510 topics** | 968 draft, 1,517 in review | Levels: 382 basics, 1,066 core, 964 advanced, 73 practice |
| Lessons | **1,809** (one per topic) | 1,788 in review, 21 sample, **0 verified** | Median **193 words**, longest 417. About 5,400 reading minutes in total (≈3 min each). |
| Questions | **≈15,740** distinct | 15,211 in review, 535 sample, **0 verified** | All original (none from official papers in the repo). 0 with images. 92% of explanations under 25 words. Difficulty is mostly 1–3; only 55 are level 5. |
| Questions loaded by SQL 067 (R33) | 2,325 | Loaded as `in_review` | 47 duplicates skipped |
| Official papers (PYQs) | Not in the repo | Live in the database through the papers service, after Desk approval | 18 official sources registered |

Topics with lessons: 1,809 of 2,510 (72%). Topics with at least one question: 1,975 of 2,510 (79%).

---

## 6. Why the consultant said "no stuff inside"

Looking at the app through their eyes:

1. **Lessons read like a summary card.** About 190 words, made of four bullet points, a "worked illustration", traps and a
   self-check. Coaching material for the same topic runs to 2,000–5,000 words, with tables, diagrams, examples and
   solved problems. Next to that, ours looks elementary.
2. **Questions are mostly recall at difficulty 1–3,** with one-line explanations. Real TNPSC, CA and UPSC papers
   test application, statements ("which of the above are correct"), match-the-following, assertion and reason, and
   numericals. A serious aspirant sees through this in 10 questions.
3. **"Practice set, not official" appears on everything.** It is honest and it must stay. But to a professional
   reviewer, when everything carries that label, it signals that nothing has been checked.
4. **Breadth hides depth.** 56 to 81 exams × thin content = every exam looks empty. One complete exam would make a
   stronger impression than 80 outlines.
5. **The features outnumber the content.** Feed, squads, chat, games, store, cosmetics and focus all work, but they are
   wrapped around a core with little inside it. A study app is judged by its study material first.

**Why only 1 in 128 pays:** the Pro list is "unlimited practice, every mock, all PYQs, readiness trend". If the free
plan already shows the learner that the bank is thin, "unlimited" means nothing to them. "All PYQs" means nothing either
while 0 are live. Still, 5 people (4%) opened checkout, so the wish to pay is there. Before you change the price, find
out (a) how many of the 128 came back in their second week, (b) why the 4 stopped at Razorpay and (c) why the one Pro
user paid. Ask them directly.

---

## 7. The plan: what to do next

### Rule for the next 60 days
**No new features.** Only content depth, verification and the learning loop. Social, games, store and cosmetics are frozen,
except for bug fixes.

### Step 1: choose one exam to make complete (this week)
Recommendation: **TNPSC Group 4**, with Group 2 next. It is the home market, it has the most questions already, its
official papers are on tnpsc.gov.in, and Group 4 and Group 2 share most of their General Studies topics.
(If your testers are mainly CA students, pick CA Foundation instead. The method is the same.)

What "complete" means for that one exam (this is your Definition of Done):

| Item | Target |
| --- | --- |
| Syllabus | Every unit and topic from the current official notification, checked line by line, `verified` |
| Lessons | One per topic, **1,200–2,500 words**, with tables, at least one diagram or chart where the topic needs one, 3 solved examples, previous-year questions on that topic, and a 1-page revision summary. Tamil Language lessons written by a Tamil expert. |
| Questions | **20–40 per topic** (≈3,000–5,000 for the exam), using real formats: statements, match, assertion and reason, numericals, image-based questions. Difficulty spread over 1–5. Explanations of 60–150 words that say why the wrong options are wrong. |
| Official PYQs | **10 years** of papers, every question approved, with our own explanations |
| Mocks | 10 full mocks in the exact pattern (200 questions, 3 hours, OMR), plus sectional mocks |
| Current affairs | A daily set from PIB and TN government press releases (the `current_affairs` module is a stub today) |
| Verification | **100% checked by a named human reviewer** (`reviewedBy` set). The "not official" label then disappears on its own for verified items. |

### Step 2: build verification capacity (the real bottleneck)
AI can draft; it cannot be the reason a learner trusts us. You need people:
- **2 to 4 part-time subject reviewers** for the chosen exam (for example a retired teacher, someone who has cleared
  TNPSC, a postgraduate in the subject), paid per verified item. Review goes in Desk, in the existing queue.
- A **weekly target**, for example 300 questions and 25 lessons per reviewer per week. At that rate, 4 reviewers
  verify one exam in 4–6 weeks.
- Use AI for the dull parts only: first drafts, formatting, flagging duplicates, a second-model answer check.
- **Unblock the 16,622 official paper drafts first.** Run `paper-drafts-blockers.sql`, fix the main failing check
  in the papers service (most likely answer-key matching), and re-run the auto-check. Then use Desk's "Approve all
  auto-checked". Official PYQs are the most trusted content you can show, and you already have the PDFs.

### Step 3: fix the learning loop for that exam (weeks 2–6)
- Lesson screen: a long-form reader with tables, images, a table of contents and "jump to questions".
- Questions: support statements, match-the-following and image options, both in the app and in Studio.
- After every mock: a topic-by-topic report that links back to the lesson. This is what makes Pro worth paying for.
- Make the readiness score depend on verified content only.

### Step 4: hide what is not ready
- Show only the complete exams as fully available in onboarding. List the others as **"Coming soon, join the list"**
  instead of letting people in to find nothing. This is honest, and it gives you a demand signal for which exam to
  build next.
- Expect that some of the 128 learners are on exams with almost nothing in them. Run the per-exam SQL with an extra
  join to users' tracks, and email those users when their exam is ready.

### Step 5: measure before changing price (in parallel)
Track these weekly in PostHog (after consent):
1. Activation: the share of sign-ups who finish 1 lesson and 1 Lit check on day 1.
2. Week-2 retention: the share who come back on days 8–14.
3. Paywall views to Pro purchase.
4. Per exam: content consumed against content available.

Talk to 10 active learners and to the one Pro user. Keep the current prices until the completed exam has been live for
4 weeks. Then test a **per-exam pass** (for example "TNPSC Group 4 till exam day"). The `exam_pass` entitlement already
exists in the billing code.

### Step 6: compliance housekeeping (the consultant will check these too)
- **GST:** fine below ₹20 lakh turnover. Keep watching it.
- **DPDP:** the consent screen, the privacy policy, the account deletion flow and the under-18 waitlist exist. Bring
  screenshots of each, and a data map (what you store and where: Supabase Mumbai, Firebase, Sentry, PostHog).
- **Content provenance:** for every item, be able to show its source, author, reviewer and date. The schema already
  stores this. It only needs reviewers to actually fill `reviewedBy`.
- **User numbers:** say 128 accounts, or explain clearly what the larger figure counts (installs, waitlist, Expo plays).

### What to bring to the consultant
One phone with TNPSC Group 4 complete: open any topic and there is a real lesson; take a 200-question mock in the real
pattern; get a topic report; open 10 years of official papers; and see a reviewer's name on every item. Do not show 80
exams. Show one exam that is complete.

---

## 8. A 90-day view

| Weeks | Focus | Done when |
| --- | --- | --- |
| 1–2 | Fix the paper auto-check blocker and publish official PYQs; check the 4 unpaid checkouts; choose the exam, hire reviewers, write a lesson and question style guide with 3 gold-standard examples | First official PYQs live; 3 reviewers active; style guide approved |
| 3–6 | Rewrite lessons and questions for the chosen exam; long-form reader; new question types; post-mock topic report | 50% of topics verified |
| 7–8 | Finish verification; 10 full mocks; daily current affairs; mark other exams "Coming soon" | 100% verified; consultant demo |
| 9–12 | Measure conversion on that exam; start Group 2 (shared GS topics make this faster); decide on per-exam pricing | Week-2 retention and conversion known per exam |

After that, add one exam a month, using the priority list (CA, CS, TNPSC, UPSC, TET, TRB) and what the "Coming soon"
sign-ups show.
