/**
 * Direct messages (r29): one chat per pair of people. Text is encrypted at rest (AES-256-GCM, see chat-crypto) and
 * disappears: every chat has a timer (off, 24 hours or 7 days, default 7 days) that stamps `expiresAt` on each message
 * when it is sent. Reads hide expired messages whether or not the purge job has run yet; the job (purgeExpired) only
 * frees the space. Moderation applies as in squad chat: the same text rules, mute and suspension limits, reports with
 * the stored text, and a moderator's action hides the message for both people.
 *
 * Who may start a chat: people who follow each other, or a recipient who allows messages from anyone. The same rule is
 * checked again on every send, so unfollowing stops new messages. Under-18 accounts never message and are never
 * messaged: to everyone else they do not exist.
 */
import { randomUUID } from "node:crypto";
import { DomainError } from "../../../shared/index.js";
import type { ChatCipher } from "../domain/chat-crypto.js";
import { chatProblem } from "./squads-service.js";
import {
  DELETE_FOR_EVERYONE_MS,
  IMAGE_MAX_BYTES,
  IMAGE_TYPES,
  isReactionEmoji,
  ONLINE_WINDOW_MS,
  type ChatImagePort,
  type LastSeenVisibility,
  type Tick,
} from "./chat-service.js";

export const DISAPPEAR_CHOICES = [0, 86_400, 604_800] as const;
export type DisappearSeconds = (typeof DISAPPEAR_CHOICES)[number];
export const DEFAULT_DISAPPEAR_SECONDS = 604_800;
export const DIRECT_PAGE = 50;

export interface DirectChatRow {
  id: string;
  userLow: string;
  userHigh: string;
  disappearSeconds: number;
  lastMessageAt: Date | null;
  createdAt: Date;
  /** One pinned message per chat (r32); either person may pin. */
  pinnedMessageId: string | null;
}

export interface DirectMemberRow {
  chatId: string;
  userId: string;
  mutedAt: Date | null;
  clearedAt: Date | null;
  lastReadAt: Date | null;
  /** Last time this person fetched the chat: the second tick on the other person's messages (r32). */
  lastDeliveredAt: Date | null;
  /** Last time this person opened the chat with read receipts on. Never written when receipts are off. */
  lastSeenReceiptAt: Date | null;
}

export interface DirectMessageRow {
  id: string;
  chatId: string;
  senderId: string;
  ciphertext: Buffer;
  nonce: Buffer;
  keyVersion: number;
  createdAt: Date;
  expiresAt: Date | null;
  hiddenAt: Date | null;
  /** r32: reply, forward flag, photo (object path in chat-images) and delete-for-everyone. */
  replyToId: string | null;
  forwarded: boolean;
  imagePath: string | null;
  deletedAt: Date | null;
  deletedBy: string | null;
}

export interface DirectPrivacyRow {
  lastSeenAt: Date | null;
  lastSeenVisibility: LastSeenVisibility;
  readReceipts: boolean;
}

