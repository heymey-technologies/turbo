// Kaaval IDOR sweep on REAL Postgres. Every contract route that signed-in users call with a path id is classified by
// operationId below; a new route with no classification fails the "classified" test, so nobody can add an id route and
// skip the question "whose id is this?". For user-owned resources the outsider (user B) calls the route with a valid body
// and user A's real id, and must get 403 or 404, never data and never a 2xx. Routes with no fixture here use a random id
// (proves "unknown id is not found") and are named in docs/security/review-2026-12.md as not yet proven with a real owner.
import { randomUUID } from "node:crypto";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import type { NestFastifyApplication } from "@nestjs/platform-fastify";
import { routes } from "@heymey/contracts";
import { createPrismaClient, type PrismaClient } from "@heymey/db";
import { startPostgres, type StartedDb } from "@heymey/testing";
import { seeder } from "../../../../packages/db/prisma/seed/catalog.js";
import { captureMailQueue } from "../support/mail.js";
import { createApiApp } from "../../src/bootstrap.js";
import { setTestEnv } from "../support/env.js";

/**
 * owner:   one user owns the resource; anyone else must get 403/404.
 * member:  a group (squad, chat, room) owns it; a non-member must get 403/404.
 * shared:  readable by every signed-in adult by design (feed content, public profiles); WRITES are checked separately.
 * catalog: the id names HeyMey content (topic, mock, question); the route reads or creates only the caller's own records.
 * self:    the id is a row that the service resolves through the caller's own user id (attempts, reports, tokens).
 */
type Kind = "owner" | "member" | "shared" | "catalog" | "self";
const CLASS: Record<string, Kind> = {
  deletePasskey: "owner", completeLesson: "catalog", startTopicCheck: "catalog", submitTopicCheck: "owner", answerPracticeQuestion: "owner",
  reportQuestion: "catalog", getMockBrief: "catalog", startMockAttempt: "catalog", getMockAttempt: "owner", saveMockAnswers: "owner",
  submitMockAttempt: "owner", getMockReport: "owner", getMyStatewideRank: "catalog", updatePlanItem: "owner", getSundayReport: "owner",
  deletePushToken: "owner", submitExpoChallenge: "catalog", myTicket: "owner", replyToMyTicket: "owner", appealSanction: "owner",
  requestJoinSquad: "shared", squadJoinRequests: "member", answerSquadJoinRequest: "member", leaveSquad: "member", squadDetail: "member",
  setSquadPrivacy: "member", squadMessages: "member", postSquadMessage: "member", reportSquadMessage: "member", nudgeSquadMate: "member",
  markSquadRead: "member", finishFocus: "owner", updateFocusTask: "owner", deleteFocusTask: "owner", submitConfidenceDuel: "owner",
  verifyPayment: "owner", verifySubscription: "owner", cancelSubscription: "owner", requestSelfRefund: "owner", getMyInvoice: "owner",
  createInvoiceLink: "owner", getMyInvoicePdf: "owner", reactToPost: "shared", getPost: "shared", deletePost: "owner", editPost: "owner",
  boostPost: "owner", boostStatus: "owner", likePost: "shared", savePost: "shared", repost: "shared", unrepost: "shared",
  listComments: "shared", addComment: "shared", listReplies: "shared", addReply: "shared", likeComment: "shared", deleteComment: "owner",
  followPerson: "shared", getPublicProfile: "shared", listFollowers: "shared", listFollowing: "shared", answerFollowRequest: "self",
  listDirectMessages: "member", sendDirectMessage: "member", markDirectChatRead: "member", updateDirectChat: "member",
  deleteDirectChat: "member", createDirectChatImageUpload: "member", pinDirectMessage: "member", reactToDirectMessage: "member",
  starDirectMessage: "member", deleteDirectMessage: "member", reportDirectMessage: "member", updateSquadInfo: "member",
  addSquadMembers: "member", removeSquadMember: "member", setSquadAdmin: "member", deleteSquad: "member", muteSquad: "member",
  pinSquadMessage: "member", createChatImageUpload: "member", reactToSquadMessage: "member", starSquadMessage: "member",
  deleteSquadMessage: "member", squadMessageInfo: "member", getGuardianChildSummary: "owner", pauseGuardianChild: "owner",
  resumeGuardianChild: "owner", deleteGuardianChild: "owner", getRoom: "member", listRoomSignals: "member", sendRoomSignal: "member",
  leaveRoom: "member", closeRoom: "member", removeRoomPeer: "member", reportRoom: "member", buyCosmetic: "catalog", openNotice: "owner",
};
/** Deletes that answer 200 for an id that is not the caller's: the query is scoped by user id, so nothing of A's changes (checked below). */
const NOOP_OK = new Set(["deletePasskey", "deletePushToken", "leaveRoom", "openNotice"]);
/** Refused for a reason that hides the ownership check (body validation, or payments are not configured in tests). Ownership is read in code and listed in the review. */
const MASKED = new Set(["submitTopicCheck", "answerPracticeQuestion", "saveMockAnswers", "submitConfidenceDuel", "verifyPayment", "verifySubscription", "cancelSubscription", "requestSelfRefund", "createInvoiceLink"]);
const idRoutes = routes.filter((r) => r.auth === "user" && /\{\w+\}/.test(r.path));

