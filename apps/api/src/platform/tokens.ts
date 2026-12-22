/**
 * Dependency-injection tokens for the composition root. Infrastructure singletons are provided by
 * InfraModule; each `<module>.http-module.ts` provides its module's API object under its token so other
 * http modules can receive it (only if that module declares the dependency in module.json).
 */
export const ENV = Symbol("ENV");
export const PRISMA = Symbol("PRISMA");
export const CLOCK = Symbol("CLOCK");
export const RATE_LIMITER = Symbol("RATE_LIMITER");
export const IDEMPOTENCY_STORE = Symbol("IDEMPOTENCY_STORE");
export const JOB_QUEUE = Symbol("JOB_QUEUE");

/** Provided by AuthHttpModule: turns a bearer token into an AuthContext (or null). */
export const ACCESS_TOKEN_VERIFIER = Symbol("ACCESS_TOKEN_VERIFIER");

export const AUDIT_API = Symbol("AUDIT_API");
export const USERS_API = Symbol("USERS_API");
export const ROLES_API = Symbol("ROLES_API");
export const AUTH_API = Symbol("AUTH_API");
export const EXAMS_API = Symbol("EXAMS_API");
export const SYLLABUS_API = Symbol("SYLLABUS_API");
export const CONTENT_API = Symbol("CONTENT_API");
export const REVIEW_API = Symbol("REVIEW_API"); // BOLT-0126
export const STUDIO_API = Symbol("STUDIO_API"); // BOLT-0127
export const PAPERS_API = Symbol("PAPERS_API"); // BOLT-0136
export const PAPER_QUESTIONS_API = Symbol("PAPER_QUESTIONS_API"); // r21 bolt D
export const PAPER_PIPELINE_API = Symbol("PAPER_PIPELINE_API"); // r22: Desk sources and review facts
export const PAPER_HOSTS = Symbol("PAPER_HOSTS"); // r22: allowlist from the PaperSource table
export const SUPPORT_API = Symbol("SUPPORT_API"); // BOLT-0128
export const USER_DIRECTORY_API = Symbol("USER_DIRECTORY_API"); // Desk Users
export const MODERATION_API = Symbol("MODERATION_API"); // BOLT-0129
export const SQUADS_API = Symbol("SQUADS_API"); // BOLT-0133
export const DIRECT_MESSAGES_API = Symbol("DIRECT_MESSAGES_API"); // r29 one-to-one messages
export const CHAT_API = Symbol("CHAT_API"); // r30 WhatsApp-style squad chat
export const FOCUS_API = Symbol("FOCUS_API"); // BOLT-0134
export const ROOMS_API = Symbol("ROOMS_API"); // ADR 0016 cam study rooms
export const CALENDAR_FEED_API = Symbol("CALENDAR_FEED_API"); // ADR 0016 calendar subscription feed
export const DISTRACTING_APPS_API = Symbol("DISTRACTING_APPS_API"); // Focus blocking app categories (CLAUDE.md 10a, item 10)
export const OPS_DESK_API = Symbol("OPS_DESK_API"); // BOLT-0130
export const LIVEOPS_API = Symbol("LIVEOPS_API"); // BOLT-0130
export const AUDIT_READER = Symbol("AUDIT_READER"); // BOLT-0130
export const EMAIL_USAGE = Symbol("EMAIL_USAGE"); // Desk Email and OTP usage (ADMIN)
export const NOTIFICATIONS_API = Symbol("NOTIFICATIONS_API"); // BOLT-0014
export const EXAM_ALERTS_API = Symbol("EXAM_ALERTS_API"); // BOLT-0014
export const EXAM_HALL_API = Symbol("EXAM_HALL_API"); // BOLT-0011
export const EXAM_CATALOGUE_API = Symbol("EXAM_CATALOGUE_API"); // BOLT-0011
export const MASTERY_API = Symbol("MASTERY_API"); // BOLT-0009
export const READINESS_API = Symbol("READINESS_API"); // BOLT-0013
export const PRACTICE_API = Symbol("PRACTICE_API"); // BOLT-0010
export const LIMITS_API = Symbol("LIMITS_API"); // R31 Free vs Pro limits
export const PRACTICE_CONTENT_API = Symbol("PRACTICE_CONTENT_API"); // BOLT-0010 (content: practice questions, PYQ, reports, packs)
export const ENTITLEMENTS = Symbol("ENTITLEMENTS"); // BOLT-0010 (billing Phase 2 stub: everyone Free)
export const PLAN_API = Symbol("PLAN_API"); // BOLT-0012
export const EXPO_API = Symbol("EXPO_API"); // BOLT-0112 (stall: expo challenge + sticker codes)
export const ECONOMY_API = Symbol("ECONOMY_API"); // BOLT-0113
export const GAMES_API = Symbol("GAMES_API"); // BOLT-0115
export const BILLING_API = Symbol("BILLING_API"); // plan v2 Phase 1 (Razorpay)
export const FEED_API = Symbol("FEED_API"); // plan v2 Phase 2
export const BADGES_API = Symbol("BADGES_API"); // release 2.1 app shell badges
export const REFERRALS_API = Symbol("REFERRALS_API"); // plan v2 Phase 4
export const INSTITUTIONS_API = Symbol("INSTITUTIONS_API"); // plan v2 Phase 8
export const GUARDIAN_API = Symbol("GUARDIAN_API"); // plan v2 Phase 7
export const GUARDIAN_GRANTS = Symbol("GUARDIAN_GRANTS"); // plan v2 Phase 7: the two calls auth needs
export const TRACKS_DESK_API = Symbol("TRACKS_DESK_API"); // plan v2 Phase 3
export const CHALLENGES_API = Symbol("CHALLENGES_API"); // r22 seasonal challenges (liveops)
export const FINANCE_DESK_API = Symbol("FINANCE_DESK_API"); // r22 Desk Finance (billing)
export const ONBOARDING_API = Symbol("ONBOARDING_API"); // r22 institution onboarding (institutions)
export const EXPO_BANK_API = Symbol("EXPO_BANK_API"); // release 2.1: Desk Expo Challenge question bank (content)
export const SYLLABUS_DESK_API = Symbol("SYLLABUS_DESK_API"); // r21 bolt B
export const QUESTION_ADMIN_API = Symbol("QUESTION_ADMIN_API"); // r22: Desk question catalogue and bulk actions
export const DESK_INBOX_API = Symbol("DESK_INBOX_API"); // r22: Desk notices and tours (liveops)
export const FLAG_READER = Symbol("FLAG_READER"); // r22: feature flags and emergency switches read by the platform guard
export const SETTINGS = Symbol("SETTINGS"); // plan v2: runtime settings reader (liveops), SettingsPort for every module
export const OTP_MAINTENANCE = Symbol("OTP_MAINTENANCE"); // plan v2: cleanup job
export const WEBHOOK_EVENTS = Symbol("WEBHOOK_EVENTS"); // handled Razorpay event ids (replay protection)
export const COSMETICS_API = Symbol("COSMETICS_API"); // Avatars, skins, frames, themes and the Sparks reports for Desk
export const ENGAGEMENT_API = Symbol("ENGAGEMENT_API"); // r23: nudge planner, next action, milestones
export const ANALYTICS_API = Symbol("ANALYTICS_API"); // r23: first-party analytics (consent-gated, adults only)
export const AI_API = Symbol("AI_API"); // AI guard layer, doubt help and the Desk usage card