export interface DirectStore {
  chat(id: string): Promise<DirectChatRow | null>;
  /** The chat of this pair (ids in either order), or null. */
  chatOfPair(a: string, b: string): Promise<DirectChatRow | null>;
  /** Creates the chat and both member rows. If the pair already has one (a race), returns that one. */
  createChat(low: string, high: string, disappearSeconds: number, at: Date): Promise<DirectChatRow>;
  member(chatId: string, userId: string): Promise<DirectMemberRow | null>;
  updateMember(
    chatId: string,
    userId: string,
    patch: { mutedAt?: Date | null; clearedAt?: Date | null; lastReadAt?: Date | null; lastDeliveredAt?: Date | null; lastSeenReceiptAt?: Date | null },
  ): Promise<void>;
  setPinned(chatId: string, messageId: string | null): Promise<void>;
  setDisappear(chatId: string, seconds: number): Promise<void>;
  addMessage(m: Omit<DirectMessageRow, "id" | "hiddenAt" | "deletedAt" | "deletedBy">): Promise<DirectMessageRow>;
  /** Not expired, not hidden-by-store rows after `after` (exclusive) and after `since`, oldest first, at most `limit` (newest ones if more). */
  messages(chatId: string, q: { after: Date | null; since: Date | null; now: Date; limit: number }): Promise<DirectMessageRow[]>;
  message(id: string): Promise<DirectMessageRow | null>;
  messagesByIds(ids: string[]): Promise<DirectMessageRow[]>;
  markDeleted(messageId: string, by: string, at: Date): Promise<void>;
  reactions(ids: string[]): Promise<{ messageId: string; userId: string; emoji: string }[]>;
  setReaction(messageId: string, userId: string, emoji: string | null): Promise<void>;
  starredIds(userId: string, ids: string[]): Promise<Set<string>>;
  setStar(messageId: string, userId: string, on: boolean): Promise<void>;
  hiddenForMe(userId: string, ids: string[]): Promise<Set<string>>;
  hideForMe(messageId: string, userId: string): Promise<void>;
  imageUsed(path: string): Promise<boolean>;
  privacy(userIds: string[]): Promise<Map<string, DirectPrivacyRow>>;
  hide(ids: string[], at: Date): Promise<void>;
  /** My chats that still hold a message I can see, each with the newest one and my unread count. */
  inbox(userId: string, now: Date): Promise<{ chat: DirectChatRow; me: DirectMemberRow; last: DirectMessageRow | null; unread: number }[]>;
  /** Deletes up to `limit` messages whose expiresAt is at or before `now`. Returns how many. */
  purgeExpired(now: Date, limit: number): Promise<number>;
  /** Account erasure: removes the person's chats, members and messages. Returns messages removed. */
  forgetUser(userId: string): Promise<number>;
  /** Account erasure: object paths of every photo in the person's chats (both sides), still held in chat-images. */
  imagePathsInChatsOf(userId: string): Promise<string[]>;
}

export interface DirectModerationPort {
  activeRestrictions(userId: string): Promise<{ kind: string }[]>;
  actionedTargets(kind: string, ids: string[]): Promise<Set<string>>;
  fileReport(input: {
    targetKind: string;
    targetId: string;
    targetUserId: string | null;
    snapshot: string;
    context: unknown;
    squadName: string | null;
    reporterId: string | null;
    reason: string;
    note: string | null;
    autoFlagged: boolean;
  }): Promise<{ caseId: string; isNew: boolean }>;
}

export interface DirectPerson {
  id: string;
  displayName: string;
  avatarId: number | null;
  avatarKey: string | null;
}

export interface DirectDeps {
  store: DirectStore;
  cipher: ChatCipher;
  moderation: DirectModerationPort;
  people: {
    people(ids: string[]): Promise<Map<string, DirectPerson>>;
    isMinor(userId: string): Promise<boolean>;
    mutualFollow(a: string, b: string): Promise<boolean>;
    allowsMessagesFromAnyone(userId: string): Promise<boolean>;
    /** Optional: who follows whom, so a refusal can say which side is missing. */
    relation?(a: string, b: string): Promise<{ aFollowsB: boolean; bFollowsA: boolean }>;
  };
  /** Private chat-images bucket. Null when the server has no storage settings: photos are then off. */
  images?: ChatImagePort | null;
  now: () => Date;
}

const aadOf = (m: { chatId: string; senderId: string }) => `${m.chatId}:${m.senderId}`;
const otherOf = (c: DirectChatRow, me: string) => (c.userLow === me ? c.userHigh : c.userLow);
const isDisappear = (n: number): n is DisappearSeconds => (DISAPPEAR_CHOICES as readonly number[]).includes(n);

/** Same text rules as squad chat, worded for a chat between two people. */
export function directProblem(body: string): string | null {
  return chatProblem(body)?.replace("in squads", "in chats") ?? null;
}

async function assertCanTalk(d: DirectDeps, userId: string) {
  const limits = await d.moderation.activeRestrictions(userId);
  if (limits.some((l) => l.kind === "suspend")) throw new DomainError("SQUAD_RESTRICTED", { kind: "suspend" });
  if (limits.some((l) => l.kind === "mute")) throw new DomainError("SQUAD_RESTRICTED", { kind: "mute" });
}

