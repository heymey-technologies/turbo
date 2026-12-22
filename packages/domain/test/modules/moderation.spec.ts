import { describe, expect, it } from "vitest";
import {
  createModerationModule,
  GUIDELINES,
  isActive,
  sanctionFor,
  type AppealRow,
  type CaseRow,
  type ModerationStore,
  type SanctionRow,
} from "../../src/modules/moderation/index.js";

const AUTHOR = "00000000-0000-7000-8000-000000000001";
const REPORTER = "00000000-0000-7000-8000-000000000002";
const MOD1 = { userId: "00000000-0000-7000-8000-000000000008", role: "MODERATOR" };
const MOD2 = { userId: "00000000-0000-7000-8000-000000000009", role: "MODERATOR" };
const T0 = new Date("2026-11-29T10:00:00Z");

function setup() {
  const cases = new Map<string, CaseRow>();
  const sanctions = new Map<string, SanctionRow>();
  const appeals = new Map<string, AppealRow>();
  const audit: string[] = [];
  let n = 0;
  const store: ModerationStore = {
    fileReport: async (i) => {
      const found = [...cases.values()].find((c) => c.targetId === i.targetId);
      if (found) {
        found.reporterCount++;
        return { caseId: found.id, isNew: false };
      }
      const id = `c${++n}`;
      cases.set(id, {
        id,
        targetKind: i.targetKind,
        targetId: i.targetId,
        targetUserId: i.targetUserId,
        snapshot: i.snapshot,
        context: null,
        squadName: i.squadName,
        status: "waiting",
        autoFlagged: i.autoFlagged,
        reporterCount: 1,
        action: null,
        reasonShown: null,
        internalNote: null,
        decidedBy: null,
        decidedAt: null,
        createdAt: T0,
        reasons: [i.reason],
      });
      return { caseId: id, isNew: true };
    },
    counts: async () => ({ waiting: 0, autoFlagged: 0, actionedToday: 0, appealsOpen: 0 }),
    cases: async (_t, _o, _l, kinds) => {
      const items = [...cases.values()].filter((c) => !kinds || kinds.includes(c.targetKind));
      return { items, total: items.length };
    },
    case: async (id) => cases.get(id) ?? null,
    reports: async () => [],
    casesForUser: async (u) => [...cases.values()].filter((c) => c.targetUserId === u),
    decide: async (id, d) => {
      const c = cases.get(id);
      if (!c || c.status !== "waiting") return false;
      Object.assign(c, { status: d.status, action: d.action, reasonShown: d.reasonShown, decidedBy: d.by, decidedAt: d.at });
      return true;
    },
    addSanction: async (s) => {
      const id = `s${++n}`;
      const row: SanctionRow = { id, userId: s.userId, kind: s.kind, reason: s.reason, until: s.until, caseId: s.caseId, createdAt: s.createdAt, liftedAt: null };
      sanctions.set(id, row);
      return row;
    },
    sanction: async (id) => sanctions.get(id) ?? null,
    sanctionsForUser: async (u) => [...sanctions.values()].filter((s) => s.userId === u),
    liftSanction: async (id, _by, at) => {
      const s = sanctions.get(id);
      if (!s || s.liftedAt) return false;
      s.liftedAt = at;
      return true;
    },
    appeals: async () => ({ items: [...appeals.values()], total: appeals.size }),
    appeal: async (id) => appeals.get(id) ?? null,
    appealsForUser: async (u) => [...appeals.values()].filter((a) => a.userId === u),
    createAppeal: async (a) => {
      if ([...appeals.values()].some((x) => x.sanctionId === a.sanctionId)) return null;
      const row: AppealRow = { id: `a${++n}`, sanctionId: a.sanctionId, userId: a.userId, message: a.message, status: "open", note: null, decidedAt: null, createdAt: a.at };
      appeals.set(row.id, row);
      return row;
    },
    targetsWithStatus: async (kind, status) => [...cases.values()].filter((c) => c.targetKind === kind && c.status === status).map((c) => c.targetId),
    restoreTarget: async (kind, id) => {
      const c = [...cases.values()].find((x) => x.targetKind === kind && x.targetId === id && x.status === "actioned");
      if (!c) return false;
      c.status = "dismissed";
      return true;
    },
    actionedTargets: async (kind, ids) => [...cases.values()].filter((c) => c.targetKind === kind && ids.includes(c.targetId) && c.status === "actioned").map((c) => c.targetId),
    decideAppeal: async (id, status, _by, note, at) => {
      const a = appeals.get(id);
      if (!a || a.status !== "open") return false;
      Object.assign(a, { status, note, decidedAt: at });
      return true;
    },
  };
  const mod = createModerationModule({
    store,
    audit: { record: async (e) => void audit.push(e.action), recordIn: async () => {} },
    people: { person: async () => ({ displayName: "Selvi", joinedAt: T0 }), idForEmail: async () => null },
    now: () => T0,
  });
  return { mod, cases, sanctions, audit };
}

const report = { targetKind: "chat_message", targetId: "m1", targetUserId: AUTHOR, snapshot: "rude text", context: null, squadName: "Group 4 Tigers", reporterId: REPORTER, reason: "harassment", note: null, autoFlagged: false };

