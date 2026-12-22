// BOLT-0112 stall: expo challenge + sticker codes through the module interface, with an in-memory repository.
import { describe, expect, it } from "vitest";
import { FakeClock } from "@heymey/testing";
import {
  canRedeemStickerCodes,
  createExpoModule,
  newStickerCode,
  normalizeStickerCode,
  type ChallengeConfig,
  type ExpoChallengeRecord,
  type ExpoRepository,
  type RedeemOutcome,
} from "../../src/modules/practice/index.js";
import type { QuestionWithKey } from "../../src/modules/content/index.js";

const U1 = "00000000-0000-4000-8000-0000000000a1";
const U2 = "00000000-0000-4000-8000-0000000000a2";
const STAFF = "00000000-0000-4000-8000-0000000000f1";
const postId = (i: number) => `00000000-0000-4000-9000-${String(i).padStart(12, "0")}`;
const qid = (i: number) => `5e000000-e001-4000-8000-${String(i).padStart(12, "0")}`;

function bank(n: number): QuestionWithKey[] {
  return Array.from({ length: n }, (_, i) => {
    const source = { citation: "HeyMey original", url: null, pyq: null };
    return {
      question: {
        id: qid(i),
        version: 1,
        topicId: qid(900),
        kind: "single_choice",
        language: "en",
        stem: `Q${i}`,
        options: [
          { id: "a", text: "A" },
          { id: "b", text: "B" },
        ],
        difficulty: 1,
        source,
        affectedNote: null,
      },
      key: { questionId: qid(i), topicId: qid(900), correctOptionIds: ["a"], explanationMarkdown: `Because ${i}.`, whyWrong: {}, source },
    } as QuestionWithKey;
  });
}

class MemRepo implements ExpoRepository {
  challenges = new Map<string, ExpoChallengeRecord>();
  codes = new Map<string, { code: string; reason: string; redeemedAt: Date | null; redeemedBy: string | null }>();
  private n = 0;
  async createChallenge(c: Omit<ExpoChallengeRecord, "id" | "submittedAt">) {
    const id = `00000000-0000-4000-8000-${String(++this.n).padStart(12, "0")}`;
    this.challenges.set(id, { ...c, id, submittedAt: null });
    return id;
  }
  async getChallenge(id: string) {
    return this.challenges.get(id) ?? null;
  }
  scores = new Map<string, number>();
  left = new Map<string, number | null>();
  captures = new Map<string, number>();
  async markSubmitted(id: string, at: Date, score: number, leftApp: number, screenCaptures: number) {
    const c = this.challenges.get(id);
    if (!c || c.submittedAt) return false;
    c.submittedAt = at;
    this.scores.set(id, score);
    this.left.set(id, leftApp);
    this.captures.set(id, screenCaptures);
    return true;
  }
  private attempt(c: ExpoChallengeRecord) {
    return {
      id: c.id,
      score: this.scores.get(c.id) ?? 0,
      total: c.questionIds.length,
      leftApp: this.left.get(c.id) ?? null,
      screenCaptures: this.captures.get(c.id) ?? null,
      submittedAt: c.submittedAt as Date,
    };
  }
  async attemptsOf(userId: string) {
    return [...this.challenges.values()].filter((c) => c.userId === userId && c.submittedAt).map((c) => this.attempt(c));
  }
  async codeOwner(code: string) {
    for (const [userId, c] of this.codes) if (c.code === code) return { userId, code: c.code, redeemedAt: c.redeemedAt };
    return null;
  }
  async stallCounts() {
    const subs = [...this.challenges.values()].filter((c) => c.submittedAt);
    const codes = [...this.codes.values()];
    return {
      started: this.challenges.size,
      submitted: subs.map((c) => ({ ...this.attempt(c), userId: c.userId })),
      issued: codes.length,
      redeemed: codes.filter((c) => c.redeemedAt).length,
      recent: codes.flatMap((c) => (c.redeemedAt ? [{ code: c.code, redeemedAt: c.redeemedAt }] : [])),
    };
  }
  async stickerCodeOf(userId: string) {
    const c = this.codes.get(userId);
    return c ? { code: c.code, redeemedAt: c.redeemedAt } : null;
  }
  async insertStickerCode(userId: string, code: string, reason: string) {
    if (this.codes.has(userId)) return "user_has_code" as const;
    if ([...this.codes.values()].some((c) => c.code === code)) return "code_taken" as const;
    this.codes.set(userId, { code, reason, redeemedAt: null, redeemedBy: null });
    return "ok" as const;
  }
  async redeem(code: string, by: string, at: Date, inTx?: (tx: never) => Promise<void>): Promise<RedeemOutcome> {
    const c = [...this.codes.values()].find((x) => x.code === code);
    if (!c) return { kind: "not_found" };
    if (c.redeemedAt) return { kind: "already" };
    c.redeemedAt = at;
    c.redeemedBy = by;
    if (inTx) await inTx(undefined as never);
    return { kind: "ok", redeemedAt: at };
  }
}