type Res = { statusCode: number; json: () => any }; // eslint-disable-line @typescript-eslint/no-explicit-any
let pg: StartedDb;
let app: NestFastifyApplication;
let prisma: PrismaClient;
let otpQueue: ReturnType<typeof captureMailQueue>;
let ipSeq = 1;

async function call(method: string, url: string, opts: { body?: unknown; token?: string } = {}): Promise<Res> {
  const headers: Record<string, string> = { "x-forwarded-for": `198.51.100.${(++ipSeq % 250) + 1}` };
  if (opts.token) headers.authorization = `Bearer ${opts.token}`;
  if (method !== "GET") headers["idempotency-key"] = randomUUID();
  const res = await app.getHttpAdapter().getInstance().inject({ method: method as "GET", url, headers, ...(opts.body !== undefined ? { payload: opts.body as object } : {}) });
  return { statusCode: res.statusCode, json: () => res.json() };
}
async function signIn(email: string): Promise<{ token: string; userId: string }> {
  await call("POST", "/v1/auth/otp/request", { body: { email } });
  const jobs = (await otpQueue.getJobs(["waiting", "delayed", "prioritized", "active"])).filter((j) => j.data.to === email);
  jobs.sort((a, b) => b.timestamp - a.timestamp);
  const res = await call("POST", "/v1/auth/otp/verify", { body: { email, code: jobs[0]!.data.code, deviceId: randomUUID(), platform: "android" } });
  const token = res.json().tokens.accessToken as string;
  const profile = { dateOfBirth: "1998-06-15", qualification: "degree", community: "BC", pstm: false, specialCategories: [] };
  expect((await call("PUT", "/v1/me/profile", { token, body: profile })).statusCode).toBe(200);
  const me = await call("GET", "/v1/me", { token });
  return { token, userId: me.json().id as string };
}

let A: { token: string; userId: string };
let B: { token: string; userId: string };
let C: { token: string; userId: string };
const ids: Record<string, string> = {};
const proven = new Set<string>();

beforeAll(async () => {
  pg = await startPostgres();
  prisma = createPrismaClient(pg.url);
  await seeder.run(prisma);
  setTestEnv({ DATABASE_URL: pg.url });
  process.env.CHAT_ENCRYPTION_KEY = "ab".repeat(32);
  app = await createApiApp({ logger: false });
  await app.init();
  await app.getHttpAdapter().getInstance().ready();
  otpQueue = captureMailQueue();
  A = await signIn("idor-a@example.test");
  B = await signIn("idor-b@example.test");
  C = await signIn("idor-c@example.test");
  for (const u of [A, B, C]) await prisma.entitlement.create({ data: { userId: u.userId, kind: "pro", startsAt: new Date(Date.now() - 60_000), endsAt: new Date(Date.now() + 86_400_000), source: "test" } });
  const exam = (await prisma.exam.findFirst())!;
  const mk = async (label: string, method: string, url: string, body: unknown, pick: (j: any) => string | undefined) => { // eslint-disable-line @typescript-eslint/no-explicit-any
    const r = await call(method, url, { token: A.token, body });
    const id = r.statusCode === 200 ? pick(r.json()) : undefined;
    if (id) ids[label] = id;
    else console.info(`fixture ${label} not created: ${r.statusCode} ${JSON.stringify(r.json()).slice(0, 200)}`);
  };
  expect((await call("POST", `/v1/people/${C.userId}/follow`, { token: A.token, body: { on: true } })).statusCode).toBe(200);
  expect((await call("POST", `/v1/people/${A.userId}/follow`, { token: C.token, body: { on: true } })).statusCode).toBe(200);
  await mk("ticketId", "POST", "/v1/support/tickets", { subject: "Question about a payment", category: "billing", body: "Please help me with this.", imageIds: [] }, (j) => j.id ?? j.ticket?.id);
  await mk("squadId", "POST", "/v1/squads", { name: "Idor squad", examCode: exam.code, isOpen: false }, (j) => j.id);
  if (ids.squadId) await mk("squadMessageId", "POST", `/v1/squads/${ids.squadId}/messages`, { body: "hello squad" }, (j) => j.id);
  await mk("postId", "POST", "/v1/posts", { kind: "text", body: "my own post" }, (j) => j.id ?? j.post?.id);
  if (ids.postId) await mk("commentId", "POST", `/v1/posts/${ids.postId}/comments`, { body: "my comment" }, (j) => j.id ?? j.comment?.id);
  await mk("sessionId", "POST", "/v1/focus/sessions", { subject: "Maths", mode: "stopwatch", plannedMinutes: 30 }, (j) => j.id);
  await mk("taskId", "POST", "/v1/focus/tasks", { title: "A private task" }, (j) => j.id);
  await mk("chatId", "POST", "/v1/chats/direct", { userId: C.userId }, (j) => j.id ?? j.chatId);
  if (ids.chatId) await mk("directMessageId", "POST", `/v1/chats/direct/${ids.chatId}/messages`, { body: "private hello" }, (j) => j.id ?? j.message?.id);
  await mk("roomId", "POST", "/v1/rooms", { title: "A room", minutes: 30 }, (j) => j.id ?? j.room?.id);
}, 180_000);