async function personOrGone(d: DirectDeps, userId: string): Promise<DirectPerson> {
  const p = (await d.people.people([userId])).get(userId);
  // Deleted and under-18 accounts do not exist for other people.
  if (!p || (await d.people.isMinor(userId))) throw new DomainError("USER_NOT_FOUND");
  return p;
}

async function assertMayMessage(d: DirectDeps, from: string, to: string) {
  if (await d.people.mutualFollow(from, to)) return;
  if (await d.people.allowsMessagesFromAnyone(to)) return;
  // Stable reason for the app: both people must follow each other, unless the other person takes messages from anyone.
  const rel = d.people.relation ? await d.people.relation(from, to).catch(() => null) : null;
  throw new DomainError("DM_NOT_ALLOWED", {
    reason: "not_mutual_follow",
    ...(rel ? { youFollowThem: rel.aFollowsB, theyFollowYou: rel.bFollowsA } : {}),
  });
}

async function mine(d: DirectDeps, userId: string, chatId: string) {
  const chat = await d.store.chat(chatId);
  if (!chat || (chat.userLow !== userId && chat.userHigh !== userId)) throw new DomainError("NOT_FOUND");
  const me = await d.store.member(chatId, userId);
  if (!me) throw new DomainError("NOT_FOUND");
  return { chat, me };
}

function summary(chat: DirectChatRow, me: DirectMemberRow, other: DirectPerson) {
  return {
    chatId: chat.id,
    person: { id: other.id, displayName: other.displayName, avatarId: other.avatarId, avatarKey: other.avatarKey },
    muted: me.mutedAt !== null,
    disappearSeconds: chat.disappearSeconds,
  };
}

/** Opens (and, the first time, creates) my chat with one person. */
export async function openChat(d: DirectDeps, userId: string, otherId: string) {
  if (otherId === userId) throw new DomainError("VALIDATION_FAILED", { field: "userId" });
  const other = await personOrGone(d, otherId);
  await assertCanTalk(d, userId);
  let chat = await d.store.chatOfPair(userId, otherId);
  if (!chat) {
    await assertMayMessage(d, userId, otherId);
    const [low, high] = userId < otherId ? [userId, otherId] : [otherId, userId];
    chat = await d.store.createChat(low, high, DEFAULT_DISAPPEAR_SECONDS, d.now());
  }
  const me = await d.store.member(chat.id, userId);
  if (!me) throw new DomainError("NOT_FOUND");
  return summary(chat, me, other);
}

export interface DirectSendInput {
  body: string;
  replyToId?: string | null | undefined;
  imageId?: string | null | undefined;
  forwarded?: boolean | undefined;
}

const IMAGE_ID = /^[0-9a-f-]{36}.(jpg|png|webp)$/;
const imagePathOf = (chatId: string, imageId: string) => `direct/${chatId}/${imageId}`;

async function guardSend(d: DirectDeps, userId: string, chatId: string) {
  const { chat } = await mine(d, userId, chatId);
  const otherId = otherOf(chat, userId);
  await personOrGone(d, otherId);
  await assertCanTalk(d, userId);
  await assertMayMessage(d, userId, otherId);
  return chat;
}

