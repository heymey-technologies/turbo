// Builds the schema part of infra/supabase/sql (files 002-008) and the Prisma baseline migration from the Prisma
// schema, so the SQL the founder runs in the Supabase SQL editor and `prisma migrate deploy` create the same database.
//
//   node tools/gen-supabase-sql.mjs           write the files
//   node tools/gen-supabase-sql.mjs --check   fail if any file is out of date (run after editing packages/db/prisma/schema)
//
// The DDL comes from `prisma migrate diff --from-empty --to-schema prisma/schema --script`. Each statement goes to the
// file of the module that owns its table (one .prisma file per module, no relations across modules, so every foreign
// key stays inside its module's file). Statements are made re-runnable: IF NOT EXISTS, and enums and foreign keys in
// DO blocks that skip duplicates. Hand-written files (001, 009-020) are not touched, except that the part of
// 009_constraints_functions.sql between the BASELINE markers is copied into the baseline migration.
import { execSync } from "node:child_process";
import { readFileSync, readdirSync, writeFileSync, mkdirSync, existsSync } from "node:fs";
import { fileURLToPath } from "node:url";

const root = new URL("../", import.meta.url);
const sqlDir = new URL("infra/supabase/sql/", root);
const schemaDir = new URL("packages/db/prisma/schema/", root);
export const BASELINE = "20261205000000_baseline";
const baselineFile = new URL(`packages/db/prisma/migrations/${BASELINE}/migration.sql`, root);

/** Output files in run order, and the Prisma module files each one holds. */
export const FILES = [
  ["002_core_identity.sql", "Core identity and platform: accounts, sign-in, roles, guardians, audit log, idempotency, rate limits, job queue.", ["_platform", "auth", "users", "roles", "guardian", "audit"]],
  ["003_tracks_content.sql", "Tracks and content: exams, stages, papers, marking schemes, syllabus, topics, lessons, questions, review.", ["exams", "syllabus", "content"]],
  ["004_learning.sql", "Learning: lamps and mastery, practice, Exam Hall mocks, study plan, readiness.", ["mastery", "practice", "exam-hall", "plan", "readiness"]],
  ["005_economy.sql", "Economy and games: Sparks and Points ledgers, XP, trophies, cosmetics, games, referrals.", ["economy", "games", "referrals"]],
  ["006_billing.sql", "Billing and institutions: products, purchases, subscriptions, invoices, refunds, institutions, seats.", ["billing", "institutions"]],
  ["007_social_feed.sql", "Social: feed, follows, squads and chat, moderation, support tickets.", ["feed", "squads", "moderation", "support"]],
  ["008_engagement.sql", "Engagement: notifications, Exam Alerts, focus and study rooms, live ops, analytics, AI.", ["notifications", "engagement", "focus", "liveops", "analytics", "ai", "marketplace"]],
  ["011_auth_methods.sql", "Sign-in methods beyond email OTP: passwords, passkeys (WebAuthn) and their challenges, per-provider daily email send counters. Runs after 010 and before 012 (RLS).", ["auth-methods"]],
];

/** Models built by a later file of their own instead of their module's file, to keep each file small and focused. */
const MOVED = { PasswordCredential: "auth-methods", Passkey: "auth-methods", PasskeyChallenge: "auth-methods", EmailSendCount: "auth-methods" };

function prismaDdl() {
  const cwd = new URL("packages/db/", root);
  const bin = new URL(`node_modules/.bin/prisma${process.platform === "win32" ? ".cmd" : ""}`, cwd);

  // The diff is computed offline; the URL only satisfies the config loader.
  const env = { ...process.env, DIRECT_URL: process.env.DIRECT_URL ?? "postgresql://offline:offline@localhost:1/offline" };
  const cmd = `"${fileURLToPath(bin)}" migrate diff --from-empty --to-schema prisma/schema --script`;
  return execSync(cmd, { cwd, env, encoding: "utf8", stdio: ["ignore", "pipe", "ignore"] });
}

