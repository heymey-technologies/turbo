/**
 * Squad chat, WhatsApp style (r30): message ticks, reactions, replies, stars, pins, delete for me and for everyone,
 * forwarding, images, share cards, group info and admin tools, system messages, and presence settings.
 *
 * Everything here sits on top of the squad tables. Membership, capacity and the moderation limits come from the
 * squad store and the moderation port; this file never loosens them. Text still goes through `chatProblem`.
 */
import { randomUUID } from "node:crypto";
import { DomainError } from "../../../shared/index.js";
import { chatProblem, MAX_SQUADS_PER_USER, type ModerationPort, type SquadStore } from "./squads-service.js";

export const SQUAD_ICONS = [
  "lamp", "book", "rocket", "target", "trophy", "flame", "star", "brain",
  "owl", "mountain", "compass", "pencil", "clock", "leaf", "bolt", "heart",
] as const;
export type SquadIcon = (typeof SQUAD_ICONS)[number];

/** A sender may delete a message for everyone for this long. Admins may at any time. */
export const DELETE_FOR_EVERYONE_MS = 48 * 3600 * 1000;
/** Someone seen in the last 90 seconds is shown as active. */
export const ONLINE_WINDOW_MS = 90 * 1000;
export const PRESENCE_WRITE_GAP_MS = 60 * 1000;
export const IMAGE_MAX_BYTES = 5 * 1024 * 1024;
export const IMAGE_TYPES = { "image/jpeg": "jpg", "image/png": "png", "image/webp": "webp" } as const;
export const MAX_FORWARD_MESSAGES = 5;
export const MAX_FORWARD_TARGETS = 5;
export const PAGE = 50;

export type MessageKind = "text" | "image" | "share" | "system";
export type LastSeenVisibility = "everyone" | "contacts" | "nobody";
export type Tick = "sent" | "delivered" | "seen";

export interface ChatMsg {
  id: string;
  squadId: string;
  userId: string;
  body: string;
  createdAt: Date;
  hiddenAt: Date | null;
  kind: string;
  replyToId: string | null;
  forwarded: boolean;
  imagePath: string | null;
  shareType: string | null;
  shareId: string | null;
  shareTitle: string | null;
  shareSubtitle: string | null;
  deletedAt: Date | null;
  deletedBy: string | null;
}

export type NewChatMsg = Omit<ChatMsg, "id" | "hiddenAt" | "deletedAt" | "deletedBy">;

export interface ChatMemberState {
  userId: string;
  role: string;
  joinedAt: Date;
  mutedAt: Date | null;
  lastDeliveredAt: Date | null;
  lastSeenReceiptAt: Date | null;
}

export interface PrivacyRow {
  userId: string;
  lastSeenAt: Date | null;
  lastSeenVisibility: LastSeenVisibility;
  readReceipts: boolean;
}

export interface ChatStore {
  squadMeta(squadId: string): Promise<{ iconKey: string; pinnedMessageId: string | null } | null>;
  setIcon(squadId: string, iconKey: string): Promise<void>;
  setDescription(squadId: string, description: string): Promise<void>;
  setPinned(squadId: string, messageId: string | null): Promise<void>;
  memberStates(squadId: string): Promise<ChatMemberState[]>;
  setRole(squadId: string, userId: string, role: string): Promise<void>;
  setMuted(squadId: string, userId: string, at: Date | null): Promise<void>;
  markDelivered(squadId: string, userId: string, at: Date): Promise<void>;
  markSeen(squadId: string, userId: string, at: Date): Promise<void>;
  /** Removes the squad with its members, messages, reactions, stars and nudges. Returns the image paths it held. */
  deleteSquad(squadId: string): Promise<string[]>;
  insert(m: NewChatMsg): Promise<ChatMsg>;
  /** Newest `limit` rows before `before` (or oldest after `after`), oldest first, leaving out what I deleted for me. */
  list(squadId: string, viewer: string, q: { after: Date | null; before: Date | null; limit: number }): Promise<ChatMsg[]>;
  get(id: string): Promise<ChatMsg | null>;
  getMany(ids: string[]): Promise<ChatMsg[]>;
  reactions(ids: string[]): Promise<{ messageId: string; userId: string; emoji: string }[]>;
  setReaction(messageId: string, userId: string, emoji: string | null): Promise<void>;
  starredIds(userId: string, ids: string[]): Promise<Set<string>>;
  setStar(messageId: string, userId: string, on: boolean, at: Date): Promise<void>;
  starred(userId: string, squadIds: string[], limit: number): Promise<ChatMsg[]>;
  hideForMe(messageId: string, userId: string, at: Date): Promise<void>;
  markDeleted(id: string, by: string, at: Date): Promise<void>;
  imageUsed(path: string): Promise<boolean>;
  /** Account erasure: object paths of the photos this person sent to squads, still held in chat-images. */
  imagePathsOfUser(userId: string): Promise<string[]>;
  /** Account erasure: after the objects are gone, marks those messages deleted for everyone. Returns how many. */
  markUserImagesDeleted(userId: string, at: Date): Promise<number>;
  privacy(userIds: string[]): Promise<Map<string, PrivacyRow>>;
  /** Writes lastSeenAt when the last write is older than `gapMs`. Returns whether it wrote. */
  touch(userId: string, at: Date, gapMs: number): Promise<boolean>;
  setPrivacy(userId: string, patch: { lastSeenVisibility?: LastSeenVisibility; readReceipts?: boolean }, at: Date): Promise<void>;
}

