/** Thrown when every model in the route failed or the budget is exhausted. Callers degrade gracefully (AI_BUSY). */
export class AiUnavailableError extends Error {
  constructor(readonly reason: "all_models_failed" | "budget_exhausted" | "user_limit" | "not_configured" | "circuit_open") {
    super(reason);
    this.name = "AiUnavailableError";
  }
}

export type BudgetScope = "user" | "global";
export type BudgetPeriod = "day" | "month";

/** A spending cap would be crossed. The API maps this to a limit message, not AI_BUSY. */
export class AiBudgetExceededError extends Error {
  constructor(
    readonly scope: BudgetScope,
    readonly period: BudgetPeriod,
    readonly unit: "tokens" | "cost" = "tokens",
  ) {
    super(`budget_exceeded:${scope}:${period}:${unit}`);
    this.name = "AiBudgetExceededError";
  }
}

/** The caller is temporarily blocked for abusive request patterns. `retryAfterMs` is the cool-down left. */
export class AiAbuseBlockedError extends Error {
  constructor(
    readonly signal: string,
    readonly retryAfterMs: number,
  ) {
    super(`abuse_blocked:${signal}`);
    this.name = "AiAbuseBlockedError";
  }
}

/** The request is larger than the hard input cap even after trimming. */
export class AiInputTooLargeError extends Error {
  constructor(
    readonly reason: "too_large" | "message_too_long" | "no_user_turn",
    readonly limit: number,
  ) {
    super(`input_too_large:${reason}`);
    this.name = "AiInputTooLargeError";
  }
}

/** Strip obvious personal data before anything leaves the server. Extended in the AI bolt. */
export function redact(text: string): string {
  return text
    .replace(/[\w.+-]+@[\w-]+\.[\w.-]+/g, "[email]")
    .replace(/(?:\+91[\s-]?)?[6-9]\d{9}\b/g, "[phone]");
}