interface FakePost {
  id: string;
  authorId: string;
  kind: string;
  body: string;
  createdAt: Date;
  hidden?: boolean;
}

function setup(opts: { questions?: number; lit?: Set<string>; randoms?: number[]; exam?: string | null; restricted?: boolean; challenge?: ChallengeConfig | null } = {}) {
  const repo = new MemRepo();
  const posts: FakePost[] = [];
  const clock = new FakeClock("2026-12-09T05:00:00.000Z");
  const all = bank(opts.questions ?? 30);
  const randoms = opts.randoms ? [...opts.randoms] : null;
  let seq = 0;
  const expo = createExpoModule({
    repository: repo,
    clock,
    randomInt: (max) => (randoms?.length ? (randoms.shift() as number) : seq++ % max),
    questions: {
      publishedIdsInSet: async () => all.map((q) => q.question.id),
      withKeys: async (ids) => all.filter((q) => ids.includes(q.question.id)),
    },
    lamps: { hasLitLamp: async (userId) => opts.lit?.has(userId) ?? false },
    // Stands in for the feed module's public API; the feed rule itself is tested in feed-stall.spec.ts.
    posts: {
      latestPostsSince: async (pairs, rule) => {
        const out = new Map<string, { id: string; body: string; createdAt: Date }>();
        for (const { userId, since } of pairs) {
          const hit = posts
            .filter((p) => p.authorId === userId && !p.hidden && p.createdAt >= since)
            .filter((p) => (rule.kinds as readonly string[]).includes(p.kind) && p.body.trim().length >= rule.minChars)
            .at(-1);
          if (hit) out.set(userId, hit);
        }
        return out;
      },
      shareComposed: async (userId, body) => {
        if (opts.restricted) throw Object.assign(new Error("restricted"), { code: "FEED_RESTRICTED" });
        posts.push({ id: postId(posts.length + 1), authorId: userId, kind: "milestone", body, createdAt: clock.now() });
        return { id: postId(posts.length) };
      },
    },
    ...("challenge" in opts ? { challenges: { active: async () => opts.challenge ?? null, byId: async () => opts.challenge ?? null } } : {}),
    profile: {
      mainExamName: async () => (opts.exam === undefined ? "TNPSC Group 4" : opts.exam),
      displayName: async (userId) => (userId === U1 ? "Kavi" : "Learner"),
    },
  });
  const post = (authorId: string, kind: string, body: string) =>
    posts.push({ id: postId(posts.length + 1), authorId, kind, body, createdAt: clock.now() });
  return { expo, repo, clock, posts, post };
}

/** Answers every question right (all keys are "a"); `leftApp` is how often the app was left. */
async function pass(expo: ReturnType<typeof setup>["expo"], user: string, leftApp = 0) {
  const c = await expo.startChallenge(user);
  return expo.submit(user, c.challengeId, {
    answers: c.questions.map((q) => ({ questionId: q.id, optionId: "a", ms: 3000 })),
    leftApp,
  });
}

/** Pass cleanly, then share the result: the whole checklist. Returns the code. */
async function earn(expo: ReturnType<typeof setup>["expo"], user: string) {
  await pass(expo, user);
  return (await expo.shareResult(user, {})).stickerCode;
}

