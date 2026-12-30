# Decision log

Append-only. Small decisions and answers to open questions. Lasting architecture decisions go to `docs/adr/` instead.
Format: `D-YYYY-MM-DD-NN` · decision · who · links. An **OPEN** entry is a question waiting for the founder.

---

### D-2026-10-20-01 · Repository is a Turborepo + pnpm monorepo with a Dart pub workspace
Decided by: founder (request) + architect. See ADR-0001, ADR-0007.

### D-2026-10-20-02 · OPEN: primary domain
The blueprint uses `heymey.app` everywhere (api., rt., desk., cdn., ops.). The current marketing site uses `heymey.in`
(`metadataBase`, privacy@ / grievance@ addresses) and links to `app.heymey.in`.
**Question for the founder:** is `heymey.app` the primary domain, with `heymey.in` redirecting to it?
Infra (Caddyfile) currently assumes `heymey.app`. Blocks INT-005 and store listings.

### D-2026-10-20-03 · OPEN: marketing site calls to action
In the new product there is no aspirant web app. Proposed: "Get started" → store pre-registration links; "Sign in" removed;
contact form → `POST /v1/public/leads`. **Founder to confirm.** Blocks INT-005.

### D-2026-10-20-04 · Port series
Applications 4567–4579, data services 4580–4589, ops tools 4590–4599; staging = production + 100.
api 4567 · realtime 4568 · desk 4569 · marketing 4570 · worker 4571 · scheduler 4572. Decided by: founder (request) + architect. See ADR-0002.

### D-2026-10-20-05 · Marketing site (Next.js) replaces the blueprint's static `apps/site`
The blueprint §35 planned static HTML legal pages in `apps/site`. The existing Next.js marketing site already has
legal pages and is kept as `apps/marketing` on port 4570. See ADR-0003.

### D-2026-10-20-06 · TypeScript 6.0 (not 7) for now
TypeScript 7 (native compiler) is current, but NestJS relies on legacy decorators + emitDecoratorMetadata. Builds use SWC;
`tsc` 6.0 is used for type-checking. Revisit when Nest and TS 7 confirm support. See ADR-0009.

### D-2026-10-20-07 · OPEN: third-party image versions
`infra/compose/images.env` uses floating tags as placeholders. INT-001 / U-infra must pin each to a verified version and digest
before the first production deploy.

---

## 2026-10-20 (second session): Phase 1 start

### D-2026-10-20-02 · RESOLVED: primary domain is `heymey.app`
Founder: "domain: heymey.app". `heymey.in` is legacy. Infra already uses heymey.app; the marketing site's
`metadataBase`, contact addresses and app links move to heymey.app (BOLT-0005).

### D-2026-10-20-08 · Week N of blueprint §43 is "Phase N"
Founder: "make the week 1 as phase 1". Phase 1 = INT-001, Phase 2 = INT-002, Phase 3 = INT-003, Phase 4 = INT-004.

### D-2026-10-20-09 · INT-001 passes G-I
Founder instruction "lets start our development ... complete the first phase" is recorded as approval of INT-001.
Open questions Q1, Q3, Q4 were answered by the conductor with the defaults below; the founder may override any of them.

### D-2026-10-20-10 · (INT-001 Q1) SMTP is provider-agnostic
The code sends plain SMTP through Nodemailer; the provider is configuration (`SMTP_*`). Local: Mailpit (:4584, inbox :4585).
Production provider (ZeptoMail / SES / Brevo) is chosen in track C with SPF/DKIM/DMARC on mail.heymey.app.

### D-2026-10-20-11 · (INT-001 Q3) Access tokens are EdDSA (Ed25519) JWTs via `jose`
15-minute access tokens; opaque refresh tokens (sha256 stored) rotating per use; 60 days (app) / 12 hours (Desk).

### D-2026-10-20-12 · (INT-001 Q4) Eligibility data in Phase 1
Engine is fully data-driven (Exam + versioned EligibilityRule). Seed data covers TNPSC Group 4, Group 2, Group 2A and
two central exams for local/staging only, marked `SEED - verify against the official notification`. Production
eligibility data is entered and human-checked by Ops (content track B) before `status = published`.

### D-2026-10-20-13 · Free/Pro lesson gating moves to Phase 3
"First 2 topics of every subject free" (§11) needs `billing` entitlements (Phase 3). Phase 1 serves published lessons
to everyone; the gate lands with U-billing without a contract break (a `PRO_REQUIRED` error code is additive).

### D-2026-10-20-14 · Per-user lamp rings arrive in Phase 2
Phase 1 serves the Study Map with every ring unlit (contract field `ring` exists). `mastery` fills it in Phase 2.
Onboarding steps 6 ("light your first lamp") and 9-10 (hours/plan, squad) move to Phase 2/3 with their modules.

### D-2026-10-20-15 · Graphify is the code knowledge graph for every agent
`graphifyy` installed project-scoped (skill in `.claude/skills/graphify`, `.agents/skills/graphify`; PreToolUse hooks;
git hooks rebuild `graphify-out/graph.json` on commit/checkout). Agents query the graph before grepping.