/** Map model and enum names to the module file that declares them, and enums to the models that use them. */
function ownership() {
  const owner = new Map();
  const enumUsers = new Map();
  for (const f of readdirSync(schemaDir).filter((f) => f.endsWith(".prisma"))) {
    const mod = f.replace(/\.prisma$/, "");
    const text = readFileSync(new URL(f, schemaDir), "utf8");
    for (const m of text.matchAll(/^(model|enum) (\w+) \{([\s\S]*?)^\}/gm)) owner.set(m[2], MOVED[m[2]] ?? mod);
  }
  for (const f of readdirSync(schemaDir).filter((f) => f.endsWith(".prisma"))) {
    const text = readFileSync(new URL(f, schemaDir), "utf8");
    for (const m of text.matchAll(/^model (\w+) \{([\s\S]*?)^\}/gm)) {
      const mod = owner.get(m[1]);
      for (const line of m[2].split("\n")) {
        const type = line.trim().split(/\s+/)[1]?.replace(/[?[\]]/g, "");
        if (type && owner.has(type)) (enumUsers.get(type) ?? enumUsers.set(type, new Set()).get(type)).add(mod);
      }
    }
  }
  return { owner, enumUsers };
}

const idempotent = (s) =>
  s
    .replace(/^CREATE TABLE "/, 'CREATE TABLE IF NOT EXISTS "')
    .replace(/^CREATE (UNIQUE )?INDEX "/, (_m, u) => `CREATE ${u ?? ""}INDEX IF NOT EXISTS "`)
    .replace(/^(CREATE TYPE [\s\S]*;|ALTER TABLE [\s\S]*ADD CONSTRAINT [\s\S]*;)$/, (x) => `DO $$ BEGIN\n  ${x.replace(/\n/g, "\n  ")}\nEXCEPTION WHEN duplicate_object THEN NULL; END $$;`);

const tableOf = (s) => (s.match(/^CREATE TABLE "(\w+)"/) ?? s.match(/ON "(\w+)"/) ?? s.match(/^ALTER TABLE "(\w+)"/) ?? [])[1];

export function build(ddl) {
  const { owner, enumUsers } = ownership();
  const order = FILES.flatMap(([, , mods]) => mods);
  const fileOf = (mod) => FILES.find(([, , mods]) => mods.includes(mod));
  const parts = ddl.replace(/\r\n/g, "\n").split(/\n\n(?=-- )/).map((p) => p.trim()).filter(Boolean);
  const buckets = new Map(FILES.map(([name]) => [name, { enums: [], tables: [], indexes: [], fks: [], names: [] }]));
  for (const part of parts) {
    const stmt = part.replace(/^-- .*\n/, "").trim();
    if (/^CREATE SCHEMA/.test(stmt)) continue;
    let mod;
    let kind;
    if (/^CREATE TYPE "(\w+)"/.test(stmt)) {
      const name = stmt.match(/^CREATE TYPE "(\w+)"/)[1];
      // An enum goes to the earliest file that declares or uses it, so it exists before any table needs it.
      mod = [owner.get(name), ...(enumUsers.get(name) ?? [])].sort((a, b) => order.indexOf(a) - order.indexOf(b))[0];
      kind = "enums";
    } else {
      const t = tableOf(stmt);
      mod = owner.get(t);
      kind = /^CREATE TABLE/.test(stmt) ? "tables" : /FOREIGN KEY/.test(stmt) ? "fks" : "indexes";
      if (kind === "tables") buckets.get(fileOf(mod)?.[0])?.names.push(t);
    }
    const file = fileOf(mod);
    if (!file) throw new Error(`no output file for statement: ${stmt.slice(0, 80)} (module ${mod})`);
    buckets.get(file[0])[kind].push(idempotent(stmt));
  }
  const out = new Map();
  for (const [name, about] of FILES) {
    const b = buckets.get(name);
    const tag = name.replace(/\.sql$/, "");
    const list = b.names.map((t) => `'${t}'`).join(", ");
    out.set(
      name,
      [
        `-- ${tag}: ${about}`,
        "-- Generated by tools/gen-supabase-sql.mjs from packages/db/prisma/schema. Do not edit; change the Prisma schema and",
        "-- run `node tools/gen-supabase-sql.mjs`. Safe to run again: every statement skips what already exists.",
        "",
        "BEGIN;",
        "",
        ...(b.enums.length ? ["-- Enums", ...b.enums, ""] : []),
        "-- Tables",
        ...b.tables.flatMap((s) => [s, ""]),
        "-- Indexes",
        ...b.indexes,
        "",
        ...(b.fks.length ? ["-- Foreign keys (inside this module only)", ...b.fks, ""] : []),
        "COMMIT;",
        "",
        "-- Verify: missing must be 0.",
        `SELECT '${tag}' AS file, ${b.names.length} AS expected_tables,`,
        `  ${b.names.length} - count(to_regclass(format('public.%I', t))) AS missing`,
        `FROM unnest(ARRAY[${list}]::text[]) AS t;`,
        "",
      ].join("\n"),
    );
  }
  // The Prisma baseline: extensions, the plain Prisma DDL, then what Prisma cannot express (009's BASELINE part).
  const extras = readFileSync(new URL("009_constraints_functions.sql", sqlDir), "utf8").replace(/\r\n/g, "\n");
  const inner = extras.split("-- BEGIN BASELINE\n")[1]?.split("-- END BASELINE")[0];
  if (!inner) throw new Error("009_constraints_functions.sql has no BASELINE markers");
  out.set(
    "baseline",
    [
      "-- Baseline (squashed 2026-12-05): the whole schema in one migration. Same database as infra/supabase/sql 001-009.",
      "-- On a Supabase project built from those files, do not run this: mark it applied instead (see infra/supabase/sql/README.md):",
      `--   pnpm --filter @heymey/db exec prisma migrate resolve --applied ${BASELINE}`,
      "CREATE EXTENSION IF NOT EXISTS pg_trgm;",
      "CREATE EXTENSION IF NOT EXISTS pgcrypto;",
      "",
      ddl.replace(/\r\n/g, "\n").trim(),
      "",
      "-- What the Prisma schema cannot express (infra/supabase/sql/009_constraints_functions.sql).",
      inner.trim(),
      "",
      "-- Reference rows the app needs to start (the ones the squashed migrations carried), copied from seed files 014,",
      "-- 018 and 019 so a database built by `prisma migrate deploy` (CI, local) behaves like one built from the SQL files.",
      ...baselineSeeds(),
      "",
    ].join("\n"),
  );
  return out;
}

const SEEDED = ["Setting", "TrophyDef", "RolePermission", "Challenge", "CosmeticItem", "DistractingApp"];
function baselineSeeds() {
  return ["014_seed_settings.sql", "018_seed_cosmetics.sql", "019_seed_distracting_apps.sql"].flatMap((f) =>
    readFileSync(new URL(f, sqlDir), "utf8")
      .replace(/\r\n/g, "\n")
      .split(/;\n/)
      .map((s) => s.split("\n").filter((l) => !l.startsWith("--")).join("\n").trim())
      .filter((s) => SEEDED.some((t) => s.startsWith(`INSERT INTO "${t}"`)))
      .map((s) => `${s};`),
  );
}

function main() {
  const check = process.argv.includes("--check");
  const out = build(prismaDdl());
  let stale = 0;
  for (const [name, text] of out) {
    const url = name === "baseline" ? baselineFile : new URL(name, sqlDir);
    const now = existsSync(url) ? readFileSync(url, "utf8").replace(/\r\n/g, "\n") : "";
    if (now === text) continue;
    if (check) {
      console.error(`out of date: ${name === "baseline" ? baselineFile.pathname : name}`);
      stale++;
    } else {
      mkdirSync(new URL(".", url), { recursive: true });
      writeFileSync(url, text);
      console.log(`wrote ${name}`);
    }
  }
  if (stale) {
    console.error("run `node tools/gen-supabase-sql.mjs` and commit the result");
    process.exit(1);
  }
}

if (process.argv[1] && /gen-supabase-sql\.mjs$/.test(process.argv[1])) main();
