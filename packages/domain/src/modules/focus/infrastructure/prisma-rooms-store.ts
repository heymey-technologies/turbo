import type { PrismaClient } from "@heymey/db";
import type { PeerRow, RoomRow, RoomStore, SignalRow } from "../application/rooms-service.js";
import type { CalendarFeedStore, FeedTask } from "../application/calendar-feed.js";

/** Cam study rooms over focus-owned tables (ADR 0016). */
export class PrismaRoomStore implements RoomStore {
  constructor(private readonly prisma: PrismaClient) {}

  create(r: Parameters<RoomStore["create"]>[0]): Promise<RoomRow> {
    return this.prisma.room.create({ data: r });
  }

  get(id: string): Promise<RoomRow | null> {
    return this.prisma.room.findUnique({ where: { id } });
  }

  byInvite(code: string): Promise<RoomRow | null> {
    return this.prisma.room.findUnique({ where: { inviteCode: code } });
  }

  async listOpen(f: { userId: string; squadIds: string[]; at: Date }): Promise<RoomRow[]> {
    const inRooms = (
      await this.prisma.roomPeer.findMany({
        where: { userId: f.userId, leftAt: null },
        select: { roomId: true },
        take: 10,
      })
    ).map((p) => p.roomId);
    return this.prisma.room.findMany({
      where: {
        status: "open",
        endsAt: { gt: f.at },
        OR: [
          ...(f.squadIds.length ? [{ squadId: { in: f.squadIds } }] : []),
          { ownerId: f.userId },
          ...(inRooms.length ? [{ id: { in: inRooms } }] : []),
        ],
      },
      orderBy: { createdAt: "desc" },
      take: 50,
    });
  }

  peers(roomId: string): Promise<PeerRow[]> {
    return this.prisma.roomPeer.findMany({ where: { roomId }, orderBy: { joinedAt: "asc" } });
  }

  async upsertPeer(roomId: string, userId: string, at: Date) {
    await this.prisma.roomPeer.upsert({
      where: { roomId_userId: { roomId, userId } },
      create: { roomId, userId, joinedAt: at, lastSeenAt: at },
      update: { joinedAt: at, lastSeenAt: at, leftAt: null },
    });
  }

  async leaveAll(userId: string, at: Date, exceptRoomId: string | null) {
    await this.prisma.roomPeer.updateMany({
      where: { userId, leftAt: null, ...(exceptRoomId ? { roomId: { not: exceptRoomId } } : {}) },
      data: { leftAt: at },
    });
  }

  async leave(roomId: string, userId: string, at: Date, removed: boolean) {
    const u = await this.prisma.roomPeer.updateMany({
      where: { roomId, userId, leftAt: null },
      data: { leftAt: at, ...(removed ? { removed: true } : {}) },
    });
    if (removed && u.count === 0) {
      await this.prisma.roomPeer.updateMany({ where: { roomId, userId }, data: { removed: true } });
    }
    return u.count > 0;
  }

  async touch(roomId: string, userId: string, at: Date) {
    await this.prisma.roomPeer.updateMany({ where: { roomId, userId, leftAt: null }, data: { lastSeenAt: at } });
  }

  async close(roomId: string, at: Date, by: "owner" | "desk") {
    return this.prisma.$transaction(async (tx) => {
      const u = await tx.room.updateMany({
        where: { id: roomId, status: "open" },
        data: { status: "closed", closedAt: at, closedBy: by },
      });
      await tx.roomPeer.updateMany({ where: { roomId, leftAt: null }, data: { leftAt: at } });
      await tx.roomSignal.deleteMany({ where: { roomId } });
      return u.count > 0;
    });
  }

  addSignal(s: Parameters<RoomStore["addSignal"]>[0]): Promise<SignalRow> {
    return this.prisma.roomSignal.create({ data: s });
  }

  sentSince(roomId: string, fromUserId: string, since: Date): Promise<number> {
    return this.prisma.roomSignal.count({ where: { roomId, fromUserId, createdAt: { gte: since } } });
  }

  inbox(roomId: string, toUserId: string, after: Date | null): Promise<SignalRow[]> {
    return this.prisma.roomSignal.findMany({
      where: { roomId, toUserId, consumedAt: null, ...(after ? { createdAt: { gt: after } } : {}) },
      orderBy: [{ createdAt: "asc" }, { id: "asc" }],
      take: 200,
    });
  }

  async consume(ids: string[], at: Date) {
    await this.prisma.roomSignal.updateMany({ where: { id: { in: ids } }, data: { consumedAt: at } });
  }
}

/** Calendar feed links and planner tasks for the feed (focus-owned tables). */
export class PrismaCalendarFeedStore implements CalendarFeedStore {
  constructor(private readonly prisma: PrismaClient) {}

  async set(userId: string, tokenHash: string, at: Date) {
    await this.prisma.calendarFeed.upsert({
      where: { userId },
      create: { userId, tokenHash, createdAt: at },
      update: { tokenHash, createdAt: at },
    });
  }

  get(userId: string): Promise<{ tokenHash: string; createdAt: Date } | null> {
    return this.prisma.calendarFeed.findUnique({ where: { userId }, select: { tokenHash: true, createdAt: true } });
  }

  async byHash(tokenHash: string) {
    return (
      (await this.prisma.calendarFeed.findUnique({ where: { tokenHash }, select: { userId: true } }))?.userId ?? null
    );
  }

  async revoke(userId: string) {
    return (await this.prisma.calendarFeed.deleteMany({ where: { userId } })).count > 0;
  }

  tasksBetween(userId: string, fromDay: string, toDay: string): Promise<FeedTask[]> {
    return this.prisma.studyTask.findMany({
      where: { userId, day: { gte: fromDay, lte: toDay }, done: false },
      orderBy: [{ day: "asc" }, { createdAt: "asc" }],
      select: { id: true, day: true, title: true, subject: true, plannedMinutes: true, done: true },
      take: 500,
    });
  }
}
