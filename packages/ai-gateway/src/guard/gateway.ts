import type { AiRequest, AiResponse, AiTask, ModelRoute } from "../contract.js";
import { AiAbuseBlockedError, AiBudgetExceededError, AiInputTooLargeError, AiUnavailableError, redact } from "../errors.js";
import { createAbuseDetector, hashPrompt, type AbuseConfig, type AbuseDetector, type AbuseSignalPort, type AbuseStateStore } from "./abuse.js";
import { createBreakers, type BreakerOptions, type Breakers } from "./breaker.js";
import { createBudgetGuard, createMemoryBudgetStore, readBudgetLimits, type BudgetAlert, type BudgetLimits, type BudgetStore } from "./budget.js";
import { cacheKeyFor, createMemoryAnswerStore, createSingleFlight, type AnswerStore } from "./cache.js";
import { estimateTokens, fitContext, type ContextLimits } from "./context.js";
import { abortError, withRetry, type RetryOptions } from "./retry.js";
import { AiTimeoutError, isAbortError, type AiProvider, type ChatMessage, type Clock, type ProviderResult } from "./types.js";
import type { UsageOutcome, UsageRecord, UsageRecorder } from "./usage.js";

const LIVE_TASKS: ReadonlySet<AiTask> = new Set<AiTask>(["doubt_help", "moderate_text"]);

export interface GuardConfig {
  liveTimeoutMs: number;
  batchTimeoutMs: number;
  maxRetries: number;
  cacheTtlMs: number;
  cacheMaxEntries: number;
  limits: BudgetLimits;
  context: Partial<ContextLimits>;
}

/**
 * AI_TIMEOUT_LIVE_MS (20000), AI_TIMEOUT_BATCH_MS (60000), AI_MAX_RETRIES (2), AI_CACHE_TTL_MS (7 days),
 * AI_CACHE_MAX_ENTRIES (500), AI_MAX_INPUT_TOKENS (6000), AI_MAX_TURNS (12), AI_MAX_MESSAGE_CHARS (4000),
 * plus the budget variables read by readBudgetLimits.
 */
export function readGuardConfig(env: Record<string, string | undefined>): GuardConfig {
  const n = (v: string | undefined, d: number) => (/^\d+$/.test(v ?? "") && Number(v) > 0 ? Number(v) : d);
  return {
    liveTimeoutMs: n(env.AI_TIMEOUT_LIVE_MS, 20_000),
    batchTimeoutMs: n(env.AI_TIMEOUT_BATCH_MS, 60_000),
    maxRetries: Math.min(5, /^\d+$/.test(env.AI_MAX_RETRIES ?? "") ? Number(env.AI_MAX_RETRIES) : 2),
    cacheTtlMs: n(env.AI_CACHE_TTL_MS, 7 * 24 * 3600 * 1000),
    cacheMaxEntries: n(env.AI_CACHE_MAX_ENTRIES, 500),
    limits: readBudgetLimits(env),
    context: { maxInputTokens: n(env.AI_MAX_INPUT_TOKENS, 6000), maxTurns: n(env.AI_MAX_TURNS, 12), maxMessageChars: n(env.AI_MAX_MESSAGE_CHARS, 4000) },
  };
}

export interface GuardedGatewayDeps {
  /** Route lookup (database-backed in production). */
  routes: (task: AiTask) => ModelRoute | Promise<ModelRoute>;
  config?: Partial<GuardConfig>;
  /** Used in breaker keys: `provider:model`. */
  providerName?: string;
  /** Required: inject the shared kernel clock (all timers use server time, tests use a fake one). */
  clock: Clock;
  random?: () => number;
  sleep?: RetryOptions["sleep"];
  usage?: UsageRecorder;
  budgetStore?: BudgetStore;
  onBudgetAlert?: (alert: BudgetAlert) => void | Promise<void>;
  /** Micro-USD estimate for the reservation. Defaults to 0 (free models). */
  estimateCostMicroUsd?: (model: string, inputTokens: number, outputTokens: number) => number;
  answers?: AnswerStore;
  breaker?: Omit<BreakerOptions, "clock">;
  abuse?: Partial<AbuseConfig>;
  abuseSignals?: AbuseSignalPort;
  /** Shared abuse counters (Postgres in production). Defaults to per-process memory. */
  abuseStore?: AbuseStateStore;
  /** Set false to turn abuse detection off (tests, internal batch jobs). */
  abuseEnabled?: boolean;
}

