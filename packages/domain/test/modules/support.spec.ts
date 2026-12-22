import { describe, expect, it } from "vitest";
import { createSupportModule, maskEmail, median, type HelpImageStorage, type MessageRow, type SupportStore, type TicketImageRow, type TicketRow } from "../../src/modules/support/index.js";

const USER = "00000000-0000-7000-8000-000000000001";
const OTHER = "00000000-0000-7000-8000-000000000002";
const AGENT = { userId: "00000000-0000-7000-8000-000000000009", role: "SUPPORT_AGENT" };

function setup() {
  const imageRows = new Map<string, TicketImageRow>();
  let failRemove = false;
  const objects = new Map<string, { bytes: number; contentType: string }>();
  let ids = 0;
  const images: HelpImageStorage = {
    signUpload: async (path) => ({ url: `https://storage.example/upload/${path}`, expiresAt: new Date("2026-11-29T11:00:00Z") }),
    stat: async (path) => objects.get(path) ?? null,
    signRead: async (paths) => new Map(paths.map((p) => [p, `https://storage.example/read/${p}`])),
    remove: async (paths) => {
      if (failRemove) throw new Error("storage down");
      for (const p of paths) objects.delete(p);
    },
  };
  const tickets = new Map<string, TicketRow>();
  const messages = new Map<string, MessageRow[]>();
  const audit: string[] = [];
  let n = 0;
  let clock = new Date("2026-11-29T10:00:00Z");
  const store: SupportStore = {
    createImage: async (r) => void imageRows.set(r.id, r),
    imagesByIds: async (u, idl) => idl.flatMap((i) => (imageRows.get(i)?.userId === u ? [imageRows.get(i) as TicketImageRow] : [])),
    claimImages: async (t, idl) => void idl.forEach((i) => imageRows.set(i, { ...(imageRows.get(i) as TicketImageRow), ticketId: t })),
    imagesOfTicket: async (t) => [...imageRows.values()].filter((r) => r.ticketId === t),
    imagePathsOfUser: async (u) => [...imageRows.values()].filter((r) => r.userId === u).map((r) => r.path),
    deleteImagesOfUser: async (u) => {
      const mine = [...imageRows.values()].filter((r) => r.userId === u);
      for (const r of mine) imageRows.delete(r.id);
      return mine.length;
    },
    create: async (i, at) => {
      const id = `t${++n}`;
      const t: TicketRow = {
        id,
        number: 1400 + n,
        userId: i.userId,
        subject: i.subject,
        category: i.category,
        priority: i.priority,
        status: "waiting_on_us",
        assigneeId: null,
        firstReplyAt: null,
        solvedAt: null,
        createdAt: at,
        updatedAt: at,
      };
      tickets.set(id, t);
      messages.set(id, [{ id: `m${n}`, authorId: i.userId, kind: "user", body: i.body, createdAt: at }]);
      return t;
    },
    get: async (id) => tickets.get(id) ?? null,
    messages: async (id, notes) => (messages.get(id) ?? []).filter((m) => notes || m.kind !== "note"),
    addMessage: async (id, by, kind, body, at) => void messages.get(id)?.push({ id: `m${++n}`, authorId: by, kind, body, createdAt: at }),
    update: async (id, patch) => void tickets.set(id, { ...(tickets.get(id) as TicketRow), ...patch }),
    inbox: async () => ({ items: [...tickets.values()], total: tickets.size }),
    counts: async () => ({
      open: 1,
      waitingOnUs: 1,
      waitingOnUser: 0,
      solvedThisWeek: 0,
      mine: 0,
      unassigned: 1,
      byCategory: { billing: 1 },
      firstReplyMinutes: [10, 30, 20],
    }),
    mine: async (u) => [...tickets.values()].filter((t) => t.userId === u),
    replies: async () => [],
    saveReply: async (id, i) => ({ id: id ?? "r1", ...i, usageCount: 0, updatedAt: clock }),
    deleteReply: async (id) => id === "r1",
    useReply: async () => {},
  };
  const support = createSupportModule({
    store,
    audit: { record: async (e) => void audit.push(e.action), recordIn: async () => {} },
    people: { person: async () => ({ displayName: "Kumar", email: "kumar@example.com", joinedAt: clock }) },
    now: () => clock,
    images,
    newId: () => `00000000-0000-7000-8000-0000000001${String(++ids).padStart(2, "0")}`,
  });
  return { support, objects, imageRows, setFailRemove: (v: boolean) => void (failRemove = v), tickets, audit, tick: (m: number) => (clock = new Date(clock.getTime() + m * 60000)) };
}

