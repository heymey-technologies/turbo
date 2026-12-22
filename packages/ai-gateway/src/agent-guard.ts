/**
 * Agent run guard. Every future agent or tool-calling loop must run through this module.
 *
 * Framework-free. It never logs and never stores tool arguments or prompt text: only sha256 hashes
 * and counters are kept, and `snapshot()` exposes counters only.
 */
import { createHash } from "node:crypto";

export type AgentLimitReason =
  | "MAX_ITERATIONS"
  | "MAX_TOOL_CALLS"
  | "MAX_TOOL_CALLS_PER_ITERATION"
  | "MAX_RECURSION_DEPTH"
  | "MAX_TOKENS"
  | "MAX_COST"
  | "WALL_CLOCK"
  | "TIMEOUT"
  | "REPEATED_TOOL_CALL"
  | "CIRCULAR_TOOL_PATTERN"
  | "CONSECUTIVE_FAILURES"
  | "TOTAL_FAILURES"
  | "CANCELLED"
  | "TOO_MANY_RUNS";

export class AgentLimitError extends Error {
  constructor(
    readonly reason: AgentLimitReason,
    message?: string,
  ) {
    super(message ?? reason);
    this.name = "AgentLimitError";
  }
}

export interface AgentLimits {
  maxIterations: number;
  maxToolCalls: number;
  maxToolCallsPerIteration: number;
  maxRecursionDepth: number;
  maxWallClockMs: number;
  maxTokens: number;
  maxCostMicroUsd: number;
  maxConsecutiveFailures: number;
  maxTotalFailures: number;
  /** Identical (tool + args) calls allowed beyond the first; the next one is rejected. */
  maxIdenticalRepeats: number;
  /** Number of recent tool-call hashes kept for cycle detection. */
  loopWindow: number;
}

export const DEFAULT_AGENT_LIMITS: AgentLimits = {
  maxIterations: 6,
  maxToolCalls: 12,
  maxToolCallsPerIteration: 12,
  maxRecursionDepth: 2,
  maxWallClockMs: 60_000,
  maxTokens: 50_000,
  maxCostMicroUsd: 100_000,
  maxConsecutiveFailures: 3,
  maxTotalFailures: 6,
  maxIdenticalRepeats: 2,
  loopWindow: 12,
};

const monotonicNow = (): number => performance.now();

export interface AgentGuardOptions {
  signal?: AbortSignal;
  now?: () => number;
}

export interface AgentSnapshot {
  depth: number;
  iterations: number;
  toolCalls: number;
  tokens: number;
  costMicroUsd: number;
  elapsedMs: number;
  consecutiveFailures: number;
  totalFailures: number;
}

/** Deterministic JSON: object keys sorted recursively. */
function canonicalJson(value: unknown): string {
  if (value === null || typeof value !== "object") return JSON.stringify(value) ?? "null";
  if (Array.isArray(value)) return `[${value.map(canonicalJson).join(",")}]`;
  const o = value as Record<string, unknown>;
  const keys = Object.keys(o)
    .filter((k) => o[k] !== undefined)
    .sort();
  return `{${keys.map((k) => `${JSON.stringify(k)}:${canonicalJson(o[k])}`).join(",")}}`;
}

export function canonicalHash(value: unknown): string {
  return createHash("sha256").update(canonicalJson(value)).digest("hex");
}

interface SharedState {
  readonly limits: AgentLimits;
  readonly startedAt: number;
  iterations: number;
  iterationToolCalls: number;
  toolCalls: number;
  tokens: number;
  costMicroUsd: number;
  consecutiveFailures: number;
  totalFailures: number;
  hashes: string[];
}

/** Created once per request. Children (`child()`) share the same state, so recursion cannot reset a budget. */
export class AgentRunGuard {
  private readonly state: SharedState;
  private readonly depth: number;
  private readonly now: () => number;
  private readonly controller: AbortController;

  constructor(limits: Partial<AgentLimits> = {}, opts: AgentGuardOptions = {}, internal?: { state: SharedState; depth: number }) {
    this.now = opts.now ?? monotonicNow;
    this.controller = new AbortController();
    if (internal) {
      this.state = internal.state;
      this.depth = internal.depth;
    } else {
      this.state = {
        limits: { ...DEFAULT_AGENT_LIMITS, ...limits },
        startedAt: this.now(),
        iterations: 0,
        iterationToolCalls: 0,
        toolCalls: 0,
        tokens: 0,
        costMicroUsd: 0,
        consecutiveFailures: 0,
        totalFailures: 0,
        hashes: [],
      };
      this.depth = 0;
    }
    const ext = opts.signal;
    if (ext) {
      if (ext.aborted) this.controller.abort(ext.reason);
      else ext.addEventListener("abort", () => this.controller.abort(ext.reason), { once: true });
    }
  }