export interface CallOptions {
  signal?: AbortSignal;
  /** Override the default timeout for this call. */
  timeoutMs?: number;
}

export interface GuardedGateway {
  complete(req: AiRequest, opts?: CallOptions): Promise<AiResponse>;
  stream(req: AiRequest, opts?: CallOptions): AsyncIterable<string>;
  readonly breakers: Breakers;
  readonly abuse: AbuseDetector;
}

interface Deadline {
  signal: AbortSignal;
  timedOut(): boolean;
  dispose(): void;
}

function deadline(ms: number, parent?: AbortSignal): Deadline {
  const c = new AbortController();
  let timedOut = false;
  const t = setTimeout(() => {
    timedOut = true;
    c.abort();
  }, Math.max(0, ms));
  const onParent = () => c.abort();
  if (parent?.aborted) c.abort();
  else parent?.addEventListener("abort", onParent, { once: true });
  return {
    signal: c.signal,
    timedOut: () => timedOut,
    dispose: () => {
      clearTimeout(t);
      parent?.removeEventListener("abort", onParent);
    },
  };
}

/**
 * The guard layer around a provider call. Order of checks: redact, route, answer cache, abuse, context cap, budget
 * reservation, then per model: circuit breaker, retry with backoff, timeout. When every model is unavailable it serves
 * a cached answer if one exists, otherwise throws AiUnavailableError (the API maps that to AI_BUSY).
 */
