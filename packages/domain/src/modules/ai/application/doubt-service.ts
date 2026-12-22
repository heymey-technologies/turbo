import type { AiGateway, BudgetStore } from "@heymey/ai-gateway";
import { ERROR_CODES } from "@heymey/contracts";
import { DomainError, type Clock } from "../../../shared/index.js";
import { DEFAULT_DOUBT_LIMITS, aiErrorToDomainError, doubtAllowance, doubtCounterKey, secondsUntilAllowanceResets, type DoubtLimits } from "../domain/rules.js";

export interface DoubtAllowanceView {
  period: "day" | "month";
  limit: number;
  used: number;
  remaining: number;
}

export type DoubtAnswer =
  | { state: "answered"; answer: string; allowance: DoubtAllowanceView }
  /** AI is busy or paused: `answer` is the written fallback text and the doubt was not counted. */
  | { state: "fallback"; answer: string; allowance: DoubtAllowanceView };

export interface DoubtDeps {
  gateway: Pick<AiGateway, "complete">;
  /** Entitlement from billing, read on the server. */
  isPro: (userId: string) => Promise<boolean>;
  /** Shared counters (Postgres). `tryAdd` is the atomic "take one if under the limit". */
  store: BudgetStore;
  /** The stored abuse block of a pseudonym, if one is still running. Checked before anything is counted. */
  blocks: { activeUntil(subjectId: string): Promise<Date | null> };
  clock: Clock;
  /** User id to pseudonym. The pseudonym is all the gateway and the tables ever see. */
  subjectOf: (userId: string) => string;
  limits?: DoubtLimits;
  /** Read on every ask when set (the Desk plan-limit settings), so a Desk change applies at once. Wins over `limits`. */
  loadLimits?: () => Promise<DoubtLimits>;
}

const SYSTEM_PROMPT =
  "You are HeyMey's study helper for Indian exam aspirants. Explain the doubt step by step in plain English, briefly. " +
  "If you are not sure, say so. Do not ask for or repeat personal details.";
const MONTH_MS = 40 * 24 * 3600 * 1000;

/**
 * AI doubt help: plan limit first (Free 3 a month, Pro 30 a day, atomic in Postgres), then the guarded gateway. Any
 * failure that is not the learner's fault gives the doubt back, so only answers use up the allowance.
 */
export function createDoubtService(d: DoubtDeps) {
  const limits = d.limits ?? DEFAULT_DOUBT_LIMITS;

  return {
    async ask(userId: string, input: { question: string }): Promise<DoubtAnswer> {
      const now = d.clock.now();
      const subjectId = d.subjectOf(userId);
      const pro = await d.isPro(userId);
      const a = doubtAllowance(pro, now, d.loadLimits ? await d.loadLimits() : limits);

      const blockedUntil = await d.blocks.activeUntil(subjectId);
      if (blockedUntil && blockedUntil.getTime() > now.getTime()) {
        throw new DomainError("AI_SLOW_DOWN", { retryAfterSeconds: Math.max(1, Math.ceil((blockedUntil.getTime() - now.getTime()) / 1000)) });
      }

      const key = doubtCounterKey(subjectId, a);
      const used = await d.store.tryAdd?.(key, 1, MONTH_MS, a.limit);
      if (used === undefined || used === null) {
        throw new DomainError("AI_LIMIT_REACHED", { period: a.period, limit: a.limit, retryAfterSeconds: secondsUntilAllowanceResets(a.period, now) });
      }
      const view = (n: number): DoubtAllowanceView => ({ period: a.period, limit: a.limit, used: n, remaining: Math.max(0, a.limit - n) });
      const giveBack = () => d.store.add(key, -1, MONTH_MS);

      try {
        const res = await d.gateway.complete({
          task: "doubt_help",
          subjectId,
          messages: [
            { role: "system", content: SYSTEM_PROMPT },
            { role: "user", content: input.question },
          ],
        });
        return { state: "answered", answer: res.text, allowance: view(used) };
      } catch (e) {
        await giveBack();
        const mapped = aiErrorToDomainError(e, now);
        if (!mapped) throw e;
        // AI is down, paused or out of shared budget: a written fallback, never a 500 and never a used-up doubt.
        if (mapped.code === "AI_BUSY") return { state: "fallback", answer: ERROR_CODES.AI_BUSY, allowance: view(used - 1) };
        throw mapped;
      }
    },
  };
}
export type DoubtService = ReturnType<typeof createDoubtService>;
