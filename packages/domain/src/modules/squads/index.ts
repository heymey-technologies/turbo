/**
 * Public API of the `squads` module. Squads, members, chat, wake-up nudges (BOLT-0133).
 * Export use cases and types only. Never export repositories or Prisma models.
 */
import { randomInt } from "node:crypto";
import type { PrismaClient } from "@heymey/db";
import * as svc from "./application/squads-service.js";
import * as dm from "./application/direct-messages.js";
import * as chat from "./application/chat-service.js";
import { PrismaChatStore } from "./infrastructure/prisma-chat-store.js";
import type { ChatCipher } from "./domain/chat-crypto.js";
import { PrismaDirectStore } from "./infrastructure/prisma-direct-store.js";
import { PrismaJoinRequestStore } from "./infrastructure/prisma-join-request-store.js";
import { PrismaSquadStore } from "./infrastructure/prisma-squad-store.js";

export const SquadsModule = { name: "squads" } as const;

export type { JoinRequestRow, JoinRequestStatus, JoinRequestStore, JoinState, MemberRow, MessageRow, ModerationPort, NudgeRow, SquadRow, SquadStore } from "./application/squads-service.js";
export type { DirectChatRow, DirectDeps, DirectMemberRow, DirectMessageRow, DirectPerson, DirectPrivacyRow, DirectSendInput, DirectMessageView, DirectStore } from "./application/direct-messages.js";
export { DEFAULT_DISAPPEAR_SECONDS, DISAPPEAR_CHOICES, SHARE_PREFIX, directProblem } from "./application/direct-messages.js";
export type {
  ChatDeps, ChatDirectPort, ChatImagePort, ChatMemberState, ChatMsg, ChatStore, ChatView, LastSeenVisibility, MessageKind, PresenceView, PrivacyRow, ShareInput, Target, Tick,
} from "./application/chat-service.js";
export { defaultIconFor, DELETE_FOR_EVERYONE_MS, IMAGE_MAX_BYTES, IMAGE_TYPES, isReactionEmoji, SQUAD_ICONS, tickOf } from "./application/chat-service.js";
export { createChatCipher, parseChatKey, type ChatCipher } from "./domain/chat-crypto.js";
export { chatProblem, DEFAULT_CAPACITY, MAX_SQUADS_PER_USER, NUDGE_GAP_HOURS } from "./application/squads-service.js";

type Create = Parameters<typeof svc.create>[2];

export interface SquadsApi {
  discover(userId: string, pref: { district: string | null; examCode: string | null }, scope: "nearby" | "exam" | "all", q: string | null): ReturnType<typeof svc.discover>;
  create(userId: string, input: Create): Promise<svc.SquadRow>;
  /** `minor`: an approved under-18 account joins only with an invite code. */
  join(userId: string, by: { squadId?: string; inviteCode?: string }, opts?: { minor?: boolean }): Promise<svc.SquadRow>;
  leave(userId: string, squadId: string): Promise<{ left: boolean }>;
  mine(userId: string): Promise<svc.SquadRow[]>;
  detail(userId: string, squadId: string): ReturnType<typeof svc.squadDetail>;
  setShowStudying(userId: string, squadId: string, show: boolean): Promise<{ showStudying: boolean }>;
  messages(userId: string, squadId: string, after: Date | null, before: Date | null): ReturnType<typeof svc.messages>;
  post(userId: string, squadId: string, body: string): Promise<svc.MessageRow>;
  report(userId: string, messageId: string, reason: string, note: string | null): Promise<{ reported: boolean; caseId: string }>;
  nudge(userId: string, squadId: string, toUserId: string): Promise<{ nudged: boolean }>;
  myNudges(userId: string): ReturnType<typeof svc.myNudges>;
  seenNudges(userId: string): Promise<{ ok: boolean }>;
  visibleMates(userId: string, squadId: string): Promise<svc.MemberRow[]>;
  rankingInputs(examCode: string): ReturnType<typeof svc.rankingInputs>;
  /** Chats list: my squads with the last message and my unread count. */
  chats(userId: string): ReturnType<typeof svc.chats>;
  /** Mark a squad chat read up to now. */
  markRead(userId: string, squadId: string): Promise<{ ok: boolean }>;
  /** Groups by name, open or private, with whether I already asked to join. */
  find(userId: string, q: string): ReturnType<typeof svc.findSquads>;
  /** Ask to join a squad that is not open. `admins` are the people to tell. */
  requestJoin(userId: string, squadId: string): ReturnType<typeof svc.requestJoin>;
  pendingRequests(userId: string, squadId: string): ReturnType<typeof svc.pendingRequests>;
  decideRequest(userId: string, squadId: string, requesterId: string, accept: boolean): ReturnType<typeof svc.decideRequest>;
}