describe("Moderation (BOLT-0129)", () => {
  it("reports on the same item join one case; self-harm is flagged first", async () => {
    const { mod, cases } = setup();
    const a = await mod.fileReport(report);
    const b = await mod.fileReport({ ...report, reporterId: "x" });
    expect(b).toEqual({ caseId: a.caseId, isNew: false });
    expect(cases.get(a.caseId)?.reporterCount).toBe(2);
    const s = await mod.fileReport({ ...report, targetId: "m2", reason: "self_harm" });
    expect(cases.get(s.caseId)?.autoFlagged).toBe(true);
  });

  it("an action needs a guideline reason and creates a timed sanction", async () => {
    const { mod } = setup();
    const { caseId } = await mod.fileReport(report);
    await expect(mod.decide(MOD1, caseId, { action: "mute_24h", reasonShown: "made up" })).rejects.toMatchObject({
      code: "MODERATION_REASON_REQUIRED",
    });
    const r = await mod.decide(MOD1, caseId, { action: "mute_24h", reasonShown: GUIDELINES[0] });
    expect(r.sanction?.until?.toISOString()).toBe("2026-11-30T10:00:00.000Z");
    expect((await mod.activeRestrictions(AUTHOR)).map((s) => s.kind)).toEqual(["mute"]);
    await expect(mod.decide(MOD2, caseId, { action: "dismiss" })).rejects.toMatchObject({ code: "CASE_ALREADY_DECIDED" });
  });

  it("dismiss needs no reason and creates no sanction", async () => {
    const { mod, sanctions } = setup();
    const { caseId } = await mod.fileReport(report);
    expect((await mod.decide(MOD1, caseId, { action: "dismiss" })).status).toBe("dismissed");
    expect(sanctions.size).toBe(0);
  });

  it("one appeal per sanction; the deciding moderator cannot decide it; overturn lifts", async () => {
    const { mod, sanctions } = setup();
    const { caseId } = await mod.fileReport(report);
    const { sanction } = await mod.decide(MOD1, caseId, { action: "suspend", reasonShown: GUIDELINES[1] });
    const sid = sanction?.id ?? "";
    await expect(mod.appeal(REPORTER, sid, "This is not my sanction at all")).rejects.toMatchObject({ code: "NOT_FOUND" });
    const ap = await mod.appeal(AUTHOR, sid, "I was quoting someone else, sorry.");
    await expect(mod.appeal(AUTHOR, sid, "Second try at appealing this")).rejects.toMatchObject({ code: "APPEAL_EXISTS" });
    await expect(mod.decideAppeal(MOD1, ap.id, "overturn", null)).rejects.toMatchObject({ code: "APPEAL_SAME_MODERATOR" });
    await mod.decideAppeal(MOD2, ap.id, "overturn", "Context shows a quote");
    expect(sanctions.get(sid)?.liftedAt).toEqual(T0);
    expect(await mod.activeRestrictions(AUTHOR)).toEqual([]);
  });

  it("warnings are records, not limits; expired mutes are inactive", () => {
    const at = new Date("2026-12-01T00:00:00Z");
    const base = { id: "s", userId: AUTHOR, reason: "r", caseId: null, createdAt: T0, liftedAt: null };
    expect(isActive({ ...base, kind: "warn", until: null }, at)).toBe(false);
    expect(isActive({ ...base, kind: "mute", until: sanctionFor("mute_24h", T0)?.until ?? null }, at)).toBe(false);
    expect(isActive({ ...base, kind: "mute", until: sanctionFor("mute_7d", T0)?.until ?? null }, at)).toBe(true);
  });
});

describe("Moderation of the feed (plan v2 Phase 4)", () => {
  const post = { ...report, targetKind: "post", targetId: "p1", squadName: null };

  it("the feed scope lists only post and comment cases", async () => {
    const { mod } = setup();
    await mod.fileReport(report);
    await mod.fileReport(post);
    await mod.fileReport({ ...post, targetKind: "post_comment", targetId: "pc1" });
    const feed = await mod.cases("waiting", 0, 20, "feed");
    expect(feed.items.map((c) => c.targetKind).sort()).toEqual(["post", "post_comment"]);
    expect((await mod.cases("waiting", 0, 20)).total).toBe(3);
  });

  it("hiding a reported post makes it an actioned target, so the feed drops it", async () => {
    const { mod } = setup();
    const { caseId } = await mod.fileReport(post);
    await mod.decide(MOD1, caseId, { action: "hide", reasonShown: GUIDELINES[2] });
    expect([...(await mod.actionedTargets("post", ["p1", "p2"]))]).toEqual(["p1"]);
    expect((await mod.actionedTargets("post_comment", ["p1"])).size).toBe(0);
  });

  it("a moderator can hide a post they found: a case is filed, decided as hide and audited", async () => {
    const { mod, cases, audit, sanctions } = setup();
    const r = await mod.staffHide(MOD1, { targetKind: "post", targetId: "p9", targetUserId: AUTHOR, snapshot: "spam link", reasonShown: GUIDELINES[2] });
    expect(r.status).toBe("actioned");
    const c = cases.get(r.id)!;
    expect(c).toMatchObject({ targetKind: "post", action: "hide", reasonShown: GUIDELINES[2], decidedBy: MOD1.userId });
    expect(audit).toContain("moderation.hide");
    expect(sanctions.size).toBe(0);
    expect((await mod.actionedTargets("post", ["p9"])).has("p9")).toBe(true);
  });

  it("a staff hide needs a guideline reason and cannot repeat", async () => {
    const { mod } = setup();
    const input = { targetKind: "post", targetId: "p9", targetUserId: AUTHOR, snapshot: "x", reasonShown: "because" };
    await expect(mod.staffHide(MOD1, input)).rejects.toMatchObject({ code: "MODERATION_REASON_REQUIRED" });
    await mod.staffHide(MOD1, { ...input, reasonShown: GUIDELINES[0] });
    await expect(mod.staffHide(MOD2, { ...input, reasonShown: GUIDELINES[0] })).rejects.toMatchObject({ code: "CASE_ALREADY_DECIDED" });
  });
});
