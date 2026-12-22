import { type ArgumentsHost, Catch, type ExceptionFilter, HttpException, Logger } from "@nestjs/common";
import type { FastifyReply, FastifyRequest } from "fastify";
import { ERROR_CODES, type ErrorCode, type ErrorEnvelope } from "@heymey/contracts";
import { DomainError } from "@heymey/domain/shared";

const STATUS: Partial<Record<ErrorCode, number>> = {
  VALIDATION_FAILED: 400,
  IDEMPOTENCY_KEY_REQUIRED: 400,
  IDEMPOTENCY_KEY_REUSED: 422,
  IDEMPOTENCY_IN_PROGRESS: 409,
  IDEMPOTENT_RESPONSE_UNAVAILABLE: 409,
  TOTP_LOCKED: 429,
  TOTP_INVALID: 400,
  // r24 sign-in
  INVALID_CREDENTIALS: 400,
  PASSWORD_LOGIN_REQUIRED: 409,
  PASSWORD_ALREADY_SET: 409,
  PASSKEY_INVALID: 400,
  PASSKEY_CHALLENGE_EXPIRED: 400,
  GOOGLE_TOKEN_INVALID: 400,
  GOOGLE_EMAIL_NOT_VERIFIED: 403,
  SIGN_IN_METHOD_UNAVAILABLE: 409,
  EMAIL_QUOTA_EXHAUSTED: 409,
  CHALLENGE_REQUIRED: 403,
  DEVICE_IN_USE: 409,
  MAIN_EXAM_REQUIRED: 409,
  UNAUTHENTICATED: 401,
  SESSION_REVOKED: 401,
  CHALLENGE_EXPIRED: 401,
  DESK_2FA_REQUIRED: 401,
  FORBIDDEN: 403,
  DESK_NOT_ALLOWED: 403,
  FIREWALL_VIOLATION: 403,
  GUEST_NOT_ALLOWED: 403,
  NOT_FOUND: 404,
  EXAM_NOT_FOUND: 404,
  // BOLT-0009 (mastery)
  TOPIC_NOT_FOUND: 404,
  CHECK_NOT_AVAILABLE: 409,
  TOPIC_LOCKED: 409,
  CHECK_ALREADY_SUBMITTED: 409,
  CHECK_EXPIRED: 409,
  GOLD_DAILY_LIMIT: 429,
  CHEST_LOCKED: 409,
  // BOLT-0112 stall
  EXPO_CHALLENGE_NOT_FOUND: 404,
  EXPO_CHALLENGE_EXPIRED: 409,
  EXPO_CHALLENGE_ALREADY_SUBMITTED: 409,
  EXPO_CHALLENGE_UNAVAILABLE: 503,
  EXPO_CHALLENGE_NOT_PASSED: 409,
  STICKER_CODE_NOT_FOUND: 404,
  STICKER_CODE_ALREADY_REDEEMED: 409,
  // BOLT-0123 staff roles
  ROLE_NOT_ALLOWED: 422,
  USER_NOT_FOUND: 404,
  LAST_ADMIN: 409,
  SYNC_ACTION_TOO_OLD: 422,
  LESSON_NOT_FOUND: 404,
  UNDER_18: 422,
  CONSENT_REQUIRED: 422,
  APP_UPDATE_REQUIRED: 426,
  RATE_LIMITED: 429,
  OTP_LOCKED: 429,
  PRACTICE_DAILY_LIMIT: 429,
  LIMIT_REACHED: 429,
  AI_LIMIT_REACHED: 429,
  AI_SLOW_DOWN: 429,
  AI_TOO_LARGE: 422,
  RANKED_DAILY_CAP: 429,
  // BOLT-0014: Exam Alerts webhook + Desk review (U-exams logical design, failure modes)
  WEBHOOK_UNAUTHORIZED: 401,
  WEBHOOK_REPLAYED: 409,
  EXAM_CHANGE_ALREADY_REVIEWED: 409,
  // BOLT-0126 Review Desk
  ALREADY_REVIEWED: 409,
  REVIEW_NOTE_REQUIRED: 422,
  REVIEW_SOURCE_MISSING: 422,
  // BOLT-0130 Ops and Admin
  ALERT_SOURCE_NOT_OFFICIAL: 422,
  SAME_PERSON_APPROVAL: 409,
  FLAG_LOCKED: 403,
  PRICE_CONFIRMATION_REQUIRED: 400,
  // BOLT-0136 Past papers
  PAPERS_SERVICE_NOT_SET_UP: 503,
  PAYMENTS_NOT_SET_UP: 503,
  POST_NOT_FOUND: 404,
  BOOST_OFF: 403,
  BOOST_NOT_ALLOWED: 403,
  BOOST_ALREADY_LIVE: 409,
  POST_NOT_EDITABLE: 422,
  REFERRAL_CODE_NOT_FOUND: 404,
  REFERRAL_ALREADY_CLAIMED: 409,
  REFERRAL_OWN_CODE: 409,
  REFERRAL_CLAIM_CLOSED: 409,
  REFERRAL_MUTUAL: 409,
  INSTITUTION_NOT_FOUND: 404,
  INSTITUTION_SUSPENDED: 409,
  INSTITUTE_CODE_INVALID: 404,
  INSTITUTE_ALREADY_JOINED: 409,
  INSTITUTE_CONSENT_REQUIRED: 400,
  INSTITUTE_NOTICE_CHANGED: 409,
  INSTITUTE_NO_SEATS: 409,
  INSTITUTE_NOT_JOINED: 404,
  SEAT_PLAN_INVALID: 400,
  SUBSCRIPTION_EXISTS: 409,
  FEED_RESTRICTED: 403,
  IMAGE_UPLOADS_DISABLED: 503,
  IMAGE_UPLOAD_INVALID: 422,
  MINOR_RESTRICTED: 403,
  PROFILE_REQUIRED: 403,
  ACCOUNT_PAUSED: 403,
  UNDER_13: 422,
  NOT_A_MINOR: 422,
  GUARDIAN_CODE_INVALID: 422,
  GUARDIAN_CODE_LOCKED: 429,
  GUARDIAN_REQUEST_EXPIRED: 410,
  GUARDIAN_PAIRING_INVALID: 422,
  GUARDIAN_SAME_PERSON: 422,
  GUARDIAN_NOT_ADULT: 403,
  GUARDIAN_LINK_NOT_FOUND: 404,
  GUARDIAN_NOTICE_OUTDATED: 409,
  GUEST_CANNOT_PAY: 403,
  PAYMENT_SIGNATURE_INVALID: 400,
  ORDER_NOT_FOUND: 404,
  PAYMENT_GATEWAY_ERROR: 502,
  NOT_ENOUGH_SPARKS: 409,
  NOT_ENOUGH_POINTS: 409,
  NOT_FOR_SALE: 409,
  COSMETIC_NOT_FOUND: 404,
  NOT_OWNED: 409,
  KIND_CHANGE_REFUSED: 409,
  ARTWORK_UPLOADS_DISABLED: 503,
  PAPERS_SERVICE_UNAVAILABLE: 503,
  // BOLT-0133 Squads, BOLT-0134 Focus
  SQUAD_NOT_FOUND: 404,
  SQUAD_NOT_MEMBER: 403,
  SQUAD_FULL: 409,
  SQUAD_LIMIT: 409,
  SQUAD_INVITE_ONLY: 403,
  JOIN_REQUEST_DECLINED: 403,
  SQUAD_MESSAGE_BLOCKED: 422,
  SQUAD_RESTRICTED: 403,
  NUDGE_TOO_SOON: 429,
  CHAT_NOT_ADMIN: 403,
  CHAT_DELETE_EXPIRED: 403,
  DM_NOT_ALLOWED: 403,
  FOCUS_NOT_RUNNING: 409,
  // ADR 0016 cam study rooms, calendar feed
  ROOM_NOT_FOUND: 404,
  ROOM_FULL: 409,
  ROOM_CLOSED: 409,
  ROOM_NOT_IN: 403,
  ROOM_INVITE_ONLY: 403,
  ROOM_NOT_OWNER: 403,
  ROOM_REMOVED: 403,
  ROOM_SIGNAL_TOO_LARGE: 413,
  ROOM_SIGNAL_RATE: 429,
  CALENDAR_FEED_NOT_FOUND: 404,
  ESSENTIAL_APP: 409,
  // BOLT-0129 Moderation
  CASE_NOT_FOUND: 404,
  CASE_ALREADY_DECIDED: 409,
  MODERATION_REASON_REQUIRED: 422,
  APPEAL_EXISTS: 409,
  APPEAL_SAME_MODERATOR: 409,
  // BOLT-0128 Support
  TICKET_NOT_FOUND: 404,
  // BOLT-0127 Studio
  STUDIO_INVALID: 422,
  STUDIO_NOT_DRAFT: 409,
  // BOLT-0011 exam-hall
  MOCK_NOT_FOUND: 404,
  MOCK_NOT_OPEN: 409,
  MOCK_CLOSED: 409,
  MOCK_NOT_READY: 409,
  MOCK_MONTHLY_LIMIT: 409,
  MOCK_FREE_LIMIT: 409,
  MOCK_DEADLINE_PASSED: 409,
  MOCK_ALREADY_SUBMITTED: 409,
  PAPER_TYPE_NOT_SUPPORTED: 409,
  RANK_NOT_READY: 409,
  REPORT_NOT_FOUND: 404,
  // BOLT-0013 readiness (REPORT_NOT_FOUND above is shared with exam-hall: Sunday report of another user = 404)
  PRO_REQUIRED: 403,
  // BOLT-0010 practice + content (U-practice logical design "Contract")
  PRACTICE_SESSION_CLOSED: 409,
  QUESTION_NOT_FOUND: 404,
  // BOLT-0012 plan (U-plan logical design, failure modes: no plan -> 404)
  PLAN_NOT_FOUND: 404,
  // BOLT-0115 games
  GAMES_SLEEPING: 409,
  DUEL_NOT_FOUND: 404,
  DUEL_ALREADY_SUBMITTED: 409,
  DUEL_NO_QUESTIONS: 409,
  DASH_NOT_ENOUGH_QUESTIONS: 409,
  DASH_ALREADY_PLAYED: 409,
  DASH_RUN_NOT_FOUND: 404,
  DASH_COURSE_CHANGED: 409,
  DASH_PRACTICE_LOCKED: 409,
  INTERNAL_ERROR: 500,
  FEATURE_PAUSED: 503,
  AI_BUSY: 503,
  PAPER_QUESTION_DECIDED: 409,
  PAPER_SOURCE_DISABLED: 409,
  PAPER_NOT_READY: 409,
  PAPER_REVIEW_NOT_CONFIRMED: 409,
  MEDIA_UPLOADS_DISABLED: 503,
  // r21 bolt B: Desk syllabus editor
  SUBJECT_NOT_FOUND: 404,
  SUBJECT_CODE_TAKEN: 409,
  TOPIC_CODE_TAKEN: 409,
  AI_DRAFTS_OFF: 409,
  // r22 Desk operations
  SELF_LOCKOUT: 409,
  SELF_ROLE_EDIT: 409,
  REASON_REQUIRED: 422,
  DESK_REAUTH_REQUIRED: 403,
  PERMISSION_INVALID: 422,
  PAYMENT_NOT_FOUND: 404,
  REFUND_NOT_ALLOWED: 409,
  REFUND_FAILED: 502,
  INVITE_INVALID: 404,
  INVITE_EXPIRED: 410,
  INVITE_EMAIL_MISMATCH: 403,
  INVITE_ALREADY_USED: 409,
  CHALLENGE_NOT_FOUND: 404,
  CHALLENGE_NOT_READY: 409,
  CHALLENGE_PREFIX_TAKEN: 409,
  CHALLENGE_LOCKED: 409,
};