/** 8 characters from an alphabet without look-alikes (no 0/O, 1/I/L). */
export function newInviteCode(pick: (n: number) => number = randomInt): string {
  const a = "ABCDEFGHJKMNPQRSTUVWXYZ23456789";
  return Array.from({ length: 8 }, () => a[pick(a.length)]).join("");
}

export function createSquadsModule(
  deps: ({ prisma: PrismaClient } | { store: svc.SquadStore }) & {
    moderation: svc.ModerationPort;
    names: svc.SquadDeps["names"];
    now?: () => Date;
    inviteCode?: () => string;
    capacityFor?: (userId: string) => Promise<number>;
    requests?: svc.JoinRequestStore;
  },
): SquadsApi {
  const d: svc.SquadDeps = {
    store: "store" in deps ? deps.store : new PrismaSquadStore(deps.prisma),
    moderation: deps.moderation,
    names: deps.names,
    now: deps.now ?? (() => new Date()),
    inviteCode: deps.inviteCode ?? (() => newInviteCode()),
    ...(deps.capacityFor ? { capacityFor: deps.capacityFor } : {}),
    ...(deps.requests ? { requests: deps.requests } : "prisma" in deps ? { requests: new PrismaJoinRequestStore(deps.prisma) } : {}),
  };
  return {
    find: (u, q) => svc.findSquads(d, u, q),
    requestJoin: (u, s) => svc.requestJoin(d, u, s),
    pendingRequests: (u, s) => svc.pendingRequests(d, u, s),
    decideRequest: (u, s, r, a) => svc.decideRequest(d, u, s, r, a),
    discover: (u, p, s, q) => svc.discover(d, u, p, s, q),
    create: (u, i) => svc.create(d, u, i),
    join: (u, b, o) => svc.join(d, u, b, o),
    leave: (u, s) => svc.leave(d, u, s),
    mine: (u) => svc.mySquads(d, u),
    detail: (u, s) => svc.squadDetail(d, u, s),
    setShowStudying: (u, s, v) => svc.setShowStudying(d, u, s, v),
    messages: (u, s, a, b) => svc.messages(d, u, s, a, b),
    post: (u, s, b) => svc.post(d, u, s, b),
    report: (u, m, r, n) => svc.report(d, u, m, r, n),
    nudge: (u, s, t) => svc.nudge(d, u, s, t),
    myNudges: (u) => svc.myNudges(d, u),
    seenNudges: (u) => svc.seenNudges(d, u),
    visibleMates: (u, s) => svc.visibleMates(d, u, s),
    rankingInputs: (e) => svc.rankingInputs(d, e),
    chats: (u) => svc.chats(d, u),
    markRead: (u, s) => svc.markRead(d, u, s),
  };
}

/** One-to-one chats (r29): encrypted at rest, disappearing, moderated like squad chat. */
export interface DirectMessagesApi {
  open(userId: string, otherId: string): ReturnType<typeof dm.openChat>;
  send(userId: string, chatId: string, input: string | dm.DirectSendInput): ReturnType<typeof dm.sendMessage>;
  imageUploadUrl(userId: string, chatId: string, contentType: string): ReturnType<typeof dm.imageUploadUrl>;
  react(userId: string, messageId: string, emoji: string | null): ReturnType<typeof dm.react>;
  star(userId: string, messageId: string, on: boolean): ReturnType<typeof dm.star>;
  deleteMessage(userId: string, messageId: string, scope: "me" | "everyone"): ReturnType<typeof dm.deleteMessage>;
  pin(userId: string, chatId: string, messageId: string | null): ReturnType<typeof dm.pin>;
  messages(userId: string, chatId: string, after: Date | null): ReturnType<typeof dm.messages>;
  markRead(userId: string, chatId: string): ReturnType<typeof dm.markRead>;
  /** Sends a share card (see docs/r30/chat.md). */
  sendShare(userId: string, chatId: string, share: dm.DirectShare): ReturnType<typeof dm.sendShare>;
  settings(userId: string, chatId: string, patch: { muted?: boolean | undefined; disappearSeconds?: number | undefined }): ReturnType<typeof dm.updateSettings>;
  remove(userId: string, chatId: string): ReturnType<typeof dm.deleteChat>;
  chats(userId: string): ReturnType<typeof dm.inbox>;
  report(userId: string, messageId: string, reason: string, note: string | null): ReturnType<typeof dm.reportMessage>;
  /** Purge job: deletes up to `limit` expired messages. */
  purgeExpired(limit: number): ReturnType<typeof dm.purgeExpired>;
  /** Account erasure. */
  forgetUser(userId: string): Promise<number>;
}