/** Sends text, a reply, a forwarded text or a photo with a caption. Text is checked by the same rules in every case. */
export async function sendMessage(d: DirectDeps, userId: string, chatId: string, input: string | DirectSendInput) {
  const o: DirectSendInput = typeof input === "string" ? { body: input } : input;
  const chat = await guardSend(d, userId, chatId);
  const text = o.body.trim();
  if (!o.imageId && !text) throw new DomainError("VALIDATION_FAILED", { field: "body" });
  if (text) {
    const problem = directProblem(text);
    if (problem) throw new DomainError("SQUAD_MESSAGE_BLOCKED", { reason: problem });
  }
  if (o.replyToId) {
    const q = await d.store.message(o.replyToId);
    if (!q || q.chatId !== chatId) throw new DomainError("VALIDATION_FAILED", { field: "replyToId" });
  }
  let imagePath: string | null = null;
  if (o.imageId) {
    if (!d.images) throw new DomainError("IMAGE_UPLOADS_DISABLED");
    if (!IMAGE_ID.test(o.imageId)) throw new DomainError("IMAGE_UPLOAD_INVALID");
    imagePath = imagePathOf(chatId, o.imageId);
    const st = await d.images.stat(imagePath);
    const okType = st && (IMAGE_TYPES as Record<string, string>)[st.contentType] === o.imageId.split(".")[1];
    if (!st || !okType || st.bytes <= 0 || st.bytes > IMAGE_MAX_BYTES) throw new DomainError("IMAGE_UPLOAD_INVALID");
    if (await d.store.imageUsed(imagePath)) throw new DomainError("IMAGE_UPLOAD_INVALID");
  }
  const at = d.now();
  const enc = d.cipher.encrypt(text, aadOf({ chatId, senderId: userId }));
  const expiresAt = chat.disappearSeconds > 0 ? new Date(at.getTime() + chat.disappearSeconds * 1000) : null;
  const row = await d.store.addMessage({
    chatId, senderId: userId, ...enc, createdAt: at, expiresAt,
    replyToId: o.replyToId ?? null, forwarded: o.forwarded === true, imagePath,
  });
  return (await present(d, userId, chat, [row]))[0] as DirectMessageView;
}

/** One signed upload URL; the app resizes first and uploads straight to the private bucket. */
export async function imageUploadUrl(d: DirectDeps, userId: string, chatId: string, contentType: string) {
  await guardSend(d, userId, chatId);
  if (!d.images) throw new DomainError("IMAGE_UPLOADS_DISABLED");
  const ext = (IMAGE_TYPES as Record<string, string>)[contentType];
  if (!ext) throw new DomainError("IMAGE_UPLOAD_INVALID");
  const imageId = `${randomUUID()}.${ext}`;
  const signed = await d.images.signUpload(imagePathOf(chatId, imageId));
  return { imageId, uploadUrl: signed.url, expiresAt: signed.expiresAt, maxBytes: IMAGE_MAX_BYTES };
}

/** A shared object travels as a marked JSON text, encrypted like any other message; the app draws it as a card. */
export const SHARE_PREFIX = "[[hm-share]]";

export interface DirectShare {
  objectType: string;
  objectId: string;
  title: string;
  subtitle: string | null;
  note: string | null;
}

/** Sends a share card. The note passes the usual text rules; the card fields were checked by the caller. */
export async function sendShare(d: DirectDeps, userId: string, chatId: string, share: DirectShare) {
  if (share.note) {
    const problem = directProblem(share.note);
    if (problem) throw new DomainError("SQUAD_MESSAGE_BLOCKED", { reason: problem });
  }
  const { chat } = await mine(d, userId, chatId);
  const otherId = otherOf(chat, userId);
  await personOrGone(d, otherId);
  await assertCanTalk(d, userId);
  await assertMayMessage(d, userId, otherId);
  const at = d.now();
  const text = SHARE_PREFIX + JSON.stringify({ t: share.objectType, i: share.objectId, ti: share.title, st: share.subtitle, n: share.note });
  const enc = d.cipher.encrypt(text, aadOf({ chatId, senderId: userId }));
  const expiresAt = chat.disappearSeconds > 0 ? new Date(at.getTime() + chat.disappearSeconds * 1000) : null;
  const row = await d.store.addMessage({ chatId, senderId: userId, ...enc, createdAt: at, expiresAt, replyToId: null, forwarded: false, imagePath: null });
  return (await present(d, userId, chat, [row]))[0] as DirectMessageView;
}

export interface DirectMessageView {
  id: string;
  mine: boolean;
  /** null when a moderator removed it, it was deleted for everyone, or it cannot be read. */
  body: string | null;
  hidden: boolean;
  deleted: boolean;
  kind: "text" | "image" | "share";
  createdAt: Date;
  expiresAt: Date | null;
  /** Sent, delivered or seen. Only on my own messages. */
  tick: Tick | null;
  replyTo: { id: string; mine: boolean; snippet: string; kind: "text" | "image" | "share" } | null;
  forwarded: boolean;
  reactions: { emoji: string; count: number; mine: boolean }[];
  starred: boolean;
  imageUrl: string | null;
}

