/**
 * Support (BOLT-0128): aspirants open Help tickets in the app; Support agents answer them on Desk.
 * Status: waiting_on_us -> (staff reply) waiting_on_user -> (user reply) waiting_on_us ... -> solved.
 * Internal notes are never shown to the user. Billing tickets start at high priority. Emails stay masked on Desk
 * until an agent reveals one, and every reveal is audited.
 */
import type { AuditApi } from "../../audit/index.js";
import { DomainError, type Actor } from "../../../shared/index.js";

export const TICKET_CATEGORIES = ["billing", "account", "content_mistake", "technical", "other"] as const;
export type TicketCategory = (typeof TICKET_CATEGORIES)[number];
export const TICKET_STATUSES = ["waiting_on_us", "waiting_on_user", "solved"] as const;
export type TicketStatus = (typeof TICKET_STATUSES)[number];
export const TICKET_PRIORITIES = ["high", "normal", "low"] as const;
export type TicketPriority = (typeof TICKET_PRIORITIES)[number];

export interface TicketRow {
  id: string;
  number: number;
  userId: string;
  subject: string;
  category: string;
  priority: string;
  status: string;
  assigneeId: string | null;
  firstReplyAt: Date | null;
  solvedAt: Date | null;
  createdAt: Date;
  updatedAt: Date;
}

export interface MessageRow {
  id: string;
  authorId: string | null;
  kind: "user" | "staff" | "note";
  body: string;
  createdAt: Date;
}

export interface SavedReplyRow {
  id: string;
  title: string;
  category: string;
  body: string;
  usageCount: number;
  updatedAt: Date;
}

export interface InboxFilter {
  view: "open" | "mine" | "unassigned" | "solved";
  category?: TicketCategory;
  me: string;
  offset: number;
  limit: number;
}

export const HELP_IMAGE_TYPES = ["image/jpeg", "image/png", "image/webp"] as const;
export const HELP_IMAGE_MAX_BYTES = 5 * 1024 * 1024;
export const HELP_IMAGE_MAX_COUNT = 3;
const UPLOAD_CLAIM_WINDOW_MS = 60 * 60 * 1000;
const IMAGE_READ_TTL_S = 15 * 60;
const EXT: Record<string, string> = { "image/jpeg": "jpg", "image/png": "png", "image/webp": "webp" };

/** Private object storage for Help images (bucket help-images). Null when the server has none configured. */
export interface HelpImageStorage {
  signUpload(path: string): Promise<{ url: string; expiresAt: Date }>;
  stat(path: string): Promise<{ bytes: number; contentType: string } | null>;
  signRead(paths: string[], ttlSeconds: number): Promise<Map<string, string>>;
  /** Deletes objects; missing ones are fine. */
  remove(paths: string[]): Promise<void>;
}

export interface TicketImageRow {
  id: string;
  userId: string;
  ticketId: string | null;
  path: string;
  contentType: string;
  bytes: number;
  createdAt: Date;
}

export interface TicketImageView {
  id: string;
  url: string;
}

export interface SupportStore {
  createImage(row: TicketImageRow): Promise<void>;
  imagesByIds(userId: string, ids: string[]): Promise<TicketImageRow[]>;
  claimImages(ticketId: string, ids: string[]): Promise<void>;
  imagesOfTicket(ticketId: string): Promise<TicketImageRow[]>;
  /** Account erasure: the paths of every Help photo this person uploaded (claimed or not). */
  imagePathsOfUser(userId: string): Promise<string[]>;
  /** Account erasure: removes the rows of those photos. Returns how many. */
  deleteImagesOfUser(userId: string): Promise<number>;
  create(input: { userId: string; subject: string; category: string; priority: string; body: string }, at: Date): Promise<TicketRow>;
  get(id: string): Promise<TicketRow | null>;
  messages(ticketId: string, includeNotes: boolean): Promise<MessageRow[]>;
  addMessage(ticketId: string, authorId: string | null, kind: MessageRow["kind"], body: string, at: Date): Promise<void>;
  update(id: string, patch: Partial<Pick<TicketRow, "status" | "assigneeId" | "priority" | "firstReplyAt" | "solvedAt">>): Promise<void>;
  inbox(f: InboxFilter): Promise<{ items: TicketRow[]; total: number }>;
  counts(me: string, weekStart: Date): Promise<{
    open: number;
    waitingOnUs: number;
    waitingOnUser: number;
    solvedThisWeek: number;
    mine: number;
    unassigned: number;
    byCategory: Record<string, number>;
    firstReplyMinutes: number[];
  }>;
  mine(userId: string): Promise<TicketRow[]>;
  replies(): Promise<SavedReplyRow[]>;
  saveReply(id: string | null, input: { title: string; category: string; body: string }, by: string | null, at: Date): Promise<SavedReplyRow>;
  deleteReply(id: string): Promise<boolean>;
  useReply(id: string): Promise<void>;
}

