# HeyMey board

The single board for the Dec 2 testing release. Owners update their row when they start, block or finish.
Branch for every bolt: `agent/<owner>/<bolt-id>`, in the owner's own worktree. One bolt per PR.
Definition of done: `CLAUDE.md` section 10. Kaaval reviews anything touching auth, money, games, personal data, uploads or
Desk; Kanakku reviews anything touching a currency or a prize. Earlier history (Phase 1, Phase 2, BOLT-0001..0023) stays
in `aidlc/state.md`.

Last updated: 2026-11-13 by Kural

## Milestones

| Date | Milestone | Status |
| --- | --- | --- |
| Nov 20 | Production infra on Vercel + Supabase, Docker out of the deploy path | open |
| Nov 27 | Every module feature-complete, flagged where approvals are pending | open |
| Nov 29 | Verified Group 4 content and question bank in production | open |
| Dec 1 | Release candidate, feature freeze | open |
| Dec 2 | Production testing release (Android, web, Desk) | open |
| Dec 3 | Flex and poster files to the printer | open |
| Dec 6 | Stall build frozen | open |
| Dec 9-13 | Stall A130, Hall A, CODISSIA | open |

## Bolts

States: `todo`, `doing`, `review`, `blocked`, `done`. Depends lists bolts that must merge first.

### Kural (orchestration)

| Bolt | Work | Depends | Reviewers | Due | State | Blocker |
| --- | --- | --- | --- | --- | --- | --- |
| BOLT-0024 | ADRs: Vercel serverless API, Supabase Queues + pg_cron jobs, Supabase Realtime, `focus` module, Flutter web app (amends Decision 2) | - | Founder | Nov 15 | doing | - |
| BOLT-0025 | Elaborate INT-003 (games, squads, money) and INT-004 (Desk, safety) into stories with acceptance criteria | - | Founder | Nov 16 | todo | - |

### Paalam (platform)

| Bolt | Work | Depends | Reviewers | Due | State | Blocker |
| --- | --- | --- | --- | --- | --- | --- |
| BOLT-0026 | Vercel projects (marketing, web app, Desk, API in `bom1`), Supabase staging + production, pooler URLs, CI deploy from green `main` | 0024 | Kaaval, Vizhi | Nov 18 | todo | Founder creates accounts and adds secrets |
| BOLT-0076 | Get CI green on `main`: gitleaks without the paid action, retire the Docker `infra` job, format generated `hm_api`, fix Dart codegen in `integration` | - | Kaaval, Vizhi | Nov 13 | doing | Blocks PR #4 and every later merge |
| BOLT-0027 | Move Docker files to `infra/legacy-docker/` with README; `pnpm dev` against staging Supabase | - | Vizhi | Nov 17 | todo | - |
| BOLT-0028 | Nightly `pg_dump` to Cloudflare R2; restore drill run and written up | 0026 | Kaaval, Vizhi | Nov 20 (drill passed by Nov 27) | todo | - |
| BOLT-0029 | pgmq + `pg_cron` + `pg_net` wiring and request signing for `/internal/jobs/*` | 0026 | Kaaval | Nov 20 | todo | - |
| BOLT-0030 | Signed APK in GitHub Actions, `dl.heymey.app` on R2, version manifest; Flutter web to `app.heymey.app`; Desk to `desk.heymey.app` | 0026 | Kaaval, Vizhi | Nov 24 | todo | Founder supplies keystore as a GitHub secret |
| BOLT-0114 | Stall ops: real QR codes, PWA icons, release-signing code path, k6 stall load test, live URL checker, stall-day runbook | - | Kaaval, Vizhi | Dec 1 | review | Founder creates keystore and sets 4 GitHub secrets (SIGNING.md); sticker-code Desk page not built |
| R24-DB | Clean database rebuild: `reset/00_drop_everything.sql`, ordered SQL 001-020 generated from the Prisma schema, Prisma migrations squashed to one baseline, slot 011 for r24/auth | - | Kaaval, Vizhi | Dec 5 | review | Founder runs the wipe and rebuild (staging first) after a fresh backup |