describe("Support (BOLT-0128)", () => {
  it("attaches up to 3 photos: signed upload, claim on send, signed reads for Desk", async () => {
    const { support, objects } = setup();
    const up = await support.requestImageUpload(USER, { contentType: "image/jpeg", bytes: 1000 });
    expect(up.uploadUrl).toContain(`${USER}/${up.uploadId}.jpg`);
    objects.set(`${USER}/${up.uploadId}.jpg`, { bytes: 1000, contentType: "image/jpeg" });
    const t = await support.open(USER, { subject: "Wrong answer", category: "content_mistake", body: "See the photo", imageIds: [up.uploadId] });
    const desk = await support.ticket(t.id);
    expect(desk.images).toHaveLength(1);
    expect(desk.images[0]?.url).toContain("https://storage.example/read/");
    expect((await support.myTicket(USER, t.id)).images).toHaveLength(1);
  });

  it("refuses photos that are too big, wrong type, missing in storage, someone else's, reused or more than 3", async () => {
    const { support, objects } = setup();
    await expect(support.requestImageUpload(USER, { contentType: "image/gif", bytes: 10 })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await expect(support.requestImageUpload(USER, { contentType: "image/png", bytes: 6 * 1024 * 1024 })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    const a = await support.requestImageUpload(USER, { contentType: "image/png", bytes: 10 });
    await expect(support.open(USER, { subject: "Missing file", category: "other", body: "No object", imageIds: [a.uploadId] })).rejects.toMatchObject({ code: "IMAGE_UPLOAD_INVALID" });
    objects.set(`${USER}/${a.uploadId}.png`, { bytes: 10, contentType: "image/png" });
    await expect(support.open(OTHER, { subject: "Not mine", category: "other", body: "Steal it", imageIds: [a.uploadId] })).rejects.toMatchObject({ code: "IMAGE_UPLOAD_INVALID" });
    await support.open(USER, { subject: "First use", category: "other", body: "Fine", imageIds: [a.uploadId] });
    await expect(support.open(USER, { subject: "Second use", category: "other", body: "Again", imageIds: [a.uploadId] })).rejects.toMatchObject({ code: "IMAGE_UPLOAD_INVALID" });
    const many = [];
    for (let i = 0; i < 4; i++) many.push((await support.requestImageUpload(USER, { contentType: "image/webp", bytes: 10 })).uploadId);
    await expect(support.open(USER, { subject: "Too many", category: "other", body: "Four", imageIds: many })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
  });

  it("billing tickets start high; others normal", async () => {
    const { support } = setup();
    expect((await support.open(USER, { subject: "Payment failed", category: "billing", body: "Charged twice" })).priority).toBe("high");
    expect((await support.open(USER, { subject: "Typo in Q5", category: "content_mistake", body: "Spelling" })).priority).toBe("normal");
  });

  it("a staff reply sets first reply, assigns, and waits on the user; a user reply reopens", async () => {
    const { support, tickets, tick } = setup();
    const t = await support.open(USER, { subject: "Locked out", category: "account", body: "Cannot sign in" });
    tick(18);
    await support.reply(AGENT, t.id, { body: "Try the email code again.", note: false, solve: true });
    expect(tickets.get(t.id)).toMatchObject({ status: "solved", assigneeId: AGENT.userId });
    expect(tickets.get(t.id)?.firstReplyAt?.toISOString()).toBe("2026-11-29T10:18:00.000Z");
    await support.userReply(USER, t.id, "Still locked");
    expect(tickets.get(t.id)).toMatchObject({ status: "waiting_on_us", solvedAt: null });
  });

  it("internal notes are hidden from the user", async () => {
    const { support } = setup();
    const t = await support.open(USER, { subject: "Coupon", category: "billing", body: "Did not apply" });
    await support.reply(AGENT, t.id, { body: "Check Razorpay test log", note: true, solve: false });
    expect((await support.myTicket(USER, t.id)).messages.map((m) => m.kind)).toEqual(["user"]);
    expect((await support.ticket(t.id)).messages.map((m) => m.kind)).toEqual(["user", "note"]);
  });

  it("users only see their own tickets", async () => {
    const { support } = setup();
    const t = await support.open(USER, { subject: "Mock result", category: "technical", body: "Blank" });
    await expect(support.myTicket(OTHER, t.id)).rejects.toMatchObject({ code: "TICKET_NOT_FOUND" });
  });

  it("emails are masked; revealing one is audited", async () => {
    const { support, audit } = setup();
    const t = await support.open(USER, { subject: "Refund", category: "billing", body: "Please refund" });
    expect((await support.ticket(t.id)).user.maskedEmail).toBe("k•••@example.com");
    expect(await support.revealEmail(AGENT, t.id)).toEqual({ email: "kumar@example.com" });
    expect(audit).toContain("support.reveal_email");
  });

  it("summary reports the median first reply", async () => {
    const { support } = setup();
    expect((await support.summary(AGENT.userId)).medianFirstReplyMinutes).toBe(20);
    expect(median([])).toBeNull();
    expect(maskEmail(null)).toBeNull();
  });
});

describe("Help photos on account erasure (DPDP)", () => {
  const ID1 = "00000000-0000-7000-8000-0000000000a1";
  const ID2 = "00000000-0000-7000-8000-0000000000a2";
  const row = (id: string, userId: string): TicketImageRow => ({ id, userId, ticketId: null, path: `${userId}/${id}.jpg`, contentType: "image/jpeg", bytes: 10, createdAt: new Date("2026-11-29T10:00:00Z") });

  it("deletes the person's photos from storage and their rows, and leaves other people's alone", async () => {
    const s = setup();
    for (const r of [row(ID1, USER), row(ID2, OTHER)]) {
      s.imageRows.set(r.id, r);
      s.objects.set(r.path, { bytes: 10, contentType: "image/jpeg" });
    }
    expect(await s.support.forgetUserImages(USER)).toEqual({ imagesRemoved: 1 });
    expect([...s.imageRows.values()].map((r) => r.userId)).toEqual([OTHER]);
    expect([...s.objects.keys()]).toEqual([`${OTHER}/${ID2}.jpg`]);
    expect(await s.support.forgetUserImages(USER)).toEqual({ imagesRemoved: 0 });
  });

  it("a storage failure throws and keeps the rows, so the account stays due and the next run retries", async () => {
    const s = setup();
    s.imageRows.set(ID1, row(ID1, USER));
    s.setFailRemove(true);
    await expect(s.support.forgetUserImages(USER)).rejects.toThrow("storage down");
    expect(s.imageRows.size).toBe(1);
    s.setFailRemove(false);
    expect(await s.support.forgetUserImages(USER)).toEqual({ imagesRemoved: 1 });
  });
});
