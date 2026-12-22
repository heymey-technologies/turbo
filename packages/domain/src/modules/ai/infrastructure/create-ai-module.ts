import {
  AiUnavailableError,
  createCostEstimator,
  createGuardedGateway,
  createOpenRouterProvider,
  parseModelPrices,
  parseModels,
  readGuardConfig,
  type AiGateway,
  type AiTask,
  type ModelRoute,
} from "@heymey/ai-gateway";
import type { PrismaClient } from "@heymey/db";
import { type Clock, type SettingsPort } from "../../../shared/index.js";
import { createDoubtService, type DoubtAnswer } from "../application/doubt-service.js";
import { DEFAULT_DOUBT_LIMITS, aiSubjectId, doubtAllowance, doubtCounterKey, safeBudgetLimits, type DoubtLimits } from "../domain/rules.js";
import { PrismaAiAdmin, type AiUsageOverview } from "./prisma-ai-admin.js";
import { PrismaAbuseState, PrismaAbuseStateStore, PrismaAnswerStore, PrismaBudgetStore, PrismaUsageRecorder } from "./prisma-ai-stores.js";

export interface AiApi {
  /** AI doubt help for a signed-in learner. Plan limit, guard layer and fallback are all inside. */
  askDoubt(userId: string, input: { question: string }): Promise<DoubtAnswer>;
  /** Desk: tokens and cost per feature per day, top consumers (5+ users only), spend against the monthly cap. */
  usageOverview(days: number): Promise<AiUsageOverview & { providerConfigured: boolean; breakers: { model: string; state: string; scope: "this_instance" }[] }>;
  /** Doubts used in the learner's current allowance period (Free: this IST month, Pro: this IST day), from the real counter. */
  doubtUsage(userId: string): Promise<number>;
  /** Part of the daily `cleanup` job. */
  purgeExpired(limit: number): Promise<Record<string, number>>;
  /** Account erasure (before the account is marked erased). */
  forgetUser(userId: string): Promise<number>;
}

export interface AiModuleDeps {
  prisma: PrismaClient;
  clock: Clock;
  /** Reads process environment values only. Secrets are never logged. */
  env: Record<string, string | undefined>;
  /** Entitlement from billing, decided on the server. */
  isPro: (userId: string) => Promise<boolean>;
  fetch?: typeof fetch;
  /** Desk settings. When given, `limits.ai_doubt_free` and `limits.ai_doubt_pro` set the doubt limits, read on every ask. */
  settings?: SettingsPort;
}

const MAX_OUTPUT: Record<AiTask, number> = { doubt_help: 600, explain_question: 800, verify_answer: 400, moderate_text: 100, weekly_report: 800 };

/** Wires the guard layer to Postgres and the plan limits to the doubt route. One instance per process. */
export function createAiModule(d: AiModuleDeps): AiApi {
  const limits = safeBudgetLimits(d.env);
  const apiKey = d.env.OPENROUTER_API_KEY ?? "";
  const salt = d.env.AI_SUBJECT_SALT ?? "";
  const models = parseModels(d.env.AI_MODEL_PRIMARY, d.env.AI_MODEL_FALLBACKS);
  const configured = apiKey !== "" && models.length > 0 && salt !== "";
  const gwClock = { now: () => d.clock.now().getTime() };
  const abuse = new PrismaAbuseState(d.prisma, d.clock);
  const admin = new PrismaAiAdmin(d.prisma, d.clock);
  const store = new PrismaBudgetStore(d.prisma, d.clock);

  const route = (task: AiTask): ModelRoute => ({
    task,
    models: models as [string, ...string[]],
    maxOutputTokens: MAX_OUTPUT[task],
    temperature: 0.2,
    modelFamily: (models[0] ?? "").split("/")[0] ?? "",
  });

  const guarded = configured
    ? createGuardedGateway(createOpenRouterProvider({ apiKey, fetch: d.fetch, now: gwClock.now }), {
        routes: route,
        providerName: "openrouter",
        clock: gwClock,
        config: { ...readGuardConfig(d.env), limits },
        budgetStore: store,
        answers: new PrismaAnswerStore(d.prisma, d.clock),
        usage: new PrismaUsageRecorder(d.prisma),
        abuseSignals: abuse,
        abuseStore: new PrismaAbuseStateStore(d.prisma, d.clock),
        estimateCostMicroUsd: createCostEstimator(parseModelPrices(d.env.AI_MODEL_PRICES)),
      })
    : null;
  const gateway: Pick<AiGateway, "complete"> = guarded ?? {
    complete: async () => {
      throw new AiUnavailableError("not_configured");
    },
  };

  const n = (v: string | undefined, fallback: number) => (/^\d+$/.test(v ?? "") && Number(v) > 0 ? Number(v) : fallback);
  const doubtLimits: DoubtLimits = {
    freePerMonth: n(d.env.AI_DOUBT_FREE_PER_MONTH, DEFAULT_DOUBT_LIMITS.freePerMonth),
    proPerDay: n(d.env.AI_DOUBT_PRO_PER_DAY, DEFAULT_DOUBT_LIMITS.proPerDay),
  };
  // One source for the numbers: env overrides the shared plan default, and the Desk setting (when wired) overrides both.
  const loadDoubtLimits = async (): Promise<DoubtLimits> =>
    d.settings
      ? {
          freePerMonth: Math.max(0, await d.settings.int("limits.ai_doubt_free", doubtLimits.freePerMonth)),
          proPerDay: Math.max(0, await d.settings.int("limits.ai_doubt_pro", doubtLimits.proPerDay)),
        }
      : doubtLimits;
  const doubts = createDoubtService({
    loadLimits: loadDoubtLimits,
    gateway,
    isPro: d.isPro,
    store,
    blocks: abuse,
    clock: d.clock,
    subjectOf: (userId) => aiSubjectId(userId, salt || "unconfigured"),
    limits: doubtLimits,
  });

  return {
    askDoubt: (userId, input) => doubts.ask(userId, input),
    async usageOverview(days) {
      const overview = await admin.overview(days, limits);
      const breakers = guarded ? models.map((m) => ({ model: m, state: guarded.breakers.state(`openrouter:${m}`), scope: "this_instance" as const })) : [];
      return { ...overview, providerConfigured: configured, breakers };
    },
    async doubtUsage(userId) {
      if (!salt) return 0;
      const a = doubtAllowance(await d.isPro(userId), d.clock.now(), await loadDoubtLimits());
      return store.peek(doubtCounterKey(aiSubjectId(userId, salt), a));
    },
    purgeExpired: (limit) => admin.purgeExpired(limit),
    async forgetUser(userId) {
      return salt ? admin.forgetSubject(aiSubjectId(userId, salt)) : 0;
    },
  };
}