export function createDirectMessagesModule(
  deps: ({ prisma: PrismaClient } | { store: dm.DirectStore }) & {
    cipher: ChatCipher;
    moderation: dm.DirectModerationPort;
    people: dm.DirectDeps["people"];
    images?: dm.DirectDeps["images"];
    now?: () => Date;
  },
): DirectMessagesApi {
  const d: dm.DirectDeps = {
    store: "store" in deps ? deps.store : new PrismaDirectStore(deps.prisma),
    cipher: deps.cipher,
    moderation: deps.moderation,
    people: deps.people,
    images: deps.images ?? null,
    now: deps.now ?? (() => new Date()),
  };
  return {
    open: (u, o) => dm.openChat(d, u, o),
    send: (u, c, b) => dm.sendMessage(d, u, c, b),
    imageUploadUrl: (u, c, t) => dm.imageUploadUrl(d, u, c, t),
    react: (u, m, e) => dm.react(d, u, m, e),
    star: (u, m, o) => dm.star(d, u, m, o),
    deleteMessage: (u, m, sc) => dm.deleteMessage(d, u, m, sc),
    pin: (u, c, m) => dm.pin(d, u, c, m),
    messages: (u, c, a) => dm.messages(d, u, c, a),
    markRead: (u, c) => dm.markRead(d, u, c),
    sendShare: (u, c, sh) => dm.sendShare(d, u, c, sh),
    settings: (u, c, p) => dm.updateSettings(d, u, c, p),
    remove: (u, c) => dm.deleteChat(d, u, c),
    chats: (u) => dm.inbox(d, u),
    report: (u, m, r, n) => dm.reportMessage(d, u, m, r, n),
    purgeExpired: (n) => dm.purgeExpired(d, n),
    forgetUser: (u) => dm.forgetUser(d, u),
  };
}

/** WhatsApp-style squad chat (r30): ticks, reactions, replies, stars, pins, deletes, images, shares, group admin, presence. */
export interface ChatApi {
  messages(userId: string, squadId: string, after: Date | null, before: Date | null): ReturnType<typeof chat.chatMessages>;
  post(userId: string, squadId: string, input: chat.PostInput): ReturnType<typeof chat.postMessage>;
  imageUploadUrl(userId: string, squadId: string, contentType: string): ReturnType<typeof chat.imageUploadUrl>;
  markRead(userId: string, squadId: string): ReturnType<typeof chat.chatMarkRead>;
  react(userId: string, messageId: string, emoji: string | null): ReturnType<typeof chat.react>;
  star(userId: string, messageId: string, on: boolean): ReturnType<typeof chat.star>;
  starred(userId: string): ReturnType<typeof chat.starredMessages>;
  pin(userId: string, squadId: string, messageId: string | null): ReturnType<typeof chat.pin>;
  deleteMessage(userId: string, messageId: string, scope: "me" | "everyone"): ReturnType<typeof chat.deleteMessage>;
  messageInfo(userId: string, messageId: string): ReturnType<typeof chat.messageInfo>;
  forward(userId: string, messageIds: string[], targets: chat.Target[]): ReturnType<typeof chat.forward>;
  share(userId: string, cmd: chat.ShareCommand): ReturnType<typeof chat.share>;
  /** After a squad is created: default icon and the "created" line. */
  initSquad(userId: string, squadId: string): ReturnType<typeof chat.initSquad>;
  meta(squadId: string): ReturnType<typeof chat.squadMeta>;
  muted(userId: string, squadId: string): Promise<boolean>;
  updateInfo(userId: string, squadId: string, patch: { description?: string | undefined; iconKey?: string | undefined }): ReturnType<typeof chat.updateInfo>;
  addMembers(userId: string, squadId: string, userIds: string[]): ReturnType<typeof chat.addMembers>;
  removeMember(userId: string, squadId: string, targetId: string): ReturnType<typeof chat.removeMember>;
  setAdmin(userId: string, squadId: string, targetId: string, admin: boolean): ReturnType<typeof chat.setAdmin>;
  leave(userId: string, squadId: string): ReturnType<typeof chat.leaveSquad>;
  deleteSquad(userId: string, squadId: string): ReturnType<typeof chat.deleteSquad>;
  setMuted(userId: string, squadId: string, muted: boolean): ReturnType<typeof chat.setMuted>;
  touch(userId: string): Promise<boolean>;
  privacy(userId: string): ReturnType<typeof chat.getPrivacy>;
  setPrivacy(userId: string, patch: { lastSeenVisibility?: chat.LastSeenVisibility | undefined; readReceipts?: boolean | undefined }): ReturnType<typeof chat.setPrivacy>;
  presence(viewerId: string, userIds: string[]): ReturnType<typeof chat.presence>;
  /** Account erasure: deletes the person's squad chat photos from storage. Throws if storage fails, so the account stays due. */
  forgetUserImages(userId: string): Promise<{ imagesRemoved: number }>;
}