### D-2026-10-20-16 · OPEN: local port collision with the old `heymey-app` containers
The old product's Docker project `heymey-app` holds 127.0.0.1:4568 (postgres), 4569 (redis), 4571/4572 (mailpit) on this
machine, which the new series assigns to realtime/desk/worker/scheduler. **Founder to decide:** stop the old containers
when working on the new stack (they restart with Docker), or keep them and accept that those four services can't run locally
at the same time. Production is unaffected (new app containers publish no host ports).

### D-2026-10-20-07 · RESOLVED: third-party images pinned (BOLT-0005)
All 18 images pinned as `tag@sha256:<multi-arch index digest>` in `infra/compose/images.env` (and Dockerfile `FROM` lines);
CI fails on an unpinned image. Our own `ghcr.io/heymey/postgres-pgbackrest` image still needs a build+tag step in deploy.yml.

### D-2026-10-20-17 · OPEN: delete-account signs the user out everywhere? (Q-A1)
Implemented: a confirmed deletion request revokes all sessions; signing in within 7 days cancels the deletion (§38.7).
**Founder to confirm** or ask for "keep the current session signed in".

### D-2026-10-20-18 · OPEN: eligibility seed choices (Q-E1, Q-E2)
Seed maps TN communities to central categories as BC/BCM/MBC_DNC → OBC, SC/SCA → SC, ST → ST; multiple special
categories use the LARGEST single relaxation (not the sum); a community missing from a rule falls back to the OC limit.
**Founder / Ops to verify** against the official notifications before any production data is published.

### D-2026-10-20-19 · Marketing hero pixel test fails on this machine (pre-existing)
`test:hero` diffs (390×844: 48%) are identical with and without BOLT-0005's domain change, so they predate Phase 1
(likely font/rendering differences vs the 2026-10-18 baseline). Hero files untouched. Owner: flutter-ui (web) to
re-baseline on the CI renderer or fix. `pnpm test:hero` also needs a Windows-safe script.

---

## 2026-10-22: Scope decisions from the founder

### D-2026-10-22-01 · HeyMey covers all Indian competitive and professional exams (multi-exam scope)
Decided by: **founder**. Founder's words: "we are not only doing this for TNPSC, we are doing this for all exams, even
for UPSC, CA and CS exams".
- Positioning changes from "Tamil Nadu government-job aspirants" to **Indian competitive and professional exams**.
- **The launch wedge stays Tamil Nadu** (TNPSC Group 4 + Group 2/2A full content, as blueprint §1 decision 16), so the
  2 Dec 2026 launch target is not put at risk. New exam families come in **waves** after launch (proposed order in
  blueprint §1a; the founder confirms the order: INT-006 Q1).
- From Phase 2 on, the catalogue, syllabus, mock and plan models are built **exam-agnostic** (exam family → exam →
  stage → paper → section, marking scheme as data, attempt cycles of months or years, objective and descriptive papers).
- Language: **English-first** interface. The "Tamil only in the Tamil Language paper" rule becomes a per-paper content
  language rule (blueprint §1 decision 3, changed).
- Exam facts for UPSC, CA and CS are **not** written into the blueprint; every pattern/syllabus detail is
  "to verify from official source (upsc.gov.in, icai.org, icsi.edu)".
Links: blueprint §1, §1a, §2, §5.1, §5.2, §22, §36, §43 (all marked "changed 2026-10-22, D-2026-10-22-01");
`aidlc/inception/intents/INT-006-multi-exam-expansion.md`; INT-002 "Exam-agnostic build rules".
Needs: architect ADR for the exam-family data model before INT-002 BOLT-0008 (Phase 2 schema).

### D-2026-10-22-02 · Study Rooms: live group study with server-timed focus hours
Decided by: **founder**. Pain point the founder found: CA and CS students study alone for years, often without an
academy; many use a group study app where everyone preparing for the same exam joins a group and sees "this person
studied 12 hours today, that person 15 hours", and they say it motivates them and makes them compete. The founder wants
this in HeyMey's gamification.
- New feature **Study Rooms** (blueprint §9.11): live rooms per exam or paper (public) and per squad (private), a
  server-timed **focus session**, live "studying now" counts, daily/weekly study-hours boards in IST days, focus-hour
  streaks, anti-cheat, wellbeing guardrails (capped hours on boards, nudges, Calm Mode hides boards), privacy (display
  name only, opt-in), moderation, and the money/game firewall.
- Proposed placement: **MVP in Phase 3**, next to `squads` and the realtime gateway (blueprint §43, reasoning there).
- Proposed ownership: a new `focus` module + `squads` (private rooms) + `apps/realtime` (presence) → **needs an
  architect ADR** (new module, new `module.json` dependencies).
Links: blueprint §9.11, §5.3, §18, §36, §40, §43; `aidlc/inception/intents/INT-007-study-rooms.md`.
Open: the numbers (heartbeat, caps, nudges), streak rules vs §7 "no streak lost", and how hours relate to lamps (INT-007 Q1–Q15).


---

## 2026-10-22: INT-002 provisional defaults (architect, BOLT-0008)

The founder asked development to proceed with sensible, blueprint-grounded defaults for INT-002 Q1-Q27. Each value
lives in one versioned config (`packages/domain/src/modules/<module>/domain/config.ts`, `version` stored on results)
or in data rows, so a change is a config edit, not a redesign. **All entries below are PROVISIONAL (founder to confirm).**
No real exam fact is decided here: patterns and marks come from data marked SEED/verify (ADR-0013).