export interface Person {
  displayName: string | null;
  email: string | null;
  joinedAt: Date | null;
}

export interface SupportDeps {
  store: SupportStore;
  audit: AuditApi;
  people: { person(userId: string): Promise<Person | null> };
  now: () => Date;
  images?: HelpImageStorage | null;
  newId?: () => string;
}

/** "h•••@gmail.com" */
export function maskEmail(email: string | null): string | null {
  if (!email) return null;
  const [name, domain] = email.split("@");
  if (!name || !domain) return "•••";
  return `${name[0]}•••@${domain}`;
}

function cleanBody(body: string) {
  const b = body.trim();
  if (b.length < 2) throw new DomainError("VALIDATION_FAILED", { field: "body" });
  return b;
}

// ------------------------------------------------------------------ aspirant side

/**
 * Account erasure (DPDP): the photos a person attached to Help requests are their own uploads, often screenshots, so
 * they are deleted from the help-images bucket and their rows removed. The ticket text stays as the support record
 * (the ticket keeps pointing at an erased account). Objects go first; a failure is not swallowed, so the deletion sweep
 * keeps the account due and retries. With no storage configured and photos on record the call fails rather than pretend.
 */
export async function forgetUserImages(d: SupportDeps, userId: string): Promise<{ imagesRemoved: number }> {
  const paths = await d.store.imagePathsOfUser(userId);
  if (!paths.length) return { imagesRemoved: 0 };
  if (!d.images) throw new Error("help image storage is not configured");
  await d.images.remove(paths);
  await d.store.deleteImagesOfUser(userId);
  return { imagesRemoved: paths.length };
}

/** A signed upload URL for one Help image. The server picks the path, so nobody can overwrite another person's file. */
export async function requestImageUpload(d: SupportDeps, userId: string, input: { contentType: string; bytes: number }) {
  if (!d.images || !d.newId) throw new DomainError("IMAGE_UPLOADS_DISABLED");
  if (!(HELP_IMAGE_TYPES as readonly string[]).includes(input.contentType)) throw new DomainError("VALIDATION_FAILED", { field: "contentType" });
  if (!Number.isInteger(input.bytes) || input.bytes < 1 || input.bytes > HELP_IMAGE_MAX_BYTES) throw new DomainError("VALIDATION_FAILED", { field: "bytes" });
  const id = d.newId();
  const path = `${userId}/${id}.${EXT[input.contentType]}`;
  const signed = await d.images.signUpload(path);
  await d.store.createImage({ id, userId, ticketId: null, path, contentType: input.contentType, bytes: input.bytes, createdAt: d.now() });
  return { uploadId: id, uploadUrl: signed.url, expiresAt: signed.expiresAt.toISOString() };
}

/** Checks each upload is mine, unused, recent, and that what landed in storage is an allowed type and size. */
async function checkImages(d: SupportDeps, userId: string, imageIds: readonly string[]): Promise<string[]> {
  if (!imageIds.length) return [];
  if (!d.images) throw new DomainError("IMAGE_UPLOADS_DISABLED");
  const ids = [...new Set(imageIds)];
  if (ids.length !== imageIds.length || ids.length > HELP_IMAGE_MAX_COUNT) throw new DomainError("VALIDATION_FAILED", { field: "imageIds" });
  const rows = new Map((await d.store.imagesByIds(userId, ids)).map((r) => [r.id, r]));
  const now = d.now().getTime();
  for (const [index, id] of ids.entries()) {
    const r = rows.get(id);
    if (!r || r.userId !== userId || r.ticketId || now - r.createdAt.getTime() > UPLOAD_CLAIM_WINDOW_MS) {
      throw new DomainError("IMAGE_UPLOAD_INVALID", { field: "imageIds", index });
    }
    const st = await d.images.stat(r.path);
    if (!st || st.bytes < 1 || st.bytes > HELP_IMAGE_MAX_BYTES || !(HELP_IMAGE_TYPES as readonly string[]).includes(st.contentType)) {
      throw new DomainError("IMAGE_UPLOAD_INVALID", { field: "imageIds", index });
    }
  }
  return ids;
}

