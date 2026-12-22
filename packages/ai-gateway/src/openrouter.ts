/**
 * OpenRouter client for the gateway. Configuration comes from the environment only (set in Vercel or Render, never in
 * the repo):
 *
 *   OPENROUTER_API_KEY     server-side key
 *   AI_MODEL_PRIMARY       the one paid model tried first
 *   AI_MODEL_FALLBACKS     up to 5 model ids, comma separated, tried in order on an error or a 429
 *   AI_DAILY_TOKEN_BUDGET  optional override of the Setting `ai.daily_token_budget` (tokens per UTC day)
 *
 * The prompt is redacted before it leaves the process, providers are asked not to retain or train on it, token cost is
 * logged through the ledger, and answers are cached by content hash so the same input is never paid for twice.
 * The papers service (Python) reads the same variable names.
 */

import { createHash } from "node:crypto";
import { AiUnavailableError, redact } from "./errors.js";

export const MAX_FALLBACKS = 5;
export const DEFAULT_DAILY_TOKENS = 200_000;
export const OPENROUTER_ENDPOINT = "https://openrouter.ai/api/v1/chat/completions";

export interface OpenRouterConfig {
  apiKey: string;
  /** primary first, then up to MAX_FALLBACKS fallbacks, no duplicates */
  models: string[];
  /** from the env override; null means use the Setting through the ledger */
  dailyTokenBudget: number | null;
  configured: boolean;
}

export function parseModels(primary?: string, fallbacks?: string): string[] {
  const out: string[] = [];
  for (const raw of [primary ?? "", ...(fallbacks ?? "").split(",")]) {
    const m = raw.trim();
    if (m && !out.includes(m)) out.push(m);
  }
  return out.slice(0, MAX_FALLBACKS + 1);
}

export function readOpenRouterConfig(env: Record<string, string | undefined>): OpenRouterConfig {
  const apiKey = env.OPENROUTER_API_KEY ?? "";
  const models = parseModels(env.AI_MODEL_PRIMARY, env.AI_MODEL_FALLBACKS);
  const budget = /^\d+$/.test(env.AI_DAILY_TOKEN_BUDGET ?? "") ? Number(env.AI_DAILY_TOKEN_BUDGET) : null;
  return { apiKey, models, dailyTokenBudget: budget, configured: apiKey !== "" && models.length > 0 };
}

export interface UsageLedger {
  tokensToday(): Promise<number>;
  /** Cost log: one call per successful request. `costMicroUsd` is 0 when the provider did not report a cost. */
  record(entry: { model: string; promptTokens: number; completionTokens: number; costMicroUsd: number }): Promise<void>;
  /** The Setting `ai.daily_token_budget`, or null when unset. */
  dailyBudget(): Promise<number | null>;
}

export interface TextCache {
  get(key: string): Promise<string | undefined>;
  set(key: string, text: string, model: string): Promise<void>;
}

export interface CompleteInput {
  system: string;
  user: string;
  maxTokens?: number;
  /** Use a hash of the content to cache (see contentHash). Omit for uncacheable calls. */
  cacheKey?: string;
}

export interface CompleteOutput {
  text: string;
  model: string;
  cached: boolean;
  promptTokens: number;
  completionTokens: number;
  costMicroUsd: number;
}

/** Stable key for "have we judged this already": case, punctuation and spacing do not matter. */
export function contentHash(...parts: string[]): string {
  const norm = parts.map((p) => p.toLowerCase().replace(/[^\p{L}\p{N}\p{M}]+/gu, ""));
  return createHash("sha256").update(norm.join("|")).digest("hex");
}

export interface OpenRouterDeps {
  config: OpenRouterConfig;
  ledger?: UsageLedger;
  cache?: TextCache;
  fetch?: typeof fetch;
}

interface ChatResponse {
  choices?: { message?: { content?: string } }[];
  usage?: { prompt_tokens?: number; completion_tokens?: number; cost?: number };
}

export function createOpenRouterClient(deps: OpenRouterDeps) {
  const doFetch = deps.fetch ?? fetch;
  const { config, ledger, cache } = deps;

  async function budget(): Promise<number> {
    if (config.dailyTokenBudget !== null) return config.dailyTokenBudget;
    return (await ledger?.dailyBudget()) ?? DEFAULT_DAILY_TOKENS;
  }

  return {
    async complete(input: CompleteInput): Promise<CompleteOutput> {
      if (input.cacheKey && cache) {
        const hit = await cache.get(input.cacheKey);
        if (hit !== undefined) {
          return { text: hit, model: "cache", cached: true, promptTokens: 0, completionTokens: 0, costMicroUsd: 0 };
        }
      }
      if (!config.configured) throw new AiUnavailableError("not_configured");
      if (ledger && (await ledger.tokensToday()) >= (await budget())) throw new AiUnavailableError("budget_exhausted");
      const body = {
        messages: [
          { role: "system", content: redact(input.system) },
          { role: "user", content: redact(input.user) },
        ],
        max_tokens: input.maxTokens ?? 800,
        temperature: 0,
        response_format: { type: "json_object" },
        provider: { data_collection: "deny" },
        usage: { include: true },
      };
      for (const model of config.models) {
        try {
          const res = await doFetch(OPENROUTER_ENDPOINT, {
            method: "POST",
            headers: { Authorization: `Bearer ${config.apiKey}`, "Content-Type": "application/json", "X-Title": "HeyMey" },
            body: JSON.stringify({ ...body, model }),
          });
          if (res.status === 429 || res.status >= 500 || res.status === 402 || res.status === 404) continue;
          if (!res.ok) continue;
          const data = (await res.json()) as ChatResponse;
          const text = data.choices?.[0]?.message?.content;
          if (typeof text !== "string") continue;
          const promptTokens = data.usage?.prompt_tokens ?? 0;
          const completionTokens = data.usage?.completion_tokens ?? 0;
          const costMicroUsd = Math.round((data.usage?.cost ?? 0) * 1_000_000);
          await ledger?.record({ model, promptTokens, completionTokens, costMicroUsd });
          if (input.cacheKey && cache) await cache.set(input.cacheKey, text, model);
          return { text, model, cached: false, promptTokens, completionTokens, costMicroUsd };
        } catch {
          continue;
        }
      }
      throw new AiUnavailableError("all_models_failed");
    },
  };
}
