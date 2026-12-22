# CLAUDE.md: HeyMey

This file is the operating manual for every Claude session and sub-agent in this repo. Read it fully before any work.
`AGENTS.md` names the crew and who owns what. When this file and an older doc disagree, this file wins, then
`docs/HEYMEY_PRODUCT_PLAN_V2.md` (the current product plan), then `docs/HEYMEY_PRODUCT_BLUEPRINT.md` (detail of the
learning core), then `aidlc/decisions.md`. `HEYMEY_COMPLETE_PLAN.md` is an earlier concept and is
superseded. Never build from it.

## 1. What HeyMey is

HeyMey is a subscription study app (SaaS) by **HeyMey Technologies** for every major Indian exam: school boards,
entrance exams (JEE, NEET, CUET, CLAT, NDA), university and GATE/CAT/placements, government exams (UPSC, SSC, banking,
railways, state PSCs, defence, teaching, judiciary), professional exams (CA, CS, CMA, NET, NEET-PG) and study abroad.
Each exam is a **Track** (syllabus, pattern, dates, question bank); adding an exam is content and configuration, not code.
TNPSC is the first track family, not the whole product.

It includes the Study Map of lamps that light and dim with memory, lessons, practice, past papers, Exam Hall mocks, a
readiness meter, a study plan, Exam Alerts, a focus timer with app blocking, study statistics, a feed with mates and
groups, games, a store, and staff tools (Desk). The brand promise is **honesty**: the readiness score is a simple,
explainable formula, and nothing in the product is faked. Full plan: `docs/HEYMEY_PRODUCT_PLAN_V2.md`.

**No creator marketplace and no partner programme** (D-2026-11-30-02). Content is written and verified by HeyMey staff.

## 2. The mission and the phases

Dates are no longer fixed; the founder sets them. Work follows the phases in the plan (section 10 there):
0 Stabilise · 1 Money (Razorpay) · 2 New app shell · 3 Tracks · 4 Social feed · 5 Study tools · 6 Jobs ·
7 Guardians (under-18) · 8 Institutions. We build the production app; there is no separate "demo app".

## 3. Production architecture (no Docker)

| Part | Runs on | Notes |
| --- | --- | --- |
| Mobile app (`apps/mobile`, Flutter) | Android release APK at `dl.heymey.app`; iOS later | Signed in GitHub Actions. In-app "update available" prompt, because sideloaded apps get no store updates. |
| Web app (same Flutter code, web target) | Vercel, `app.heymey.app` | The no-install "try it" path for iPhone users and stall visitors. Log this as a decision that amends Decision 2 (no web for aspirants). |
| Desk (`apps/desk`, `dart/hm_desk`) | Vercel, `desk.heymey.app` | Staff only. TOTP required. |
| Marketing (`apps/marketing`, Next.js) | Vercel, `heymey.app` | Includes `/try`, `/waitlist`, `/privacy`, `/terms`, `/refunds`, `/rules` (Game Rules & Odds), `/community-guidelines`. |
| API (`apps/api`, NestJS + Fastify) | Vercel Functions, Node runtime, Mumbai region (`bom1`) | Serverless adapter. Keep handlers stateless and fast. Check the plan's maximum duration and keep every request well under it. |
| Database | Supabase Postgres, separate **staging** and **production** projects | Prisma with `DATABASE_URL` = transaction pooler (port 6543, `pgbouncer=true`, `connection_limit=1`, `sslmode=require`) and `DIRECT_URL` = session pooler (port 5432, `sslmode=require`) for migrations; the API refuses to boot in production without `sslmode`. Never the IPv6-only direct host. Schema: ordered SQL in `infra/supabase/sql/001`–`020` plus a reset script and `manual/grant_staff.sql`; older scripts in `legacy/`; Prisma baseline migration `20261205000000_baseline`. |
| Background jobs (was BullMQ worker + scheduler) | Supabase Queues (pgmq) + `pg_cron` + `pg_net` calling signed `/internal/jobs/*` endpoints on Vercel | Every one of the 8 old processors becomes an idempotent, chunked HTTP job. Vercel Cron is used only where its plan frequency allows. |
| Realtime (was `apps/realtime`, Socket.IO) | Supabase Realtime (broadcast + presence) | The server stays authoritative: game and room state live in Postgres and change only through API endpoints. Clients only listen. Check current free-tier connection limits. |
| Cache, rate limits, idempotency (was Valkey) | Postgres tables with TTL cleanup jobs | Add Upstash Redis free tier only if measurements show the need. |
| Files | Supabase Storage (content packs, avatars); Cloudflare R2 (APK downloads, backups) | Signed URLs for Pro packs. |
| Sign-in | Email OTP only at first sign-up and forgot-password, then password; passkeys (WebAuthn, `credential_manager`); Continue with Google | Never SMS. |
| Email | Brevo from `notifications@heymey.app` (300/day) → Gmail SMTP `heymeyapp@gmail.com` (500/day) → other providers when quotas run out | SPF, DKIM and DMARC on heymey.app. |
| Push | Firebase Cloud Messaging | APNs when iOS ships. |
| AI | `packages/ai-gateway` only: OpenRouter and Gemini, free models first | Budgets, fallbacks, no personal data in prompts, log costs. |
| Payments | Razorpay (account of HeyMey Technologies; **test mode** now) | Orders for one-time payments, Subscriptions for Pro; the webhook is the source of truth. Keys `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET`, `RAZORPAY_WEBHOOK_SECRET`: test keys in the git-ignored root `.env` (local) and Vercel staging, live keys only in Vercel production. The secret never reaches the app. Flag `billing.live=false` until the founder switches to live keys. Play Store build's billing approach is a founder decision. |
| Observability | Sentry (Flutter + NestJS), PostHog (after consent), Vercel logs, UptimeRobot | Strip personal data from events. |
| CI/CD | GitHub Actions → Vercel; `prisma migrate deploy`; APK build; daily database backup (`db-backup`, see `docs/BACKUP.md`); daily papers job | Production deploys only from `main` after CI is green. |