  get signal(): AbortSignal {
    return this.controller.signal;
  }

  cancel(reason?: string): void {
    this.controller.abort(reason ?? "cancelled");
  }

  /** A child run (sub-agent). Shares the budget and counters; depth is checked here. */
  child(): AgentRunGuard {
    if (this.depth + 1 > this.state.limits.maxRecursionDepth) throw new AgentLimitError("MAX_RECURSION_DEPTH");
    this.check();
    const c = new AgentRunGuard({}, { signal: this.signal, now: this.now }, { state: this.state, depth: this.depth + 1 });
    return c;
  }

  beforeModelCall(): void {
    this.check();
    if (this.state.iterations >= this.state.limits.maxIterations) throw new AgentLimitError("MAX_ITERATIONS");
    this.state.iterations++;
    this.state.iterationToolCalls = 0;
  }

  /** Returns the call hash (tool + canonical args). Throws before the tool runs. */
  beforeToolCall(tool: string, args: unknown): string {
    this.check();
    const s = this.state;
    const l = s.limits;
    if (s.toolCalls >= l.maxToolCalls) throw new AgentLimitError("MAX_TOOL_CALLS");
    if (s.iterationToolCalls >= l.maxToolCallsPerIteration) throw new AgentLimitError("MAX_TOOL_CALLS_PER_ITERATION");
    const hash = canonicalHash([tool, args]);
    // Identical calls: the first plus `maxIdenticalRepeats` repeats are allowed within the window.
    const prior = s.hashes.filter((h) => h === hash).length;
    if (prior >= l.maxIdenticalRepeats + 1) throw new AgentLimitError("REPEATED_TOOL_CALL");
    const seq = [...s.hashes, hash];
    for (const len of [2, 3]) {
      if (seq.length < len * 2) continue;
      const a = seq.slice(-len * 2, -len);
      const b = seq.slice(-len);
      if (a.every((h, i) => h === b[i]) && new Set(b).size > 1) throw new AgentLimitError("CIRCULAR_TOOL_PATTERN");
    }
    s.hashes = seq.slice(-l.loopWindow);
    s.toolCalls++;
    s.iterationToolCalls++;
    return hash;
  }

  recordUsage(u: { tokens: number; costMicroUsd: number }): void {
    this.state.tokens += u.tokens;
    this.state.costMicroUsd += u.costMicroUsd;
  }

  recordFailure(): void {
    this.state.consecutiveFailures++;
    this.state.totalFailures++;
  }

  recordSuccess(): void {
    this.state.consecutiveFailures = 0;
  }

  snapshot(): AgentSnapshot {
    const s = this.state;
    return {
      depth: this.depth,
      iterations: s.iterations,
      toolCalls: s.toolCalls,
      tokens: s.tokens,
      costMicroUsd: s.costMicroUsd,
      elapsedMs: this.now() - s.startedAt,
      consecutiveFailures: s.consecutiveFailures,
      totalFailures: s.totalFailures,
    };
  }

  /** Throws if any limit is already exceeded or the run was cancelled. */
  check(): void {
    const s = this.state;
    const l = s.limits;
    if (this.signal.aborted) throw new AgentLimitError("CANCELLED");
    if (this.now() - s.startedAt > l.maxWallClockMs) throw new AgentLimitError("WALL_CLOCK");
    if (s.tokens > l.maxTokens) throw new AgentLimitError("MAX_TOKENS");
    if (s.costMicroUsd > l.maxCostMicroUsd) throw new AgentLimitError("MAX_COST");
    if (s.consecutiveFailures >= l.maxConsecutiveFailures) throw new AgentLimitError("CONSECUTIVE_FAILURES");
    if (s.totalFailures >= l.maxTotalFailures) throw new AgentLimitError("TOTAL_FAILURES");
  }

