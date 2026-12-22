// Private calendar subscription feed (ADR 0016): a secret link any calendar app can subscribe to, no Google sign-in.
import { describe, expect, it } from "vitest";
import {
  buildFeedIcs,
  createCalendarFeedModule,
  hashFeedToken,
  type CalendarFeedStore,
} from "../../src/modules/focus/index.js";

const U = "00000000-0000-7000-8000-000000000001";

function setup() {
  const rows = new Map<string, { tokenHash: string; createdAt: Date }>();
  const store: CalendarFeedStore = {
    set: async (userId, tokenHash, at) => void rows.set(userId, { tokenHash, createdAt: at }),
    get: async (userId) => rows.get(userId) ?? null,
    byHash: async (h) => [...rows.entries()].find(([, v]) => v.tokenHash === h)?.[0] ?? null,
    revoke: async (userId) => rows.delete(userId),
    tasksBetween: async () => [],
  };
  let i = 0;
  const api = createCalendarFeedModule({
    store,
    now: () => new Date("2026-11-30T10:00:00Z"),
    random: () => Buffer.alloc(32, ++i),
  });
  return { api, rows };
}

describe("calendar feed link", () => {
  it("makes a long random token, stores only its hash, and resolves the token back to the user", async () => {
    const { api, rows } = setup();
    const { token } = await api.issue(U);
    expect(token).toMatch(/^[A-Za-z0-9_-]{43}$/);
    expect(rows.get(U)?.tokenHash).toBe(hashFeedToken(token));
    expect(rows.get(U)?.tokenHash).not.toContain(token);
    expect(await api.resolve(token)).toBe(U);
  });

  it("a new link replaces the old one, and a revoked or malformed link is not found", async () => {
    const { api } = setup();
    const first = (await api.issue(U)).token;
    const second = (await api.issue(U)).token;
    await expect(api.resolve(first)).rejects.toMatchObject({ code: "CALENDAR_FEED_NOT_FOUND" });
    expect(await api.resolve(second)).toBe(U);
    await api.revoke(U);
    await expect(api.resolve(second)).rejects.toMatchObject({ code: "CALENDAR_FEED_NOT_FOUND" });
    await expect(api.resolve("short")).rejects.toMatchObject({ code: "CALENDAR_FEED_NOT_FOUND" });
    expect(await api.status(U)).toEqual({ active: false, createdAt: null });
  });
});

describe("calendar feed content", () => {
  const now = new Date("2026-11-30T10:00:00Z");

  it("has exam dates as all-day entries and open planner tasks as evening blocks in India time", () => {
    const ics = buildFeedIcs({
      now,
      exams: [{ examCode: "TNPSC_G4", title: "TNPSC Group 4 exam", examDate: "2026-12-20" }],
      tasks: [
        { id: "t1", day: "2026-12-01", title: "Algebra", subject: "Maths", plannedMinutes: 60, done: false },
        { id: "t2", day: "2026-12-01", title: "Done one", subject: null, plannedMinutes: 30, done: true },
        { id: "t3", day: "2026-12-01", title: "Polity notes", subject: null, plannedMinutes: null, done: false },
      ],
    });
    const lines = ics.split("\r\n");
    expect(lines[0]).toBe("BEGIN:VCALENDAR");
    expect(lines).toContain("DTSTART;VALUE=DATE:20261220");
    expect(lines).toContain("DTEND;VALUE=DATE:20261221");
    expect(lines).toContain("SUMMARY:TNPSC Group 4 exam");
    // 18:00 IST = 12:30 UTC; 60 minutes, a 10 minute gap, then a default 45 minute block.
    expect(lines).toContain("DTSTART:20261201T123000Z");
    expect(lines).toContain("DTEND:20261201T133000Z");
    expect(lines).toContain("DTSTART:20261201T134000Z");
    expect(lines).toContain("DTEND:20261201T142500Z");
    expect(ics).not.toContain("Done one");
    expect(lines.filter((l) => l === "BEGIN:VEVENT")).toHaveLength(3);
    expect(lines.at(-2)).toBe("END:VCALENDAR");
  });

  it("escapes text so a task title cannot inject calendar fields", () => {
    const ics = buildFeedIcs({
      now,
      exams: [],
      tasks: [
        { id: "t1", day: "2026-12-01", title: "a\r\nX-EVIL:1;b,c", subject: null, plannedMinutes: 30, done: false },
      ],
    });
    expect(ics).toContain("SUMMARY:Study: a\\nX-EVIL:1\\;b\\,c");
    expect(ics.split("\r\n")).not.toContain("X-EVIL:1");
  });
});
