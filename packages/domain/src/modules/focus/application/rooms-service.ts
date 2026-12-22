/**
 * Cam study rooms (ADR 0016). Up to 6 people study together; video and audio go directly between phones (WebRTC
 * mesh). The server never sees media. It keeps who is in each room and relays short signalling messages, polled by
 * the app every 1 to 2 seconds while it is in a room. Nothing is recorded. Rooms are server-timed: `endsAt` is set
 * when the room opens and the app only displays it.
 *
 * Under-18 accounts cannot open or join a room (CLAUDE.md rule 3); the platform guard refuses these operations too.
 */
import { DomainError } from "../../../shared/index.js";

export const ROOM_MAX_PEOPLE = 6;
export const ROOM_MAX_MINUTES = 900;
export const ROOM_MIN_MINUTES = 15;
/** Largest signalling payload, in UTF-8 bytes. An SDP offer is usually 2 to 6 KB. */
export const SIGNAL_MAX_BYTES = 8192;
/** Signals one peer may send in one room per minute (ICE candidates come in bursts). */
export const SIGNALS_PER_MINUTE = 240;
/** A peer that has not polled for this long is shown as gone and frees its seat. */
export const PRESENCE_TIMEOUT_MS = 30_000;
export const SIGNAL_KINDS = ["offer", "answer", "ice", "bye"] as const;
export type SignalKind = (typeof SIGNAL_KINDS)[number];

export interface RoomRow {
  id: string;
  ownerId: string;
  squadId: string | null;
  title: string;
  maxPeople: number;
  inviteCode: string | null;
  status: string;
  createdAt: Date;
  endsAt: Date;
  closedAt: Date | null;
  closedBy: string | null;
}

export interface PeerRow {
  roomId: string;
  userId: string;
  joinedAt: Date;
  lastSeenAt: Date;
  leftAt: Date | null;
  removed: boolean;
}

export interface SignalRow {
  id: string;
  roomId: string;
  fromUserId: string;
  toUserId: string;
  kind: string;
  payload: string;
  createdAt: Date;
  consumedAt: Date | null;
}

export interface RoomStore {
  create(r: {
    ownerId: string;
    squadId: string | null;
    title: string;
    maxPeople: number;
    inviteCode: string | null;
    createdAt: Date;
    endsAt: Date;
    closedBy: null;
  }): Promise<RoomRow>;
  get(id: string): Promise<RoomRow | null>;
  byInvite(code: string): Promise<RoomRow | null>;
  /** Open, unexpired rooms of these squads, plus rooms the user owns or is in. */
  listOpen(f: { userId: string; squadIds: string[]; at: Date }): Promise<RoomRow[]>;
  peers(roomId: string): Promise<PeerRow[]>;
  upsertPeer(roomId: string, userId: string, at: Date): Promise<void>;
  /** Leaves every room the user is in, except one. */
  leaveAll(userId: string, at: Date, exceptRoomId: string | null): Promise<void>;
  leave(roomId: string, userId: string, at: Date, removed: boolean): Promise<boolean>;
  touch(roomId: string, userId: string, at: Date): Promise<void>;
  close(roomId: string, at: Date, by: "owner" | "desk"): Promise<boolean>;
  addSignal(s: {
    roomId: string;
    fromUserId: string;
    toUserId: string;
    kind: string;
    payload: string;
    createdAt: Date;
  }): Promise<SignalRow>;
  sentSince(roomId: string, fromUserId: string, since: Date): Promise<number>;
  /** Unread signals for one peer, oldest first. */
  inbox(roomId: string, toUserId: string, after: Date | null): Promise<SignalRow[]>;
  consume(ids: string[], at: Date): Promise<void>;
}

export interface RoomModerationPort {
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
  actionedTargets(kind: string, ids: string[]): Promise<Set<string>>;
}

export interface RoomDeps {
  store: RoomStore;
  squads: { mySquadIds(userId: string): Promise<string[]> };
  moderation: RoomModerationPort;
  names: { displayNames(ids: string[]): Promise<Map<string, string>> };
  now: () => Date;
  inviteCode: () => string;
}

export const ROOM_KIND = "room";

const present = (p: PeerRow, at: Date) => !p.leftAt && at.getTime() - p.lastSeenAt.getTime() <= PRESENCE_TIMEOUT_MS;

function noMinors(opts: { minor?: boolean } | undefined) {
  if (opts?.minor) throw new DomainError("MINOR_RESTRICTED", { reason: "no_cam_rooms" });
}

async function visible(d: RoomDeps, id: string): Promise<RoomRow> {
  const r = await d.store.get(id);
  if (!r || (await d.moderation.actionedTargets(ROOM_KIND, [r.id])).has(r.id)) throw new DomainError("ROOM_NOT_FOUND");
  return r;
}

