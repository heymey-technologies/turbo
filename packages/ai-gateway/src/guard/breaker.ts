import type { Clock } from "./types.js";

export type BreakerState = "closed" | "open" | "half_open";

export interface BreakerOptions {
  failureThreshold?: number;
  windowMs?: number;
  coolDownMs?: number;
  /** Inject the shared kernel clock; there is no wall-clock default in this package. */
  clock: Clock;
}

interface Entry {
  failures: number[];
  openedAt: number | null;
  probing: boolean;
}

/** One breaker per key (use `provider:model`). Closed -> open on N failures in a window -> half-open after a cool-down. */
export function createBreakers(opts: BreakerOptions) {
  const threshold = opts.failureThreshold ?? 5;
  const windowMs = opts.windowMs ?? 60_000;
  const coolDownMs = opts.coolDownMs ?? 30_000;
  const clock = opts.clock;
  const entries = new Map<string, Entry>();
  const get = (k: string): Entry => {
    let e = entries.get(k);
    if (!e) entries.set(k, (e = { failures: [], openedAt: null, probing: false }));
    return e;
  };

  function state(key: string): BreakerState {
    const e = get(key);
    if (e.openedAt === null) return "closed";
    return clock.now() - e.openedAt >= coolDownMs ? "half_open" : "open";
  }

  return {
    state,
    /** True when a call may go ahead. In half-open exactly one probe is allowed at a time. */
    canRequest(key: string): boolean {
      const s = state(key);
      if (s === "closed") return true;
      if (s === "open") return false;
      const e = get(key);
      if (e.probing) return false;
      e.probing = true;
      return true;
    },
    onSuccess(key: string): void {
      const e = get(key);
      e.failures = [];
      e.openedAt = null;
      e.probing = false;
    },
    onFailure(key: string): void {
      const e = get(key);
      const t = clock.now();
      if (e.openedAt !== null) {
        // A failed half-open probe re-opens for a fresh cool-down.
        e.openedAt = t;
        e.probing = false;
        return;
      }
      e.failures = e.failures.filter((f) => t - f < windowMs);
      e.failures.push(t);
      if (e.failures.length >= threshold) e.openedAt = t;
    },
    /** A probe that ended without a verdict (caller cancelled) must not wedge half-open. */
    onNeutral(key: string): void {
      get(key).probing = false;
    },
  };
}
export type Breakers = ReturnType<typeof createBreakers>;
