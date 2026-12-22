/** Price of one model in micro-USD per 1000 tokens. */
export interface ModelPrice {
  inputPer1kMicroUsd: number;
  outputPer1kMicroUsd: number;
}

/** Used for any paid model not in the table: $3 per million input tokens, $15 per million output. Never zero. */
export const PESSIMISTIC_PRICE: ModelPrice = { inputPer1kMicroUsd: 3_000, outputPer1kMicroUsd: 15_000 };

/** `AI_MODEL_PRICES`: `model=inPer1k/outPer1k;model2=...` in micro-USD per 1000 tokens. Malformed entries are skipped. */
export function parseModelPrices(raw: string | undefined): Record<string, ModelPrice> {
  const out: Record<string, ModelPrice> = {};
  for (const part of (raw ?? "").split(";")) {
    const m = /^\s*([^=\s]+)\s*=\s*(\d+)\s*\/\s*(\d+)\s*$/.exec(part);
    if (m) out[m[1] as string] = { inputPer1kMicroUsd: Number(m[2]), outputPer1kMicroUsd: Number(m[3]) };
  }
  return out;
}

/**
 * Estimate in whole micro-USD, rounded up so a reservation is never below the real cost. Listed models use their price,
 * unlisted `:free` models and the placeholder "none" cost nothing, any other unlisted model uses PESSIMISTIC_PRICE.
 */
export function createCostEstimator(prices: Record<string, ModelPrice>) {
  return (model: string, inputTokens: number, outputTokens: number): number => {
    const p = prices[model] ?? (model === "none" || model.endsWith(":free") ? undefined : PESSIMISTIC_PRICE);
    if (!p) return 0;
    return Math.ceil((inputTokens * p.inputPer1kMicroUsd) / 1000) + Math.ceil((outputTokens * p.outputPer1kMicroUsd) / 1000);
  };
}
