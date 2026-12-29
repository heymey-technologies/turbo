import type { Clock } from "./clock.js";

/**
 * Keeps a loaded value in this process for `ttlMs`, one entry per key. For shared reference data only (syllabus, exam
 * catalogue), never for anything that belongs to one learner. Calls that arrive while a load is running share it, and a
 * failed load is not kept. Values are shared between callers, so callers must not change them.
 */
export function ttlCache<V>(o: { clock: Clock; ttlMs: number; maxKeys?: number }): (key: string, load: () => Promise<V>) => Promise<V> {
  const entries = new Map<string, { at: number; value: Promise<V> }>();
  const maxKeys = o.maxKeys ?? 200;
  return (key, load) => {
    const now = o.clock.now().getTime();
    const hit = entries.get(key);
    if (hit && now - hit.at < o.ttlMs) return hit.value;
    const entry = { at: now, value: load() };
    entries.delete(key);
    entries.set(key, entry);
    if (entries.size > maxKeys) {
      const oldest = entries.keys().next().value;
      if (oldest !== undefined) entries.delete(oldest);
    }
    entry.value.catch(() => {
      if (entries.get(key) === entry) entries.delete(key);
    });
    return entry.value;
  };
}