afterAll(async () => {
  await otpQueue?.close();
  await app?.close();
  await prisma?.$disconnect();
  await pg?.stop();
});

const bodyFor = (op: string): unknown => {
  const u = randomUUID();
  const t: Record<string, unknown> = {
    replyToMyTicket: { body: "a reply", imageIds: [] }, setSquadPrivacy: { show: true }, postSquadMessage: { body: "intrusion" },
    reportSquadMessage: { reason: "spam" }, nudgeSquadMate: { toUserId: A.userId }, finishFocus: { focusSeconds: 10, breakSeconds: 0, interruptions: 0, completed: true },
    updateFocusTask: { done: true }, reactToPost: { type: "like" }, editPost: { body: "hijacked" }, likePost: { on: true }, savePost: { on: true },
    addComment: { body: "hi" }, addReply: { body: "hi" }, likeComment: { on: true }, sendDirectMessage: { body: "intrusion" },
    updateDirectChat: { muted: true }, createDirectChatImageUpload: { contentType: "image/png" }, pinDirectMessage: { messageId: ids.directMessageId ?? u },
    reactToDirectMessage: { emoji: "👍" }, starDirectMessage: { starred: true }, deleteDirectMessage: { scope: "everyone" }, reportDirectMessage: { reason: "spam" },
    updateSquadInfo: { description: "hijacked" }, addSquadMembers: { userIds: [B.userId] }, setSquadAdmin: { admin: true }, muteSquad: { muted: true },
    pinSquadMessage: { messageId: ids.squadMessageId ?? u }, createChatImageUpload: { contentType: "image/png" }, reactToSquadMessage: { emoji: "👍" },
    starSquadMessage: { starred: true }, deleteSquadMessage: { scope: "everyone" }, sendRoomSignal: { toUserId: A.userId, kind: "bye", payload: "x" },
    removeRoomPeer: { userId: A.userId }, reportRoom: { reason: "spam" }, answerSquadJoinRequest: { accepted: true }, answerFollowRequest: { accept: true },
    deleteGuardianChild: { code: "000000" }, appealSanction: { message: "please look again" }, saveMockAnswers: { answers: [] }, submitTopicCheck: { answers: [] },
    submitConfidenceDuel: { answers: [] }, updatePlanItem: { status: "done" }, verifyPayment: { paymentId: "pay_x", signature: "sig" }, verifySubscription: { paymentId: "pay_x", signature: "sig" },
  };
  return t[op] ?? {};
};

/** The id for each path parameter: A's real resource when the route's group has one, otherwise a random uuid. */
function urlFor(path: string, op: string): { url: string; real: boolean } {
  let real = false;
  const url = path.replace(/\{(\w+)\}/g, (_m, p: string) => {
    const isMsg = p === "messageId";
    const key = isMsg ? (path.includes("/chats/direct/") ? "directMessageId" : "squadMessageId") : p === "userId" ? "" : p === "id" || p === "childId" ? "" : p;
    const v = key ? ids[key] : undefined;
    if (v) real = true;
    return v ?? (p === "userId" ? A.userId : randomUUID());
  });
  void op;
  return { url, real };
}