### Thoon (backend)

| Bolt | Work | Depends | Reviewers | Due | State | Blocker |
| --- | --- | --- | --- | --- | --- | --- |
| BOLT-0031 | NestJS on Vercel Functions (serverless adapter, stateless handlers, duration budget) | 0024 | Vizhi, Kaaval | Nov 18 | todo | - |
| BOLT-0032 | The 8 BullMQ processors become idempotent, chunked `/internal/jobs/*` endpoints | 0029, 0031 | Vizhi, Kaaval | Nov 20 | todo | - |
| BOLT-0033 | Postgres rate limits, idempotency and cache with TTL cleanup (Valkey removed) | 0031 | Vizhi, Kaaval | Nov 19 | todo | - |
| BOLT-0034 | Phase 2 carry-overs: nightly readiness snapshot, Pro readiness trend, `MOCK_NOT_SUBMITTED`, Exam Alert outbox, signed Pro-pack links, FCM push + delete token on logout, Brevo/Resend OTP | 0032 | Vizhi, Kaaval | Nov 25 | todo | - |
| BOLT-0035 | `analytics` module: consent-gated, personal data stripped | 0031 | Kaaval | Nov 26 | todo | - |
| BOLT-0036 | Sticker codes: issue a one-time code on first lit lamp, verify and burn from Desk | 0031 | Kaaval, Vizhi | Nov 24 | todo | - |
| BOLT-0104 | Guest mode (founder decision 2026-11-27): `POST /v1/auth/guest` (18+, 30-day session), guest to email upgrade via OTP verify, inactive-guest cleanup, "Try it now" + "Save your progress" in the app | - | Kaaval, Vizhi | Nov 28 | review | `dart/hm_api` needs regenerating with Docker |
| BOLT-0112 | Stall: expo challenge (`GET /v1/expo/challenge`, single-submit grading), one sticker code per user (challenge finished or first lit lamp), Desk "Sticker codes" check and redeem with audit. Covers BOLT-0036 | - | Kaaval, Vizhi | Nov 28 | review | - |

### Kalai (Flutter UI)