const isOpen = (r: RoomRow, at: Date) => r.status === "open" && r.endsAt > at;

async function presentPeers(d: RoomDeps, roomId: string): Promise<PeerRow[]> {
  const at = d.now();
  return (await d.store.peers(roomId)).filter((p) => present(p, at));
}

/** The caller must be present in an open room. */
async function mustBeIn(d: RoomDeps, userId: string, roomId: string) {
  const r = await visible(d, roomId);
  const at = d.now();
  if (!isOpen(r, at)) throw new DomainError("ROOM_CLOSED");
  const peers = await presentPeers(d, roomId);
  if (!peers.some((p) => p.userId === userId)) throw new DomainError("ROOM_NOT_IN");
  return { room: r, peers };
}

export async function create(
  d: RoomDeps,
  userId: string,
  input: { title: string; squadId: string | null; minutes: number; maxPeople?: number },
  opts?: { minor?: boolean },
): Promise<RoomRow> {
  noMinors(opts);
  const title = input.title.trim();
  const maxPeople = input.maxPeople ?? ROOM_MAX_PEOPLE;
  if (!title || title.length > 60) throw new DomainError("VALIDATION_FAILED", { field: "title" });
  if (!Number.isInteger(maxPeople) || maxPeople < 2 || maxPeople > ROOM_MAX_PEOPLE)
    throw new DomainError("VALIDATION_FAILED", { field: "maxPeople" });
  if (!Number.isInteger(input.minutes) || input.minutes < ROOM_MIN_MINUTES || input.minutes > ROOM_MAX_MINUTES) {
    throw new DomainError("VALIDATION_FAILED", { field: "minutes" });
  }
  if (input.squadId && !(await d.squads.mySquadIds(userId)).includes(input.squadId))
    throw new DomainError("SQUAD_NOT_MEMBER");
  const at = d.now();
  const room = await d.store.create({
    ownerId: userId,
    squadId: input.squadId,
    title,
    maxPeople,
    inviteCode: input.squadId ? null : d.inviteCode(),
    createdAt: at,
    endsAt: new Date(at.getTime() + input.minutes * 60_000),
    closedBy: null,
  });
  await d.store.leaveAll(userId, at, room.id);
  await d.store.upsertPeer(room.id, userId, at);
  return room;
}

export async function join(
  d: RoomDeps,
  userId: string,
  by: { roomId?: string; inviteCode?: string },
  opts?: { minor?: boolean },
): Promise<RoomRow> {
  noMinors(opts);
  let room: RoomRow;
  if (by.inviteCode) {
    const r = await d.store.byInvite(by.inviteCode.trim().toUpperCase());
    if (!r) throw new DomainError("ROOM_NOT_FOUND");
    room = await visible(d, r.id);
  } else if (by.roomId) {
    room = await visible(d, by.roomId);
    if (room.squadId) {
      if (!(await d.squads.mySquadIds(userId)).includes(room.squadId)) throw new DomainError("SQUAD_NOT_MEMBER");
    } else if (room.ownerId !== userId) {
      throw new DomainError("ROOM_INVITE_ONLY");
    }
  } else {
    throw new DomainError("VALIDATION_FAILED", { field: "roomId" });
  }
  const at = d.now();
  if (!isOpen(room, at)) throw new DomainError("ROOM_CLOSED");
  const all = await d.store.peers(room.id);
  if (all.some((p) => p.userId === userId && p.removed)) throw new DomainError("ROOM_REMOVED");
  const here = all.filter((p) => present(p, at));
  if (!here.some((p) => p.userId === userId) && here.length >= room.maxPeople) throw new DomainError("ROOM_FULL");
  await d.store.leaveAll(userId, at, room.id);
  await d.store.upsertPeer(room.id, userId, at);
  return room;
}

export async function leave(d: RoomDeps, userId: string, roomId: string) {
  return { left: await d.store.leave(roomId, userId, d.now(), false) };
}

/** Rooms I can see: open rooms of my squads and rooms I own or am in. Hidden rooms are left out. */
export async function list(d: RoomDeps, userId: string) {
  const at = d.now();
  const rows = await d.store.listOpen({ userId, squadIds: await d.squads.mySquadIds(userId), at });
  const hidden = await d.moderation.actionedTargets(
    ROOM_KIND,
    rows.map((r) => r.id),
  );
  const out: (RoomRow & { peopleNow: number; joined: boolean })[] = [];
  for (const r of rows.filter((x) => !hidden.has(x.id) && isOpen(x, at))) {
    const peers = (await d.store.peers(r.id)).filter((p) => present(p, at));
    out.push({ ...r, peopleNow: peers.length, joined: peers.some((p) => p.userId === userId) });
  }
  return out.sort((a, b) => b.createdAt.getTime() - a.createdAt.getTime());
}