/** Signed, short-lived read links for a ticket's images. Without storage, or when signing fails, there are none. */
export async function ticketImages(d: SupportDeps, ticketId: string): Promise<TicketImageView[]> {
  if (!d.images) return [];
  const rows = await d.store.imagesOfTicket(ticketId);
  if (!rows.length) return [];
  const urls = await d.images.signRead(rows.map((r) => r.path), IMAGE_READ_TTL_S);
  return rows.flatMap((r) => {
    const url = urls.get(r.path);
    return url ? [{ id: r.id, url }] : [];
  });
}

export async function openTicket(d: SupportDeps, userId: string, input: { subject: string; category: TicketCategory; body: string; imageIds?: readonly string[] }) {
  const subject = input.subject.trim();
  if (subject.length < 3) throw new DomainError("VALIDATION_FAILED", { field: "subject" });
  const priority = input.category === "billing" ? "high" : "normal";
  const body = cleanBody(input.body);
  const imageIds = await checkImages(d, userId, input.imageIds ?? []);
  const t = await d.store.create({ userId, subject, category: input.category, priority, body }, d.now());
  if (imageIds.length) await d.store.claimImages(t.id, imageIds);
  return t;
}

export async function myTickets(d: SupportDeps, userId: string) {
  return d.store.mine(userId);
}

async function ownTicket(d: SupportDeps, userId: string, id: string) {
  const t = await d.store.get(id);
  if (!t || t.userId !== userId) throw new DomainError("TICKET_NOT_FOUND");
  return t;
}

export async function myTicket(d: SupportDeps, userId: string, id: string) {
  const t = await ownTicket(d, userId, id);
  return { ticket: t, messages: await d.store.messages(id, false), images: await ticketImages(d, id) };
}

export async function userReply(d: SupportDeps, userId: string, id: string, body: string, imageIds: readonly string[] = []) {
  const t = await ownTicket(d, userId, id);
  const claimed = await checkImages(d, userId, imageIds);
  const existing = claimed.length ? (await d.store.imagesOfTicket(id)).length : 0;
  if (existing + claimed.length > HELP_IMAGE_MAX_COUNT) throw new DomainError("VALIDATION_FAILED", { field: "imageIds" });
  if (claimed.length) await d.store.claimImages(id, claimed);
  const at = d.now();
  await d.store.addMessage(id, userId, "user", cleanBody(body), at);
  // A reply reopens a solved ticket.
  await d.store.update(id, { status: "waiting_on_us", solvedAt: t.status === "solved" ? null : t.solvedAt });
  return myTicket(d, userId, id);
}

// ------------------------------------------------------------------ Desk side

export function median(xs: number[]): number | null {
  if (!xs.length) return null;
  const s = [...xs].sort((a, b) => a - b);
  const m = Math.floor(s.length / 2);
  const at = (i: number) => s[i] ?? 0;
  return s.length % 2 ? at(m) : Math.round((at(m - 1) + at(m)) / 2);
}

export async function summary(d: SupportDeps, me: string) {
  const now = d.now();
  const weekStart = new Date(now.getTime() - 7 * 24 * 3600 * 1000);
  const c = await d.store.counts(me, weekStart);
  return {
    open: c.open,
    waitingOnUs: c.waitingOnUs,
    waitingOnUser: c.waitingOnUser,
    solvedThisWeek: c.solvedThisWeek,
    mine: c.mine,
    unassigned: c.unassigned,
    byCategory: c.byCategory,
    medianFirstReplyMinutes: median(c.firstReplyMinutes),
  };
}

