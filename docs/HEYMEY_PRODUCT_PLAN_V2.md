# HeyMey Product Plan v2: every exam, one study app

Status: **FROZEN** (D-2026-11-30-09). Changes need a new founder decision. Approved direction D-2026-11-30-01..08. This plan replaces the TNPSC-only scope of
`docs/HEYMEY_PRODUCT_BLUEPRINT.md` wherever they disagree. The blueprint still governs the parts it describes in
detail (lamps, readiness formula, Exam Hall, economy rules) unless this plan changes them.

---

## 1. What HeyMey is

HeyMey is a study app for Indian students and job aspirants, sold as a subscription by **HeyMey Technologies**.
A student picks their exam, and HeyMey gives them:

- a map of the syllabus that shows what they know and what is fading;
- daily practice and full mock tests;
- a study plan with the exam date counted down;
- a focus timer that blocks distracting apps;
- study mates and groups that keep them coming back.

Positioning (founder, 2026-11-30): **a professional network for learners**. Like LinkedIn in spirit (a profile that shows real progress, mates, a feed of useful posts) but built around gamified learning and good study connections, not job hunting or self-promotion.

Brand promise, unchanged: **honest**. Readiness is a simple formula we can explain. No fake users, counts, reviews or
"streak lost" guilt. Missing a day resets nothing.

Business model: **freemium SaaS**. The free plan is genuinely useful every day. Pro removes limits and adds depth.
Revenue comes from subscriptions, exam passes, cosmetics and (later) institution seats. No creator marketplace,
no ads, no money games.

---

## 2. Exam catalogue

Every exam is a **Track**: a syllabus tree, an exam pattern (sections, marks, negative marking, duration),
official dates and eligibility rules, and a question bank. The app is exam-agnostic; adding an exam is content and
configuration, not code.

| Category | Tracks |
| --- | --- |
| School | Primary (1–5), Middle (6–8), Class 9–10 Boards, Class 11–12 Science, Commerce, Arts |
| Entrance | JEE Main & Advanced, NEET UG, JEE/NEET Repeater, CUET UG, CLAT, NDA |
| University | UG (college and diploma), PG (masters and PhD), GATE, CAT, Placements (coding interviews) |
| Government | UPSC CSE, SSC (CGL, CHSL, MTS, GD), Banking (IBPS, SBI, RBI), Railway (RRB NTPC, Group D, ALP), State PSC (TNPSC first, then other states), CDS and AFCAT, CTET and State TET, Judicial Services |
| Professional | CA, CS, CMA, ACCA and US CPA, UGC NET and CSIR NET, NEET-PG, INI-CET and FMGE |
| Others | IELTS, GRE, GMAT, Language learning, Skills and certifications |

### Launch waves

Content is the bottleneck, not code. A track goes live only when its syllabus and at least one full verified mock exist.

| Wave | Tracks | Why |
| --- | --- | --- |
| 1 | TNPSC Group 4, Group 2/2A, Group 1 | Content and pipeline exist |
| 2 | SSC CGL/CHSL, Banking (IBPS PO/Clerk, SBI), RRB NTPC, UPSC Prelims, CTET | Adult, large audiences, shared GS/aptitude/reasoning content |
| 3 | Other State PSCs, GATE, CAT, CA Foundation, UGC NET, Placements, CDS/AFCAT | Adult, focused audiences |
| 4 | Class 9–12 boards, JEE, NEET, CUET, CLAT, NDA, School 1–8 | Mostly under 18: needs the guardian consent flow (section 3) first |
| 5 | IELTS/GRE/GMAT, languages, skills | Different content style |

Shared content: aptitude, reasoning, English, current affairs and general studies are written once and mapped to every
track that tests them. That is what makes many exams affordable to cover.

---

## 3. Users and roles

### App roles