export function createGuardedGateway(provider: AiProvider, deps: GuardedGatewayDeps): GuardedGateway {
  const clock = deps.clock;
  const cfg: GuardConfig = {
    liveTimeoutMs: 20_000,
    batchTimeoutMs: 60_000,
    maxRetries: 2,
    cacheTtlMs: 7 * 24 * 3600 * 1000,
    cacheMaxEntries: 500,
    limits: {},
    context: {},
    ...deps.config,
  };
  const providerName = deps.providerName ?? "provider";
  const breakers = createBreakers({ clock, ...deps.breaker });
  const abuse = createAbuseDetector({ clock, config: deps.abuse, signals: deps.abuseSignals, store: deps.abuseStore });
  const answers = deps.answers ?? createMemoryAnswerStore({ maxEntries: cfg.cacheMaxEntries, clock });
  const budget = createBudgetGuard({ store: deps.budgetStore ?? createMemoryBudgetStore(clock), limits: cfg.limits, clock, onAlert: deps.onBudgetAlert });
  const flights = createSingleFlight<AiResponse>();
  const estCost = deps.estimateCostMicroUsd ?? (() => 0);

  async function record(rec: Omit<UsageRecord, "at">): Promise<void> {
    try {
      await deps.usage?.record({ ...rec, at: clock.now() });
    } catch {
      /* cost logging must never fail a request */
    }
  }

  function prepare(req: AiRequest) {
    // redact() runs first: nothing below, including hashes and cache keys, ever sees unredacted text.
    const messages: ChatMessage[] = req.messages.map((m) => ({ role: m.role, content: redact(m.content) }));
    const fitted = fitContext(messages, cfg.context);
    const lastUser = fitted.messages[fitted.messages.length - 1]?.content ?? "";
    return { fitted, promptHash: hashPrompt(lastUser) };
  }

  const timeoutFor = (req: AiRequest, opts?: CallOptions) => opts?.timeoutMs ?? (LIVE_TASKS.has(req.task) ? cfg.liveTimeoutMs : cfg.batchTimeoutMs);

  /** Everything up to and including the reservation. Returns what the model loop needs. */
  async function admit(req: AiRequest, route: ModelRoute) {
    const { fitted, promptHash } = prepare(req);
    if (deps.abuseEnabled !== false) await abuse.check(req.subjectId, promptHash);
    const maxOut = route.maxOutputTokens;
    const reservation = await budget.reserve({
      subjectId: req.subjectId,
      tokens: fitted.estimatedInputTokens + maxOut,
      // Worst case: the dearest model on the route, because a fallback may be the one that answers.
      costMicroUsd: Math.max(...route.models.map((m) => estCost(m, fitted.estimatedInputTokens, maxOut))),
    });
    return { fitted, reservation };
  }

  function outcomeOf(e: unknown): UsageOutcome {
    if (e instanceof AiBudgetExceededError) return "budget_exceeded";
    if (e instanceof AiAbuseBlockedError) return "abuse_blocked";
    if (e instanceof AiInputTooLargeError) return "too_large";
    if (isAbortError(e)) return "cancelled";
    if (e instanceof AiTimeoutError) return "timeout";
    return "unavailable";
  }

  async function runModels(req: AiRequest, route: ModelRoute, messages: ChatMessage[], total: Deadline, opts: CallOptions, totalMs: number, started: number) {
    let skippedByBreaker = 0;
    for (const model of route.models) {
      const key = `${providerName}:${model}`;
      if (!breakers.canRequest(key)) {
        skippedByBreaker++;
        continue;
      }
      const attemptMs = Math.max(1, Math.floor(totalMs / 2));
      try {
        const result = await withRetry(
          async () => {
            const attempt = deadline(attemptMs, total.signal);
            try {
              return await provider.complete({ model, messages, maxOutputTokens: route.maxOutputTokens, temperature: route.temperature, signal: attempt.signal });
            } catch (e) {
              if (attempt.timedOut() && !total.signal.aborted) throw new AiTimeoutError();
              throw e;
            } finally {
              attempt.dispose();
            }
          },
          { maxRetries: cfg.maxRetries, totalBudgetMs: totalMs - (clock.now() - started), random: deps.random, sleep: deps.sleep, signal: total.signal, now: () => clock.now() },
        );
        breakers.onSuccess(key);
        return { result, model } as { result: ProviderResult; model: string } | { skipped: number };
      } catch {
        if (opts.signal?.aborted) {
          breakers.onNeutral(key);
          throw abortError();
        }
        breakers.onFailure(key);
        if (total.timedOut()) throw new AiTimeoutError();
      }
    }
    return { skipped: skippedByBreaker };
  }

  async function complete(req: AiRequest, opts: CallOptions = {}): Promise<AiResponse> {
    const started = clock.now();
    const route = await deps.routes(req.task);
    const ckey = cacheKeyFor(req);

    if (ckey) {
      const hit = await answers.get(ckey);
      if (hit) {
        await record({ task: req.task, subjectId: req.subjectId, model: hit.model, inputTokens: 0, outputTokens: 0, costMicroUsd: 0, cached: true, outcome: "cached", latencyMs: clock.now() - started });
        return { text: hit.text, model: hit.model, cached: true, costMicroUsd: 0 };
      }
      // Single flight: identical concurrent requests share one provider call. The shared call ignores any one
      // caller's signal so a single cancel cannot fail the others; each caller can still stop waiting.
      return flights.run(ckey, () => execute(req, route, { timeoutMs: opts.timeoutMs }, ckey), opts.signal);
    }
    return execute(req, route, opts, null);
  }

  async function execute(req: AiRequest, route: ModelRoute, opts: CallOptions, ckey: string | null): Promise<AiResponse> {
    const started = clock.now();
    const base = { task: req.task, subjectId: req.subjectId };
    let admitted: Awaited<ReturnType<typeof admit>>;
    try {
      admitted = await admit(req, route);
    } catch (e) {
      await record({ ...base, model: "none", inputTokens: 0, outputTokens: 0, costMicroUsd: 0, cached: false, outcome: outcomeOf(e), latencyMs: clock.now() - started });
      throw e;
    }
    const { fitted, reservation } = admitted;
    const totalMs = timeoutFor(req, opts);
    const total = deadline(totalMs, opts.signal);
    try {
      let res: Awaited<ReturnType<typeof runModels>> | undefined;
      let timedOut = false;
      try {
        res = await runModels(req, route, fitted.messages, total, opts, totalMs, started);
      } catch (e) {
        if (!(e instanceof AiTimeoutError)) throw e;
        timedOut = true;
      }
      if (res && "result" in res) {
        const { result, model } = res;
        await budget.settle(reservation, { tokens: result.inputTokens + result.outputTokens, costMicroUsd: result.costMicroUsd });
        if (ckey) await answers.set(ckey, { text: result.text, model }, cfg.cacheTtlMs);
        if (deps.abuseEnabled !== false) await abuse.recordOutcome(req.subjectId, true);
        await record({ ...base, model, inputTokens: result.inputTokens, outputTokens: result.outputTokens, costMicroUsd: result.costMicroUsd, cached: false, outcome: "ok", latencyMs: clock.now() - started });
        return { text: result.text, model, cached: false, costMicroUsd: result.costMicroUsd };
      }

      await budget.release(reservation);
      if (deps.abuseEnabled !== false) await abuse.recordOutcome(req.subjectId, false);
      const stale = ckey ? await answers.get(ckey, { allowStale: true }) : undefined;
      if (stale) {
        await record({ ...base, model: stale.model, inputTokens: 0, outputTokens: 0, costMicroUsd: 0, cached: true, outcome: "cached", latencyMs: clock.now() - started });
        return { text: stale.text, model: stale.model, cached: true, costMicroUsd: 0 };
      }
      const allOpen = !timedOut && res !== undefined && "skipped" in res && res.skipped === route.models.length;
      await record({ ...base, model: "none", inputTokens: 0, outputTokens: 0, costMicroUsd: 0, cached: false, outcome: timedOut ? "timeout" : "unavailable", latencyMs: clock.now() - started });
      throw new AiUnavailableError(allOpen ? "circuit_open" : "all_models_failed");
    } catch (e) {
      if (isAbortError(e)) {
        await budget.release(reservation);
        await record({ ...base, model: "none", inputTokens: 0, outputTokens: 0, costMicroUsd: 0, cached: false, outcome: "cancelled", latencyMs: clock.now() - started });
      }
      throw e;
    } finally {
      total.dispose();
    }
  }

  async function* stream(req: AiRequest, opts: CallOptions = {}): AsyncGenerator<string> {
    const started = clock.now();
    const base = { task: req.task, subjectId: req.subjectId };
    const route = await deps.routes(req.task);
    let admitted: Awaited<ReturnType<typeof admit>>;
    try {
      admitted = await admit(req, route);
    } catch (e) {
      await record({ ...base, model: "none", inputTokens: 0, outputTokens: 0, costMicroUsd: 0, cached: false, outcome: outcomeOf(e), latencyMs: clock.now() - started });
      throw e;
    }
    const { fitted, reservation } = admitted;
    const totalMs = timeoutFor(req, opts);
    const total = deadline(totalMs, opts.signal);
    let outChars = 0;
    let usedModel = "none";
    let outcome = "unavailable" as UsageOutcome;
    let skipped = 0;
    let started_out = false;
    try {
      for (const model of route.models) {
        const key = `${providerName}:${model}`;
        if (!breakers.canRequest(key)) {
          skipped++;
          continue;
        }
        const preq = { model, messages: fitted.messages, maxOutputTokens: route.maxOutputTokens, temperature: route.temperature, signal: total.signal };
        try {
          const source = provider.stream ? provider.stream(preq) : fallbackStream(await provider.complete(preq));
          for await (const chunk of source) {
            if (total.signal.aborted) throw opts.signal?.aborted ? abortError() : new AiTimeoutError();
            started_out = true;
            usedModel = model;
            outChars += chunk.length;
            yield chunk;
          }
          if (total.signal.aborted) throw opts.signal?.aborted ? abortError() : new AiTimeoutError();
          breakers.onSuccess(key);
          outcome = "ok";
          return;
        } catch (e) {
          if (opts.signal?.aborted || isAbortError(e) && !total.timedOut()) {
            breakers.onNeutral(key);
            outcome = "cancelled";
            throw abortError();
          }
          breakers.onFailure(key);
          if (total.timedOut() || e instanceof AiTimeoutError) {
            outcome = "timeout";
            throw new AiUnavailableError("all_models_failed");
          }
          // Once text has reached the caller we cannot switch models mid-answer.
          if (started_out) {
            outcome = "error";
            throw new AiUnavailableError("all_models_failed");
          }
        }
      }
      throw new AiUnavailableError(skipped === route.models.length ? "circuit_open" : "all_models_failed");
    } finally {
      total.dispose();
      const outTokens = estimateTokens(" ".repeat(outChars), cfg.context.charsPerToken);
      const ok = outcome === "ok";
      if (outcome === "cancelled" || outcome === "ok" || started_out) {
        await budget.settle(reservation, { tokens: fitted.estimatedInputTokens + outTokens, costMicroUsd: estCost(usedModel, fitted.estimatedInputTokens, outTokens) });
      } else {
        await budget.release(reservation);
      }
      if (deps.abuseEnabled !== false && outcome !== "cancelled") await abuse.recordOutcome(req.subjectId, ok);
      await record({ ...base, model: usedModel, inputTokens: ok || started_out ? fitted.estimatedInputTokens : 0, outputTokens: outTokens, costMicroUsd: ok || started_out ? estCost(usedModel, fitted.estimatedInputTokens, outTokens) : 0, cached: false, outcome, latencyMs: clock.now() - started });
    }
  }

  return { complete, stream, breakers, abuse };
}

async function* fallbackStream(r: ProviderResult): AsyncGenerator<string> {
  yield r.text;
}