async function withPeople(d: SupportDeps, rows: TicketRow[]) {
  const cache = new Map<string, Person | null>();
  const out = [];
  for (const r of rows) {
    if (!cache.has(r.userId)) cache.set(r.userId, await d.people.person(r.userId));
    out.push({ ...r, userName: cache.get(r.userId)?.displayName ?? "Aspirant" });
  }
  return out;
}

export async function inbox(d: SupportDeps, f: InboxFilter) {
  const page = await d.store.inbox(f);
  return { items: await withPeople(d, page.items), total: page.total };
}

async function deskTicket(d: SupportDeps, id: string) {
  const t = await d.store.get(id);
  if (!t) throw new DomainError("TICKET_NOT_FOUND");
  return t;
}

export async function ticketDetail(d: SupportDeps, id: string) {
  const t = await deskTicket(d, id);
  const p = await d.people.person(t.userId);
  return {
    ticket: { ...t, userName: p?.displayName ?? "Aspirant" },
    user: { displayName: p?.displayName ?? "Aspirant", maskedEmail: maskEmail(p?.email ?? null), joinedAt: p?.joinedAt ?? null },
    messages: await d.store.messages(id, true),
    images: await ticketImages(d, id),
  };
}

export async function revealEmail(d: SupportDeps, actor: Actor, id: string) {
  const t = await deskTicket(d, id);
  const p = await d.people.person(t.userId);
  await d.audit.record({ actor, action: "support.reveal_email", target: `ticket:${id}` });
  return { email: p?.email ?? null };
}

/** Staff reply (shown to the user) or internal note. A reply can also solve the ticket. */
export async function staffReply(
  d: SupportDeps,
  actor: Actor,
  id: string,
  input: { body: string; note: boolean; solve: boolean; savedReplyId?: string | null },
) {
  const t = await deskTicket(d, id);
  const at = d.now();
  await d.store.addMessage(id, actor.userId, input.note ? "note" : "staff", cleanBody(input.body), at);
  if (input.savedReplyId) await d.store.useReply(input.savedReplyId);
  if (!input.note) {
    await d.store.update(id, {
      status: input.solve ? "solved" : "waiting_on_user",
      firstReplyAt: t.firstReplyAt ?? at,
      solvedAt: input.solve ? at : null,
      assigneeId: t.assigneeId ?? actor.userId,
    });
  } else if (input.solve) {
    await d.store.update(id, { status: "solved", solvedAt: at });
  }
  await d.audit.record({ actor, action: input.note ? "support.note" : "support.reply", target: `ticket:${id}`, after: { solve: input.solve } });
  return ticketDetail(d, id);
}

export async function updateTicket(
  d: SupportDeps,
  actor: Actor,
  ids: string[],
  patch: { status?: TicketStatus; assigneeId?: string | null; priority?: TicketPriority },
) {
  const at = d.now();
  for (const id of ids) {
    const t = await deskTicket(d, id);
    await d.store.update(id, {
      ...(patch.status ? { status: patch.status, solvedAt: patch.status === "solved" ? at : null } : {}),
      ...(patch.assigneeId !== undefined ? { assigneeId: patch.assigneeId } : {}),
      ...(patch.priority ? { priority: patch.priority } : {}),
    });
    await d.audit.record({ actor, action: "support.update", target: `ticket:${id}`, before: { status: t.status, assigneeId: t.assigneeId }, after: patch });
  }
  return { updated: ids.length };
}

export function savedReplies(d: SupportDeps) {
  return d.store.replies();
}

export async function saveReply(d: SupportDeps, actor: Actor, id: string | null, input: { title: string; category: string; body: string }) {
  if (input.title.trim().length < 2 || input.body.trim().length < 5) throw new DomainError("VALIDATION_FAILED");
  const r = await d.store.saveReply(id, { title: input.title.trim(), category: input.category, body: input.body.trim() }, actor.userId, d.now());
  await d.audit.record({ actor, action: id ? "support.reply_template_edit" : "support.reply_template_create", target: `saved_reply:${r.id}` });
  return r;
}

export async function deleteReply(d: SupportDeps, actor: Actor, id: string) {
  if (!(await d.store.deleteReply(id))) throw new DomainError("NOT_FOUND");
  await d.audit.record({ actor, action: "support.reply_template_delete", target: `saved_reply:${id}` });
  return { deleted: true };
}
