import { OFFICIAL_PAPER_HOSTS } from "./past-papers.js";

/** Where the allowlist comes from: hosts of the enabled PaperSource rows. */
export interface HostSource {
  enabledHosts(): Promise<string[]>;
}

export type HostLoader = () => Promise<readonly string[]>;

/**
 * The allowlist of official hosts: the enabled PaperSource rows, cached for `ttlMs`; the static list when the table is
 * empty or cannot be read, so a database hiccup never opens or closes the gate by accident.
 */
export function officialHostLoader(src: HostSource, nowMs: () => number, ttlMs = 5 * 60_000): HostLoader {
  let cached: { hosts: readonly string[]; at: number } | null = null;
  return async () => {
    const t = nowMs();
    if (cached && t - cached.at < ttlMs) return cached.hosts;
    let hosts: readonly string[];
    try {
      const rows = (await src.enabledHosts()).map((h) => h.toLowerCase());
      hosts = rows.length > 0 ? rows : OFFICIAL_PAPER_HOSTS;
    } catch {
      hosts = OFFICIAL_PAPER_HOSTS;
    }
    cached = { hosts, at: t };
    return hosts;
  };
}