const DELETED_TEXT = "This message was deleted";

/** Plain text of one stored message, or null if moderators hid it, it was deleted, or it cannot be read. */
async function readable(d: DirectDeps, rows: DirectMessageRow[]) {
  const live = rows.filter((r) => !r.hiddenAt);
  const actioned = live.length ? await d.moderation.actionedTargets("direct_message", live.map((r) => r.id)) : new Set<string>();
  const stale = [...actioned];
  if (stale.length) await d.store.hide(stale, d.now());
  return (m: DirectMessageRow): string | null =>
    m.hiddenAt || m.deletedAt || actioned.has(m.id) ? null : d.cipher.decrypt(m, aadOf(m));
}

const kindOf = (m: DirectMessageRow, text: string | null): "text" | "image" | "share" =>
  m.imagePath ? "image" : text?.startsWith(SHARE_PREFIX) ? "share" : "text";

function snippetOf(m: DirectMessageRow, text: string | null): string {
  if (m.deletedAt || text === null) return DELETED_TEXT;
  if (m.imagePath) return text.trim() ? text.slice(0, 80) : "Photo";
  return text.startsWith(SHARE_PREFIX) ? "Shared item" : text.slice(0, 80);
}

/** The ticks on one of my messages. Seen needs receipts on for both people. */
export function directTick(m: Pick<DirectMessageRow, "createdAt">, other: DirectMemberRow | null, mineOn: boolean, theirsOn: boolean): Tick {
  const t = m.createdAt.getTime();
  const reached = (x: Date | null | undefined) => !!x && x.getTime() >= t;
  if (!other || !(reached(other.lastDeliveredAt) || reached(other.lastReadAt) || reached(other.lastSeenReceiptAt))) return "sent";
  return mineOn && theirsOn && reached(other.lastSeenReceiptAt) ? "seen" : "delivered";
}

async function present(d: DirectDeps, viewer: string, chat: DirectChatRow, rows: DirectMessageRow[]): Promise<DirectMessageView[]> {
  if (rows.length === 0) return [];
  const text = await readable(d, rows);
  const ids = rows.map((r) => r.id);
  const replyIds = [...new Set(rows.flatMap((r) => (r.replyToId ? [r.replyToId] : [])))];
  const otherId = otherOf(chat, viewer);
  const [reactions, stars, replied, other, privacy] = await Promise.all([
    d.store.reactions(ids),
    d.store.starredIds(viewer, ids),
    replyIds.length ? d.store.messagesByIds(replyIds) : Promise.resolve([] as DirectMessageRow[]),
    d.store.member(chat.id, otherId),
    d.store.privacy([viewer, otherId]),
  ]);
  const repliedById = new Map(replied.filter((r) => r.chatId === chat.id).map((r) => [r.id, r]));
  const repliedText = await readable(d, [...repliedById.values()]);
  const paths = rows.flatMap((r) => (r.imagePath && !r.deletedAt && !r.hiddenAt ? [r.imagePath] : []));
  const urls = paths.length && d.images ? await d.images.signRead(paths, 3600).catch(() => new Map<string, string>()) : new Map<string, string>();
  const mineOn = privacy.get(viewer)?.readReceipts ?? true;
  const theirsOn = privacy.get(otherId)?.readReceipts ?? true;
  return rows.map((r) => {
    const body = text(r);
    const moderated = body === null && !r.deletedAt;
    const gone = !!r.deletedAt || moderated;
    const mineRow = r.senderId === viewer;
    const q = r.replyToId ? repliedById.get(r.replyToId) : undefined;
    const byEmoji = new Map<string, { emoji: string; count: number; mine: boolean }>();
    for (const x of reactions.filter((y) => y.messageId === r.id)) {
      const e = byEmoji.get(x.emoji) ?? { emoji: x.emoji, count: 0, mine: false };
      e.count++;
      if (x.userId === viewer) e.mine = true;
      byEmoji.set(x.emoji, e);
    }
    return {
      id: r.id,
      mine: mineRow,
      body,
      hidden: moderated,
      deleted: !!r.deletedAt,
      kind: kindOf(r, body),
      createdAt: r.createdAt,
      expiresAt: r.expiresAt,
      tick: mineRow && !gone ? directTick(r, other, mineOn, theirsOn) : null,
      replyTo:
        q && !gone
          ? { id: q.id, mine: q.senderId === viewer, snippet: snippetOf(q, repliedText(q)), kind: kindOf(q, repliedText(q)) }
          : null,
      forwarded: r.forwarded && !gone,
      reactions: gone ? [] : [...byEmoji.values()].sort((x, y) => y.count - x.count),
      starred: stars.has(r.id),
      imageUrl: !gone && r.imagePath ? (urls.get(r.imagePath) ?? null) : null,
    };
  });
}

