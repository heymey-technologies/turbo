/**
 * AI gateway (blueprint §20.4). Design contract only; the implementation is built in the week-3 bolt.
 *
 * - One OpenRouter key, server-side only. Never shipped in the app.
 * - Per-task model lists live in the database (AiModelRoute, owned by the `ai` module) so they change
 *   without a release. Each call sends OpenRouter's `models: [primary, ...fallbacks]`.
 * - Provider preferences: providers that do not retain or train on our data.
 * - No names, emails, phone numbers or other personal data ever reach a model (`redact` runs first).
 * - Shared outputs (explanations) are generated ONCE per question and cached, never per user.
 * - Monthly budget cap with alerts at 50% / 80% / 100%.
 * - AI never publishes on its own: content needs a cited source + a verifier on a DIFFERENT model family + human checks.
 */

export * from "./contract.js";
export {
  AiAbuseBlockedError,
  AiBudgetExceededError,
  AiInputTooLargeError,
  AiUnavailableError,
  redact,
  type BudgetPeriod,
  type BudgetScope,
} from "./errors.js";

export * from "./clean-text.js";
export * from "./openrouter.js";
export * from "./openrouter-provider.js";
export * from "./guard/index.js";
export * from "./agent-guard.js";