| Bolt | Work | Depends | Reviewers | Due | State | Blocker |
| --- | --- | --- | --- | --- | --- | --- |
| BOLT-0037 | Bento grid and motion patterns in `hm_design`: Rive/Lottie celebrations, shared Study Map -> topic transition, haptics, reduce-motion and Lite variants | - | Vizhi | Nov 20 | todo | - |
| BOLT-0038 | Harden learning screens; bento Today, Readiness, Profile; offline cache for Today, plan, meter; goldens at 200% text | 0037 | Vizhi | Nov 27 | todo | - |
| BOLT-0039 | Finish stubs: `current_affairs`, `library`, `support`, `wellbeing`, `staff_quick_actions` | 0037 | Vizhi | Nov 27 | todo | - |
| BOLT-0040 | Flutter web target, in-app "update available" prompt, "Collect your sticker" screen | 0030, 0036 | Vizhi, Kaaval | Nov 26 | todo | - |
| BOLT-0103 | Aspirant app builds for web: drift WASM storage, committed `apps/mobile/web/`, web-deploy without `flutter create` (part of 0040) | - | Vizhi | Nov 27 | review (PR #33) | - |
| BOLT-0110 | Bauhaus theme as the default (founder decision 2026-11-27): tokens, widgets, 32 hand-written SVGs with `HmArt`, bento Today/Study Map/Plan/Readiness/Profile, lesson reader, practice feedback motion, Beta chip | 0037 | Vizhi | Nov 28 | review | Goldens need regenerating on Linux CI |
| BOLT-0111 | Story onboarding "The Lamplighter", Expo Challenge (`/expo`) with timer, lamp finale and "Collect your sticker", beta line (part of 0040) | Thoon expo API | Vizhi | Nov 28 | review | API built in parallel by Thoon |
| R21-10 | Release 2.1 item 10: Focus blocking with real app icons and categories (Social, Games, Video, Shopping, Chat, Other); `DistractingApp` list with `GET /v1/focus/distracting-apps`, Desk "Distracting apps" editor (audited), Android icons and categories over the focus channel | - | Vizhi, Kaaval | Dec 1 | review (r21/focus) | Linux goldens generated in Docker; confirm on CI |
| R22-01 | App guidance: How HeyMey works guided flow (re-openable in Settings > Help), coach marks for Plan, Create and Profile, progressive disclosure on Today and My Plan, no dead ends on Alerts and Readiness | - | Vizhi | Dec 1 | review (r22/app-guidance) | Server-side "seen" flag needs a contract field; Linux goldens generated in Docker |
| R24-UI | One premium component set for the app and Desk (HmButton, HmTextField, HmListTile, HmPanel, HmDialog, showHmSheet, HmDataTable, HmSpinner, HmStatusChip); rich dark palette shared with Desk; screens migrated off raw SnackBar/AlertDialog/sheets/spinners and literal radii/paddings. Also fixes the graphify skill on Windows (`pnpm graph`) | - | Vizhi | Dec 2 | review (r24/ui) | Goldens regenerated on Linux via goldens/r24-ui |

### Vilaiyattu (games)

| Bolt | Work | Depends | Reviewers | Due | State | Blocker |
| --- | --- | --- | --- | --- | --- | --- |
| BOLT-0041 | Game engine and Supabase Realtime spike: Flame scene, Postgres state, broadcast channel, reconnect | 0024 | Kanakku, Kaaval, Vizhi | Nov 19 | todo | - |
| BOLT-0042 | Daily Spin + Lucky Slot with server odds table, odds button and rules card | 0041, 0046 | Kanakku, Kaaval, Vizhi | Nov 26 | todo | Founder approves odds and prizes |
| BOLT-0043 | Confidence Duel + Clue Poker | 0041 | Kanakku, Kaaval, Vizhi | Nov 27 | todo | - |
| BOLT-0044 | Squad Battles (with Koottam) | 0041, 0049 | Kanakku, Kaaval, Vizhi | Nov 27 | todo | - |
| BOLT-0115 | Daily Spin (server CSPRNG, published odds) + solo Confidence Duel (calibration scoring, daily Points cap), `/v1/games/rules`, marketing `/rules` games section, Play hub (Flutter) | 0113 | Kanakku, Kaaval, Vizhi | Nov 28 | review | Founder approves prize table, odds and duel Points cap |

### Kanakku (economy and billing)

| Bolt | Work | Depends | Reviewers | Due | State | Blocker |
| --- | --- | --- | --- | --- | --- | --- |
| R24-RZP | Razorpay end to end and live readiness: per-mode plan ids (`RAZORPAY_PLAN_IDS`, `test:`/`live:` stored plans), reuse of an unpaid subscription after a closed checkout, HTTP integration test on real Postgres, `tools/razorpay-e2e.mjs`, `docs/RAZORPAY_LIVE.md` | - | Kaaval, Founder | Dec 2 | review (r24/razorpay) | Founder: KYC, live keys, Vercel Pro, BILLING_LIVE switch (no GSTIN needed, 2026-12-02) |
| R24-RCPT | Receipts not GST invoices (no GSTIN; Udyam line, payment method, period, email copy, refund receipt); self-serve refunds (first Pro within 7 days under 3 full mocks, unspent Sparks within 7 days; Pro ends, auto-renew stops); duplicate payments refunded automatically; partial and goodwill refunds keep Pro; prices net of Razorpay fees (`docs/PRICING.md`), 1-month Pro default; `/refunds` page; SQL 021 | R24-RZP | Kaaval, Founder | Dec 2 | review (r24/receipts) | Founder: approve the price table and refund copy; run 021 on staging |
| R24-PDF | In-app PDF reader for official and written papers: pdfrx (MIT) page view, hiding bottom toolbar, contents or page thumbnails, light/sepia/dark tint and in-app brightness, page progress with resume, zoom/fit/one-page layout, highlights, per-paper notebook with share, word look-up (HeyMey glossary first). Notes stay on the device | - | Vizhi | Dec 2 | review (r24/pdf-reader) | Goldens via goldens/r24-pdf-reader |
| BOLT-0045 | Ledger design and ADR (double-entry Sparks, Points, XP) | - | Kaaval, Founder | Nov 18 | todo | - |
| BOLT-0046 | Economy: Sparks, Points, XP, Trophies, Match chips, daily check-in, cosmetics, Season Pass | 0045 | Kaaval, Founder | Nov 25 | todo | - |
| BOLT-0047 | Billing: Razorpay test mode, Play Billing, entitlements, restore, spending limits, paywalls with "Not now", `billing.live=false` | 0045 | Kaaval, Founder | Nov 27 | todo | Founder sets prices |
| BOLT-0048 | Firewall audit across economy, billing and games | 0042-0047 | Kaaval | Dec 1 | todo | - |
| BOLT-0113 | Phase B gamification part 1: XP and levels from learning events, Points, daily check-in, trophies, opt-in weekly leaderboard (API + Flutter) | - | Kaaval, Founder | Nov 28 | in review | Founder confirms XP amounts and trophy list |
| BOLT-R22-PRICING | One-screen Pro paywall (3 plan cards, auto-renew switch), Sparks shelf, premium OTP email (HTML + text), Razorpay checkout audit, Pro entitlement for any user (agent/kanakku r22/pricing-otp) | - | Kaaval, Founder | Dec 2 | review | Founder confirms copy and the Pro feature list |

### Koottam (social)

| Bolt | Work | Depends | Reviewers | Due | State | Blocker |
| --- | --- | --- | --- | --- | --- | --- |
| BOLT-0049 | Squads data model, squads, chat with moderation hooks, Help Requests | 0031 | Kaaval, Vizhi | Nov 25 | todo | - |
| BOLT-0050 | Study Rooms (`focus` module): server-timed rooms, hours boards, nudges, privacy toggles; cam study rooms (WebRTC mesh) and calendar feed (ADR 0016) | 0024 | Kaaval, Vizhi | Nov 27 | review (agent/p9-rooms, not pushed) | ADR 0016 founder review; TURN decision |

### Arivu (AI)

| Bolt | Work | Depends | Reviewers | Due | State | Blocker |
| --- | --- | --- | --- | --- | --- | --- |
| BOLT-0051 | AI gateway: budgets, fallbacks, redaction, cost log | - | Kaaval | Nov 20 | todo | - |
| BOLT-0052 | AI doubt help with safety filters and limits | 0051 | Kaaval | Nov 27 | todo | - |

### Medai (Desk)

| Bolt | Work | Depends | Reviewers | Due | State | Blocker |
| --- | --- | --- | --- | --- | --- | --- |
| BOLT-0053 | Desk shell and roles on `desk.heymey.app`, TOTP, audit log | - | Kaaval, Vizhi | Nov 20 | todo | - |
| BOLT-0054 | Desk screens: Support, Moderation, Review, Ops, Admin, Institution, Creator Studio, Partner, Exam Alert approval, content and watcher queues | 0053 | Kaaval, Vizhi | Nov 25 | todo | - |
| BOLT-0055 | Backend modules: `support`, `moderation`, `liveops`, `institutions`, `marketplace` | 0031 | Kaaval, Vizhi | Nov 26 | todo | - |
| BOLT-0056 | Sticker-code check page | 0036, 0053 | Kaaval | Dec 1 | todo | - |

### Thedal (research)

| Bolt | Work | Depends | Reviewers | Due | State | Blocker |
| --- | --- | --- | --- | --- | --- | --- |
| BOLT-0057 | `content/sources.md`, robots.txt checks, TNPSC scrapers (notifications, syllabi, schemes, past papers, answer keys) | - | Thirutham | Nov 19 | todo | - |
| BOLT-0058 | Group 4 papers and keys collected; eligibility rules and patterns from official notifications with URL and date | 0057 | Thirutham | Nov 25 | todo | - |
| BOLT-0059 | Daily official-page watcher sending changes to the Desk queue | 0032, 0054 | Thirutham, Kaaval | Nov 27 | todo | - |
| BOLT-0060 | Group 2/2A collection | 0058 | Thirutham | Dec 1 | todo | - |
| R30-OPS | Ops content coverage, official syllabus r30 (049-051), papers page watcher, Desk bulk publish with undo | - | Thirutham | Dec 4 | in PR (feat/r30-ops) | Unreachable sources in content/syllabus/MISSING.md |

### Ezhuthu (content)

| Bolt | Work | Depends | Reviewers | Due | State | Blocker |
| --- | --- | --- | --- | --- | --- | --- |
| BOLT-0061 | Group 4 original lessons, explanations and questions, all units | 0057 | Thirutham | Nov 26 | todo | - |
| BOLT-0062 | Glossary, Final Stretch checklist, Expo Challenge sets | 0061 | Thirutham | Dec 1 | todo | - |

### Thirutham (verification)

| Bolt | Work | Depends | Reviewers | Due | State | Blocker |
| --- | --- | --- | --- | --- | --- | --- |
| BOLT-0063 | Source fields in the content schema, `content:validate` rules, review process | - | Founder | Nov 18 | todo | - |
| BOLT-0064 | Verify Group 4; seed staging by Nov 27, production by Nov 29 after a fresh backup | 0058, 0061, 0063, 0028 | Founder spot-check | Nov 29 | todo | Lawyer answer on reproducing TNPSC papers |
| BOLT-0065 | Correction Log and "Report a mistake" flow | 0054 | Kaaval | Nov 27 | todo | - |

### Vizhi (QA)

| Bolt | Work | Depends | Reviewers | Due | State | Blocker |
| --- | --- | --- | --- | --- | --- | --- |
| BOLT-0066 | Test plan; integration suites on staging Supabase (replacing Testcontainers + Valkey) | 0026 | Kural | Nov 20 | todo | - |
| BOLT-0067 | Patrol E2E (Android, web) and k6 against staging | 0066 | Kural | Nov 27 | todo | - |
| BOLT-0068 | Release smoke tests Dec 1-2; stall build on budget phones by Dec 6 | 0067 | Kural | Dec 6 | todo | - |

### Kaaval (security and compliance)

| Bolt | Work | Depends | Reviewers | Due | State | Blocker |
| --- | --- | --- | --- | --- | --- | --- |
| BOLT-0069 | Drafts: Privacy, Terms, Refunds, Community Guidelines, Game Rules & Odds; processor list; under-18 gate spec | - | Founder, lawyer | Nov 20 | todo | - |
| BOLT-0070 | Security audits on every risky bolt (rolling) | - | Founder | Nov 27 | doing | - |
| BOLT-0071 | Compliance sign-off for the release candidate | 0070 | Founder | Dec 1 | todo | - |

### Murasu (marketing and stall)

| Bolt | Work | Depends | Reviewers | Due | State | Blocker |
| --- | --- | --- | --- | --- | --- | --- |
| BOLT-0072 | Honesty fix: remove invented testimonials, counts and the "content is live" claim; fix FAQ | - | Kaaval | Nov 17 | todo | - |
| BOLT-0073 | `/try` device routing with 3-step install guide, `/waitlist` (under 18), legal pages live | 0069, 0030 | Kaaval, Kalai | Nov 26 | todo | - |
| BOLT-0074 | Flex banner and A3/A4 Group 4 syllabus-checklist poster, print-ready, with tagged QR codes | 0058 | Kaaval, Kalai | Dec 3 | todo | Founder confirms printer specs |
| BOLT-0075 | Sticker art, demo video, stall kit | 0040 | Kaaval, Kalai | Dec 6 | todo | - |

- 2026-12-03, feat/mock-builder: automatic mock builder (SQL 025, job build-mocks, Desk Mock tests, Exam Hall empty state). Founder: run 025 on staging, then production.