describe("expo challenge", () => {
  it("serves 10 distinct questions with 20 seconds each and no answers", async () => {
    const { expo } = setup();
    const c = await expo.startChallenge(U1);
    expect(c.questions).toHaveLength(10);
    expect(new Set(c.questions.map((q) => q.id)).size).toBe(10);
    expect(c.secondsPerQuestion).toBe(20);
    expect(Object.keys(c.questions[0] ?? {}).sort()).toEqual(["id", "options", "stem"]);
    expect(JSON.stringify(c)).not.toContain("Because");
  });

  it("serves what there is when the set has fewer than 10, and refuses an empty set", async () => {
    expect((await setup({ questions: 4 }).expo.startChallenge(U1)).questions).toHaveLength(4);
    await expect(setup({ questions: 0 }).expo.startChallenge(U1)).rejects.toMatchObject({ code: "EXPO_CHALLENGE_UNAVAILABLE" });
  });

  it("grades on the server, counts unanswered as wrong and gives no code below the pass mark", async () => {
    const { expo } = setup();
    const c = await expo.startChallenge(U1);
    const [q0, q1] = c.questions.map((q) => q.id) as [string, string];
    const r = await expo.submit(U1, c.challengeId, {
      answers: [
        { questionId: q0, optionId: "a", ms: 3000 },
        { questionId: q1, optionId: "b", ms: 4000 },
      ],
    });
    expect(r.score).toBe(1);
    expect(r.total).toBe(10);
    expect(r.results).toHaveLength(10);
    expect(r.results[0]).toEqual({ questionId: q0, correct: true, correctOptionId: "a", explanation: expect.stringMatching(/^Because/) });
    expect(r.results[1]?.correct).toBe(false);
    expect(r.results[2]?.correct).toBe(false);
    expect(r.stickerCode).toBeNull();
    expect(r.stickerWithheld).toBe("low_score");
    expect(r.passMark).toBe(6);
    expect(await expo.myStickerCode(U1)).toEqual({ code: null, redeemed: false });
  });

  it("asks for a post after a pass, and withholds when the app was left during the challenge", async () => {
    const { expo } = setup();
    const ok = await pass(expo, U1);
    expect(ok.stickerCode).toBeNull();
    expect(ok.stickerWithheld).toBe("needs_post");
    const left = await pass(expo, U2, 2);
    expect(left.score).toBe(10);
    expect(left.stickerCode).toBeNull();
    expect(left.stickerWithheld).toBe("left_app");
    expect((await pass(expo, U2, 1)).stickerWithheld).toBe("needs_post");
  });

  it("ignores answers to questions that were not in the challenge", async () => {
    const { expo } = setup();
    const c = await expo.startChallenge(U1);
    const r = await expo.submit(U1, c.challengeId, { answers: [{ questionId: qid(777), optionId: "a", ms: 1 }] });
    expect(r.score).toBe(0);
    expect(r.results.map((x) => x.questionId)).toEqual(c.questions.map((q) => q.id));
  });

  it("accepts one submit only, refuses other users and refuses after 15 minutes", async () => {
    const { expo, clock } = setup();
    const c = await expo.startChallenge(U1);
    await expect(expo.submit(U2, c.challengeId, { answers: [] })).rejects.toMatchObject({ code: "EXPO_CHALLENGE_NOT_FOUND" });
    await expo.submit(U1, c.challengeId, { answers: [] });
    await expect(expo.submit(U1, c.challengeId, { answers: [] })).rejects.toMatchObject({ code: "EXPO_CHALLENGE_ALREADY_SUBMITTED" });

    const late = await expo.startChallenge(U2);
    clock.set("2026-12-09T05:15:00.001Z");
    await expect(expo.submit(U2, late.challengeId, { answers: [] })).rejects.toMatchObject({ code: "EXPO_CHALLENGE_EXPIRED" });
  });

  it("keeps the first code when the same user finishes again", async () => {
    const { expo } = setup();
    const a = await earn(expo, U1);
    const b = await pass(expo, U1);
    expect(a).toMatch(/^HM-/);
    expect(b.stickerCode).toBe(a);
    expect(b.stickerWithheld).toBeNull();
  });
});