export function createChatModule(
  deps: ({ prisma: PrismaClient; chatStore?: undefined } | { chatStore: chat.ChatStore; prisma?: undefined }) & {
    /** Defaults to the Prisma squad store. */
    squads?: svc.SquadStore;
    moderation: svc.ModerationPort;
    names: chat.ChatDeps["names"];
    people: chat.ChatDeps["people"];
    images: chat.ChatDeps["images"];
    direct: chat.ChatDeps["direct"];
    now?: () => Date;
  },
): ChatApi {
  const d: chat.ChatDeps = {
    store: deps.chatStore ?? new PrismaChatStore(deps.prisma as PrismaClient),
    squads: deps.squads ?? new PrismaSquadStore((deps.prisma ?? (undefined as never)) as PrismaClient),
    moderation: deps.moderation,
    names: deps.names,
    people: deps.people,
    images: deps.images,
    direct: deps.direct,
    now: deps.now ?? (() => new Date()),
  };
  return {
    messages: (u, s, a, b) => chat.chatMessages(d, u, s, a, b),
    post: (u, s, i) => chat.postMessage(d, u, s, i),
    imageUploadUrl: (u, s, t) => chat.imageUploadUrl(d, u, s, t),
    markRead: (u, s) => chat.chatMarkRead(d, u, s),
    react: (u, m, e) => chat.react(d, u, m, e),
    star: (u, m, on) => chat.star(d, u, m, on),
    starred: (u) => chat.starredMessages(d, u),
    pin: (u, s, m) => chat.pin(d, u, s, m),
    deleteMessage: (u, m, sc) => chat.deleteMessage(d, u, m, sc),
    messageInfo: (u, m) => chat.messageInfo(d, u, m),
    forward: (u, ids, t) => chat.forward(d, u, ids, t),
    share: (u, c) => chat.share(d, u, c),
    initSquad: (u, s) => chat.initSquad(d, u, s),
    meta: (s) => chat.squadMeta(d, s),
    muted: (u, s) => chat.myMuted(d, u, s),
    updateInfo: (u, s, p) => chat.updateInfo(d, u, s, p),
    addMembers: (u, s, ids) => chat.addMembers(d, u, s, ids),
    removeMember: (u, s, t) => chat.removeMember(d, u, s, t),
    setAdmin: (u, s, t, a) => chat.setAdmin(d, u, s, t, a),
    leave: (u, s) => chat.leaveSquad(d, u, s),
    deleteSquad: (u, s) => chat.deleteSquad(d, u, s),
    setMuted: (u, s, m) => chat.setMuted(d, u, s, m),
    touch: (u) => chat.touch(d, u),
    privacy: (u) => chat.getPrivacy(d, u),
    setPrivacy: (u, p) => chat.setPrivacy(d, u, p),
    presence: (v, ids) => chat.presence(d, v, ids),
    forgetUserImages: (u) => chat.forgetUserImages(d, u),
  };
}
