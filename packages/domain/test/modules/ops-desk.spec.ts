import { describe, expect, it } from "vitest";
import { createOpsDesk, isOfficialUrl, type DraftRow, type OpsDeskStore } from "../../src/modules/exams/index.js";
import { createLiveopsModule, isLockedFlag, type FlagStore } from "../../src/modules/liveops/index.js";

const OPS1 = { userId: "00000000-0000-7000-8000-000000000001", role: "OPS" };
const OPS2 = { userId: "00000000-0000-7000-8000-000000000002", role: "OPS" };
const T0 = new Date("2026-11-29T10:00:00Z");

function opsSetup() {
  const drafts = new Map<string, DraftRow>();
  const events: string[] = [];
  const audit: string[] = [];
  let n = 0;
  const store: OpsDeskStore = {
    examIdByCode: async (c) => (c === "tnpsc-group-4" ? "exam-1" : null),
    createDraft: async (d) => {
      const row: DraftRow = { ...d, id: `d${++n}`, status: "waiting", decidedBy: null, decidedAt: null, alertId: null };
      drafts.set(row.id, row);
      return row;
    },
    draft: async (id) => drafts.get(id) ?? null,
    drafts: async (s) => [...drafts.values()].filter((d) => d.status === s),
    publishDraft: async (id, _exam, by, at) => {
      const d = drafts.get(id);
      if (!d || d.status !== "waiting") return null;
      Object.assign(d, { status: "published", decidedBy: by, decidedAt: at, alertId: "alert-1" });
      return { alertId: "alert-1" };
    },
    discardDraft: async (id) => {
      const d = drafts.get(id);
      if (!d || d.status !== "waiting") return false;
      d.status = "discarded";
      return true;
    },
    sent: async () => [],
    counts: async () => ({ pendingChanges: 1, draftsWaiting: drafts.size, sentThisWeek: 0 }),
    sources: async () => [],
  };
  const ops = createOpsDesk({
    store,
    audit: { record: async (e) => void audit.push(e.action), recordIn: async () => {} },
    clock: { now: () => T0 },
    events: { publish: async (e) => void events.push(e.type) },
  });
  return { ops, events, audit };
}

const good = {
  examCode: "tnpsc-group-4",
  kind: "notification" as const,
  title: "Group 4 notification out",
  summary: "TNPSC published the Group 4 notification. Apply on the official site.",
  officialUrl: "https://www.tnpsc.gov.in/notifications",
};

describe("Ops Desk alerts (BOLT-0130)", () => {
  it("only official https links are accepted", async () => {
    const { ops } = opsSetup();
    expect(isOfficialUrl("https://tnpsc.gov.in/x")).toBe(true);
    expect(isOfficialUrl("http://tnpsc.gov.in/x")).toBe(false);
    expect(isOfficialUrl("https://coaching.example.com/x")).toBe(false);
    await expect(ops.createDraft(OPS1, { ...good, officialUrl: "https://t.me/leaks" })).rejects.toMatchObject({
      code: "ALERT_SOURCE_NOT_OFFICIAL",
    });
  });

  it("the author cannot publish; a second person can, once", async () => {
    const { ops, events, audit } = opsSetup();
    const d = await ops.createDraft(OPS1, good);
    await expect(ops.approve(OPS1, d.id)).rejects.toMatchObject({ code: "SAME_PERSON_APPROVAL" });
    expect(await ops.approve(OPS2, d.id)).toMatchObject({ status: "published", alertId: "alert-1" });
    expect(events).toEqual(["exams.notification_published"]);
    expect(audit).toEqual(["exam_alert.draft", "exam_alert.publish"]);
    await expect(ops.approve(OPS2, d.id)).rejects.toMatchObject({ code: "EXAM_CHANGE_ALREADY_REVIEWED" });
  });

  it("unknown exams are refused", async () => {
    const { ops } = opsSetup();
    await expect(ops.createDraft(OPS1, { ...good, examCode: "nope" })).rejects.toMatchObject({ code: "EXAM_NOT_FOUND" });
  });
});

describe("Flags and switches (BOLT-0130)", () => {
  function flagSetup() {
    const flags = new Map<string, boolean>();
    const switches = new Map<string, { on: boolean; reason: string | null }>();
    const store: FlagStore = {
      flags: async () => [...flags].map(([key, enabled]) => ({ key, enabled, updatedBy: null, updatedAt: null })),
      setFlag: async (k, e) => void flags.set(k, e),
      switches: async () => [...switches].map(([key, s]) => ({ key, ...s, updatedBy: null, updatedAt: null })),
      setSwitch: async (k, on, reason) => void switches.set(k, { on, reason }),
    };
    return createLiveopsModule({ store, audit: { record: async () => {}, recordIn: async () => {} } });
  }

  it("money flags are locked", async () => {
    const live = flagSetup();
    expect(isLockedFlag("billing.live")).toBe(true);
    expect(isLockedFlag("store.enabled")).toBe(false);
    await expect(live.setFlag(OPS1, "billing.live", true)).rejects.toMatchObject({ code: "FLAG_LOCKED" });
    await live.setFlag(OPS1, "store.enabled", true);
    const view = await live.list();
    expect(view.flags.find((f) => f.key === "store.enabled")?.enabled).toBe(true);
    expect(view.flags.find((f) => f.key === "billing.live")?.locked).toBe(true);
  });

  it("an emergency switch needs a reason to turn on", async () => {
    const live = flagSetup();
    await expect(live.setSwitch(OPS1, "pause_games", true, null)).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await live.setSwitch(OPS1, "pause_games", true, "Duel bug at the stall");
    expect((await live.list()).switches.find((s) => s.key === "pause_games")?.on).toBe(true);
    await expect(live.setSwitch(OPS1, "launch_rockets", true, "why not")).rejects.toMatchObject({ code: "NOT_FOUND" });
  });
});