describe("sticker codes", () => {
  it("has no code before finishing the challenge or lighting a lamp", async () => {
    expect(await setup().expo.myStickerCode(U1)).toEqual({ code: null, redeemed: false });
  });

  it("no longer earns a code for lighting a lamp", async () => {
    const { expo } = setup({ lit: new Set([U1]) });
    expect(await expo.myStickerCode(U1)).toEqual({ code: null, redeemed: false });
  });

  it("retries when a generated code is already taken", async () => {
    // User 1 draws index 0 four times = HM-2222; user 2 first draws the same, then index 1 four times = HM-3333.
    const { expo } = setup({ questions: 1, randoms: [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1] });
    expect(await earn(expo, U1)).toBe("HM-2222");
    expect(await earn(expo, U2)).toBe("HM-3333");
  });

  it("redeems a code once, forgiving case and spaces, with an audit hook", async () => {
    const { expo, clock } = setup();
    const code = String(await earn(expo, U1));
    const audited: string[] = [];
    const r = await expo.redeem(STAFF, `  ${code.toLowerCase()} `, async () => void audited.push(code));
    expect(r).toEqual({ redeemed: true, redeemedAt: clock.now().toISOString() });
    expect(audited).toEqual([code]);
    expect(await expo.myStickerCode(U1)).toEqual({ code, redeemed: true });
    await expect(expo.redeem(STAFF, code)).rejects.toMatchObject({ code: "STICKER_CODE_ALREADY_REDEEMED" });
  });

  it("counts the stall for Desk: started, submitted, passed, issued, redeemed", async () => {
    const { expo } = setup();
    await expo.startChallenge(U1);
    const fail = await expo.startChallenge(U2);
    await expo.submit(U2, fail.challengeId, { answers: [] });
    const code = await earn(expo, U1);
    await expo.redeem(STAFF, String(code));
    await pass(expo, U2);
    const s = await expo.stallStats();
    expect(s).toMatchObject({ challengesStarted: 4, challengesSubmitted: 3, challengesPassed: 2, codesIssued: 1, codesRedeemed: 1 });
    expect(s).toMatchObject({ checklistChallengeDone: 2, checklistPostDone: 1 });
    expect(s.recentRedemptions).toEqual([{ code, redeemedAt: expect.any(String) }]);
  });

  it("refuses unknown or malformed codes", async () => {
    const { expo } = setup();
    await expect(expo.redeem(STAFF, "HM-2345")).rejects.toMatchObject({ code: "STICKER_CODE_NOT_FOUND" });
    await expect(expo.redeem(STAFF, "HM-0OI1")).rejects.toMatchObject({ code: "STICKER_CODE_NOT_FOUND" });
  });
});

describe("sticker code rules", () => {
  it("builds HM- plus 4 characters without 0, O, 1 or I", () => {
    expect(newStickerCode(() => 0)).toBe("HM-2222");
    expect(newStickerCode((max) => max - 1)).toBe("HM-ZZZZ");
  });

  it("normalizes input and rejects ambiguous characters", () => {
    expect(normalizeStickerCode(" hm-7kqx ")).toBe("HM-7KQX");
    expect(normalizeStickerCode("HM-7KQO")).toBeNull();
    expect(normalizeStickerCode("7KQX")).toBeNull();
  });

  it("lets only Ops, Admin and Support agents redeem", () => {
    expect(canRedeemStickerCodes(["OPS"])).toBe(true);
    expect(canRedeemStickerCodes(["SUPPORT_AGENT"])).toBe(true);
    expect(canRedeemStickerCodes(["ADMIN"])).toBe(true);
    expect(canRedeemStickerCodes(["REVIEWER", "ASPIRANT"])).toBe(false);
  });
});