/** Private object storage for chat images (bucket chat-images). Null when the server has no storage settings. */
export interface ChatImagePort {
  signUpload(path: string): Promise<{ url: string; expiresAt: Date }>;
  stat(path: string): Promise<{ bytes: number; contentType: string } | null>;
  signRead(paths: string[], ttlSeconds: number): Promise<Map<string, string>>;
  remove(paths: string[]): Promise<void>;
}

export interface ShareInput {
  objectType: string;
  objectId: string;
  title: string;
  subtitle: string | null;
  note: string | null;
}

export interface ChatDirectPort {
  /** Opens (or creates) my chat with one person, enforcing the direct-message rules. */
  openWith(userId: string, otherId: string): Promise<{ chatId: string }>;
  sendText(userId: string, chatId: string, body: string): Promise<{ id: string }>;
  sendShare(userId: string, chatId: string, share: ShareInput): Promise<{ id: string }>;
}

export interface ChatDeps {
  store: ChatStore;
  squads: SquadStore;
  moderation: ModerationPort;
  names: { displayNames(userIds: string[]): Promise<Map<string, string>> };
  people: {
    isMinor(userId: string): Promise<boolean>;
    /** False for deleted accounts. */
    exists(userId: string): Promise<boolean>;
    mutualFollow(a: string, b: string): Promise<boolean>;
  };
  images: ChatImagePort | null;
  direct: ChatDirectPort;
  now: () => Date;
}

const isAdminRole = (role: string) => role === "captain" || role === "admin";

async function assertCanTalk(d: ChatDeps, userId: string) {
  const limits = await d.moderation.activeRestrictions(userId);
  if (limits.some((l) => l.kind === "suspend")) throw new DomainError("SQUAD_RESTRICTED", { kind: "suspend" });
  if (limits.some((l) => l.kind === "mute")) throw new DomainError("SQUAD_RESTRICTED", { kind: "mute" });
}

async function requireMember(d: ChatDeps, squadId: string, userId: string) {
  const m = await d.squads.member(squadId, userId);
  if (!m) throw new DomainError("SQUAD_NOT_MEMBER");
  return m;
}

async function requireAdmin(d: ChatDeps, squadId: string, userId: string) {
  const m = await requireMember(d, squadId, userId);
  if (!isAdminRole(m.role)) throw new DomainError("CHAT_NOT_ADMIN");
  return m;
}

async function nameOf(d: ChatDeps, userId: string) {
  return (await d.names.displayNames([userId])).get(userId) ?? "Someone";
}

/** One emoji, or a short run of emoji joined together (skin tones, flags, families). Never letters or digits. */
export function isReactionEmoji(s: string): boolean {
  if (s.length === 0 || s.length > 16) return false;
  return /\p{Extended_Pictographic}/u.test(s) && !/[A-Za-z0-9\s]/.test(s);
}

export function defaultIconFor(seed: string): SquadIcon {
  let h = 0;
  for (const ch of seed) h = (h * 31 + ch.charCodeAt(0)) >>> 0;
  return SQUAD_ICONS[h % SQUAD_ICONS.length] as SquadIcon;
}

async function system(d: ChatDeps, squadId: string, actorId: string, text: string) {
  return d.store.insert({
    squadId,
    userId: actorId,
    body: text,
    createdAt: d.now(),
    kind: "system",
    replyToId: null,
    forwarded: false,
    imagePath: null,
    shareType: null,
    shareId: null,
    shareTitle: null,
    shareSubtitle: null,
  });
}

// ---------------------------------------------------------------- reading

export interface ChatView {
  id: string;
  userId: string;
  displayName: string;
  kind: MessageKind;
  body: string | null;
  hidden: boolean;
  deleted: boolean;
  mine: boolean;
  createdAt: Date;
  tick: Tick | null;
  replyTo: { id: string; displayName: string; snippet: string; kind: MessageKind } | null;
  forwarded: boolean;
  reactions: { emoji: string; count: number; mine: boolean }[];
  starred: boolean;
  imageUrl: string | null;
  share: { objectType: string; objectId: string; title: string; subtitle: string | null } | null;
}