Free-tier facts every agent must respect:
- Supabase Free has no backups of its own and pauses after a week idle. The `db-backup` Action copies production into
  a second Supabase Free project (owned by the founder) every day at 02:00 IST, keeps the dump 7 days as an artifact
  (and in R2 when configured), and runs a weekly row-count drill. Restore steps: `docs/BACKUP.md`.
- Free tiers only until real revenue.
- Vercel Hobby is for **non-commercial** use. Before the first real payment or paid promotion, the founder moves the team
  to Pro. Flag this in the release checklist; do not decide it yourself.
- Move `infra/` Docker files to `infra/legacy-docker/` with a README. Do not delete git history. Local development runs
  `pnpm dev` against the **staging** Supabase project.

## 4. Scope: everything in the plan

Each module ships complete, tested and behind a flag if an outside approval is still pending.

- **App shell (v2):** bottom bar Today · Map · + (Create) · Alerts · Play. Profile photo top-left opens a side sheet
  (profile, metrics, settings and privacy); the Me tab is removed. Search and chat in the top bar. One-time story cards
  explain each major screen.
- **Tracks:** multi-exam model (`trackId` everywhere, shared topics, up to 3 tracks per user), Desk Tracks editor.
- **Feed:** For you and Mates tabs; posts, comments, likes, reposts, saves, share, report; moderated in the write path.
- **Study tools:** focus timer, Android app blocking, statistics, planner, Google Calendar sync, cam study rooms.
- **Payments:** Razorpay orders, subscriptions, webhooks, GST invoices, Subscription screen, Finance in Desk.
- **Referrals:** Points and cosmetics only, never cash or Sparks.
- **Guardians:** verifiable guardian consent before any under-18 account.

- **Learning (built, harden it):** auth, onboarding, eligibility, Study Map and lamps, lessons + Listen, Lit/recall/relight/Gold checks,
  practice, mistakes, PYQ Vault, Exam Hall (OMR + CBT), plan, Today, readiness + Sunday Report, Exam Alerts, offline sync.
- **Economy:** Sparks ledger (double-entry, bought only), Points, XP, Trophies, Match chips, daily check-in, cosmetics, Season Pass.
- **Games (`dart/hm_games`, Flame):** Daily Spin, Lucky Slot, Confidence Duel, Clue Poker, Squad Battles. Server-authoritative, odds shown,
  no stake, prizes are Points, XP or cosmetics only.