/**
 * The other person presence, as far as they allow and I allow. Like WhatsApp it is mutual: if I hide my own last
 * seen, I do not see theirs. Under-18 accounts never appear in a chat, so they are not handled here.
 */
async function presenceOf(d: DirectDeps, viewer: string, otherId: string) {
  const none = { online: false, lastSeenAt: null as Date | null };
  const priv = await d.store.privacy([viewer, otherId]);
  if ((priv.get(viewer)?.lastSeenVisibility ?? "contacts") === "nobody") return none;
  const vis = priv.get(otherId)?.lastSeenVisibility ?? "contacts";
  const allowed = vis === "everyone" || (vis === "contacts" && (await d.people.mutualFollow(viewer, otherId)));
  const seen = allowed ? (priv.get(otherId)?.lastSeenAt ?? null) : null;
  return { online: !!seen && d.now().getTime() - seen.getTime() <= ONLINE_WINDOW_MS, lastSeenAt: seen };
}

/** Opening or polling a chat: marks it delivered for me, and returns the page plus the pinned message and presence. */
export async function messages(d: DirectDeps, userId: string, chatId: string, after: Date | null) {
  const { chat, me } = await mine(d, userId, chatId);
  await d.store.updateMember(chatId, userId, { lastDeliveredAt: d.now() });
  const rows = await d.store.messages(chatId, { after, since: me.clearedAt, now: d.now(), limit: DIRECT_PAGE });
  const gone = await d.store.hiddenForMe(userId, rows.map((r) => r.id));
  const visible = rows.filter((r) => !gone.has(r.id));
  const otherId = otherOf(chat, userId);
  const other = (await d.people.people([otherId])).get(otherId);
  let pinned: DirectMessageView | null = null;
  if (chat.pinnedMessageId) {
    const pm = await d.store.message(chat.pinnedMessageId);
    const alive = pm && pm.chatId === chatId && !pm.deletedAt && (!pm.expiresAt || pm.expiresAt > d.now()) && !(me.clearedAt && pm.createdAt <= me.clearedAt);
    if (alive) pinned = (await present(d, userId, chat, [pm]))[0] ?? null;
    if (pinned?.hidden) pinned = null;
  }
  return {
    items: await present(d, userId, chat, visible),
    pinned,
    muted: me.mutedAt !== null,
    disappearSeconds: chat.disappearSeconds,
    person: other ? { id: other.id, displayName: other.displayName, avatarId: other.avatarId, avatarKey: other.avatarKey } : null,
    presence: await presenceOf(d, userId, otherId),
  };
}

/** Read up to now. "Seen" is only sent when my read receipts are on. */
export async function markRead(d: DirectDeps, userId: string, chatId: string) {
  await mine(d, userId, chatId);
  const at = d.now();
  const on = (await d.store.privacy([userId])).get(userId)?.readReceipts ?? true;
  await d.store.updateMember(chatId, userId, { lastReadAt: at, lastDeliveredAt: at, ...(on ? { lastSeenReceiptAt: at } : {}) });
  return { ok: true };
}

// ---------------------------------------------------------------- message actions