const snippetOf = (m: ChatMsg) => (m.kind === "image" ? "Photo" : m.kind === "share" ? (m.shareTitle ?? "Shared item") : m.body.slice(0, 80));

/** The ticks on one of my messages. Sent until everyone has fetched it; then delivered; seen only with receipts on. */
export function tickOf(
  m: Pick<ChatMsg, "createdAt" | "userId">,
  members: ChatMemberState[],
  privacy: Map<string, PrivacyRow>,
): Tick {
  const others = members.filter((x) => x.userId !== m.userId && x.joinedAt.getTime() <= m.createdAt.getTime());
  if (others.length === 0) return "sent";
  if (!others.every((o) => o.lastDeliveredAt && o.lastDeliveredAt.getTime() >= m.createdAt.getTime())) return "sent";
  const on = (id: string) => privacy.get(id)?.readReceipts ?? true;
  if (!on(m.userId)) return "delivered";
  const counting = others.filter((o) => on(o.userId));
  if (counting.length > 0 && counting.every((o) => o.lastSeenReceiptAt && o.lastSeenReceiptAt.getTime() >= m.createdAt.getTime())) return "seen";
  return "delivered";
}

async function present(d: ChatDeps, viewer: string, squadId: string | null, rows: ChatMsg[]): Promise<ChatView[]> {
  if (rows.length === 0) return [];
  const actioned = await d.moderation.actionedTargets("chat_message", rows.filter((r) => !r.hiddenAt && r.kind !== "system").map((r) => r.id));
  if (actioned.size) await d.squads.hide([...actioned], d.now());
  const replyIds = [...new Set(rows.flatMap((r) => (r.replyToId ? [r.replyToId] : [])))];
  const replied = replyIds.length ? await d.store.getMany(replyIds) : [];
  const repliedById = new Map(replied.map((r) => [r.id, r]));
  const names = await d.names.displayNames([...new Set([...rows, ...replied].map((r) => r.userId))]);
  const ids = rows.map((r) => r.id);
  const [reactions, stars] = await Promise.all([d.store.reactions(ids), d.store.starredIds(viewer, ids)]);
  const paths = rows.flatMap((r) => (r.imagePath && !r.deletedAt && !r.hiddenAt ? [r.imagePath] : []));
  const urls = paths.length && d.images ? await d.images.signRead(paths, 3600).catch(() => new Map<string, string>()) : new Map<string, string>();
  const members = squadId ? await d.store.memberStates(squadId) : [];
  const mineRows = rows.filter((r) => r.userId === viewer && r.kind !== "system");
  const privacy = mineRows.length && squadId ? await d.store.privacy(members.map((m) => m.userId)) : new Map<string, PrivacyRow>();
  return rows.map((r) => {
    const deleted = !!r.deletedAt;
    const hidden = !!r.hiddenAt || actioned.has(r.id);
    const gone = deleted || hidden;
    const q = r.replyToId ? repliedById.get(r.replyToId) : undefined;
    const mine = r.userId === viewer;
    const rs = reactions.filter((x) => x.messageId === r.id);
    const byEmoji = new Map<string, { emoji: string; count: number; mine: boolean }>();
    for (const x of rs) {
      const e = byEmoji.get(x.emoji) ?? { emoji: x.emoji, count: 0, mine: false };
      e.count++;
      if (x.userId === viewer) e.mine = true;
      byEmoji.set(x.emoji, e);
    }
    return {
      id: r.id,
      userId: r.userId,
      displayName: names.get(r.userId) ?? "Aspirant",
      kind: r.kind as MessageKind,
      body: gone ? null : r.body,
      hidden,
      deleted,
      mine,
      createdAt: r.createdAt,
      tick: mine && r.kind !== "system" && !gone ? tickOf(r, members, privacy) : null,
      replyTo:
        q && !gone
          ? { id: q.id, displayName: names.get(q.userId) ?? "Aspirant", snippet: q.deletedAt || q.hiddenAt ? "This message was deleted" : snippetOf(q), kind: q.kind as MessageKind }
          : null,
      forwarded: r.forwarded && !gone,
      reactions: gone ? [] : [...byEmoji.values()].sort((a, b) => b.count - a.count),
      starred: stars.has(r.id),
      imageUrl: !gone && r.imagePath ? (urls.get(r.imagePath) ?? null) : null,
      share: !gone && r.kind === "share" && r.shareType && r.shareId ? { objectType: r.shareType, objectId: r.shareId, title: r.shareTitle ?? "", subtitle: r.shareSubtitle } : null,
    };
  });
}

