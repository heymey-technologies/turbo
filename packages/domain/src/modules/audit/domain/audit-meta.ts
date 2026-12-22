import { createHash } from "node:crypto";

/** Who, where and how serious: derived once at write time so the log stays readable and never holds a raw address. */
export type AuditSeverity = "info" | "notice" | "warning" | "critical";

/**
 * Coarse, salted hash of a network address. IPv4 keeps the first three parts, IPv6 the first three groups, so a person
 * on the same network maps to the same value while the address itself cannot be read back. Null when there is no address.
 */
export function coarseIpHash(ip: string | undefined, salt: string): string | null {
  if (!ip) return null;
  const clean = ip.replace(/^::ffff:/i, "");
  let coarse: string;
  if (clean.includes(":")) coarse = clean.split(":").slice(0, 3).join(":");
  else coarse = clean.split(".").slice(0, 3).join(".");
  return createHash("sha256").update(`${salt}|${coarse}`).digest("hex").slice(0, 16);
}

/** "Chrome 131 on Windows": browser, major version and system only. The raw header is never stored. */
export function summarizeUserAgent(ua: string | undefined): string | null {
  if (!ua) return null;
  const browser =
    /Edg\/(\d+)/.exec(ua)?.[1] !== undefined
      ? `Edge ${/Edg\/(\d+)/.exec(ua)?.[1]}`
      : /OPR\/(\d+)/.exec(ua)
        ? `Opera ${/OPR\/(\d+)/.exec(ua)?.[1]}`
        : /Firefox\/(\d+)/.exec(ua)
          ? `Firefox ${/Firefox\/(\d+)/.exec(ua)?.[1]}`
          : /Chrome\/(\d+)/.exec(ua)
            ? `Chrome ${/Chrome\/(\d+)/.exec(ua)?.[1]}`
            : /Version\/(\d+).*Safari/.exec(ua)
              ? `Safari ${/Version\/(\d+)/.exec(ua)?.[1]}`
              : "Unknown browser";
  const system = /Windows/.test(ua)
    ? "Windows"
    : /Android/.test(ua)
      ? "Android"
      : /iPhone|iPad|iOS/.test(ua)
        ? "iOS"
        : /Mac OS X/.test(ua)
          ? "macOS"
          : /Linux/.test(ua)
            ? "Linux"
            : "an unknown system";
  return `${browser} on ${system}`;
}

const CRITICAL = /^(role\.(grant|revoke)|staff\.(disable|enable)|permission\.|refund\.|auth\.totp_reset|flag\.|switch\.)/;
const WARNING = /(\.(delete|discard|reject|revoke|hide|remove|archive|withdraw)|override|\.disable)/;
const NOTICE = /\.(create|publish|approve|edit|update|set|redeem|invite|resend|send)/;

/** Critical: access and money. Warning: something taken away. Notice: a normal change. Info: everything else. */
export function severityOf(action: string): AuditSeverity {
  if (CRITICAL.test(action)) return "critical";
  if (WARNING.test(action)) return "warning";
  if (NOTICE.test(action)) return "notice";
  return "info";
}

/** "user:abc" -> { entityType: "user", entityId: "abc" }. */
export function entityOf(target: string | undefined): { entityType: string | null; entityId: string | null } {
  if (!target) return { entityType: null, entityId: null };
  const i = target.indexOf(":");
  if (i <= 0) return { entityType: target, entityId: null };
  return { entityType: target.slice(0, i), entityId: target.slice(i + 1) };
}

const CSV_RISKY = /^[=+\-@\t\r]/;
/** One CSV cell. Cells that would run as a formula in a spreadsheet are prefixed so they stay plain text. */
export function csvCell(v: unknown): string {
  const raw = v === null || v === undefined ? "" : typeof v === "string" ? v : typeof v === "object" ? JSON.stringify(v) : String(v);
  const safe = CSV_RISKY.test(raw) ? `'${raw}` : raw;
  return /[",\n\r]/.test(safe) ? `"${safe.replace(/"/g, '""')}"` : safe;
}

export function csvLine(cells: readonly unknown[]): string {
  return cells.map(csvCell).join(",");
}