### D-2026-10-22-10 PROVISIONAL (founder to confirm) · Q1 Lit check
3 questions, pass = 2 of 3; retry at once with a new question set. `MASTERY_CONFIG.litCheck`. [§5.1]

### D-2026-10-22-11 PROVISIONAL (founder to confirm) · Q2 Steady and the recall ladder
Steady is earned at the first passed recall (day 1). `steady_level` 1..4 = passed recalls at +1, +3, +7, +21 IST days.
After level 4, a maintenance recall every 30 days (level stays 4). A failed recall steps back one level and is due again
in 1 day; at level 0 the lamp stays Lit. A recall before `next_due_at` never advances the ladder. `MASTERY_CONFIG.recall`.

### D-2026-10-22-12 PROVISIONAL (founder to confirm) · Q3 Dimming
One "dimming" stage starts at `next_due_at`; after 7 more days overdue the lamp is "dim" and the Steady ring is lost
(history kept in `RingEvent`). Gold is not removed by dimming (§5.1 only says Steady is lost). `MASTERY_CONFIG.dimming`.

### D-2026-10-22-13 PROVISIONAL (founder to confirm) · Q4 Gold set
15 exam-level questions (difficulty 3 or more, PYQs preferred), 15 minutes on the server timer (60 s each), pass at 80%
(12 of 15), needs Lit (not Steady), max 2 attempts per lamp per IST day, answers later than deadline + 5 s are ignored.
Gold is never lost.

### D-2026-10-22-14 PROVISIONAL (founder to confirm) · Q5 Relight
5 questions, pass 4 of 5 (about 3 minutes). A passed relight counts as a passed recall (a dim lamp returns to Steady level 1).

### D-2026-10-22-15 PROVISIONAL (founder to confirm) · Q6 Career Ladder thresholds
Rank = lamp points as a percent of the maximum over the user's syllabus (union of followed exams, shared lamps once),
so it is fair across exam families of different size. Levels 1-11 at 0, 2, 5, 10, 18, 27, 37, 48, 60, 75, 90 %.
Rank is recomputed (it may go down quietly; never "rank lost" copy). Titles are per-family data (`ExamFamily.rankTitles`, R6).

### D-2026-10-22-16 PROVISIONAL (founder to confirm) · Q7 XP
XP is not a currency and has no ledger: XP = lamp points (Lit 10, each Steady step 5, Gold 20; max 50 per lamp),
owned by `mastery`. "XP for rank progress" (§5.3) and "rank only from lamps" (§5.2) are then the same number.
Firewall: the rank/XP functions take ring counts only (new FW tests in BOLT-0009).

### D-2026-10-22-17 PROVISIONAL (founder to confirm) · Q8 What counts toward 30 a day
Only `practice` and `pyq` answers count. Lit checks, recalls, relights, Gold sets, mocks, drills and onboarding do not.
Offline answers count on the IST day of their client time, clamped to [server now - 7 days, server now]; answers over
that day's limit are kept as study log only (no error, no ring effect). `PRACTICE_CONFIG`.

### D-2026-10-22-18 PROVISIONAL (founder to confirm) · Q9 Mistake loop
Mistake review ("why mine was wrong") is free for everyone. Concept drills are built now behind the Pro entitlement (the
Phase 2 billing stub says free, so drills show `locked`): 3 wrong answers on one lamp within 14 days create an 8-question drill.

### D-2026-10-22-19 PROVISIONAL (founder to confirm) · Q10 Limit sheet before Pro can be bought
Limit message + "Not now" only; no price line until Pro can be bought (Phase 3). At most once per IST day (§13).
Offer text still needs compliance review and founder approval.

### D-2026-10-22-20 PROVISIONAL (founder to confirm) · Q23 PYQ Vault "latest 2 years"
The 2 most recent exam years for which that exam has published PYQs (not calendar years).

### D-2026-10-22-21 PROVISIONAL (founder to confirm) · Q11 Exam patterns
Patterns live in `exams` (Paper, PaperSection, MarkingScheme; ADR-0013), seeded as "SEED - verify" for local and staging
only. Production rows are entered and human-checked by Track B before `published`. Verified Group 4 / 2 / 2A patterns
are NOT ready; unverified schemes are served with `verified: false` and never in production.

### D-2026-10-22-22 PROVISIONAL (founder to confirm) · Q12 Monthly mock and Pro-only scope
"1 full mock a month" = IST calendar month. Week 2 builds entitlement checks only where cheap: PYQ older years locked,
Readiness Exam performance + Speed bars locked, trends return PRO_REQUIRED, drills locked, blurred full mock report.
Retry Wrong Only, Custom Test Builder, life profiles and pace forecast move to Phase 3 with `billing`.

### D-2026-10-22-23 PROVISIONAL (founder to confirm) · Q13 State Mock Sunday
1st and 3rd Sunday IST, opens 10:00, late join until 10:30, the paper's own duration. It can be taken later the same day
(until 23:59) as an unranked practice attempt. Rank is published at 20:00 IST by a worker job. Before `liveops`
(Phase 4) Ops schedules it as `Mock` rows (kind `state_mock_sunday`) with an ops script. Rank scope is per family (R6).

