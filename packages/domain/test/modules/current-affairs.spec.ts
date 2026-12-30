// Current affairs cards: staff write them from an official page, a reviewer publishes, learners read the last 60 days.
import { describe, expect, it } from "vitest";
import { FakeClock } from "@heymey/testing";
import type { AuditEntry } from "../../src/modules/audit/index.js";
import { canPublishCurrentAffairs, canWriteCurrentAffairs, createCurrentAffairs, isOfficialSource, type CardRow, type CurrentAffairsStore } from "../../src/modules/exams/index.js";
import type { Actor } from "../../src/shared/ports.js";

const uuid = (n: number) => `0199f5a0-0000-7000-8000-${String(n).padStart(12, "0")}`;
const editor: Actor = { userId: uuid(901), role: "CREATOR" };
const otherEditor: Actor = { userId: uuid(902), role: "CREATOR" };
const reviewer: Actor = { userId: uuid(903), role: "REVIEWER" };

const input = {
  title: "Cabinet approves a new rail line",
  summary: "The Union Cabinet approved a new rail line. The release gives its length and cost.",
  category: "national" as const,
  eventDate: "2026-12-28",
  sourceName: "PIB",
  sourceUrl: "https://pib.gov.in/release/1",
  examCodes: [] as string[],
};

/** Same rules as the Prisma store, in memory. `follows` maps a learner to exam codes. */
class MemStore implements CurrentAffairsStore {
  rows: CardRow[] = [];
  follows = new Map<string, string[]>();
  reads = 0;
  tableMissing = false;
  async examCodesOf(userId: string) {
    return this.follows.get(userId) ?? [];
  }
  async knownExams(codes: string[]) {
    return codes.filter((c) => ["ssc-cgl", "tnpsc-group-4"].includes(c));
  }
  async list(q: Parameters<CurrentAffairsStore["list"]>[0]) {
    if (this.tableMissing) return null;
    this.reads++;
    return this.rows
      .filter((r) => (!q.status || r.status === q.status) && (!q.createdBy || r.createdBy === q.createdBy) && (!q.category || r.category === q.category))
      .filter((r) => (!q.since || r.eventDate >= q.since) && (!q.forExams || r.examCodes.length === 0 || r.examCodes.some((c) => q.forExams!.includes(c))))
      .sort((a, b) => (a.eventDate + a.id < b.eventDate + b.id ? 1 : -1))
      .filter((r) => !q.after || r.eventDate < q.after.eventDate || (r.eventDate === q.after.eventDate && r.id < q.after.id))
      .slice(0, q.limit);
  }
  async find(id: string) {
    return this.rows.find((r) => r.id === id) ?? null;
  }
  async create(data: Parameters<CurrentAffairsStore["create"]>[0], log: Parameters<CurrentAffairsStore["create"]>[1]) {
    const row: CardRow = { ...data, id: uuid(this.rows.length + 1), publishedBy: null, publishedAt: null };
    await log(undefined as never, row.id);
    this.rows.push(row);
    return row;
  }
  async change(id: string, from: Parameters<CurrentAffairsStore["change"]>[1], data: Partial<CardRow>, log: Parameters<CurrentAffairsStore["change"]>[3]) {
    const i = this.rows.findIndex((r) => r.id === id && from.status.includes(r.status) && (!from.updatedAt || r.updatedAt.getTime() === from.updatedAt.getTime()));
    if (i < 0) return null;
    await log(undefined as never, id);
    return (this.rows[i] = { ...this.rows[i]!, ...data });
  }
}

function setup(cacheMs = 0) {
  const store = new MemStore();
  const clock = new FakeClock("2026-12-30T06:30:00.000Z");
  const audited: AuditEntry[] = [];
  const api = createCurrentAffairs({ store, clock, cacheMs, audit: { recordIn: async (_tx, e) => void audited.push(e) } });
  const publish = async (over: Partial<typeof input> = {}) => {
    const c = await api.create(editor, { ...input, ...over });
    clock.advance(1000);
    return api.publish(reviewer, c.id, c.updatedAt);
  };
  return { store, clock, audited, api, publish };
}
const page = { limit: 20 };

