/**
 * Vercel Web Analytics custom events. Names only, plus a source tag and a platform word.
 * Never emails, names or free text. Does nothing when the analytics script is not loaded.
 */
type Va = (cmd: "event", payload: { name: string; data?: Record<string, string> }) => void;

export function track(name: string, data?: Record<string, string | null | undefined>): void {
  if (typeof window === "undefined") return;
  const va = (window as unknown as { va?: Va }).va;
  if (typeof va !== "function") return;
  const clean: Record<string, string> = {};
  for (const [k, v] of Object.entries(data ?? {})) if (typeof v === "string" && v) clean[k] = v;
  va("event", Object.keys(clean).length ? { name, data: clean } : { name });
}