- **Squads:** squads, chat with moderation, Help Requests, Squad Battles.
- **Study Rooms:** new `focus` module (write the ADR first), server-timed rooms, hours boards, nudges, privacy toggles.
- **Billing:** Razorpay, Google Play Billing, entitlements, restore purchases, spending limits, paywalls with "Not now".
- **AI:** AI gateway and AI doubt help with budgets and safety filters.
- **Desk:** Home, Support, Moderation, Studio (staff only), Review, Tracks, Past papers, Ops, Finance, Growth, Institutions, Admin,
  Exam Alert approval. No Creator marketplace, no Partner area.
- **Backend stubs to finish:** `ai`, `analytics`, `institutions`, `liveops`, `moderation`, `squads`, `support`,
  plus `economy`, `billing` and `games`. New modules: `feed`, `payments`, `guardian`, `referrals`, `calendar`.
  The `marketplace` module is retired.
- **Flutter stubs to finish:** `play`, `squad`, `store`, `current_affairs`, `library`, `support`, `wellbeing`, `staff_quick_actions`.
- **Phase 2 carry-overs:** offline cache for Today, plan and meter; Pro readiness trend; nightly readiness snapshot; real push;
  delete push token on logout; outbox for Exam Alert fan-out; `MOCK_NOT_SUBMITTED`; signed Pro-pack links; glossary and
  Final Stretch content; goldens at 200% text.

## 5. Rules that never bend

1. **Money/game firewall.** `pnpm firewall:check` must pass on every PR. No game rewards Sparks or anything worth money.
   Sparks are only bought. Points are never bought. No stake, no cash-out, odds always shown. India's Online Gaming Act 2025
   and its Rules (in force from 1 May 2026) ban online money games; the firewall is how we stay out of that category.
2. **Honesty.** No invented testimonials, users, counts, activity feeds or reviews. Live feeds and leaderboards show only real,
   opt-in activity, using display names only. No "streak lost" wording; missing a day resets nothing.
3. **Privacy (DPDP Act).** Users under 18 join the waitlist only, with no account, until the guardian consent flow ships;
   after that, an under-18 account exists only once a verified guardian approves it, with no behavioural analytics,
   targeted promotion, public posting or nearby discovery. Consent before analytics. No personal data
   sent to AI. Never read `.env`. Secrets live only in Vercel, Supabase and GitHub settings.
4. **Contract first.** Zod routes → OpenAPI 3.1 → generated Dart client (`dart/hm_api`). The contract test must pass.
5. **Clean boundaries.** Business logic lives in `packages/domain`, free of frameworks. Controllers stay thin.
   Every write route uses `PlatformGuard`, rate limits and `Idempotency-Key`.
6. **Language.** The interface is English (Decision 3). Tamil appears in Tamil Language paper content.
7. **Repo conventions.** pnpm only. Ports: api 4567, marketing 4570. Conventional commits. One bolt per PR.
8. **Process.** AIDLC: intent → stories → unit design → G-D → bolt (contract → failing tests → code → verify) → QA,
   security and compliance review → G-C. The founder approves gates, prices, legal text and money or personal-data code.
   To keep pace, the orchestrator batches approvals into one daily list for the founder.

## 6. Content, scraping and the question bank

Goal: verified content per track, in launch waves (plan section 2): TNPSC first, then SSC, banking, railways, UPSC, CTET,
then other adult tracks, then under-18 tracks once guardians ship. Shared topics (aptitude, reasoning, English, GS) are
written once and mapped to every track that tests them. A track goes live only with its syllabus and one full verified mock.

**Allowed sources** (respect `robots.txt` and terms of use; rate-limit to 1 request per second or slower; identify the crawler):
- Official exam bodies' own sites (tnpsc.gov.in, upsc.gov.in, ssc.gov.in, ibps.in, rrb sites, nta.ac.in, other state PSCs,
  icai.org, natboard.edu.in and similar): notifications, syllabi, schemes, previous papers, answer keys.
- Government textbooks (NCERT, Samacheer Kalvi, other state boards) and other government portals, **as references to write original lessons
  from**, not text to copy.
