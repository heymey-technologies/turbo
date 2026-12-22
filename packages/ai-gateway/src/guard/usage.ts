import type { AiTask } from "../contract.js";

export type UsageOutcome =
  | "ok"
  | "cached"
  | "error"
  | "timeout"
  | "cancelled"
  | "budget_exceeded"
  | "abuse_blocked"
  | "too_large"
  | "unavailable";

export interface UsageRecord {
  /** The feature that made the call. */
  task: AiTask;
  /** Pseudonymous id, never a name or email. */
  subjectId?: string;
  model: string;
  inputTokens: number;
  outputTokens: number;
  costMicroUsd: number;
  cached: boolean;
  outcome: UsageOutcome;
  latencyMs: number;
  /** Epoch ms from the injected clock. */
  at: number;
}

/** Called after every request, success or not. The `ai` module supplies the database-backed adapter. */
export interface UsageRecorder {
  record(rec: UsageRecord): Promise<void>;
}

export function createMemoryUsageRecorder(): UsageRecorder & { records(): readonly UsageRecord[] } {
  const rows: UsageRecord[] = [];
  return {
    async record(rec) {
      rows.push(rec);
    },
    records: () => rows,
  };
}

export interface UsageTotals {
  requests: number;
  inputTokens: number;
  outputTokens: number;
  costMicroUsd: number;
  cachedHits: number;
  failures: number;
}

export type UsageGroup = "subject" | "task" | "day";

const FAILED = new Set<UsageOutcome>(["error", "timeout", "unavailable"]);

/** Group records by subject, task (feature) or UTC day and total them. Records with no subject group under "(none)". */
export function aggregateUsage(records: readonly UsageRecord[], by: UsageGroup): Record<string, UsageTotals> {
  const out: Record<string, UsageTotals> = {};
  for (const r of records) {
    const key = by === "subject" ? (r.subjectId ?? "(none)") : by === "task" ? r.task : new Date(r.at).toISOString().slice(0, 10);
    const t = (out[key] ??= { requests: 0, inputTokens: 0, outputTokens: 0, costMicroUsd: 0, cachedHits: 0, failures: 0 });
    t.requests += 1;
    t.inputTokens += r.inputTokens;
    t.outputTokens += r.outputTokens;
    t.costMicroUsd += r.costMicroUsd;
    if (r.cached) t.cachedHits += 1;
    if (FAILED.has(r.outcome)) t.failures += 1;
  }
  return out;
}