### D-2026-10-22-24 PROVISIONAL (founder to confirm) · Q25 Mocks on a weak connection
Starting a mock needs a connection (the server issues start and deadline). During the attempt answers are saved on the
phone and sent when possible; the server keeps answers that arrive by deadline + 2 minutes and ignores later ones.
Any answer that arrives after the deadline makes the attempt unranked. There is no fully offline mock.

### D-2026-10-22-25 PROVISIONAL (founder to confirm) · Q19 Rebalance and balance dial
Rebalance after 2 missed plan days (nightly job and on next app open). Mix by days left to the next stage date of the
attempt cycle (R2): over 90: new 60 / relight 20 / PYQ 15 / mocks 5; 61-90: 45/25/20/10; 31-60: 30/30/20/20;
8-30: 5/40/25/30; 0-7: 0/50/30/20. The balance dial (-2..+2) moves 10 points per step between new topics and relight.

### D-2026-10-22-26 PROVISIONAL (founder to confirm) · Q18 Final Stretch "critical" topics
Critical = `TopicExamTag.priority` of 2 or more, set by the content track per exam. The hall-ticket checklist and
exam-centre tips are content items written by content-writer and checked by content-verifier.

### D-2026-10-22-27 PROVISIONAL (founder to confirm) · Q24 Multi-exam plans
One daily minutes budget: main exam 60%, the others share 40%; within 60 days of an exam's next stage date that exam
gets +15 points. Shared lamps are planned once.

### D-2026-10-22-28 PROVISIONAL (founder to confirm) · Q22 Today tiles not built yet
Check-in, lucky-game and featured-game tiles are absent in Phase 2 (no placeholders).

### D-2026-10-22-29 PROVISIONAL (founder to confirm) · Q14 + Q27 Readiness labels
Checked top-down: Mock-ready = coverage 80+, memory 70+, exam performance 60+ (last 3 mocks); Close = coverage 60+,
memory 50+; Building = coverage 20+; otherwise Not yet. "Ready for full mocks" badge = coverage 60+ and memory 50+.
Labels use all server evidence; free users see only the Coverage and Memory bars. Q27: these rules and cutoff history
are TN-only in Phase 2, per-family rules per wave. `READINESS_CONFIG`.

### D-2026-10-22-30 PROVISIONAL (founder to confirm) · Q15 Sunday Report
Built Sunday 08:00 IST (cron `0 8 * * 0`; the worker registry entry moves from 06:00 in BOLT-0013), template text only.
AI notes arrive with `ai` (Phase 3). Never promises selection.

### D-2026-10-22-31 PROVISIONAL (founder to confirm) · Q16 Quiet hours
Default quiet hours 22:00-07:00 IST, on. Exam Alerts inside quiet hours are held until they end (not dropped).
Morning alert at 07:30 IST, only when lamps are really dimming. `NOTIFICATIONS_CONFIG`.

### D-2026-10-22-32 PROVISIONAL (founder to confirm) · Q17 Exam Alert approval before Desk
A minimal Desk API (`/v1/desk/exam-changes`: Desk session + role OPS or ADMIN, audited). No alert without a human
approval. The Desk screen arrives in Phase 4; until then Ops calls the API from an internal tool.

### D-2026-10-22-33 OPEN (founder action) · Q21 Firebase / APNs accounts
The founder creates the Firebase project and the APNs key in the company accounts (free; no new paid service).
Until then the push sender runs `log_only`.

### D-2026-10-22-34 PROVISIONAL (founder to confirm) · Q20 Content packs
One pack per exam per subject (zip of JSON + images + audio), max 25 MB each, `free` and `pro` tiers; free users get
free packs only. Packs contain answers (study only; ranked play never runs offline).

### D-2026-10-22-35 PROVISIONAL (founder to confirm) · Q26 Exam-family model now
Yes: BOLT-0008 adds the exam-family schema (ADR-0013) with TN data only, plus ADR-0012 (`exam-hall` depends on `exams`).