/** Opening or polling a chat: marks it delivered for me, and returns the page plus the pinned message. */
export async function chatMessages(d: ChatDeps, userId: string, squadId: string, after: Date | null, before: Date | null) {
  await requireMember(d, squadId, userId);
  const at = d.now();
  await d.store.markDelivered(squadId, userId, at);
  const rows = await d.store.list(squadId, userId, { after, before, limit: PAGE });
  const meta = await d.store.squadMeta(squadId);
  const pinnedRow = meta?.pinnedMessageId ? await d.store.get(meta.pinnedMessageId) : null;
  const [items, pinned] = await Promise.all([present(d, userId, squadId, rows), pinnedRow && !pinnedRow.deletedAt ? present(d, userId, squadId, [pinnedRow]) : Promise.resolve([])]);
  return { items, pinned: pinned[0] ?? null };
}

// ---------------------------------------------------------------- sending

export interface PostInput {
  body: string;
  replyToId: string | null;
  imageId: string | null;
}

async function checkReply(d: ChatDeps, squadId: string, replyToId: string | null) {
  if (!replyToId) return;
  const q = await d.store.get(replyToId);
  if (!q || q.squadId !== squadId) throw new DomainError("VALIDATION_FAILED", { field: "replyToId" });
}

export async function postMessage(d: ChatDeps, userId: string, squadId: string, input: PostInput): Promise<ChatView> {
  await requireMember(d, squadId, userId);
  await assertCanTalk(d, userId);
  const text = input.body.trim();
  if (!input.imageId && !text) throw new DomainError("VALIDATION_FAILED", { field: "body" });
  // Moderation rules apply to the words, including the caption of a photo.
  if (text) {
    const problem = chatProblem(text);
    if (problem) throw new DomainError("SQUAD_MESSAGE_BLOCKED", { reason: problem });
  }
  await checkReply(d, squadId, input.replyToId);
  let imagePath: string | null = null;
  if (input.imageId) {
    if (!d.images) throw new DomainError("IMAGE_UPLOADS_DISABLED");
    if (!/^[0-9a-f-]{36}\.(jpg|png|webp)$/.test(input.imageId)) throw new DomainError("IMAGE_UPLOAD_INVALID");
    imagePath = `${squadId}/${input.imageId}`;
    const st = await d.images.stat(imagePath);
    const ext = input.imageId.split(".")[1];
    const okType = st && (IMAGE_TYPES as Record<string, string>)[st.contentType] === ext;
    if (!st || !okType || st.bytes <= 0 || st.bytes > IMAGE_MAX_BYTES) throw new DomainError("IMAGE_UPLOAD_INVALID");
    if (await d.store.imageUsed(imagePath)) throw new DomainError("IMAGE_UPLOAD_INVALID");
  }
  const row = await d.store.insert({
    squadId,
    userId,
    body: text,
    createdAt: d.now(),
    kind: imagePath ? "image" : "text",
    replyToId: input.replyToId,
    forwarded: false,
    imagePath,
    shareType: null,
    shareId: null,
    shareTitle: null,
    shareSubtitle: null,
  });
  return (await present(d, userId, squadId, [row]))[0] as ChatView;
}

/** One signed upload URL for one image; the app compresses first and uploads straight to private storage. */
export async function imageUploadUrl(d: ChatDeps, userId: string, squadId: string, contentType: string) {
  await requireMember(d, squadId, userId);
  await assertCanTalk(d, userId);
  if (!d.images) throw new DomainError("IMAGE_UPLOADS_DISABLED");
  const ext = (IMAGE_TYPES as Record<string, string>)[contentType];
  if (!ext) throw new DomainError("IMAGE_UPLOAD_INVALID");
  const imageId = `${randomUUID()}.${ext}`;
  const signed = await d.images.signUpload(`${squadId}/${imageId}`);
  return { imageId, uploadUrl: signed.url, expiresAt: signed.expiresAt, maxBytes: IMAGE_MAX_BYTES };
}

/** Opening a chat marks it read; "seen" ticks go out only when read receipts are on. */
export async function chatMarkRead(d: ChatDeps, userId: string, squadId: string) {
  await requireMember(d, squadId, userId);
  const at = d.now();
  await d.squads.markRead(squadId, userId, at);
  await d.store.markDelivered(squadId, userId, at);
  const p = (await d.store.privacy([userId])).get(userId);
  if (p?.readReceipts ?? true) await d.store.markSeen(squadId, userId, at);
  return { ok: true };
}

// ---------------------------------------------------------------- message actions

async function messageInMySquad(d: ChatDeps, userId: string, messageId: string) {
  const m = await d.store.get(messageId);
  if (!m) throw new DomainError("NOT_FOUND");
  const member = await requireMember(d, m.squadId, userId);
  return { m, member };
}