- Official government sources (Gazette, PIB, TN government press releases) for current affairs.

**Not allowed:** copying question banks, notes or explanations from coaching institutes, apps, YouTube, Telegram PDFs or
paid books. When an item cannot be traced to an allowed source, write an original question instead.

**Daily papers job:** a GitHub Action wakes the Render papers service (`services/papers`), which fetches official
papers, runs OCR, stores images on Cloudinary and auto-checks each item; staff approve checked items in Desk with one
click. Nothing reaches learners without that human approval.
**Pipeline:** `scripts/content/scrape-*` → raw files in `content/raw/` (git-ignored) → extract → normalise to the
`content/` YAML schema → `pnpm content:validate` → human review → `pnpm db:seed:content` (idempotent upserts with stable IDs)
to staging, then production. Every question stores `source_url`, `source_title`, `retrieved_at`, `exam`, `year`,
`question_no`, `answer_key_source`, `review_status` and `reviewed_by`. Only `verified` items reach users. Items still
unverified show the label "practice set, not official". Every item has a "Report a mistake" action feeding the Correction Log.
Official previous-year papers may be extracted in full into our database and shown to learners as PYQs and real-paper
mocks (founder decision D-2026-12-02-01; no lawyer gate). **Auto-publish (D-2026-12-02-02):** a question from an official
paper that passes every automatic check and has an answer from the official key may publish without a human click,
labelled "Auto-checked from the official paper". Two learner reports send it back to the manual queue. Ops verifies
in bulk afterwards in Desk (Automation log, with bulk undo). A question with no official answer never auto-publishes.
UPSC Mains and other descriptive papers are shown read-only as question papers, never as phone mocks.
Learners see only official PYQs; other material is a reference for original, reviewed questions only, never copied
and never with watermarks removed (D-2026-12-02-03, `docs/content/MOCKS_AND_PYQ_POLICY.md`).
**Priority exams for testers:** CA, CS, TNPSC, UPSC, TET, TRB. **Free tiers only** until revenue (Vercel Hobby, Supabase
Free, Render free with ~50 s cold start): design jobs to be chunked, idempotent and cold-start tolerant.
**Release flow:** everything lands in `dev`; `main` is merged only after the founder has set env vars and run SQL.
The Android app must stay Play Store ready (see `docs/playstore/`).

**Exam data:** eligibility rules, age limits, community relaxations, exam patterns, negative marking and dates come only
from official notifications. Store the notification URL and date on each rule. A watcher job checks official pages daily,
and any change goes to Desk. A parsed official notice with an exam, dates and a known exam code may auto-publish
with its official link (D-2026-12-02-02); anything else waits for staff approval.

## 7. UI and UX standard

- Extend design system v2 in `dart/hm_design`; reuse its shared premium components. Desk uses `HmRichDark`. Run
  `pnpm graph` to refresh the graphify knowledge graph.
- Themes: Nunito, warm light and rich dark themes. Do not start a second system.
- Use **bento grid** layouts for Today, Readiness, Profile, the Play hub, the Store and the Desk home, with clear hierarchy, generous
  spacing and one hero tile per screen.
- **Motion:** `flutter_animate` for transitions; Rive or Lottie for celebrations (lamp lighting, Gold, level-up). Durations of
  150–400 ms with spring curves. Shared-element transitions between the Study Map and topics. Haptics on key wins.
- **Accessibility:** respect Calm Mode, Lite Mode, the OS reduce-motion setting, high contrast and 200% text. Golden tests
  for every new screen at 100% and 200% text, in light and dark.
- **Performance:** 60 fps on a budget Android phone with 3 GB RAM, APK under 40 MB if possible, first screen in under 2 s on 4G.
- The marketing site and posters use the same tokens. Avoid generic AI-looking layouts; run the taste and impeccable skills
  on every screen before review.

## 8. The stall (no TV)

What we have: a flex banner, take-away posters and stickers for people who actually tried the app.

- **One QR everywhere → `heymey.app/try`.** The page detects the device: Android → download the APK from `dl.heymey.app`
  with a 3-step visual install guide; iPhone or laptop → open `app.heymey.app` instantly; under 18 → waitlist.
