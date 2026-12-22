import { AiTimeoutError, ProviderHttpError, isAbortError } from "./types.js";

export interface RetryOptions {
  /** Hard cap on retries after the first attempt. Default 2, never above 5. */
  maxRetries?: number;
  baseDelayMs?: number;
  maxDelayMs?: number;
  /** A provider Retry-After above this is capped to it. */
  maxRetryAfterMs?: number;
  /** Total elapsed cap across all attempts and sleeps. */
  totalBudgetMs?: number;
  /** 0..1, injectable for tests. */
  random?: () => number;
  /** Clock for the elapsed cap. The gateway always passes its injected clock. */
  now?: () => number;
  sleep?: (ms: number, signal?: AbortSignal) => Promise<void>;
  signal?: AbortSignal;
}

export function abortError(): Error {
  const e = new Error("aborted");
  e.name = "AbortError";
  return e;
}

export function isRetryable(e: unknown): boolean {
  if (e instanceof AiTimeoutError || isAbortError(e)) return false;
  if (e instanceof ProviderHttpError) return e.status === 429 || e.status >= 500;
  // Network failures (fetch rejects with TypeError, resets, DNS) are worth another go.
  return e instanceof Error;
}

export function defaultSleep(ms: number, signal?: AbortSignal): Promise<void> {
  return new Promise((resolve, reject) => {
    if (signal?.aborted) return reject(abortError());
    const onAbort = () => {
      clearTimeout(t);
      reject(abortError());
    };
    const t = setTimeout(() => {
      signal?.removeEventListener("abort", onAbort);
      resolve();
    }, ms);
    signal?.addEventListener("abort", onAbort, { once: true });
  });
}

/** Exponential backoff with full jitter, honouring a capped Retry-After. Retries only 429, 5xx and network errors. */
export async function withRetry<T>(fn: (attempt: number) => Promise<T>, opts: RetryOptions = {}): Promise<T> {
  const maxRetries = Math.max(0, Math.min(opts.maxRetries ?? 2, 5));
  const base = opts.baseDelayMs ?? 300;
  const maxDelay = opts.maxDelayMs ?? 4000;
  const maxRetryAfter = opts.maxRetryAfterMs ?? 5000;
  const total = opts.totalBudgetMs ?? Infinity;
  const random = opts.random ?? Math.random;
  const now = opts.now ?? (() => 0); // without a clock the elapsed cap is not enforced
  const sleep = opts.sleep ?? defaultSleep;
  const started = now();

  for (let attempt = 0; ; attempt++) {
    if (opts.signal?.aborted) throw abortError();
    try {
      return await fn(attempt);
    } catch (e) {
      if (attempt >= maxRetries || !isRetryable(e)) throw e;
      let delay = Math.round(random() * Math.min(maxDelay, base * 2 ** attempt));
      if (e instanceof ProviderHttpError && e.retryAfterMs !== undefined) {
        delay = Math.max(delay, Math.min(e.retryAfterMs, maxRetryAfter));
      }
      if (now() - started + delay >= total) throw e;
      await sleep(delay, opts.signal);
    }
  }
}