| Role | Who | Can |
| --- | --- | --- |
| Guest | Tried the app without an email | Study, practise; progress kept on the device for 30 days; no social, no payment |
| Learner (free) | Signed in, 18+ (or under 18 with guardian consent) | Everything in the free plan |
| Pro learner | Paid subscription or exam pass | Free plan plus Pro features (section 7) |
| Guardian | Parent of a learner under 18 | Gives consent, sees progress summary, pays, sets limits. Cannot read chats |
| Group owner / group mod | A learner who runs a study group | Invite, remove, pin, mute in their group |
| Institution admin | School, college or coaching centre on a seat plan | Assign seats, see aggregate progress of their learners (with each learner's consent) |

### Desk (staff) roles

| Role | Can |
| --- | --- |
| Support | Tickets, account look-up (masked), refunds up to a limit, appeals |
| Moderator | Feed, chat and profile reports; warn, hide, suspend |
| Content reviewer | Review and verify questions, lessons, corrections; per-track permissions |
| Content editor | Draft lessons and questions in Studio (never publish own work) |
| Ops | Exam alerts, official-page watcher approvals, past papers, feature flags, announcements |
| Finance | Payments, refunds, invoices, GST reports, reconciliation with Razorpay |
| Admin | Staff accounts and roles, institution accounts, settings |
| Founder | Everything; approves prices, legal text, role grants |

All Desk roles need TOTP. Every action is audited.

### Minors (DPDP Act 2023 and Rules)

- Wave 1–3 tracks are adult tracks. Users who state an age under 18 join the waitlist, as today.
- Wave 4 opens under-18 accounts **only** with verifiable guardian consent: the guardian creates or links their own
  account, verifies with email OTP, and approves. Until a guardian approves, the account is waitlist only.
- For under-18 learners: no behavioural analytics, no targeted promotion, no public feed posting, no nearby
  discovery, chat only inside groups, no Sparks purchase without the guardian.

---

## 4. Mobile app (Android, iOS later, same code as the web app)

### Navigation

Bottom bar: **Today · Map · + (Create) · Alerts · Play**.

Top bar on Today: profile photo (left), search (centre), chat (right).

Tapping the profile photo opens a **side sheet** (about 80% width, slides from the left):

- photo, name, exam track, level and title;
- this week's numbers (study hours, questions, accuracy, lamps lit);
- links: My profile, My stats, My plan, Subscription, Orders and invoices, Saved posts, Groups;
- settings: Settings and privacy, Notifications, Permissions, Calm and Lite modes, Help and appeals, Log out.

The old **Me** tab is removed; everything it held moves to the side sheet and the profile page.

### Today (home)

- Hero tile: today's plan (next task, minutes left, D-day countdown).
- Tabs below the hero: **For you** and **Mates**.
  - For you: posts from learners on the same track, ranked by recency, track match and quality signals
    (replies, saves; never paid boosts).
  - Mates: posts from people you follow and your groups.
- Each post: like, comment, repost, save, share outside the app, report.
- Post types: text, photo (notes, a solved problem), a question to solve, a doubt, a study log
  ("2 h 10 m today, 80 questions"), a mock score card, a milestone (lamp lit, level up). Milestone and study-log posts
  come from real activity only.
- Infinite scroll with cursor paging; cached for offline reading.

### Map

The Study Map per track: units → topics as lamps on a zig-zag path. Lamps light from lessons and checks, dim with
time, relight with recall. Gold for mastery. The path animates to the next topic when one is completed. Each level
shows what unlocks next and why these topics come first (syllabus weight and exam frequency, shown on the topic).

### Create (+)

Post, ask a doubt, start a focus session, start a study room, create a group, log a mock score.

### Alerts

Exam alerts (official notifications, dates, admit cards, results) for the user's tracks, group activity, replies,
mentions, plan reminders. Every alert links to its official source.

### Play

Daily check-in, Daily Spin, Lucky Slot, Confidence Duel, Clue Poker, Group Battles, Season Pass, leaderboards.
Prizes are Points, XP and cosmetics only, with odds shown.

### Study tools

- **Focus timer:** Pomodoro and free timer, subject tagging, daily goal, break reminders.
- **Distraction blocking (Android):** blocks chosen apps during a focus session through Usage Access and an overlay.
  The user can always end the session; ending early is recorded honestly, never shamed.
- **Study statistics:** hours per day, week and month; per subject; best time of day; questions and accuracy trend;
  mock score trend; consistency calendar.
- **Planner:** daily and weekly plan built from the exam date and available minutes; rebalances itself.
- **Calendar sync (optional, no Google sign-in):** a private subscription link (`/v1/calendar/{token}.ics`) that
  Google Calendar ("Other calendars", "From URL"), Apple Calendar, Outlook or any calendar app subscribes to. It holds
  exam dates and the next 14 days of planned study blocks, refreshes on its own, and can be turned off or replaced at
  any time. Only a hash of the link token is stored. No OAuth and no Google Cloud project (ADR 0016).
- **Cam study (optional):** a study room of up to 6 adults who show their desk on camera. Video and audio go
  directly between phones (WebRTC with free public STUN servers), so there is no paid video service; the API relays
  only the connection messages and keeps the room timer. Squad rooms are for squad members; other rooms need an
  invite code. Camera and microphone are off by default and each needs its own reason screen;
  nothing is recorded or stored; under-18 users cannot join camera rooms.
- **Listen:** lessons read aloud with a speed control (0.75×, 1×, 1.25×, 1.5×).

### Social

- **Mates:** follow other learners on your track; profile shows only what the user chose to show.
- **Groups:** study groups with chat, shared goals, an hours board and group battles.
- **Nearby (opt-in):** find groups in your district; never exact location.
- **Rankings:** weekly and monthly by study hours and by Points, per track, per group and per district. Only users who
  opted in appear; display names only.
- **Referrals:** invite friends; when they sign up and study for 3 days, both get Points and a cosmetic. Never cash,
  never Sparks.

### Learning core (from the blueprint, kept)

Lessons, Lit/recall/relight/Gold checks, practice, mistakes notebook, past papers (official sources only),
Exam Hall mocks (OMR and CBT styles), readiness meter, Sunday Report, current affairs, glossary, eligibility check,
AI doubt help.

### First-run and guidance

- Onboarding: pick a track (or several), exam date, daily minutes, display name and avatar. Saved to the account and
  never asked again.
- Each major screen has a one-time **story card**: three short panels that explain what the screen does and how it
  helps. It can be replayed from Help, and it never blocks the screen.

### Permissions (asked only when the feature is used, with a reason screen first)

| Permission | Asked when | Why |
| --- | --- | --- |
| Notifications | First plan or alert setup | Study reminders, exam alerts |
| Usage Access + overlay (Android) | First time the user turns on app blocking | Block distracting apps during focus |
| Calendar (none: file or subscription link) | User taps "Add to calendar" or makes a calendar link | Study blocks and exam dates |
| Camera | User turns the camera on in a cam study room, cam focus, or posts a photo | Cam study, photo posts |
| Microphone | User turns the mic on in a cam study room | Talking in a study room |
| Location (approximate) | User turns on Nearby | District-level group discovery |

---

## 5. Gamification: the daily loop

The goal is a reason to open the app every day that does not depend on paying.

| Element | How it works | Earned by |
| --- | --- | --- |
| XP and levels | Levels with titles per track family | Any real study action |
| Points | Spent on cosmetics and game entries | Study, check-ins, referrals, games |
| Lamps | The map lights up as you learn and dims if you do not revise | Lessons and checks |
| Daily check-in | A small daily reward; a missed day resets nothing | Opening the app and doing one task |
| Weekly goals | Three goals a week, sized from the plan | Plan tasks |
| Trophies | Milestones (first mock, 100 hours, 10 Golds) | Real activity |
| Season Pass | Monthly track of cosmetic rewards; free and Pro lanes | XP |
| Leaderboards | Weekly study hours and Points, opt-in | Real activity |
| Group battles | Group vs group quiz, Points only | Groups |

Rules: no streak shame, no fake activity, prizes never worth money, odds always shown, Sparks only bought.

### Mey, the mascot, everywhere

Mey is the guide of the whole app. One character, a fixed set of moods, used with purpose, never as decoration noise.

| Mood (asset) | Used for |
| --- | --- |
| wave (`mey9_wave`, `mascot_wave`) | Greeting in the side sheet, onboarding step 1, story cards |
| think (`mey9_think`, `mascot_think`) | Doubts, AI help, loading longer than 2 s, hard questions |
| cheer / fired (`mey9_cheer`, `mey9_fired`) | Lamp lit, Gold, level up, mock finished, weekly goal done |
| wow / wink (`mey9_wow`, `mey9_wink`) | Spin and slot wins, trophies, referral joined |
| oops / worried (`mey9_oops`, `mey9_worried`) | Errors, offline, wrong answer explanations (kind, never mocking) |
| sleep (`mascot_sleep`) | Calm Mode, night-time study reminder, focus break |
| props (`mey_hold_lamp`, `mey_reading`, `mey_calendar`, `mey_bell`, `mey_pencil`, `mey_squad`) | Map, lessons, plan, alerts, practice, groups headers and empty states |

### Premium feel

- Celebrations: Rive/Lottie for lamp lighting, Gold, level up, chest opening; confetti shapes from `svg/confetti_*`;
  haptics on wins; all of it reduced under Calm Mode, Lite Mode and OS reduce-motion.
- Reward reveal: daily chest (`chest.png`) after the first task of the day; contents are Points, XP or a cosmetic,
  odds listed on the chest sheet.
- Level-up screen: full-screen moment with Mey, the new title, and what unlocked.
- Badges (`svg/badge_*`) as a trophy shelf on the profile.
- Avatar frames, themes and Map skins as cosmetics (Points or Sparks).
- Sound: optional, off by default, short and soft.

---

## 6. Desk (staff web app, `desk.heymey.app`)

| Area | What staff do |
| --- | --- |
| Home | Bento overview: open tickets, reports, review queue, alerts awaiting approval, payments today |
| Support | Tickets, canned replies, account look-up (masked), refunds within limits, appeals |
| Moderation | Feed, comment, chat and profile reports; actions with reasons; repeat-offender view; grievance log (IT Rules 2021) |
| Content: Studio | Write lessons and questions per track; AI drafting through the gateway; never publish own work |
| Content: Review | Verify against sources; per-track reviewer permissions; Correction Log |
| Content: Tracks | Create a track; syllabus tree; exam pattern; map shared topics; go-live checklist |
| Content: Past papers | Fetch from official sites; publish or hide |
| Ops | Exam alerts and approvals, official-page watcher, feature flags, announcements, audit log |
| Finance | Payments, subscriptions, refunds, invoices with GST, daily reconciliation with Razorpay, failed-payment list |
| Growth | Referral stats, track funnels, retention cohorts (aggregate only) |
| Institutions | Institution accounts, seat plans, invoices |
| Admin | Staff accounts, roles and permissions, TOTP resets, settings |

Ctrl+K command palette and notifications everywhere. Creator Studio as a marketplace and the Partner area are
removed. Studio stays, for staff only.

---

## 7. Revenue

### Plans (prices are set by the founder; the numbers below are the proposal)

| Plan | Includes | Proposed price (GST included) |
| --- | --- | --- |
| Free | Map, lessons, daily practice (limit per day), 1 full mock a week, short Sunday Report, focus timer, app blocking, groups, feed, games | ₹0 |
| Pro Monthly | Unlimited practice and mocks, full Sunday Report and readiness trend, AI doubt help, offline packs, mistakes drills, detailed stats, ad-free forever, Pro Season Pass lane | ₹149 |
| Pro Quarterly | Same | ₹399 |
| Pro Yearly | Same | ₹999 |
| Exam Pass | Pro until the chosen exam date (max 12 months) | ₹499 one time |
| Multi-track add-on | Pro on a second and third track | ₹49 a month each |
| Sparks | Cosmetics, avatar frames, themes | Packs ₹29–₹199 |
| Institution seats | Pro for a batch, admin dashboard, invoices | Per seat per year, quoted |

Prices follow regional ability to pay; student discounts only through verified institution codes.

### Payments: Razorpay

- Razorpay is the payment gateway for HeyMey Technologies: Orders for one-time payments (Exam Pass, Sparks) and
  Subscriptions for Pro plans, with UPI Autopay and card e-mandates.
- Flow: app asks the API for an order or subscription → Razorpay Checkout → the API verifies the payment signature
  → entitlement granted. The **webhook** (`payment.captured`, `subscription.charged`, `subscription.cancelled`,
  `refund.processed`) is the source of truth; the client result is never trusted alone.
- Keys: `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET`, `RAZORPAY_WEBHOOK_SECRET`. Test keys locally in the git-ignored
  root `.env` and in Vercel staging; live keys only in Vercel production. The key secret never reaches the app.
- Google Play's billing policy for digital goods applies to the Play Store build. Until a Play-compliant approach is
  decided (Play Billing, or Play's alternative/user-choice billing programme in India), the sideloaded APK and web app
  use Razorpay; the Play build is decided before the Play listing.

### Rules for money (India)

- Prices shown with 18% GST included; GST invoice for every payment, emailed and available in the app.
- Consumer Protection Act and the 2023 dark-pattern guidelines: no hidden charges, no fake urgency or scarcity,
  no pre-ticked add-ons, cancel in one tap from Subscription, the same way it was bought.
- RBI e-mandate rules: pre-debit notice before each renewal; the user can stop the mandate any time.
- Refund policy on `/refunds`; refunds processed through Razorpay.
- Online Gaming Act 2025: no game accepts money or gives anything worth money. `pnpm firewall:check` stays.
- Under-18: purchases only by the guardian.

### Why free users stay and some pay

Free covers daily study fully. Pro is for the serious final months: more mocks, deeper reports, AI help, offline.
The Exam Pass matches how aspirants actually spend (once, before an exam).

---

## 7a. Nothing static (founder, 2026-11-30)

Business values live in the database and are edited in Desk, never hard-coded: product prices and plans, referral rewards and caps, limits, copy that changes with campaigns. Code keeps only safe defaults used when a value is missing. Every change is audited; money values are ADMIN only.

## 7b. Security baseline

Every route: authenticated unless public by design, role-checked for Desk, ownership-checked (no IDOR), validated with Zod and length caps, rate-limited, idempotent for writes. Secrets only in Vercel, Supabase and GitHub settings. Findings and fixes are kept in docs/security/.

## 8. Architecture changes

The production stack in CLAUDE.md section 3 stays. Changes:

1. **Tracks everywhere.** `examCode` becomes a `trackId` on syllabus, content, plans, mocks, readiness, feed and
   leaderboards. A user can follow up to 3 tracks; one is primary.
2. **Shared topics.** A topic can map to many tracks (aptitude, reasoning, English, GS).
3. **New modules:** `feed` (posts, comments, likes, reposts, saves, follows, ranking), `payments` (Razorpay orders,
   subscriptions, webhooks, invoices), `guardian` (consent, links), `referrals`, `calendar`.
4. **Jobs:** every scheduled job runs as a signed `/internal/jobs/*` endpoint called by `pg_cron` + `pg_net`
   (Sunday reports, readiness snapshots, alert fan-out, subscription reminders, reconciliation, cleanup).
5. **Moderation in the write path:** every post, comment and chat message passes the text filter; images pass an
   image check before they are shown.
6. **Feed scale:** cursor paging, precomputed per-track candidate lists refreshed by a job, cache in Postgres.

---

## 9. Content at scale

- Allowed sources stay the same in spirit: official exam bodies (UPSC, SSC, IBPS, RRB, NTA, state PSCs, ICAI, NBE,
  and so on), government textbooks (NCERT, state boards) as references, PIB and gazettes for current affairs.
- Every question keeps source, year, answer key source, review status and reviewer.
- Shared content first (aptitude, reasoning, English, GS), then track-specific.
- AI drafts through the gateway; humans verify; only verified content is shown as such.

---

## 10. Roadmap (phases, not dates)

| Phase | Delivers |
| --- | --- |
| 0. Stabilise | Sign-in persistence, release keystore, map progression, plan and Sunday Report, profile saved once, Daily Spin layout, textbook links, Listen speed, Expo Challenge done-state |
| 1. Money | Razorpay orders, subscriptions, webhooks, invoices with GST, Subscription screen, Finance in Desk, paywalls with "Not now" |
| 2. New shell | Navigation (Today · Map · + · Alerts · Play), profile side sheet, search, chat entry, story cards |
| 3. Tracks | Track model, multi-track onboarding, shared topics, Desk Tracks; Wave 2 content |
| 4. Social | Feed (For you, Mates), follows, comments, reposts, sharing, moderation; referrals |
| 5. Study tools | Stats page, calendar sync, cam study rooms, app-blocking polish, rankings by hours |
| 6. Jobs | All scheduled jobs on pg_cron; alert fan-out; reminders |
| 7. Guardians | Guardian consent and accounts; Wave 4 tracks |
| 8. Institutions | Seat plans, institution admin, invoices |

Each phase is split into bolts following AIDLC.

---

## 11. Measures of success

Daily active learners, day-7 and day-30 retention, study minutes per active learner, mocks per week, free → Pro
conversion, refund rate, report rate per 1,000 posts. Measured with consent, without personal data in events.

---

## 12. Decisions still open for the founder

1. Final prices and the Exam Pass length.
2. The Play Store billing approach.
3. Whether institution seats start before or after guardians.
4. The lawyer's answer on reproducing official past papers for each exam body.
5. Hosting plan: Vercel Pro is required before the first live payment (Hobby is non-commercial).