- Each print piece carries its own QR source tag (`?src=flex`, `?src=poster`) for PostHog.
- **Sticker earned in-app:** a visitor who passes the Expo Challenge (6 of 10, without leaving the app) gets a one-time
  code that staff verify on Desk. One code per person for the whole stall, one sticker per code (D-2026-11-29-01).
- **Take-away poster:** an A3/A4 Group 4 syllabus checklist with the QR. It is useful on its own wall, so it keeps working
  after the expo.
- No deploys during stall hours. Critical fixes only, after hours.

## 9. Skills

Skills and plugins live in `.claude/skills/` (project skills) or are installed as plugins. Every one is pinned to a commit in
`.claude/skills/SKILLS.lock.md`, listing repo, commit, install date and what it does. **Before enabling any skill, read its
`SKILL.md` and every script or hook it ships.** Reject anything that sends code, secrets or user data to an outside service,
runs network calls you did not expect, or edits files outside this repo.

| Use | Installed skills |
| --- | --- |
| Writing code | cloudflare/security-audit-skill, mattpocock/skills, multica-ai/andrej-karpathy-skills, dietrichgebert/ponytail |
| Research | Egonex-AI/Understand-Anything |
| Workflow and context | juliusbrussee/caveman (terse voice and review prompts only) |
| UI and design | nextlevelbuilder/ui-ux-pro-max-skill, leonxlnx/taste-skill, tt-a1i/archify, pbakaus/impeccable, hugohe3/ppt-master, cathrynlavery/diagram-design |
| Focus, marketing, media, copy | uditakhourii/adhd, coreyhaines31/marketingskills, blader/humanizer |

**Rejected (D-2026-11-13-03), do not install or use:** affaan-m/ecc, Panniantong/agent-reach, mvanhorn/last30days-skill,
garrytan/gstack, headroomlabs-ai/headroom, thedotmack/claude-mem, OpenMontageInc/OpenMontage, heygen-com/hyperframes.
Reasons and pinned commits are in `SKILLS.lock.md`. Claude Code's built-in memory replaces claude-mem; it must never store
secrets, `.env` contents or user personal data.

Usage rules:
- Run the security audit skill on every PR touching auth, billing, economy, games, uploads or Desk.
- Caveman's terse style applies to agent-to-agent notes only. Never use it in user-facing copy, docs, commit messages or
  code comments.
- Run humanizer on every piece of user-facing copy (app strings, emails, site, posters). Content must still be factually exact.

## 10. Definition of done (every bolt)

Contract updated and Dart client regenerated; failing tests written first, then passing; `pnpm verify` green; firewall check green;
coverage at least 90% for money, economy and games code and at least 80% elsewhere; golden tests for new screens; security and
compliance review notes in the PR; deployed to staging and smoke-tested; a short screen recording attached for UI work;
`aidlc/status` updated.

## 10a. Release 2.1 scope (founder, 2026-12-01). All in scope; build in phases with sub-agents.

**Quality bar for every screen and flow.** No generic "AI" styling, cookie-cutter templates, cluttered or noisy screens,
buzzword-heavy copy, repetitive phrasing, fake or placeholder data, happy-path-only flows, inconsistent interactions,
or shallow or bloated features. Every screen handles loading, empty, offline, error, permission-denied, slow network,
retry and 200% text. Every action has a clear purpose and one consistent interaction pattern across the app.

1. **Exam personalisation.** The exam chosen in onboarding drives everything: Study Map, lessons, practice, mocks,
   papers, alerts, feed "For you", rankings. No screen shows TNPSC content to a learner of another exam.
2. **Complete syllabus, basic to advanced.** Every track has its full official syllabus as levels (basic → advanced),
   not a sample; topics are data in the database, managed in Desk (Tracks, Studio, Review). Lessons and questions are
   drafted (AI gateway allowed), human-verified, then published.
3. **Official data pipeline (services/papers, Python).** From official sites only: latest exam dates and notifications,
   syllabus PDFs, previous papers and answer keys. Papers are parsed into draft questions with options, answers and
   images (images compressed and stored on Cloudinary); everything lands in Desk as draft and reaches learners only
   after Ops/Review approval.