async function messageOfMine(d: DirectDeps, userId: string, messageId: string) {
  const m = await d.store.message(messageId);
  if (!m || (m.expiresAt && m.expiresAt <= d.now())) throw new DomainError("NOT_FOUND");
  const { chat, me } = await mine(d, userId, m.chatId);
  if (me.clearedAt && m.createdAt <= me.clearedAt) throw new DomainError("NOT_FOUND");
  return { m, chat };
}

/** One emoji per person; choosing the same emoji again takes it back. */
export async function react(d: DirectDeps, userId: string, messageId: string, emoji: string | null) {
  const { m } = await messageOfMine(d, userId, messageId);
  await assertCanTalk(d, userId);
  if (m.deletedAt) throw new DomainError("VALIDATION_FAILED", { field: "messageId" });
  if (emoji !== null && !isReactionEmoji(emoji)) throw new DomainError("VALIDATION_FAILED", { field: "emoji" });
  const current = (await d.store.reactions([messageId])).find((r) => r.userId === userId);
  await d.store.setReaction(messageId, userId, emoji === null || current?.emoji === emoji ? null : emoji);
  return { ok: true };
}

export async function star(d: DirectDeps, userId: string, messageId: string, on: boolean) {
  await messageOfMine(d, userId, messageId);
  await d.store.setStar(messageId, userId, on);
  return { ok: true };
}

/** Delete for me hides it from my view only. Delete for everyone: the sender, within 48 hours. */
export async function deleteMessage(d: DirectDeps, userId: string, messageId: string, scope: "me" | "everyone") {
  const { m, chat } = await messageOfMine(d, userId, messageId);
  const at = d.now();
  if (scope === "me") {
    await d.store.hideForMe(messageId, userId);
    return { ok: true };
  }
  if (m.senderId !== userId) throw new DomainError("FORBIDDEN");
  if (at.getTime() - m.createdAt.getTime() > DELETE_FOR_EVERYONE_MS) throw new DomainError("CHAT_DELETE_EXPIRED");
  if (!m.deletedAt) {
    await d.store.markDeleted(messageId, userId, at);
    if (m.imagePath && d.images) await d.images.remove([m.imagePath]).catch(() => undefined);
  }
  if (chat.pinnedMessageId === messageId) await d.store.setPinned(chat.id, null);
  return { ok: true };
}

/** Either person may pin one message, or clear the pin with null. */
export async function pin(d: DirectDeps, userId: string, chatId: string, messageId: string | null) {
  await mine(d, userId, chatId);
  if (messageId) {
    const m = await d.store.message(messageId);
    if (!m || m.chatId !== chatId || m.deletedAt || m.hiddenAt) throw new DomainError("VALIDATION_FAILED", { field: "messageId" });
  }
  await d.store.setPinned(chatId, messageId);
  return { ok: true };
}

export async function updateSettings(
  d: DirectDeps,
  userId: string,
  chatId: string,
  patch: { muted?: boolean | undefined; disappearSeconds?: number | undefined },
) {
  const { chat } = await mine(d, userId, chatId);
  if (patch.disappearSeconds !== undefined) {
    if (!isDisappear(patch.disappearSeconds)) throw new DomainError("VALIDATION_FAILED", { field: "disappearSeconds" });
    // The timer applies to messages sent from now on; what is already stamped keeps its time.
    await d.store.setDisappear(chatId, patch.disappearSeconds);
  }
  if (patch.muted !== undefined) await d.store.updateMember(chatId, userId, { mutedAt: patch.muted ? d.now() : null });
  const now = (await d.store.chat(chatId)) ?? chat;
  const me = await d.store.member(chatId, userId);
  return { muted: me?.mutedAt != null, disappearSeconds: now.disappearSeconds };
}

/** "Delete chat" clears it for me only. The other person keeps their copy; a new message brings the chat back. */
export async function deleteChat(d: DirectDeps, userId: string, chatId: string) {
  await mine(d, userId, chatId);
  const at = d.now();
  await d.store.updateMember(chatId, userId, { clearedAt: at, lastReadAt: at });
  return { deleted: true };
}