export async function react(d: ChatDeps, userId: string, messageId: string, emoji: string | null) {
  const { m } = await messageInMySquad(d, userId, messageId);
  await assertCanTalk(d, userId);
  if (m.kind === "system" || m.deletedAt) throw new DomainError("VALIDATION_FAILED", { field: "messageId" });
  if (emoji !== null && !isReactionEmoji(emoji)) throw new DomainError("VALIDATION_FAILED", { field: "emoji" });
  const current = (await d.store.reactions([messageId])).find((r) => r.userId === userId);
  // Choosing the emoji you already chose takes it back, like WhatsApp.
  await d.store.setReaction(messageId, userId, emoji === null || current?.emoji === emoji ? null : emoji);
  return { ok: true };
}

export async function star(d: ChatDeps, userId: string, messageId: string, on: boolean) {
  const { m } = await messageInMySquad(d, userId, messageId);
  if (m.kind === "system" || m.deletedAt) throw new DomainError("VALIDATION_FAILED", { field: "messageId" });
  await d.store.setStar(messageId, userId, on, d.now());
  return { ok: true };
}

export async function starredMessages(d: ChatDeps, userId: string) {
  const mine = await d.squads.mine(userId);
  const rows = await d.store.starred(userId, mine.map((s) => s.id), 100);
  const out: { squadId: string; squadName: string; message: ChatView }[] = [];
  const bySquad = new Map<string, ChatMsg[]>();
  for (const r of rows) bySquad.set(r.squadId, [...(bySquad.get(r.squadId) ?? []), r]);
  for (const [squadId, list] of bySquad) {
    const views = await present(d, userId, squadId, list);
    const name = mine.find((s) => s.id === squadId)?.name ?? "";
    for (const v of views) if (!v.deleted && !v.hidden) out.push({ squadId, squadName: name, message: v });
  }
  return out.sort((a, b) => b.message.createdAt.getTime() - a.message.createdAt.getTime());
}

export async function pin(d: ChatDeps, userId: string, squadId: string, messageId: string | null) {
  await requireAdmin(d, squadId, userId);
  if (messageId) {
    const m = await d.store.get(messageId);
    if (!m || m.squadId !== squadId || m.kind === "system" || m.deletedAt) throw new DomainError("VALIDATION_FAILED", { field: "messageId" });
  }
  await d.store.setPinned(squadId, messageId);
  return { ok: true };
}

/** Delete for me hides it from my view only. Delete for everyone: the sender for 48 hours, an admin at any time. */
export async function deleteMessage(d: ChatDeps, userId: string, messageId: string, scope: "me" | "everyone") {
  const { m, member } = await messageInMySquad(d, userId, messageId);
  const at = d.now();
  if (scope === "me") {
    await d.store.hideForMe(messageId, userId, at);
    return { ok: true };
  }
  if (m.kind === "system") throw new DomainError("VALIDATION_FAILED", { field: "messageId" });
  const isSender = m.userId === userId;
  if (!isSender && !isAdminRole(member.role)) throw new DomainError("CHAT_NOT_ADMIN");
  if (isSender && !isAdminRole(member.role) && at.getTime() - m.createdAt.getTime() > DELETE_FOR_EVERYONE_MS) throw new DomainError("CHAT_DELETE_EXPIRED");
  if (!m.deletedAt) await d.store.markDeleted(messageId, userId, at);
  const meta = await d.store.squadMeta(m.squadId);
  if (meta?.pinnedMessageId === messageId) await d.store.setPinned(m.squadId, null);
  return { ok: true };
}

/** Who has got and seen one of my messages. Seen shows only for members who have read receipts on, and only if mine are on. */
export async function messageInfo(d: ChatDeps, userId: string, messageId: string) {
  const { m } = await messageInMySquad(d, userId, messageId);
  if (m.userId !== userId || m.kind === "system") throw new DomainError("FORBIDDEN");
  const members = (await d.store.memberStates(m.squadId)).filter((x) => x.userId !== userId && x.joinedAt.getTime() <= m.createdAt.getTime());
  const privacy = await d.store.privacy([userId, ...members.map((x) => x.userId)]);
  const mineOn = privacy.get(userId)?.readReceipts ?? true;
  const names = await d.names.displayNames(members.map((x) => x.userId));
  const t = m.createdAt.getTime();
  const rows = members.map((x) => {
    const theirsOn = privacy.get(x.userId)?.readReceipts ?? true;
    const delivered = !!x.lastDeliveredAt && x.lastDeliveredAt.getTime() >= t;
    const seen = mineOn && theirsOn && !!x.lastSeenReceiptAt && x.lastSeenReceiptAt.getTime() >= t;
    return { userId: x.userId, displayName: names.get(x.userId) ?? "Aspirant", delivered, seen };
  });
  return {
    sentAt: m.createdAt,
    tick: tickOf(m, await d.store.memberStates(m.squadId), privacy),
    receiptsOn: mineOn,
    seen: rows.filter((r) => r.seen),
    delivered: rows.filter((r) => r.delivered && !r.seen),
    waiting: rows.filter((r) => !r.delivered),
  };
}

