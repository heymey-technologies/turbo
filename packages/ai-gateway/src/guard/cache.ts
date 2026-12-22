import type { AiRequest, AiTask } from "../contract.js";
import { abortError } from "./retry.js";
import type { Clock } from "./types.js";

/**
 * Only shared, repeatable outputs are cached. doubt_help and moderate_text carry user text and are never cached,
 * whatever cacheKey a caller passes.
 */
export const CACHEABLE_TASKS: ReadonlySet<AiTask> = new Set<AiTask>(["explain_question", "verify_answer", "weekly_report"]);

export function cacheKeyFor(req: Pick<AiRequest, "task" | "cacheKey">): string | null {
  if (!CACHEABLE_TASKS.has(req.task) || !req.cacheKey) return null;
  return `${req.task}:${req.cacheKey}`;
}

export interface CachedAnswer {
  text: string;
  model: string;
}

export interface AnswerStore {
  /** `allowStale` returns an entry past its TTL (used only when every model is down). */
  get(key: string, opts?: { allowStale?: boolean }): Promise<CachedAnswer | undefined>;
  set(key: string, value: CachedAnswer, ttlMs: number): Promise<void>;
}

export function createMemoryAnswerStore(opts: { maxEntries?: number; clock: Clock }): AnswerStore {
  const max = opts.maxEntries ?? 500;
  const clock = opts.clock;
  const map = new Map<string, CachedAnswer & { expires: number }>();
  return {
    async get(key, o) {
      const e = map.get(key);
      if (!e) return undefined;
      if (e.expires <= clock.now() && !o?.allowStale) return undefined;
      map.delete(key); // refresh recency
      map.set(key, e);
      return { text: e.text, model: e.model };
    },
    async set(key, value, ttlMs) {
      map.delete(key);
      map.set(key, { ...value, expires: clock.now() + ttlMs });
      while (map.size > max) map.delete(map.keys().next().value as string);
    },
  };
}

/** Concurrent identical requests share one in-flight call. Each caller can still abandon its own wait. */
export function createSingleFlight<T>() {
  const inflight = new Map<string, Promise<T>>();
  return {
    run(key: string, fn: () => Promise<T>, signal?: AbortSignal): Promise<T> {
      let p = inflight.get(key);
      if (!p) {
        p = fn().finally(() => inflight.delete(key));
        inflight.set(key, p);
      }
      if (!signal) return p;
      const shared = p;
      return new Promise<T>((resolve, reject) => {
        if (signal.aborted) return reject(abortError());
        const onAbort = () => reject(abortError());
        signal.addEventListener("abort", onAbort, { once: true });
        shared.then(resolve, reject).finally(() => signal.removeEventListener("abort", onAbort));
      });
    },
    size: () => inflight.size,
  };
}
