import { z } from "../zod.js";

/** AI doubt help (plan v2). Free 3 a month, Pro 30 a day; the server decides the plan, the app never sends it. */
export const AskDoubtBody = z
  .object({ question: z.string().trim().min(3).max(2000) })
  .strict()
  .openapi("AskDoubtBody");

export const DoubtAllowance = z
  .object({ period: z.enum(["day", "month"]), limit: z.int(), used: z.int(), remaining: z.int() })
  .openapi("DoubtAllowance");

export const AskDoubtResult = z
  .object({
    /** `fallback`: AI is busy or paused. `answer` is a short written message, and this doubt was not counted. */
    state: z.enum(["answered", "fallback"]),
    answer: z.string(),
    allowance: DoubtAllowance,
  })
  .openapi("AskDoubtResult");
export type AskDoubtResult = z.infer<typeof AskDoubtResult>;

export const AiUsageQuery = z.object({ days: z.coerce.number().int().min(1).max(30).default(7) }).openapi("AiUsageQuery");

/** Desk card: counts only. User-level rows are pseudonym prefixes and appear only when 5 or more people used AI. */
export const AiUsageOverview = z
  .object({
    from: z.string(),
    to: z.string(),
    byFeature: z.array(
      z.object({ day: z.string(), task: z.string(), requests: z.int(), failures: z.int(), cached: z.int(), inputTokens: z.number(), outputTokens: z.number(), costMicroUsd: z.number() }),
    ),
    topConsumers: z.object({
      shown: z.boolean(),
      minGroupSize: z.int(),
      distinctUsers: z.int(),
      rows: z.array(z.object({ pseudonym: z.string(), requests: z.int(), tokens: z.number(), costMicroUsd: z.number() })),
    }),
    spend: z.object({
      day: z.object({ tokens: z.number(), costMicroUsd: z.number(), tokenCap: z.number(), costCapMicroUsd: z.number() }),
      month: z.object({ tokens: z.number(), costMicroUsd: z.number(), tokenCap: z.number(), costCapMicroUsd: z.number() }),
    }),
    /** Staff flag: thresholds of the global monthly cap reached this month, each recorded once. No email is sent. */
    budgetAlerts: z.object({
      month: z.string(),
      /** 0, 50, 80 or 100: the highest threshold reached. */
      level: z.number().int().min(0).max(100),
      reached: z.array(z.object({ unit: z.enum(["tokens", "cost"]), threshold: z.number().int().min(50).max(100) })),
    }),
    providerConfigured: z.boolean(),
    /** Circuit breaker state as seen by the instance that answered. Serverless instances do not share it. */
    breakers: z.array(z.object({ model: z.string(), state: z.string(), scope: z.literal("this_instance") })),
  })
  .openapi("AiUsageOverview");
export type AiUsageOverview = z.infer<typeof AiUsageOverview>;