// ---------------------------------------------------------------- forward and share

export type Target = { targetType: "squad" | "direct" | "person"; targetId: string };

async function directChatOf(d: ChatDeps, userId: string, t: Target) {
  return t.targetType === "person" ? (await d.direct.openWith(userId, t.targetId)).chatId : t.targetId;
}

/**
 * Forward up to 5 of my squad messages to up to 5 squads or people. Text and share cards go; photos and system lines
 * are skipped (counted in `skipped`). Forwarded text passes the same text rules again.
 */
export async function forward(d: ChatDeps, userId: string, messageIds: string[], targets: Target[]) {
  if (messageIds.length === 0 || messageIds.length > MAX_FORWARD_MESSAGES || targets.length === 0 || targets.length > MAX_FORWARD_TARGETS) {
    throw new DomainError("VALIDATION_FAILED", { field: "messageIds" });
  }
  await assertCanTalk(d, userId);
  const rows: ChatMsg[] = [];
  for (const id of messageIds) rows.push((await messageInMySquad(d, userId, id)).m);
  rows.sort((a, b) => a.createdAt.getTime() - b.createdAt.getTime());
  let sent = 0;
  let skipped = 0;
  for (const target of targets) {
    if (target.targetType === "squad") await requireMember(d, target.targetId, userId);
    for (const m of rows) {
      const gone = !!m.deletedAt || !!m.hiddenAt;
      const text = m.kind === "text" && !chatProblem(m.body);
      const card = m.kind === "share" && !!m.shareType && !!m.shareId;
      if (gone || !(text || card)) {
        skipped++;
        continue;
      }
      if (target.targetType === "squad") {
        await d.store.insert({
          squadId: target.targetId, userId, body: m.body, createdAt: d.now(), kind: m.kind, replyToId: null, forwarded: true,
          imagePath: null, shareType: m.shareType, shareId: m.shareId, shareTitle: m.shareTitle, shareSubtitle: m.shareSubtitle,
        });
      } else {
        const chatId = await directChatOf(d, userId, target);
        if (text) await d.direct.sendText(userId, chatId, m.body);
        else await d.direct.sendShare(userId, chatId, { objectType: m.shareType ?? "", objectId: m.shareId ?? "", title: m.shareTitle ?? "", subtitle: m.shareSubtitle, note: m.body.trim() || null });
      }
      sent++;
    }
  }
  return { sent, skipped };
}

export interface ShareCommand {
  target: Target;
  objectType: string;
  objectId: string;
  title: string;
  subtitle: string | null;
  note: string | null;
}

/** Share any object (a post, a doubt, a topic) into a squad or a one-to-one chat as a preview card the app can open. */
export async function share(d: ChatDeps, userId: string, c: ShareCommand) {
  await assertCanTalk(d, userId);
  if (await d.people.isMinor(userId)) throw new DomainError("MINOR_RESTRICTED", { reason: "no_sharing" });
  const note = c.note?.trim() || null;
  for (const text of [note, c.title, c.subtitle]) {
    const problem = text ? chatProblem(text) : null;
    if (problem) throw new DomainError("SQUAD_MESSAGE_BLOCKED", { reason: problem });
  }
  const card: ShareInput = { objectType: c.objectType, objectId: c.objectId, title: c.title.trim().slice(0, 80), subtitle: c.subtitle?.trim().slice(0, 140) || null, note };
  if (c.target.targetType === "squad") {
    await requireMember(d, c.target.targetId, userId);
    const row = await d.store.insert({
      squadId: c.target.targetId, userId, body: note ?? "", createdAt: d.now(), kind: "share", replyToId: null, forwarded: false,
      imagePath: null, shareType: card.objectType, shareId: card.objectId, shareTitle: card.title, shareSubtitle: card.subtitle,
    });
    return { targetType: "squad" as const, targetId: c.target.targetId, messageId: row.id };
  }
  const chatId = await directChatOf(d, userId, c.target);
  const sent = await d.direct.sendShare(userId, chatId, card);
  return { targetType: "direct" as const, targetId: chatId, messageId: sent.id };
}

// ---------------------------------------------------------------- group info and admin

export async function initSquad(d: ChatDeps, userId: string, squadId: string) {
  await d.store.setIcon(squadId, defaultIconFor(squadId));
  await system(d, squadId, userId, `${await nameOf(d, userId)} created this squad`);
  return { iconKey: defaultIconFor(squadId) };
}

export async function squadMeta(d: ChatDeps, squadId: string) {
  return (await d.store.squadMeta(squadId)) ?? { iconKey: "lamp", pinnedMessageId: null };
}