4. **Mock tests.** Free and Pro mocks are clearly different (count, reports). Timing, sections, marks and negative
   marking follow the real exam pattern of the track. Questions and options may carry images. No "Something went
   wrong" without a reason and a recovery path.
5. **Expo Challenge is strict.** Screenshots blocked on Android (FLAG_SECURE) and detected where possible; leaving the
   app is counted; questions can carry images or diagrams; all challenge content is in the database and set in Desk.
6. **Feed like a professional network for learners.** Image posts with captions; reactions (like, support, love,
   insightful, funny, sad) on long-press / hover; comments, reposts, share, save for everyone; post impressions shown
   only to the author; search finds people and posts by topic.
7. **App shell.** Top bar (profile, search, chat) stays fixed on main routes; on Today the bottom bar and top bar hide
   while scrolling down and return on scroll up. Unread badges with counts on Alerts and chat.
8. **Profile and settings.** Profile shows the learner; a separate Settings screen holds every control (account,
   privacy, notifications, focus, appearance, data, deletion) and each one works. Account deletion follows §38.
9. **Avatars.** DiceBear (open source) avatar by default, changeable by the learner; stored on the account.
10. **Focus blocking.** Allowed and blocked apps show real app icons; distracting apps are pre-sorted into categories
    (social, games, video, shopping, chat) from a list kept in the database and edited in Desk.
11. **Feedback.** One toast/alert system with distinct types (success, info, warning, error, offline, permission) and
    plain-English messages for every client-side failure. An in-app update dialog when a newer APK is available.
12. **Pro screen.** Honest, mascot-led pricing: what changes for the learner, their own progress in the app, and for
    new learners the advice to use the free plan consistently first. No fake urgency.

## 10b. Release R30 (2026-12-04): what changed and the rules it adds

Details per area: `docs/r30/chat.md`, `feed.md`, `learn.md`, `ops.md`.

- **Learning:** the Study Map never locks topics; a Lit check needs at least 3 visible questions and is topped up with
  labelled unverified items. The daily goal defaults to 600 seconds, and the goal is not asked on every sign-in.
- **Chat (squads and direct):** ticks (sent, delivered, seen), reactions, reply, forward, star, pin, copy, delete,
  report, images, squad icon and description, last seen and read receipts with privacy settings. Direct messages are
  AES-256-GCM encrypted with `CHAT_ENCRYPTION_KEY` (64 hex characters, set in Vercel).
- **Feed and social:** accounts are public by default, private optional; follow requests; Requested and Following state
  everywhere; repost toggles off on a second tap; post edit, delete and boost (boost spends bought Sparks only and sits
  behind a Desk setting, so the money/game firewall still holds).
- **Ops:** official syllabus data for more exams (see `content/syllabus/MISSING.md` for what is still missing), the
  Content coverage screen in Desk, and AI cleanup and dedupe of scraped questions through `packages/ai-gateway`
  (`AI_MODEL_PRIMARY`, `AI_MODEL_FALLBACKS`, `AI_DAILY_TOKEN_BUDGET`; cheap models first).
- **Payments:** Razorpay test keys must be one matching pair from a single key generation. Regenerating a key kills the
  old pair; update Vercel and redeploy. Never turn on the Razorpay IP whitelist: Vercel has no fixed outbound IP.
- **Release hygiene:** SQL files `041`-`051` are run by hand in Supabase, then `012` again. The Android release build
  can fail on a Gradle download; rerun the failed job before investigating.

## 11. Never

Push to `main` without green CI. Run a production migration without a fresh backup. Delete user data outside the deletion flow.
Commit secrets. Disable or weaken the firewall tests. Seed unverified or SEED data as real. Scrape a source on the
not-allowed list. Use an invented person, review or number anywhere.

## 12. Focus-exam content work: read `docs/content/HANDOFF.md` first

Any session touching content, syllabus maps or exam SQL starts with `docs/content/HANDOFF.md` and
`node scripts/content/focus-status.mjs`. Founder standing rules: **never push** (no `git push`, no PR) until the
founder says so in that chat; commit locally on `feat/focus-exam-g4` only; never run SQL or touch a database; all
content stays `in_review`.