/** The room as I see it: present peers only (display names), and the server time for the shared timer. */
export async function state(d: RoomDeps, userId: string, roomId: string) {
  const { room, peers } = await mustBeIn(d, userId, roomId);
  const names = await d.names.displayNames(peers.map((p) => p.userId));
  return {
    room,
    serverNow: d.now(),
    peers: peers.map((p) => ({
      userId: p.userId,
      displayName: names.get(p.userId) ?? "Aspirant",
      isOwner: p.userId === room.ownerId,
      isMe: p.userId === userId,
      joinedAt: p.joinedAt,
    })),
  };
}

export async function sendSignal(
  d: RoomDeps,
  userId: string,
  roomId: string,
  s: { toUserId: string; kind: string; payload: string },
) {
  if (!(SIGNAL_KINDS as readonly string[]).includes(s.kind))
    throw new DomainError("VALIDATION_FAILED", { field: "kind" });
  if (s.toUserId === userId) throw new DomainError("VALIDATION_FAILED", { field: "toUserId" });
  if (new TextEncoder().encode(s.payload).length > SIGNAL_MAX_BYTES) throw new DomainError("ROOM_SIGNAL_TOO_LARGE");
  const { peers } = await mustBeIn(d, userId, roomId);
  if (!peers.some((p) => p.userId === s.toUserId)) throw new DomainError("ROOM_NOT_IN", { who: "toUserId" });
  const at = d.now();
  if ((await d.store.sentSince(roomId, userId, new Date(at.getTime() - 60_000))) >= SIGNALS_PER_MINUTE)
    throw new DomainError("ROOM_SIGNAL_RATE");
  const row = await d.store.addSignal({
    roomId,
    fromUserId: userId,
    toUserId: s.toUserId,
    kind: s.kind,
    payload: s.payload,
    createdAt: at,
  });
  return { id: row.id };
}

/** My unread signals, oldest first. Reading marks them read and keeps me present. */
export async function signals(d: RoomDeps, userId: string, roomId: string, after: Date | null) {
  const r = await visible(d, roomId);
  const at = d.now();
  if (!isOpen(r, at)) throw new DomainError("ROOM_CLOSED");
  const me = (await d.store.peers(roomId)).find((p) => p.userId === userId && !p.leftAt);
  if (!me) throw new DomainError("ROOM_NOT_IN");
  await d.store.touch(roomId, userId, at);
  const rows = (await d.store.inbox(roomId, userId, after)).slice(0, 200);
  if (rows.length)
    await d.store.consume(
      rows.map((x) => x.id),
      at,
    );
  return rows;
}

async function ownerOnly(d: RoomDeps, userId: string, roomId: string) {
  const r = await visible(d, roomId);
  if (r.ownerId !== userId) throw new DomainError("ROOM_NOT_OWNER");
  return r;
}

export async function close(d: RoomDeps, userId: string, roomId: string) {
  await ownerOnly(d, userId, roomId);
  return { closed: await d.store.close(roomId, d.now(), "owner") };
}

export async function removePeer(d: RoomDeps, userId: string, roomId: string, peerId: string) {
  await ownerOnly(d, userId, roomId);
  if (peerId === userId) throw new DomainError("VALIDATION_FAILED", { field: "userId" });
  return { removed: await d.store.leave(roomId, peerId, d.now(), true) };
}

/** Anyone who is or was in the room can report it. The owner is the reported person; the title is the snapshot. */
export async function report(d: RoomDeps, userId: string, roomId: string, reason: string, note: string | null) {
  const r = await visible(d, roomId);
  if (!(await d.store.peers(roomId)).some((p) => p.userId === userId)) throw new DomainError("ROOM_NOT_IN");
  const filed = await d.moderation.fileReport({
    targetKind: ROOM_KIND,
    targetId: r.id,
    targetUserId: r.ownerId,
    snapshot: r.title,
    context: { squadId: r.squadId },
    squadName: null,
    reporterId: userId,
    reason,
    note,
    autoFlagged: false,
  });
  await d.store.leave(roomId, userId, d.now(), false);
  return { reported: true, caseId: filed.caseId };
}

export async function deskClose(d: RoomDeps, roomId: string) {
  if (!(await d.store.get(roomId))) throw new DomainError("ROOM_NOT_FOUND");
  return { closed: await d.store.close(roomId, d.now(), "desk") };
}
