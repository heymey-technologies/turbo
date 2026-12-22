/**
 * Private calendar subscription feed (ADR 0016). Instead of Google sign-in, each learner can make a secret link
 * (`/v1/calendar/{token}.ics`) that Google Calendar, Apple Calendar or Outlook subscribe to. Only a SHA-256 hash of
 * the token is stored, so a database leak does not leak working links; a new link replaces the old one.
 *
 * The feed has exam dates (all-day) and open planner tasks for the next 14 days, laid out one after another from
 * 18:00 India time with a 10 minute gap, like the "Add to calendar" file in the app.
 */
import { createHash, timingSafeEqual } from "node:crypto";
import { DomainError } from "../../../shared/index.js";

export const FEED_DAYS = 14;
const IST = 5.5 * 3600 * 1000;
const BLOCK_START_MINUTES = 18 * 60;
const DEFAULT_BLOCK_MINUTES = 45;
const GAP_MINUTES = 10;
const TOKEN_RE = /^[A-Za-z0-9_-]{43}$/;

export interface FeedTask {
  id: string;
  day: string;
  title: string;
  subject: string | null;
  plannedMinutes: number | null;
  done: boolean;
}

export interface CalendarFeedStore {
  set(userId: string, tokenHash: string, at: Date): Promise<void>;
  get(userId: string): Promise<{ tokenHash: string; createdAt: Date } | null>;
  /** The user whose link has this hash (a unique index lookup), or null. */
  byHash(tokenHash: string): Promise<string | null>;
  revoke(userId: string): Promise<boolean>;
  tasksBetween(userId: string, fromDay: string, toDay: string): Promise<FeedTask[]>;
}

export interface CalendarFeedDeps {
  store: CalendarFeedStore;
  now: () => Date;
  random: (bytes: number) => Buffer;
}

export const hashFeedToken = (token: string) => createHash("sha256").update(token, "utf8").digest("hex");

export async function issue(d: CalendarFeedDeps, userId: string) {
  const token = d.random(32).toString("base64url");
  await d.store.set(userId, hashFeedToken(token), d.now());
  return { token };
}

export async function status(d: CalendarFeedDeps, userId: string) {
  const r = await d.store.get(userId);
  return { active: r !== null, createdAt: r?.createdAt ?? null };
}

export async function revoke(d: CalendarFeedDeps, userId: string) {
  return { revoked: await d.store.revoke(userId) };
}

/** The owner of a feed token. Refuses malformed tokens before touching the database. */
export async function resolve(d: CalendarFeedDeps, token: string): Promise<string> {
  if (!TOKEN_RE.test(token)) throw new DomainError("CALENDAR_FEED_NOT_FOUND");
  const hash = hashFeedToken(token);
  const userId = await d.store.byHash(hash);
  const row = userId ? await d.store.get(userId) : null;
  if (!userId || !row || !timingSafeEqual(Buffer.from(row.tokenHash, "hex"), Buffer.from(hash, "hex")))
    throw new DomainError("CALENDAR_FEED_NOT_FOUND");
  return userId;
}

/** Days (YYYY-MM-DD, India time) covered by the feed. */
export function feedRange(now: Date): { from: string; to: string } {
  const from = new Date(now.getTime() + IST);
  const to = new Date(from.getTime() + (FEED_DAYS - 1) * 86400000);
  return { from: from.toISOString().slice(0, 10), to: to.toISOString().slice(0, 10) };
}

const two = (n: number) => String(n).padStart(2, "0");
const dateOnly = (day: string) => day.replaceAll("-", "");
const utc = (t: Date) =>
  `${t.getUTCFullYear()}${two(t.getUTCMonth() + 1)}${two(t.getUTCDate())}T${two(t.getUTCHours())}${two(t.getUTCMinutes())}${two(t.getUTCSeconds())}Z`;

/** RFC 5545 3.3.11 text escaping. Newlines become a literal \n, so text can never start a new field. */
export const icsEscape = (s: string) =>
  s
    .replaceAll("\\", "\\\\")
    .replaceAll(";", "\\;")
    .replaceAll(",", "\\,")
    .replace(/\r\n|\r|\n/g, "\\n");

/** RFC 5545 3.1 line folding at 75 characters. */
function fold(line: string): string {
  if (line.length <= 75) return line;
  const parts = [line.slice(0, 75)];
  for (let i = 75; i < line.length; i += 74) parts.push(` ${line.slice(i, i + 74)}`);
  return parts.join("\r\n");
}

export function buildFeedIcs(input: {
  now: Date;
  exams: { examCode: string; title: string; examDate: string }[];
  tasks: FeedTask[];
}): string {
  const stamp = utc(input.now);
  const lines = [
    "BEGIN:VCALENDAR",
    "VERSION:2.0",
    "PRODID:-//HeyMey//Study calendar//EN",
    "CALSCALE:GREGORIAN",
    "METHOD:PUBLISH",
    "X-WR-CALNAME:HeyMey study plan",
    "REFRESH-INTERVAL;VALUE=DURATION:PT6H",
    "X-PUBLISHED-TTL:PT6H",
  ];
  const event = (uid: string, when: string[], summary: string, description: string) =>
    lines.push(
      "BEGIN:VEVENT",
      `UID:${uid}@heymey.app`,
      `DTSTAMP:${stamp}`,
      ...when,
      fold(`SUMMARY:${icsEscape(summary)}`),
      fold(`DESCRIPTION:${icsEscape(description)}`),
      "END:VEVENT",
    );
  for (const e of input.exams) {
    const next = new Date(Date.parse(`${e.examDate}T00:00:00Z`) + 86400000).toISOString().slice(0, 10);
    event(
      `exam-${e.examCode}-${e.examDate}`,
      [`DTSTART;VALUE=DATE:${dateOnly(e.examDate)}`, `DTEND;VALUE=DATE:${dateOnly(next)}`],
      e.title,
      "Check the official notification for the exam time and centre. From HeyMey.",
    );
  }
  const byDay = new Map<string, FeedTask[]>();
  for (const t of input.tasks) if (!t.done) byDay.set(t.day, [...(byDay.get(t.day) ?? []), t]);
  for (const [day, tasks] of [...byDay.entries()].sort(([a], [b]) => a.localeCompare(b))) {
    let at = Date.parse(`${day}T00:00:00Z`) - IST + BLOCK_START_MINUTES * 60000;
    for (const t of tasks) {
      const end = at + (t.plannedMinutes ?? DEFAULT_BLOCK_MINUTES) * 60000;
      event(
        `task-${t.id}`,
        [`DTSTART:${utc(new Date(at))}`, `DTEND:${utc(new Date(end))}`],
        t.subject ? `Study ${t.subject}: ${t.title}` : `Study: ${t.title}`,
        "Planned in the HeyMey planner.",
      );
      at = end + GAP_MINUTES * 60000;
    }
  }
  lines.push("END:VCALENDAR");
  return `${lines.join("\r\n")}\r\n`;
}