export async function updateInfo(d: ChatDeps, userId: string, squadId: string, patch: { description?: string | undefined; iconKey?: string | undefined }) {
  await requireAdmin(d, squadId, userId);
  await assertCanTalk(d, userId);
  const who = await nameOf(d, userId);
  if (patch.iconKey !== undefined) {
    if (!(SQUAD_ICONS as readonly string[]).includes(patch.iconKey)) throw new DomainError("VALIDATION_FAILED", { field: "iconKey" });
    await d.store.setIcon(squadId, patch.iconKey);
    await system(d, squadId, userId, `${who} changed the group icon`);
  }
  if (patch.description !== undefined) {
    const text = patch.description.trim().slice(0, 300);
    const problem = text ? chatProblem(text) : null;
    if (problem) throw new DomainError("SQUAD_MESSAGE_BLOCKED", { reason: problem });
    await d.store.setDescription(squadId, text);
    await system(d, squadId, userId, `${who} changed the group description`);
  }
  return { ok: true };
}

export async function addMembers(d: ChatDeps, userId: string, squadId: string, userIds: string[]) {
  await requireAdmin(d, squadId, userId);
  await assertCanTalk(d, userId);
  if (await d.people.isMinor(userId)) throw new DomainError("MINOR_RESTRICTED", { reason: "no_group_creation" });
  const who = await nameOf(d, userId);
  const added: string[] = [];
  const skipped: { userId: string; reason: "already_in" | "not_found" | "not_contact" | "squad_limit" | "full" | "not_available" }[] = [];
  for (const id of [...new Set(userIds)]) {
    if (await d.squads.member(squadId, id)) {
      skipped.push({ userId: id, reason: "already_in" });
      continue;
    }
    if (!(await d.people.exists(id))) {
      skipped.push({ userId: id, reason: "not_found" });
      continue;
    }
    // Under-18 accounts join a group only with an invite code, so they cannot be added by name.
    if (await d.people.isMinor(id)) {
      skipped.push({ userId: id, reason: "not_available" });
      continue;
    }
    if (!(await d.people.mutualFollow(userId, id))) {
      skipped.push({ userId: id, reason: "not_contact" });
      continue;
    }
    if ((await d.squads.mine(id)).length >= MAX_SQUADS_PER_USER) {
      skipped.push({ userId: id, reason: "squad_limit" });
      continue;
    }
    if (!(await d.squads.join(squadId, id, "member", d.now()))) {
      skipped.push({ userId: id, reason: "full" });
      continue;
    }
    added.push(id);
    await system(d, squadId, userId, `${who} added ${await nameOf(d, id)}`);
  }
  return { added, skipped };
}

export async function removeMember(d: ChatDeps, userId: string, squadId: string, targetId: string) {
  const me = await requireAdmin(d, squadId, userId);
  if (targetId === userId) throw new DomainError("VALIDATION_FAILED", { field: "userId" });
  const target = await d.squads.member(squadId, targetId);
  if (!target) throw new DomainError("NOT_FOUND");
  if (target.role === "captain" || (target.role === "admin" && me.role !== "captain")) throw new DomainError("CHAT_NOT_ADMIN");
  await d.squads.leave(squadId, targetId);
  await system(d, squadId, userId, `${await nameOf(d, userId)} removed ${await nameOf(d, targetId)}`);
  return { ok: true };
}

export async function setAdmin(d: ChatDeps, userId: string, squadId: string, targetId: string, admin: boolean) {
  await requireAdmin(d, squadId, userId);
  const target = await d.squads.member(squadId, targetId);
  if (!target) throw new DomainError("NOT_FOUND");
  if (target.role === "captain") throw new DomainError("CHAT_NOT_ADMIN");
  if (!admin && targetId === userId) {
    // Stepping down is fine as long as someone else keeps the keys.
    const others = (await d.squads.members(squadId)).filter((m) => m.userId !== userId && isAdminRole(m.role));
    if (others.length === 0) throw new DomainError("VALIDATION_FAILED", { field: "admin" });
  }
  await d.store.setRole(squadId, targetId, admin ? "admin" : "member");
  const who = await nameOf(d, userId);
  await system(d, squadId, userId, admin ? `${who} made ${await nameOf(d, targetId)} an admin` : `${who} removed ${await nameOf(d, targetId)} as admin`);
  return { ok: true };
}

/**
 * Leaving. If the last admin leaves, the member who has been here longest becomes admin (and captain, so the squad
 * always has an owner). If the last member leaves, the squad is deleted.
 */