## D-2026-10-23-01 PROVISIONAL (founder to confirm): design system v2 (BOLT-0021)
Founder asked for a premium, gamified (Duolingo-like) UI in light and dark. Changes to §10.3/§10.4:
interface font Nunito (bundled, OFL) replaces Plus Jakarta Sans/Sora; primary action colour Peacock Teal (#19B5AE light / #2DD4C8 dark);
Temple Gold becomes the reward colour (lamps, Gold, XP); dark background #100D2B. All pairs WCAG AA (tested).

## 2026-11-01

### D-2026-11-01-01 PROVISIONAL (founder to confirm) · T2 · Free-tier launch architecture
Launch on free/starter tiers; pay only once revenue comes in. Postgres → Supabase (Free; **Pro $25/mo before public
launch**; app via transaction pooler 6543, migrations via direct URL; Prisma stays; Supabase Auth NOT adopted).
Files/packs → Cloudflare R2 (`cdn.heymey.app`). Marketing → Cloudflare Workers (`@opennextjs/cloudflare`; not Vercel Hobby).
Desk → Firebase Hosting. api/worker/scheduler/realtime/valkey/caddy/changedetection → one VM (Oracle Always Free ARM;
fallback Hetzner CX22), ports 4567+ unchanged. SES email, FCM push, Sentry + Grafana Cloud free (or self-hosted), Cloudflare DNS/WAF.
Nightly `pg_dump` → R2 always. T2 because it moves personal data to new processors (Supabase, Cloudflare): **security +
compliance review required; privacy-notice processor list must be updated**. Changes blueprint decision 5, §14.1, §20.2,
§20.3, §21, §23, §25, §42 and the pitch deck (marked in place). AGENTS.md §2 "one VPS" wording change pending founder.
Decided by: founder (request) + main session + architect. See ADR-0014. Infra: devops (parallel).

## 2026-11-04

### D-2026-11-04-01 · Marketing on Vercel (amends D-2026-11-01-01)
Founder decision: `apps/marketing` (Next.js) is hosted on **Vercel** at heymey.app, deployed by Vercel's GitHub
integration (Root Directory `apps/marketing`, `vercel.json`, `turbo-ignore`). Replaces Cloudflare Workers /
`@opennextjs/cloudflare` from BOLT-0023. Supabase, R2, Firebase Hosting (Desk) and the one VM are unchanged.
**Open for the founder:** the Vercel Hobby plan forbids commercial use, so the commercial site needs **Vercel Pro
($20/mo)**; founder's choice. Recorded in ADR-0014 (amendment 2026-11-04), blueprint §1/§5/§20.3/§25/§42 marked in place.
Decided by: founder. Implemented by: devops (BOLT-0023 amendment).


## 2026-11-04 — SEC-P2-L2 follow-up: per-user clientActionId dedupe for RingEvent and PracticeAnswer (PENDING ARCHITECT APPROVAL)
`RingEvent.clientActionId` was globally unique and `PracticeAnswer.id` was the client's UUID (global PK). Both now dedupe
on `(userId, clientActionId)` like `StudyLog` (BOLT-0020). Migration `20261104010000_ring_event_practice_client_action_per_user`:
creates `RingEvent_userId_clientActionId_key` then drops `RingEvent_clientActionId_key`; adds `PracticeAnswer.clientActionId`
(backfilled from `id`, NOT NULL) + `PracticeAnswer_userId_clientActionId_key`; new answer ids are server-generated.
Open: `SyncReceipt.clientActionId` is a global PK but no code uses the table; architect to decide (drop or re-key).
**Needs: architect approval of the schema/migration (owner of `packages/db/prisma`).** Implemented by: backend.


## 2026-11-13: Founder approvals on the crew setup (Kural)
- D-2026-11-13-01. Vercel Hobby through the Dec 2 testing release (billing is test mode). Kural raises the move to Pro
  the same day the first real payment or paid promotion is planned. Supersedes the open question in ADR-0014.
- D-2026-11-13-02. `apps/marketing` stays a normal monorepo folder. Old standalone histories are kept as branches
  `archive/marketing-standalone` (hellomey/hellomay-landing) and `archive/marketing-standalone-brittytino`
  (brittytino/heymey-marketting). Never delete history to save space.
- D-2026-11-13-03. Rejected skills confirmed: ecc, gstack, headroom, claude-mem, agent-reach, last30days-skill,
  OpenMontage, hyperframes. Substitutes as wired in `.claude/agents/`.
- D-2026-11-13-04. Until the lawyer answers on reproducing TNPSC papers, every question and explanation is original
  content tied to an allowed source, never a close paraphrase of one past-paper item. Past papers are used to learn
  coverage and style only.
- D-2026-11-13-05. Game prizes are Points, XP and cosmetics only. The odds table is published on `/rules` and goes to
  the founder for sign-off by Nov 22; no game ships with live odds before sign-off.
- D-2026-11-13-06. Study Rooms (INT-007) provisional defaults accepted; each default is logged in the `focus` ADR so the
  founder can challenge any one later.
- D-2026-11-13-07. Vendored skills under `.claude/skills/` store binary and bulk asset files (svg, png, jpg, webp, wav,
  ttf) in Git LFS. CI verifies LFS objects resolve.
- D-2026-11-13-08. Kaaval may block a merge touching auth, money, games, personal data, uploads or Desk without asking
  the founder; escalate only if the block would miss a date. Any bolt at risk of missing the Dec 1 freeze is reported to
  the founder the same day.
- D-2026-11-13-09. Third-party accounts (Vercel, Supabase, R2, Brevo, Resend, Firebase) are created by the founder:
  sign-up accepts terms in the founder's name and needs email or phone verification. Paalam supplies the checklist.
Decided by: founder. Recorded by: Kural.

## 2026-11-29

- D-2026-11-29-01. Stall sticker rule changes CLAUDE.md section 8: a sticker code is issued only for a passed Expo
  Challenge (at least 60% right, 6 of 10) taken without leaving the app more than once. Lighting a first lamp no
  longer earns a code. One code per person for the whole stall, and each code gives one sticker (server enforced).
  Screenshots cannot be detected on the web, so they are never penalised; leaving the app is what is counted.
Decided by: founder. Recorded by: Claude (BOLT-0122).

## 2026-11-30

- D-2026-11-30-01. HeyMey covers every major Indian exam, not TNPSC alone. Each exam is a Track; launch follows the waves
  in `docs/HEYMEY_PRODUCT_PLAN_V2.md` section 2. The plan becomes the second source of truth after CLAUDE.md.
- D-2026-11-30-02. No creator marketplace and no Partner area. Studio stays for staff only. The `marketplace` module is retired.
- D-2026-11-30-03. Business model: freemium SaaS (Free, Pro monthly/quarterly/yearly, Exam Pass, multi-track add-on, Sparks for
  cosmetics, institution seats). Prices in the plan are proposals until the founder confirms them.
- D-2026-11-30-04. Razorpay is the payment gateway, on the HeyMey Technologies account. Test keys now; live keys only in Vercel
  production when the founder switches. The webhook is the source of truth for entitlements.
- D-2026-11-30-05. New app shell: Today · Map · + · Alerts · Play; profile side sheet replaces the Me tab; feed with For you and
  Mates tabs on Today.
- D-2026-11-30-06. Under-18 accounts only after a verified guardian approves (DPDP). Until the guardian flow ships, the waitlist
  rule stays.
- D-2026-11-30-07. The fixed Dec dates in CLAUDE.md section 2 are replaced by phases; the founder sets dates.
- D-2026-11-30-08. The Play Store build's billing approach is decided before the Play listing.
Decided by: founder. Recorded by: Claude.
- D-2026-11-30-09. Product plan v2 frozen, with Mey mascot and premium gamification sections. Development runs locally on
  `dev/v2` through all phases; nothing is pushed until the last phase and end-to-end tests pass (founder instruction).
Decided by: founder. Recorded by: Claude.
- D-2026-11-30-10. Stall sticker checklist, amending D-2026-11-29-01. A visitor gets the sticker code only after both
  steps: (1) pass the Expo Challenge (at least 6 of 10, leaving the app at most once) and (2) publish a post on their
  HeyMey feed about the challenge or their study. The post counts when it is made after the first clean pass, is a
  milestone, study log, text, doubt or question post (not a repost), has at least 20 characters and is neither deleted
  nor hidden by a moderator. "Share my result" posts text the server writes from the real score and the user's main exam,
  with an optional own line of up to 200 characters under the same text rules as the feed. The server checks both steps
  before it issues a code. One code per person and one sticker per code stay as before.
Decided by: founder. Recorded by: Claude.
- D-2026-11-30-12. Institutions and seat plans (plan v2 Phase 8). (1) An institution (school, college or coaching) has
  batches, each for one exam track, with one live invite code that staff can rotate. Seat plans (seats, start, end, total
  price) are recorded by an Admin in Desk after an invoice or offline payment, and every such action is audited; the
  Razorpay order path for seat plans is not built yet. Seat prices and defaults (default seat price, invite code lifetime,
  largest plan) live in Desk settings, not in code; a default seat price of 0 means the price must be typed. (2) A learner
  joins a batch with the code and gets a seat, which grants Pro through the billing module (entitlement source
  `seat:<id>`) until the plan ends; leaving, removal, plan cancellation, plan end or account deletion revokes it. (3) Privacy
  (DPDP): an institution sees a learner only after the learner reads the notice and agrees when joining; it shows display
  name, study hours, lamps lit and mock scores, and never chats, posts or other personal details. Leaving stops sharing at
  once. The notice carries a version; a changed notice asks again. Guests cannot join; under-18 accounts follow the
  guardian rule. The notice wording is legal text and needs founder approval before launch. (4) The INSTITUTION_ADMIN role
  only opens Desk. What an institution admin can see is decided on every request from a membership table, so one
  institution's admin never reaches another's data; the CSV export covers consenting learners only.
Decided by: Claude (design), pending founder approval of the notice text. Recorded by: Claude.
- D-2026-11-30-11. Guardians and under-18 accounts (plan v2 Phase 7), amending D-2026-11-30-06. A young person aged 13 to 17
  can ask a parent or legal guardian to approve. The guardian signs in with their own email (email OTP), reads a versioned
  consent notice and approves with a single-use code that locks after 5 wrong tries and expires after 7 days. Until then
  only a pending record exists (hashed guardian email, date of birth, hashed secrets) and it is erased after 7 days.
  Under 13 stays on the waitlist. The approved account is restricted on the server until the 18th birthday: no posting,
  commenting, reposting, liking or following; no name search; no public profile; no nearby or public group discovery
  (groups by invite only); no payments or Sparks purchase; no referrals; no rankings or public leaderboards; no
  promotional or research consent; only exams written for minors; no behavioural analytics. The guardian can pause,
  resume, see a progress summary (never messages) and withdraw consent, which closes the account at once and erases it
  after the 7-day grace. Desk Support can see the link state and revoke on request, audited. Awaiting the lawyer: whether
  email OTP of a self-declared adult is enough verification (see docs/security/guardian-dpdp.md).
Decided by: founder (design default). Recorded by: Claude.

## 2026-12-02

- D-2026-12-02-01. Official previous-year questions may be shown to learners and used to build mocks; the per-exam
  lawyer check in CLAUDE.md section 6 no longer gates this. All questions from official papers are extracted into the
  database (deduplicated, compact text, images on Cloudinary, indexes for read paths only). Admin or Ops approval in
  Desk remains the publish gate. Priority bodies: ICAI, ICSI, TNPSC, UPSC, CTET, TN TRB (TN TET).
Decided by: founder (relayed by the orchestrator on 2026-12-02). Recorded by: Claude (Thedal, r23/papers2).
Pending: the matching edit to the lawyer sentence in CLAUDE.md section 6 is left to the founder or Kural; a sub-agent
does not edit CLAUDE.md.

- D-2026-12-02-02. Automatic publishing of official-paper content, with staff checking afterwards.
  (1) A question read from an official paper that passes every automatic check (answer from the official key and one
  of its options, 4 or 5 clean options, figure present when mentioned, not a duplicate, confidence at least 0.85) is
  published to learners without a click, labelled "Auto-checked from the official paper" next to "Report a mistake".
  A question without an official key answer is never published; answers are never invented. Items that fail a check
  stay in the manual queue. (2) Two learner reports on an unverified auto-published question take it down at once and
  return it to the manual queue. (3) Ops verifies or unpublishes in bulk in Desk, filtered by exam, year and paper.
  (4) Notices read from an official page with an exam and dates are published as Exam Alerts automatically, with the
  official link. (5) Every automatic action is listed in Desk's Automation log and can be undone in bulk.
  (6) Descriptive exams (UPSC Mains) get no mock on the phone: the app shows the official question papers of every
  sub-paper (Essay, General Studies I-IV, qualifying and optional papers), read-only.
  Switches: settings papers.auto_publish and exam_alerts.auto_publish, both 0 until switched on in Desk (Admin,
  Settings), so the rollout is one deliberate step and can be reversed at once.
Decided by: founder (relayed by the orchestrator on 2026-12-02, "update everything . im accepted everything").
Recorded by: Claude (Thedal, r24/papers-v3).
Pending: the matching edit to CLAUDE.md section 6 ("Only verified items reach users"; "any change goes to Desk for
staff approval before it reaches users") is left to the founder or Kural; a sub-agent does not edit CLAUDE.md.
Suggested wording is in the PR description.

- D-2026-12-02-03. Learners see only OFFICIAL previous-year questions. Third-party and academic material may be used
  only as a reference (topics, difficulty, style) for ORIGINAL questions written by staff or generated through
  packages/ai-gateway and reviewed by a person; never copied, never watermark-stripped. Mocks follow the official
  exam pattern; descriptive exams get read-only official paper sets, not phone mocks. Working rule:
  docs/content/MOCKS_AND_PYQ_POLICY.md.
Decided by: founder (relayed by the orchestrator on 2026-12-02). Recorded by: Claude (Thedal, r24/papers-v4).
Pending: the one-line CLAUDE.md section 6 addition is left to the orchestrator, who has committed section 6 edits on
this branch before; suggested line: "Learners see only official PYQs; other material is a reference for original,
reviewed questions only (D-2026-12-02-03, docs/content/MOCKS_AND_PYQ_POLICY.md)."

- D-2026-12-03-01. In-app updates compare build numbers (versionCode), not version names, and staff control them
  from Desk. The GitHub APK's newest build is read from `heymey-latest.json`, which android-beta publishes with each
  APK; Desk > App updates sets whether it is offered (soft update) and the oldest build that may run (hard update).
  The Play build uses Play numbers entered in the same card and updates through Google Play. The
  `X-Min-App-Version` header and the `MIN_APP_VERSION` env are retired: with `1.0.0` against beta `0.1.0` they told
  every phone to update, including the newest one. Runbook: docs/runbooks/app-updates.md.
Decided by: founder (2026-12-03, "make it proper update system that we handle through desk application").
Recorded by: Claude (feat/app-updates).

- D-2026-12-03-02. The eligibility check covers only the learner's own picked exams (`examCodes`), asks the category
  for every exam (Tamil Nadu communities for TNPSC and TN exams, General or EWS / OBC / SC / ST otherwise, or
  "Prefer not to say", which uses the general limit), and never blocks studying: Continue is always shown. An exam
  with no published rule is reported as "Rules not added yet" with its official link, never as "eligible for 0".
  Official rules for 27 exams ship as `infra/supabase/sql/023_seed_eligibility_rules.sql` (version 2, above the
  local SEED rules), read from each exam's latest official notification. Upper limits are stored as the last age
  allowed in completed years: "must not have completed / attained N" and the SSC and IBPS date-of-birth windows
  become N - 1; SBI's "not above N" stays N. Where posts differ, the widest range is stored.
Decided by: founder (2026-12-03, "for all exam I tried it saying the same. kindly resolve this issue ... include all
in the database").
Recorded by: Claude (feat/eligibility-picker).

- D-2026-12-03-03. Exam Hall mocks are built automatically from published questions only (`build-mocks` job, daily,
  and Desk "Mock tests"). Exams with a pattern already in `017` keep it (still unverified by staff); every other exam
  with topics, except mains papers, gets a 25-question, 30-minute practice paper whose mocks are titled
  "practice test". The first 2 full mocks of an exam are free for everyone, later ones are Pro with the existing one
  free start a week; sectional tests are free; one-section papers get no sectional tests. The numbers are Desk
  settings and are provisional until the founder confirms them.
Recorded by: Claude (feat/mock-builder).

- D-2026-12-14-01. Depth before breadth: HeyMey makes five exams complete, one at a time, in this order: TNPSC
  Group 4, TNPSC Group 2 and 2A, CA Foundation, CS Executive, TN TET. No timeline; an exam is finished when it meets
  the Definition of Done in `docs/content/FOCUS_EXAMS.md` (official syllabus map, lessons and questions to the written
  standard with a named reviewer, all official PYQs approved, 10 full mocks in the real pattern). Other exams stay as
  they are until then. Reason: a compliance consultant found the app "elementary, nothing inside"; production has a
  median lesson of 190 words, 0 published official PYQs and 1 reviewed lesson.
Decided by: founder (2026-12-14, "select only 5 exams and do that ... dont specify the timeline").
Recorded by: Claude.

- D-2026-12-23-01. Expo Challenge and sticker codes retired because the expo ended. Desk loses the Stall, Sticker codes, Challenges and Challenge questions pages; the stall section of CLAUDE.md is now a historical note and `/try` stays as the install page.
Recorded by: Claude (feat/remove-expo-onboarding).

- D-2026-12-29-01. Repository moved from `hellomey/turbo` to `heymey-technologies/turbo`; releases, the update feed and
  `/download/android` read the new repository (runbook: `docs/runbooks/repo-cutover.md`). Same database. The priority exams of
  D-2026-12-14-01 get all new content; "delete all old" is done as retire, supersede and hide with an undo, because learners'
  progress and answers point at the old rows. Exams that learners already use stay visible. Supabase stays on Free: exam and
  topic lists are cached 5 minutes per API instance, the daily backup skips unchanged content, PDFs are no longer copied to
  Supabase Storage.
Decided by: founder (2026-12-29, move, focus and free plan). The method is Claude's proposal; running the SQL is the founder's step.
Recorded by: Claude (fix/repo-cutover-and-egress).

- D-2026-12-29-02. Only six exams are offered: TNPSC Group 4, Group 2, Group 2A, CA Foundation, CS Executive and TN TET. All others are
  hidden, also for learners who chose them; those learners see which exams are ready and that more will come. This replaces "exams that
  learners already use stay visible" in D-2026-12-29-01. "Delete" is done as hide (`Exam.status = draft`), so nothing is lost. The backup
  project, its GitHub jobs and the restore guides are removed; HeyMey runs on the production project alone. Risk accepted: Supabase Free
  has no backups, so data that is deleted or damaged cannot be restored.
Decided by: founder (2026-12-29, "we dont need backup we can go with prod alone" and "delete other exams, only focus on priority exams").
Recorded by: Claude (feat/priority-exams-only).

- D-2026-12-29-03. The offered exams change to: TNPSC Group 4, Group 2, Group 2A, Group 1, TN TET, SSC CGL, RRB NTPC, TN TRB BT Assistant,
  TN TRB PG Assistant, UPSC CSE and UGC NET (ten entries on the founder's list, 11 exam codes). This replaces the exam list in
  D-2026-12-29-02. CA Foundation and CS Executive are now hidden with the rest. Hidden still means `Exam.status = draft`, nothing deleted.
Decided by: founder (2026-12-29, "only this 10 will be in our app, in future we can add other exam").
Recorded by: Claude (feat/priority-exams-only).

- D-2026-12-29-04. No daily papers job and no papers service on Render (its free limit ran out). Past papers are fetched by hand on the
  founder's computer, once per file, kept there, shrunk and uploaded to Cloudinary. GitHub runs only `exam-news`, 4 or 5 times a month:
  official notice pages of the offered exams, no PDFs. UPSC and railway sites cannot be read automatically, so their news is added in Desk.
  The Supabase Storage copy of papers is removed from the code.
Decided by: founder (2026-12-29, "stop downloading pdf", "monthly only 4 or 5 times", "make the script work in my local machine").
Recorded by: Claude (feat/priority-exams-only).

- D-2026-12-30-01. Razorpay is live in production with the first paying customer, and the Vercel team is on Pro. Billing code now
  touches real money: changes need tests, a billing review and the founder's yes. Supabase stays on Free.
Decided by: founder (2026-12-30, "razorpay we are in live only, and we have 1 paid user, also we using vercel pro plan only").
Recorded by: Claude (feat/robustness).

- D-2026-12-30-02. Content goes live without a person's check first. The agent drafts, the validator and a second AI pass that does not see
  the answer key check it, and the founder's SQL run (or a Studio submit, or the past-papers tool) puts it live. The founder reads it
  afterwards. Settings `content.auto_publish`, `papers.auto_publish` and `exam_alerts.auto_publish` default to 1; 0 brings the queue back.
  Replaces "human review before publishing" in CLAUDE.md section 6 and D-2026-12-02-03. Unchanged: nothing is marked verified or given a
  reviewer until a person has read it, learners see that in the label, a past question without an official answer is not published, and
  two learner reports take an auto-published past question down. The founder now works mainly on content (`docs/content/INTAKE.md`).
Decided by: founder (2026-12-30, "no need of manual verification, all done by ai itself. ill verify manually after publishing" and "ill give
all my content curated to my agent it will categorize and feed to supabase as sql files").
Recorded by: Claude (feat/ai-publishing).