describe("stall checklist (D-2026-11-30-10)", () => {
  it("starts with both steps open and no code", async () => {
    const { expo } = setup();
    const c = await expo.checklist(U1);
    expect(c.steps.map((x) => [x.key, x.done])).toEqual([
      ["challenge", false],
      ["post", false],
    ]);
    expect(c).toMatchObject({ challenge: null, post: null, shareText: null, stickerCode: null, redeemed: false });
  });

  it("does not count a failed or app-left attempt as step 1", async () => {
    const { expo } = setup();
    const c = await expo.startChallenge(U1);
    await expo.submit(U1, c.challengeId, { answers: [] });
    await pass(expo, U1, 2);
    expect((await expo.checklist(U1)).steps[0]?.done).toBe(false);
  });

  it("after a pass, offers server-written share text with the real score and main exam", async () => {
    const { expo } = setup();
    await pass(expo, U1);
    const c = await expo.checklist(U1);
    expect(c.steps[0]).toMatchObject({ key: "challenge", done: true });
    expect(c.challenge).toEqual({ score: 10, total: 10, passMark: 6 });
    expect(c.shareText).toBe("I scored 10/10 in the Expo Challenge on HeyMey. Preparing for TNPSC Group 4.");
    expect(c.steps[1]?.done).toBe(false);
    expect(c.stickerCode).toBeNull();
  });

  it("leaves the exam out when the user has not picked one", async () => {
    const { expo } = setup({ exam: null });
    await pass(expo, U1);
    expect((await expo.checklist(U1)).shareText).toBe("I scored 10/10 in the Expo Challenge on HeyMey.");
  });

  it("issues the code once the result is shared, with the user's own line under the server text", async () => {
    const { expo, posts } = setup();
    await pass(expo, U1);
    const c = await expo.shareResult(U1, { line: "  Group 4 in June!  " });
    expect(posts).toHaveLength(1);
    expect(posts[0]?.body).toBe("I scored 10/10 in the Expo Challenge on HeyMey. Preparing for TNPSC Group 4.\n\nGroup 4 in June!");
    expect(c.steps.every((x) => x.done)).toBe(true);
    expect(c.stickerCode).toMatch(/^HM-[2-9A-HJ-NP-Z]{4}$/);
    expect(c.post?.id).toBe(posts[0]?.id);
    expect(await expo.myStickerCode(U1)).toEqual({ code: c.stickerCode, redeemed: false });
  });

  it("does not post twice when the post step is already done", async () => {
    const { expo, posts } = setup();
    await pass(expo, U1);
    const a = await expo.shareResult(U1, {});
    const b = await expo.shareResult(U1, {});
    expect(posts).toHaveLength(1);
    expect(b.stickerCode).toBe(a.stickerCode);
  });

  it("refuses to share before a clean pass", async () => {
    const { expo, posts } = setup();
    await pass(expo, U1, 3);
    await expect(expo.shareResult(U1, {})).rejects.toMatchObject({ code: "EXPO_CHALLENGE_NOT_PASSED" });
    expect(posts).toHaveLength(0);
  });

  it("refuses an own line with a phone number or longer than 200 characters", async () => {
    const { expo, posts } = setup();
    await pass(expo, U1);
    await expect(expo.shareResult(U1, { line: "call 9876543210" })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await expect(expo.shareResult(U1, { line: "x".repeat(201) })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    expect(posts).toHaveLength(0);
  });

  it("passes on a feed restriction and issues no code", async () => {
    const { expo } = setup({ restricted: true });
    await pass(expo, U1);
    await expect(expo.shareResult(U1, {})).rejects.toMatchObject({ code: "FEED_RESTRICTED" });
    expect((await expo.checklist(U1)).stickerCode).toBeNull();
  });

  it("counts the user's own study post made after the pass ('I already posted')", async () => {
    const { expo, post, clock } = setup();
    post(U1, "text", "Revising Indian polity before the pass");
    clock.set("2026-12-09T05:05:00.000Z");
    await pass(expo, U1);
    expect((await expo.checklist(U1)).steps[1]?.done).toBe(false);
    clock.set("2026-12-09T05:06:00.000Z");
    post(U1, "text", "too short");
    expect((await expo.checklist(U1)).steps[1]?.done).toBe(false);
    post(U1, "study_log", "Finished two hours of aptitude today");
    const c = await expo.checklist(U1);
    expect(c.steps[1]?.done).toBe(true);
    expect(c.post?.body).toBe("Finished two hours of aptitude today");
    expect(c.stickerCode).toMatch(/^HM-/);
  });

  it("does not count a post that a moderator hid", async () => {
    const { expo, posts, clock } = setup();
    await pass(expo, U2);
    posts.push({ id: postId(99), authorId: U2, kind: "text", body: "My Group 4 study plan for June", createdAt: clock.now(), hidden: true });
    expect((await expo.checklist(U2)).stickerCode).toBeNull();
  });

  it("submit hands out the code when the post step is already done from an earlier pass", async () => {
    const { expo } = setup();
    const code = await earn(expo, U1);
    const again = await pass(expo, U1);
    expect(again.stickerCode).toBe(code);
  });
});

describe("Desk code lookup", () => {
  it("shows both checklist ticks and the post by display name before redeeming", async () => {
    const { expo } = setup();
    const code = String(await earn(expo, U1));
    const l = await expo.lookup(` ${code.toLowerCase()}`);
    expect(l).toMatchObject({ code, redeemed: false, redeemedAt: null, challengeDone: true, challengeScore: { score: 10, total: 10 }, postDone: true });
    expect(l.post).toEqual({ displayName: "Kavi", body: expect.stringMatching(/^I scored 10\/10/), createdAt: expect.any(String) });
    expect(JSON.stringify(l)).not.toContain(U1);
    await expo.redeem(STAFF, code);
    expect((await expo.lookup(code)).redeemed).toBe(true);
  });

  it("refuses unknown codes", async () => {
    const { expo } = setup();
    await expect(expo.lookup("HM-2345")).rejects.toMatchObject({ code: "STICKER_CODE_NOT_FOUND" });
    await expect(expo.lookup("nope")).rejects.toMatchObject({ code: "STICKER_CODE_NOT_FOUND" });
  });
});

describe("expo challenge, release 2.1 (strict, exam-relevant, pictures)", () => {
  function withSets(examSetSize: number, examCode: string | null) {
    const general = bank(30);
    const examBank = bank(40).slice(30).map((q) => ({ ...q, question: { ...q.question, stem: `Exam ${q.question.stem}` } }));
    const all = [...general, ...examBank];
    const asked: string[] = [];
    const expo = createExpoModule({
      repository: new MemRepo(),
      clock: new FakeClock("2026-12-09T05:00:00.000Z"),
      randomInt: () => 0,
      questions: {
        publishedIdsInSet: async (setName) => {
          asked.push(setName);
          if (setName === "expo-challenge-ssc-cgl") return examBank.slice(0, examSetSize).map((q) => q.question.id);
          return setName === "expo-challenge-1" ? general.map((q) => q.question.id) : [];
        },
        withKeys: async (ids) => all.filter((q) => ids.includes(q.question.id)),
      },
      lamps: { hasLitLamp: async () => false },
      posts: { latestPostsSince: async () => new Map(), shareComposed: async () => undefined },
      profile: { mainExamName: async () => null, mainExamCode: async () => examCode, displayName: async () => "Learner" },
    });
    return { expo, asked };
  }

  it("draws from the learner's exam set when it has a full challenge", async () => {
    const { expo } = withSets(10, "ssc-cgl");
    const c = await expo.startChallenge(U1);
    expect(c.examCode).toBe("ssc-cgl");
    expect(c.questions.every((q) => q.stem.startsWith("Exam "))).toBe(true);
  });

  it("falls back to the general set when the exam set is short or there is no exam", async () => {
    const short = await withSets(9, "ssc-cgl").expo.startChallenge(U1);
    expect(short.examCode).toBeUndefined();
    expect(short.questions.some((q) => q.stem.startsWith("Exam "))).toBe(false);
    const { expo, asked } = withSets(10, null);
    await expo.startChallenge(U1);
    expect(asked).toEqual(["expo-challenge-1"]);
  });

  it("sends question and option pictures with their alt text", async () => {
    const { expo } = setup({ questions: 10 });
    // bank() has no pictures: the keys must simply be absent, never null.
    const c = await expo.startChallenge(U1);
    expect(c.questions[0]).not.toHaveProperty("imageUrl");
    const pic = { imageUrl: "https://cdn.heymey.app/q.png", imageAlt: "A right triangle" };
    const all = bank(10).map((q) => ({ ...q, question: { ...q.question, ...pic, options: q.question.options.map((o) => ({ ...o, ...pic })) } }));
    const withPics = createExpoModule({
      repository: new MemRepo(),
      clock: new FakeClock("2026-12-09T05:00:00.000Z"),
      randomInt: () => 0,
      questions: { publishedIdsInSet: async () => all.map((q) => q.question.id), withKeys: async (ids) => all.filter((q) => ids.includes(q.question.id)) },
      lamps: { hasLitLamp: async () => false },
      posts: { latestPostsSince: async () => new Map(), shareComposed: async () => undefined },
      profile: { mainExamName: async () => null, displayName: async () => "Learner" },
    });
    const q = (await withPics.startChallenge(U1)).questions[0];
    expect(q).toMatchObject(pic);
    expect(q?.options[0]).toMatchObject(pic);
  });

  it("withholds the sticker when the phone reported a screenshot or recording", async () => {
    const { expo } = setup();
    const c = await expo.startChallenge(U1);
    const r = await expo.submit(U1, c.challengeId, {
      answers: c.questions.map((q) => ({ questionId: q.id, optionId: "a", ms: 3000 })),
      leftApp: 0,
      screenCaptures: 1,
    });
    expect(r.score).toBe(10);
    expect(r.stickerWithheld).toBe("screen_capture");
    expect((await expo.checklist(U1)).steps[0]?.done).toBe(false);
  });
});

const SEASON: ChallengeConfig = {
  id: "00000000-0000-4000-8000-0000000000c1",
  name: "Spring Fest Challenge",
  venueTag: "spring-fest",
  setName: "expo-challenge-spring-fest",
  passShare: 0.8,
  questionCount: 5,
  timeLimitSeconds: 100,
  secondsPerQuestion: 20,
  blockScreenshots: false,
  maxLeaves: 3,
  codePrefix: "SPR",
  perExamSets: false,
};

describe("seasonal challenge (r22)", () => {
  it("serves the running challenge's own settings", async () => {
    const { expo } = setup({ challenge: SEASON });
    const c = await expo.startChallenge(U1);
    expect(c.questions).toHaveLength(5);
    expect(c).toMatchObject({ title: "Spring Fest Challenge", venueTag: "spring-fest", blockScreenshots: false, maxLeaves: 3, timeLimitSeconds: 100, secondsPerQuestion: 20 });
  });

  it("refuses to start when no challenge is running", async () => {
    await expect(setup({ challenge: null }).expo.startChallenge(U1)).rejects.toMatchObject({ code: "EXPO_CHALLENGE_UNAVAILABLE" });
  });

  it("uses its own pass mark, leave allowance and code prefix, and its name in the share text", async () => {
    const { expo } = setup({ challenge: SEASON });
    const r = await pass(expo, U1, 3);
    expect(r).toMatchObject({ score: 5, total: 5, passMark: 4, stickerCode: null, stickerWithheld: "needs_post" });
    const list = await expo.shareResult(U1, {});
    expect(list.shareText).toBe("I scored 5/5 in the Spring Fest Challenge on HeyMey. Preparing for TNPSC Group 4.");
    expect(list.stickerCode).toMatch(/^SPR-[2-9A-HJ-NP-Z]{4}$/);
    expect(normalizeStickerCode(list.stickerCode ?? "")).toBe(list.stickerCode);
  });

  it("withholds when the app was left more often than this challenge allows", async () => {
    const { expo } = setup({ challenge: SEASON });
    expect(await pass(expo, U1, 4)).toMatchObject({ stickerCode: null, stickerWithheld: "left_app" });
  });

  it("does not withhold for screenshots when the challenge does not block them", async () => {
    const { expo } = setup({ challenge: SEASON });
    const c = await expo.startChallenge(U1);
    const r = await expo.submit(U1, c.challengeId, { answers: c.questions.map((q) => ({ questionId: q.id, optionId: "a", ms: 1000 })), leftApp: 0, screenCaptures: 2 });
    expect(r.stickerWithheld).toBe("needs_post");
  });
});