export async function inbox(d: DirectDeps, userId: string) {
  const rows = await d.store.inbox(userId, d.now());
  const people = await d.people.people(rows.map((r) => otherOf(r.chat, userId)));
  const lasts = rows.flatMap((r) => (r.last ? [r.last] : []));
  const decode = await readable(d, lasts);
  // Messaging paused (no encryption key): the list still opens, with the last line hidden, instead of failing whole.
  const text = (m: DirectMessageRow): string | null => {
    try {
      return decode(m);
    } catch (e) {
      if (e instanceof DomainError && e.code === "FEATURE_PAUSED") return null;
      throw e;
    }
  };
  const items = rows.flatMap((r) => {
    const other = people.get(otherOf(r.chat, userId));
    if (!other) return []; // deleted account
    const raw = r.last ? text(r.last) : null;
    const deleted = !!r.last?.deletedAt;
    const body = deleted
      ? DELETED_TEXT
      : raw !== null && raw.startsWith(SHARE_PREFIX)
        ? "Shared an item"
        : raw !== null && r.last?.imagePath
          ? raw.trim() || "Photo"
          : raw;
    return [
      {
        ...summary(r.chat, r.me, other),
        unread: r.unread,
        last: r.last ? { id: r.last.id, body, hidden: body === null && !deleted, mine: r.last.senderId === userId, createdAt: r.last.createdAt } : null,
      },
    ];
  });
  items.sort((a, b) => (b.last?.createdAt.getTime() ?? 0) - (a.last?.createdAt.getTime() ?? 0));
  // Muted chats stay in the list but do not add to the badge.
  return { items, totalUnread: items.reduce((s, i) => s + (i.muted ? 0 : i.unread), 0) };
}

export async function reportMessage(d: DirectDeps, userId: string, messageId: string, reason: string, note: string | null) {
  const m = await d.store.message(messageId);
  if (!m || (m.expiresAt && m.expiresAt <= d.now())) throw new DomainError("NOT_FOUND");
  const { chat, me } = await mine(d, userId, m.chatId);
  if (m.senderId === userId || (me.clearedAt && m.createdAt <= me.clearedAt)) throw new DomainError("VALIDATION_FAILED", { field: "messageId" });
  const now = d.now();
  // Two messages either side, from what both people could still see.
  const recent = await d.store.messages(chat.id, { after: null, since: me.clearedAt, now, limit: 200 });
  const idx = recent.findIndex((x) => x.id === m.id);
  const near = idx < 0 ? [] : recent.slice(Math.max(0, idx - 2), idx + 3).filter((x) => x.id !== m.id);
  const names = await d.people.people([chat.userLow, chat.userHigh]);
  const line = (x: DirectMessageRow) => `${names.get(x.senderId)?.displayName ?? "Aspirant"}: ${d.cipher.decrypt(x, aadOf(x)) ?? "(unreadable)"}`;
  const text = d.cipher.decrypt(m, aadOf(m));
  if (text === null) throw new DomainError("NOT_FOUND");
  const r = await d.moderation.fileReport({
    targetKind: "direct_message",
    targetId: m.id,
    targetUserId: m.senderId,
    snapshot: text,
    context: { nearby: near.map(line) },
    squadName: null,
    reporterId: userId,
    reason,
    note: note?.trim() || null,
    autoFlagged: false,
  });
  return { reported: true, caseId: r.caseId };
}

/** The purge job: one bounded chunk per call. `done` is true when fewer than `limit` rows were left. */
export async function purgeExpired(d: DirectDeps, limit: number) {
  const purged = await d.store.purgeExpired(d.now(), limit);
  return { purged, done: purged < limit };
}

/**
 * Account erasure: the chats go, and so do their photos in the chat-images bucket (the rows that point at them are
 * deleted with the chat, so nothing else could find the objects). The objects go first and a storage failure is not
 * swallowed: the deletion sweep keeps the account due and retries. Returns the number of messages removed.
 */
export async function forgetUser(d: DirectDeps, userId: string) {
  const paths = await d.store.imagePathsInChatsOf(userId);
  if (paths.length) {
    if (!d.images) throw new Error("chat image storage is not configured");
    await d.images.remove(paths);
  }
  return d.store.forgetUser(userId);
}