  /** Race a promise against cancellation, an optional timeout and the remaining wall clock. */
  race<T>(p: Promise<T>, opts: { timeoutMs?: number } = {}): Promise<T> {
    try {
      this.check();
    } catch (e) {
      void p.catch(() => undefined);
      return Promise.reject(e);
    }
    const remaining = this.state.limits.maxWallClockMs - (this.now() - this.state.startedAt);
    const useOwn = opts.timeoutMs !== undefined && opts.timeoutMs < remaining;
    const ms = Math.max(0, useOwn ? (opts.timeoutMs ?? 0) : remaining);
    const timeoutReason: AgentLimitReason = useOwn ? "TIMEOUT" : "WALL_CLOCK";
    return new Promise<T>((resolve, reject) => {
      const onAbort = () => finish(() => reject(new AgentLimitError("CANCELLED")));
      const timer = setTimeout(() => finish(() => reject(new AgentLimitError(timeoutReason))), ms);
      const finish = (fn: () => void) => {
        clearTimeout(timer);
        this.signal.removeEventListener("abort", onAbort);
        fn();
      };
      this.signal.addEventListener("abort", onAbort, { once: true });
      p.then(
        (v) => finish(() => resolve(v)),
        (e: unknown) => finish(() => reject(e)),
      );
    });
  }
}

/** Port for a shared counter (a Postgres table with TTL in production). Increment returns the new value. */
export interface InFlightCounter {
  increment(subject: string): Promise<number>;
  decrement(subject: string): Promise<void>;
}

/** Reserve an in-flight run slot for a subject. Returns an idempotent release function. */
export async function acquireRun(counter: InFlightCounter, subject: string, maxInFlight: number): Promise<() => Promise<void>> {
  const n = await counter.increment(subject);
  if (n > maxInFlight) {
    await counter.decrement(subject);
    throw new AgentLimitError("TOO_MANY_RUNS");
  }
  let released = false;
  return async () => {
    if (released) return;
    released = true;
    await counter.decrement(subject);
  };
}

export interface AgentRetryOptions {
  /** Hard ceiling of 5 regardless of the value passed. Default 3. */
  maxAttempts?: number;
  baseDelayMs?: number;
  maxDelayMs?: number;
  totalTimeMs?: number;
  signal?: AbortSignal;
  isRetryable?: (e: unknown) => boolean;
  sleep?: (ms: number, signal?: AbortSignal) => Promise<void>;
  random?: () => number;
  now?: () => number;
}

export const HARD_MAX_ATTEMPTS = 5;

const markedRetryable = (e: unknown): boolean => typeof e === "object" && e !== null && (e as { retryable?: unknown }).retryable === true;

const abortableSleep = (ms: number, signal?: AbortSignal): Promise<void> =>
  new Promise((resolve, reject) => {
    if (signal?.aborted) return reject(new AgentLimitError("CANCELLED"));
    const onAbort = () => {
      clearTimeout(t);
      reject(new AgentLimitError("CANCELLED"));
    };
    const t = setTimeout(() => {
      signal?.removeEventListener("abort", onAbort);
      resolve();
    }, ms);
    signal?.addEventListener("abort", onAbort, { once: true });
  });

/** Bounded retry: exponential backoff with equal jitter, hard attempt cap, total time cap, retryable errors only. */
export async function retryWithBackoff<T>(fn: (attempt: number) => Promise<T>, opts: AgentRetryOptions = {}): Promise<T> {
  const max = Math.min(Math.max(1, Math.floor(opts.maxAttempts ?? 3)), HARD_MAX_ATTEMPTS);
  const base = opts.baseDelayMs ?? 200;
  const cap = opts.maxDelayMs ?? 5_000;
  const total = opts.totalTimeMs ?? 15_000;
  const isRetryable = opts.isRetryable ?? markedRetryable;
  const sleep = opts.sleep ?? abortableSleep;
  const random = opts.random ?? Math.random;
  const now = opts.now ?? monotonicNow;
  const start = now();
  for (let attempt = 1; ; attempt++) {
    try {
      if (opts.signal?.aborted) throw new AgentLimitError("CANCELLED");
      return await fn(attempt);
    } catch (e) {
      if (e instanceof AgentLimitError) throw e;
      if (opts.signal?.aborted) throw new AgentLimitError("CANCELLED");
      if (attempt >= max || !isRetryable(e)) throw e;
      const ceiling = Math.min(cap, base * 2 ** (attempt - 1));
      const delay = Math.round(ceiling * (0.5 + random() * 0.5));
      if (now() - start + delay > total) throw e;
      await sleep(delay, opts.signal);
    }
  }
}