export async function leaveSquad(d: ChatDeps, userId: string, squadId: string) {
  const me = await requireMember(d, squadId, userId);
  const who = await nameOf(d, userId);
  await d.squads.leave(squadId, userId);
  const rest = (await d.squads.members(squadId)).sort((a, b) => a.joinedAt.getTime() - b.joinedAt.getTime());
  if (rest.length === 0) {
    await purge(d, squadId);
    return { left: true, squadDeleted: true };
  }
  await system(d, squadId, userId, `${who} left`);
  if (isAdminRole(me.role) && !rest.some((m) => isAdminRole(m.role))) {
    const next = rest[0];
    if (next) {
      await d.squads.setCaptain(squadId, next.userId);
      await system(d, squadId, next.userId, `${await nameOf(d, next.userId)} is now an admin`);
    }
  } else if (me.role === "captain") {
    // The owner left but another admin remains: the oldest admin takes the captain role.
    const next = rest.find((m) => isAdminRole(m.role));
    if (next) await d.squads.setCaptain(squadId, next.userId);
  }
  return { left: true, squadDeleted: false };
}

async function purge(d: ChatDeps, squadId: string) {
  const paths = await d.store.deleteSquad(squadId);
  if (paths.length && d.images) await d.images.remove(paths).catch(() => undefined);
}

/**
 * Account erasure (DPDP): deletes the photos this person sent to squad chats from the chat-images bucket, then marks
 * those messages deleted. The objects go first, and a failure is NOT swallowed here: the caller (the deletion sweep)
 * keeps the account due and retries. Photos exist only when storage is configured, so with no storage and photos on
 * record the call fails rather than pretend. Safe to repeat.
 */
export async function forgetUserImages(d: ChatDeps, userId: string): Promise<{ imagesRemoved: number }> {
  const paths = await d.store.imagePathsOfUser(userId);
  if (!paths.length) return { imagesRemoved: 0 };
  if (!d.images) throw new Error("chat image storage is not configured");
  await d.images.remove(paths);
  await d.store.markUserImagesDeleted(userId, d.now());
  return { imagesRemoved: paths.length };
}

export async function deleteSquad(d: ChatDeps, userId: string, squadId: string) {
  await requireAdmin(d, squadId, userId);
  await purge(d, squadId);
  return { ok: true };
}

export async function setMuted(d: ChatDeps, userId: string, squadId: string, muted: boolean) {
  await requireMember(d, squadId, userId);
  await d.store.setMuted(squadId, userId, muted ? d.now() : null);
  return { muted };
}

export async function myMuted(d: ChatDeps, userId: string, squadId: string) {
  return (await d.store.memberStates(squadId)).find((m) => m.userId === userId)?.mutedAt != null;
}

// ---------------------------------------------------------------- presence and privacy

export async function touch(d: ChatDeps, userId: string) {
  return d.store.touch(userId, d.now(), PRESENCE_WRITE_GAP_MS);
}

export async function getPrivacy(d: ChatDeps, userId: string) {
  const p = (await d.store.privacy([userId])).get(userId);
  return { lastSeenVisibility: p?.lastSeenVisibility ?? ("contacts" as LastSeenVisibility), readReceipts: p?.readReceipts ?? true };
}

export async function setPrivacy(d: ChatDeps, userId: string, patch: { lastSeenVisibility?: LastSeenVisibility | undefined; readReceipts?: boolean | undefined }) {
  await d.store.setPrivacy(userId, {
    ...(patch.lastSeenVisibility !== undefined ? { lastSeenVisibility: patch.lastSeenVisibility } : {}),
    ...(patch.readReceipts !== undefined ? { readReceipts: patch.readReceipts } : {}),
  }, d.now());
  return getPrivacy(d, userId);
}

export interface PresenceView {
  userId: string;
  online: boolean;
  lastSeenAt: Date | null;
}

/**
 * Who is active and when they were last seen, as far as each person lets me see. Like WhatsApp it is mutual: if I
 * hide my own last seen, I do not see anyone else's. Under-18 accounts are never shown and never see others.
 */
export async function presence(d: ChatDeps, viewer: string, userIds: string[]): Promise<PresenceView[]> {
  const ids = [...new Set(userIds)].slice(0, 50);
  const hiddenAll = ids.map((userId) => ({ userId, online: false, lastSeenAt: null }));
  if (await d.people.isMinor(viewer)) return hiddenAll;
  const priv = await d.store.privacy([viewer, ...ids]);
  if ((priv.get(viewer)?.lastSeenVisibility ?? "contacts") === "nobody") return hiddenAll;
  const now = d.now().getTime();
  const out: PresenceView[] = [];
  for (const userId of ids) {
    const p = priv.get(userId);
    const vis = p?.lastSeenVisibility ?? "contacts";
    let allowed = userId === viewer || vis === "everyone";
    if (!allowed && vis === "contacts") allowed = await d.people.mutualFollow(viewer, userId);
    if (allowed && userId !== viewer && (await d.people.isMinor(userId))) allowed = false;
    const seen = allowed ? (p?.lastSeenAt ?? null) : null;
    out.push({ userId, online: !!seen && now - seen.getTime() <= ONLINE_WINDOW_MS, lastSeenAt: seen });
  }
  return out;
}