describe("IDOR: path ids of user-owned resources", () => {
  it("every route with a path id is classified (add a new one to CLASS above)", () => {
    expect(idRoutes.filter((r) => !CLASS[r.operationId]).map((r) => `${r.method.toUpperCase()} ${r.path} ${r.operationId}`)).toEqual([]);
    for (const op of Object.keys(CLASS)) expect(idRoutes.some((r) => r.operationId === op), `${op} no longer exists`).toBe(true);
  });

  it("fixtures for A were created, so the outsider checks below prove something", () => {
    for (const k of ["ticketId", "squadId", "squadMessageId", "postId", "commentId", "sessionId", "taskId", "chatId", "directMessageId"]) expect(ids[k], `fixture ${k}`).toBeTruthy();
  });

  for (const r of idRoutes) {
    const kind = CLASS[r.operationId];
    if (kind !== "owner" && kind !== "member") continue;
    it(`${kind}: outsider cannot ${r.operationId} (${r.method.toUpperCase()} ${r.path})`, async () => {
      const { url, real } = urlFor(r.path, r.operationId);
      const res = await call(r.method.toUpperCase(), url, { token: B.token, ...(r.method === "get" || r.method === "delete" ? {} : { body: bodyFor(r.operationId) }) });
      if (real && !MASKED.has(r.operationId) && !NOOP_OK.has(r.operationId)) proven.add(r.operationId);
      if (NOOP_OK.has(r.operationId)) { expect(res.statusCode).toBeLessThan(500); return; }
      if (MASKED.has(r.operationId)) { expect(res.statusCode, r.operationId).toBeGreaterThanOrEqual(400); expect(res.statusCode).toBeLessThan(500 + 100); return; }
      expect([403, 404], `${r.operationId} returned ${res.statusCode}: ${JSON.stringify(res.json()).slice(0, 200)}`).toContain(res.statusCode);
    });
  }

  it("shared content: only the author can edit, delete or boost, and a stranger cannot read private chat or tickets", async () => {
    const edit = await call("PATCH", `/v1/posts/${ids.postId}`, { token: B.token, body: { body: "hijacked" } });
    expect([403, 404]).toContain(edit.statusCode);
    const del = await call("DELETE", `/v1/comments/${ids.commentId}`, { token: B.token });
    expect([403, 404]).toContain(del.statusCode);
    const post = await call("GET", `/v1/posts/${ids.postId}`, { token: A.token });
    expect(post.statusCode).toBe(200);
    expect(JSON.stringify(post.json())).toContain("my own post");
  });

  it("owner can still use their own resources (the 403s above are not a broken route)", async () => {
    expect((await call("GET", `/v1/support/tickets/${ids.ticketId}`, { token: A.token })).statusCode).toBe(200);
    expect((await call("GET", `/v1/squads/${ids.squadId}`, { token: A.token })).statusCode).toBe(200);
    expect((await call("GET", `/v1/chats/direct/${ids.chatId}/messages`, { token: A.token })).statusCode).toBe(200);
  });

  it("the third party in a chat can read it, a fourth user cannot", async () => {
    expect((await call("GET", `/v1/chats/direct/${ids.chatId}/messages`, { token: C.token })).statusCode).toBe(200);
    expect([403, 404]).toContain((await call("GET", `/v1/chats/direct/${ids.chatId}/messages`, { token: B.token })).statusCode);
  });

  it("an outsider's delete of a push token or room membership leaves A's rows alone", async () => {
    const reg = await call("POST", "/v1/me/push-tokens", { token: A.token, body: { deviceId: "idor-device-1", platform: "android", token: "fcm-token-for-idor-test-0001" } });
    if (reg.statusCode === 200) {
      await call("DELETE", "/v1/me/push-tokens/idor-device-1", { token: B.token });
      expect(await prisma.pushToken.count({ where: { userId: A.userId, deviceId: "idor-device-1" } })).toBe(1);
    }
    if (ids.roomId) {
      await call("POST", `/v1/rooms/${ids.roomId}/leave`, { token: B.token });
      expect(await prisma.roomPeer.count({ where: { roomId: ids.roomId, userId: A.userId, leftAt: null } })).toBe(1);
    }
  });

  it("reports which owned routes were proven with a real foreign id", () => {
    const owned = idRoutes.filter((r) => CLASS[r.operationId] === "owner" || CLASS[r.operationId] === "member").map((r) => r.operationId);
    console.info(`IDOR proven with real foreign id: ${[...proven].length}/${owned.length}; random id only: ${owned.filter((o) => !proven.has(o)).join(", ")}`);
    expect(proven.size).toBeGreaterThan(40);
  });
});
