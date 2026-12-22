/**
 * Plan limit for AI doubt help, the one source of truth: Free 3 a month, Pro 30 a day (IST calendar). The `ai` module
 * enforces it, billing shows it to the learner, and the Desk setting defaults come from it.
 */
export const AI_DOUBT_PLAN_LIMITS = { freePerMonth: 3, proPerDay: 30 } as const;