/** Every error leaves the API in the one envelope format (blueprint §37). Unknown errors never leak details. */
@Catch()
export class DomainErrorFilter implements ExceptionFilter {
  private readonly log = new Logger("errors");

  catch(exception: unknown, host: ArgumentsHost): void {
    const reply = host.switchToHttp().getResponse<FastifyReply>();
    const req = host.switchToHttp().getRequest<FastifyRequest>();

    let code: ErrorCode;
    let status: number;
    let details: Record<string, unknown> | undefined;

    if (exception instanceof DomainError) {
      code = exception.code;
      status = STATUS[code] ?? 400;
      details = exception.details;
    } else if (exception instanceof HttpException) {
      status = exception.getStatus();
      code = status === 404 ? "NOT_FOUND" : status === 401 ? "UNAUTHENTICATED" : status === 403 ? "FORBIDDEN" : status === 429 ? "RATE_LIMITED" : status >= 500 ? "INTERNAL_ERROR" : "VALIDATION_FAILED";
    } else if (isFastifyClientError(exception)) {
      // Malformed JSON, wrong content type, body too large...
      status = exception.statusCode;
      code = "VALIDATION_FAILED";
    } else {
      // Database errors can echo values (emails, codes): redact before logging (SEC-L5).
      const raw = exception instanceof Error ? (exception.stack ?? exception.message) : String(exception);
      this.log.error({ requestId: req.id, err: redactForLog(raw) });
      status = 500;
      code = "INTERNAL_ERROR";
      details = { requestId: String(req.id) };
      // Staging triage only: API_DEBUG_ERRORS=1 adds a scrubbed one-line reason. Never enable it in production.
      if (process.env.API_DEBUG_ERRORS === "1") {
        details.reason = redactForLog(raw).replace(/[a-z]+:\/\/\S+/gi, "<url>").split("\n").map((l) => l.trim()).filter(Boolean).slice(0, 8).join(" | ").slice(0, 700);
      }
    }

    if ((code === "RATE_LIMITED" || code === "AI_SLOW_DOWN" || code === "AI_LIMIT_REACHED" || code === "AI_BUSY") && typeof details?.retryAfterSeconds === "number") {
      void reply.header("Retry-After", String(details.retryAfterSeconds));
    }
    const body: ErrorEnvelope = { error: { code, message: ERROR_CODES[code], ...(details ? { details } : {}) } };
    void reply.status(status).send(body);
  }
}

/** Strips emails and 6-digit codes from text that may end up in logs. */
export function redactForLog(text: string): string {
  return text.replace(/[\w.+-]+@[\w-]+(\.[\w-]+)+/g, "[email]").replace(/\b\d{6}\b/g, "[code]");
}

function isFastifyClientError(e: unknown): e is { statusCode: number } {
  const s = (e as { statusCode?: unknown })?.statusCode;
  return typeof s === "number" && s >= 400 && s < 500;
}