describe("official sources only", () => {
  it("accepts https pages on government domains and the exam bodies' own sites", () => {
    for (const url of ["https://pib.gov.in/x", "https://gov.in/", "https://www.tn.gov.in/a?b=1", "https://ctet.nic.in/", "https://ibps.in/", "https://ugcnet.nta.ac.in/n"]) {
      expect(isOfficialSource(url), url).toBe(true);
    }
  });

  it("refuses http, look-alike hosts, news sites and anything that is not a web address", () => {
    for (const url of [
      "http://pib.gov.in/x", "https://pib.gov.in.example.com/", "https://fakegov.in/", "https://notnic.in/", "https://thehindu.com/x",
      "https://pib.gov.in@example.com/", "https://user:pw@pib.gov.in/", "javascript:alert(1)", "pib.gov.in", "",
    ]) {
      expect(isOfficialSource(url), url).toBe(false);
    }
  });
});

describe("writing cards", () => {
  it("saves a draft, audited, and no learner sees it", async () => {
    const s = setup();
    const c = await s.api.create(editor, input);
    expect(c).toMatchObject({ status: "draft", publishedAt: null, title: input.title });
    expect(s.audited).toMatchObject([{ action: "current_affairs.create", target: `current_affairs_card:${c.id}` }]);
    expect((await s.api.mine(uuid(1), page)).items).toEqual([]);
  });

  it("refuses an unofficial source, an unknown exam and an event that has not happened yet", async () => {
    const s = setup();
    await expect(s.api.create(editor, { ...input, sourceUrl: "https://example.com/x" })).rejects.toMatchObject({ code: "ALERT_SOURCE_NOT_OFFICIAL" });
    await expect(s.api.create(editor, { ...input, examCodes: ["ssc-cgl", "no-such"] })).rejects.toMatchObject({ code: "EXAM_NOT_FOUND" });
    await expect(s.api.create(editor, { ...input, eventDate: "2026-12-31" })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    expect(s.store.rows).toEqual([]);
  });

  it("today is the day in India, not in UTC", async () => {
    const s = setup();
    s.clock.set("2026-12-30T19:00:00.000Z"); // 00:30 on 31 December in India
    await expect(s.api.create(editor, { ...input, eventDate: "2026-12-31" })).resolves.toMatchObject({ eventDate: "2026-12-31" });
  });

  it("an editor sees and edits only their own cards; a reviewer sees and edits all", async () => {
    const s = setup();
    const c = await s.api.create(editor, input);
    await expect(s.api.edit(otherEditor, c.id, input)).rejects.toMatchObject({ code: "FORBIDDEN" });
    expect((await s.api.desk(otherEditor, page)).items).toEqual([]);
    expect((await s.api.desk(reviewer, page)).items).toHaveLength(1);
    await expect(s.api.edit(reviewer, c.id, { ...input, title: "A corrected title" })).resolves.toMatchObject({ title: "A corrected title" });
  });

  it("a published card cannot be edited; a withdrawn one becomes a draft again", async () => {
    const s = setup();
    const c = await s.publish();
    await expect(s.api.edit(reviewer, c.id, input)).rejects.toMatchObject({ code: "STUDIO_NOT_DRAFT" });
    await s.api.withdraw(reviewer, c.id);
    await expect(s.api.edit(reviewer, c.id, input)).resolves.toMatchObject({ status: "draft", publishedAt: null });
  });
});

describe("publishing", () => {
  it("only reviewers and admins publish; editors, reviewers and admins write", () => {
    expect(["CREATOR", "REVIEWER", "OPS", "ADMIN", "ASPIRANT"].filter((r) => canPublishCurrentAffairs([r]))).toEqual(["REVIEWER", "ADMIN"]);
    expect(["CREATOR", "REVIEWER", "OPS", "ADMIN", "ASPIRANT"].filter((r) => canWriteCurrentAffairs([r]))).toEqual(["CREATOR", "REVIEWER", "ADMIN"]);
  });

  it("publishes and withdraws, audited each time", async () => {
    const s = setup();
    const c = await s.publish();
    expect(c).toMatchObject({ status: "published", publishedAt: s.clock.now().toISOString() });
    expect((await s.api.mine(uuid(1), page)).items.map((i) => i.id)).toEqual([c.id]);
    await s.api.withdraw(reviewer, c.id);
    expect((await s.api.mine(uuid(1), page)).items).toEqual([]);
    expect(s.audited.map((a) => a.action)).toEqual(["current_affairs.create", "current_affairs.publish", "current_affairs.withdraw"]);
  });

  it("refuses a card that changed after the reviewer read it", async () => {
    const s = setup();
    const read = await s.api.create(editor, input);
    s.clock.advance(1000);
    await s.api.edit(editor, read.id, { ...input, title: "Something else now" });
    await expect(s.api.publish(reviewer, read.id, read.updatedAt)).rejects.toMatchObject({ code: "ALREADY_REVIEWED" });
    expect((await s.api.mine(uuid(1), page)).items).toEqual([]);
  });

  it("refuses a second publish, a withdraw of a draft and an unknown card", async () => {
    const s = setup();
    const c = await s.publish();
    await expect(s.api.publish(reviewer, c.id, c.updatedAt)).rejects.toMatchObject({ code: "ALREADY_REVIEWED" });
    const draft = await s.api.create(editor, input);
    await expect(s.api.withdraw(reviewer, draft.id)).rejects.toMatchObject({ code: "ALREADY_REVIEWED" });
    await expect(s.api.withdraw(reviewer, uuid(999))).rejects.toMatchObject({ code: "NOT_FOUND" });
  });
});

describe("the learner's list", () => {
  it("holds cards for the learner's exams and for every exam, and nothing about staff", async () => {
    const s = setup();
    const all = await s.publish();
    const ssc = await s.publish({ examCodes: ["ssc-cgl"] });
    await s.publish({ examCodes: ["tnpsc-group-4"] });
    s.store.follows.set(uuid(1), ["ssc-cgl"]);
    const { items } = await s.api.mine(uuid(1), page);
    expect(items.map((i) => i.id).sort()).toEqual([all.id, ssc.id].sort());
    expect(Object.keys(items[0]!).sort()).toEqual(["category", "eventDate", "id", "sourceName", "sourceUrl", "summary", "title"]);
  });

  it("goes back 60 days", async () => {
    const s = setup();
    await s.publish({ eventDate: "2026-10-31" });
    await s.publish({ eventDate: "2026-10-30" });
    expect((await s.api.mine(uuid(1), page)).items.map((i) => i.eventDate)).toEqual(["2026-10-31"]);
  });

  it("pages newest event first without repeats, and filters by category", async () => {
    const s = setup();
    for (const eventDate of ["2026-12-01", "2026-12-03", "2026-12-03", "2026-12-02"]) await s.publish({ eventDate });
    await s.publish({ eventDate: "2026-12-04", category: "sports" as never });
    const first = await s.api.mine(uuid(1), { limit: 3 });
    expect(first.items.map((i) => i.eventDate)).toEqual(["2026-12-04", "2026-12-03", "2026-12-03"]);
    const second = await s.api.mine(uuid(1), { limit: 3, cursor: first.nextCursor! });
    expect(second.items.map((i) => i.eventDate)).toEqual(["2026-12-02", "2026-12-01"]);
    expect(second.nextCursor).toBeNull();
    expect((await s.api.mine(uuid(1), { limit: 3, category: "sports" })).items).toHaveLength(1);
  });

  it("learners of the same exams share one database read until the cache runs out", async () => {
    const s = setup(5 * 60_000);
    await s.publish();
    for (const u of [1, 2, 3]) s.store.follows.set(uuid(u), u === 3 ? ["tnpsc-group-4"] : ["ssc-cgl"]);
    for (const u of [1, 2, 1]) await s.api.mine(uuid(u), page);
    expect(s.store.reads).toBe(1);
    await s.api.mine(uuid(3), page);
    expect(s.store.reads).toBe(2);
    s.clock.advanceMinutes(5);
    await s.api.mine(uuid(1), page);
    expect(s.store.reads).toBe(3);
  });

  it("before the SQL has been run the list is empty and Desk is told so", async () => {
    const s = setup();
    s.store.tableMissing = true;
    expect(await s.api.mine(uuid(1), page)).toEqual({ items: [], nextCursor: null });
    expect(await s.api.desk(reviewer, page)).toEqual({ ready: false, items: [], nextCursor: null });
  });
});
