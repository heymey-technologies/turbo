import { describe, expect, it } from "vitest";
import {
  archiveChallenge,
  challengeProblem,
  createChallenge,
  phaseOf,
  publishChallenge,
  slugOf,
  toRunnerConfig,
  updateChallenge,
  type ChallengeDeps,
  type ChallengeInput,
  type ChallengeRow,
  type ChallengeStore,
} from "../../src/modules/liveops/application/challenges.js";

const input: ChallengeInput = {
  name: "Spring Fest Challenge",
  venueTag: "spring-fest",
  startsAt: new Date("2027-01-10T04:00:00Z"),
  endsAt: new Date("2027-01-12T16:00:00Z"),
  passPercent: 60,
  questionCount: 10,
  timeLimitSeconds: 200,
  blockScreenshots: true,
  maxLeaves: 1,
  codePrefix: "SPR",
};
const actor = { userId: "u1", role: "OPS" };

function harness(activeQuestions = 12) {
  const rows = new Map<string, ChallengeRow>();
  const audits: { action: string; before?: unknown; after?: unknown }[] = [];
  let n = 0;
  const store: ChallengeStore = {
    list: async () => [...rows.values()],
    get: async (id) => rows.get(id) ?? null,
    insert: async (r) => {
      const row: ChallengeRow = { ...r, id: `c${++n}`, perExamSets: false, createdAt: r.at, updatedAt: r.at };
      rows.set(row.id, row);
      return row;
    },
    update: async (id, patch, at) => {
      const row = { ...rows.get(id)!, ...patch, updatedAt: at } as ChallengeRow;
      rows.set(id, row);
      return row;
    },
    prefixTakenBy: async (p) => [...rows.values()].find((r) => r.codePrefix === p && r.status !== "archived")?.id ?? null,
    slugTaken: async (s) => [...rows.values()].some((r) => r.slug === s),
    liveAt: async () => null,
  };
  const d: ChallengeDeps = {
    store,
    questions: { activeIn: async () => activeQuestions },
    audit: { record: async (e) => void audits.push(e), recordIn: async () => {} },
    now: () => new Date("2027-01-01T00:00:00Z"),
  };
  return { d, rows, audits };
}

describe("challenge rules", () => {
  it("accepts a sound challenge and names the first problem otherwise", () => {
    expect(challengeProblem(input)).toBeNull();
    expect(challengeProblem({ ...input, endsAt: input.startsAt })?.field).toBe("endsAt");
    expect(challengeProblem({ ...input, passPercent: 0 })?.field).toBe("passPercent");
    expect(challengeProblem({ ...input, timeLimitSeconds: 20 })?.field).toBe("timeLimitSeconds");
    expect(challengeProblem({ ...input, codePrefix: "ab1" })?.field).toBe("codePrefix");
    expect(challengeProblem({ ...input, questionCount: 2 })?.field).toBe("questionCount");
    expect(challengeProblem({ ...input, name: " " })?.field).toBe("name");
  });
  it("makes a plain slug", () => {
    expect(slugOf("Spring Fest 2027 — Coimbatore!")).toBe("spring-fest-2027-coimbatore");
  });
  it("describes where a challenge is in time", () => {
    const now = new Date("2027-01-11T00:00:00Z");
    const t = { startsAt: input.startsAt, endsAt: input.endsAt };
    expect(phaseOf({ ...t, status: "draft" }, now)).toBe("draft");
    expect(phaseOf({ ...t, status: "live" }, now)).toBe("running");
    expect(phaseOf({ ...t, status: "live" }, new Date("2027-01-01T00:00:00Z"))).toBe("scheduled");
    expect(phaseOf({ ...t, status: "live" }, new Date("2027-02-01T00:00:00Z"))).toBe("ended");
    expect(phaseOf({ ...t, status: "archived" }, now)).toBe("archived");
  });
});

describe("challenge lifecycle", () => {
  it("creates a draft with its own set name and audits it", async () => {
    const h = harness();
    const c = await createChallenge(h.d, actor, input);
    expect(c).toMatchObject({ status: "draft", slug: "spring-fest-challenge", setName: "expo-challenge-spring-fest-challenge", codePrefix: "SPR" });
    expect(h.audits.map((a) => a.action)).toEqual(["challenge.create"]);
  });
  it("refuses a prefix another challenge uses, and invalid input", async () => {
    const h = harness();
    await createChallenge(h.d, actor, input);
    await expect(createChallenge(h.d, actor, { ...input, name: "Other" })).rejects.toMatchObject({ code: "CHALLENGE_PREFIX_TAKEN" });
    await expect(createChallenge(h.d, actor, { ...input, name: "Third", codePrefix: "X" })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
  });
  it("gives two same-named challenges different slugs", async () => {
    const h = harness();
    await createChallenge(h.d, actor, input);
    const b = await createChallenge(h.d, actor, { ...input, codePrefix: "SPT" });
    expect(b.slug).toBe("spring-fest-challenge-2");
  });
  it("publishes only with enough active questions", async () => {
    const low = harness(4);
    const c = await createChallenge(low.d, actor, input);
    await expect(publishChallenge(low.d, actor, c.id)).rejects.toMatchObject({ code: "CHALLENGE_NOT_READY" });
    const ok = harness(10);
    const c2 = await createChallenge(ok.d, actor, input);
    expect((await publishChallenge(ok.d, actor, c2.id)).status).toBe("live");
    expect(ok.audits.map((a) => a.action)).toEqual(["challenge.create", "challenge.publish"]);
  });
  it("edits with before and after, but keeps the prefix of a live challenge", async () => {
    const h = harness();
    const c = await createChallenge(h.d, actor, input);
    const edited = await updateChallenge(h.d, actor, c.id, { passPercent: 70 });
    expect(edited.passPercent).toBe(70);
    expect(h.audits.at(-1)).toMatchObject({ action: "challenge.update", before: { passPercent: 60 }, after: { passPercent: 70 } });
    await publishChallenge(h.d, actor, c.id);
    await expect(updateChallenge(h.d, actor, c.id, { codePrefix: "NEW" })).rejects.toMatchObject({ code: "CHALLENGE_LOCKED" });
  });
  it("archives and then locks", async () => {
    const h = harness();
    const c = await createChallenge(h.d, actor, input);
    expect((await archiveChallenge(h.d, actor, c.id)).status).toBe("archived");
    await expect(updateChallenge(h.d, actor, c.id, { passPercent: 50 })).rejects.toMatchObject({ code: "CHALLENGE_LOCKED" });
    await expect(publishChallenge(h.d, actor, c.id)).rejects.toMatchObject({ code: "CHALLENGE_LOCKED" });
    await expect(archiveChallenge(h.d, actor, "missing")).rejects.toMatchObject({ code: "CHALLENGE_NOT_FOUND" });
  });
  it("hands practice a runner config with a pass share and seconds per question", async () => {
    const h = harness();
    const c = await createChallenge(h.d, actor, input);
    expect(toRunnerConfig(c)).toMatchObject({ id: c.id, passShare: 0.6, secondsPerQuestion: 20, codePrefix: "SPR", name: "Spring Fest Challenge" });
  });
});
