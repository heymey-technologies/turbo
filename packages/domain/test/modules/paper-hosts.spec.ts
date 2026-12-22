import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { describe, expect, it } from "vitest";
import { officialHostLoader } from "../../src/modules/content/application/paper-hosts.js";
import { ARCHIVE_HOSTS, isOfficialPaperUrl, OFFICIAL_PAPER_HOSTS } from "../../src/modules/content/application/past-papers.js";

describe("official paper hosts", () => {
  it("static list covers every host of every source seeded enabled in sql 020", () => {
    const sql = readFileSync(fileURLToPath(new URL("../../../../infra/supabase/sql/020_seed_paper_sources.sql", import.meta.url)), "utf8");
    const seed = sql.slice(sql.indexOf("INSERT INTO \"PaperSource\""), sql.indexOf("-- END SEED"));
    const missing: string[] = [];
    for (const line of seed.split("\n")) {
      const hosts = /ARRAY\[([^\]]*)\]::text\[\], '[a-z]+', '\{/.exec(line)?.[1];
      if (!hosts || /, (false), '/.test(line.slice(line.indexOf("::jsonb")))) continue; // sources seeded off are left to the table
      for (const m of hosts.matchAll(/'([^']+)'/g)) {
        if (ARCHIVE_HOSTS.includes(m[1]!)) continue; // bytes are read there, but it is never accepted as a source
        if (!OFFICIAL_PAPER_HOSTS.includes(m[1]!)) missing.push(m[1]!);
      }
    }
    expect(missing).toEqual([]);
    expect(isOfficialPaperUrl("https://www.rrbcdg.gov.in/a.pdf")).toBe(true);
    expect(isOfficialPaperUrl("https://bank.sbi/x.pdf")).toBe(true);
    expect(isOfficialPaperUrl("https://web.archive.org/web/2020id_/https://upsc.gov.in/a.pdf")).toBe(false);
  });

  it("reads hosts from the source table, caches them, and refreshes after the ttl", async () => {
    let calls = 0;
    let now = 0;
    const load = officialHostLoader({ enabledHosts: async () => { calls++; return ["new.example.gov.in"]; } }, () => now, 1000);
    expect(await load()).toEqual(["new.example.gov.in"]);
    now = 500;
    await load();
    expect(calls).toBe(1);
    now = 1500;
    await load();
    expect(calls).toBe(2);
    expect(isOfficialPaperUrl("https://new.example.gov.in/p.pdf", await load())).toBe(true);
    expect(isOfficialPaperUrl("https://www.tnpsc.gov.in/p.pdf", await load())).toBe(false);
  });

  it("falls back to the static list when the table is empty or unreadable", async () => {
    expect(await officialHostLoader({ enabledHosts: async () => [] }, () => 0)()).toBe(OFFICIAL_PAPER_HOSTS);
    expect(await officialHostLoader({ enabledHosts: async () => { throw new Error("db down"); } }, () => 0)()).toBe(OFFICIAL_PAPER_HOSTS);
  });
});
