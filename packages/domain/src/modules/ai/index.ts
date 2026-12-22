/**
 * Public API of the `ai` module. AI tasks, model routes, usage and budgets (via @heymey/ai-gateway).
 * Export use cases and types only. Never export repositories or Prisma models.
 */
export const AiModule = { name: "ai" } as const;

export {
  DEFAULT_DOUBT_LIMITS,
  SAFE_BUDGET_DEFAULTS,
  aiErrorToDomainError,
  aiSubjectId,
  describeCounterKey,
  doubtAllowance,
  doubtCounterKey,
  summariseBudgetAlerts,
  safeBudgetLimits,
  secondsUntilAllowanceResets,
} from "./domain/rules.js";
export type { Allowance, BudgetAlertFlag, CounterKeyInfo, DoubtLimits } from "./domain/rules.js";
export { createDoubtService } from "./application/doubt-service.js";
export type { DoubtAllowanceView, DoubtAnswer, DoubtDeps, DoubtService } from "./application/doubt-service.js";
export { createAiModule } from "./infrastructure/create-ai-module.js";
export type { AiApi, AiModuleDeps } from "./infrastructure/create-ai-module.js";
export type { AiUsageOverview } from "./infrastructure/prisma-ai-admin.js";
