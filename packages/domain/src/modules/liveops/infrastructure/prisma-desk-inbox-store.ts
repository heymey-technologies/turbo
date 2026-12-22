import type { PrismaClient } from "@heymey/db";
import type { NoticeQuery, NoticeRow, NoticeStore } from "../application/desk-inbox.js";

/** Notices a person may see: those for none in particular, or for one of their roles. Admin sees all. */
const visible = (roles: string[]) =>
  roles.includes("ADMIN") ? {} : { OR: [{ roles: { isEmpty: true } }, { roles: { hasSome: roles } }] };

export class PrismaDeskInboxStore implements NoticeStore {
  constructor(private readonly prisma: PrismaClient) {}

  async upsert(n: Parameters<NoticeStore["upsert"]>[0]) {
    const old = await this.prisma.deskNotification.findUnique({ where: { dedupeKey: n.dedupeKey }, select: { id: true, count: true, title: true } });
    if (!old) {
      if (n.count === 0) return; // nothing was waiting, so there is nothing to announce
      await this.prisma.deskNotification.create({
        data: { dedupeKey: n.dedupeKey, type: n.type, title: n.title, body: n.body, section: n.section, count: n.count, roles: n.roles, createdAt: n.at, updatedAt: n.at },
      });
      return;
    }
    if (old.count === n.count && old.title === n.title) return;
    await this.prisma.$transaction([
      this.prisma.deskNotification.update({
        where: { id: old.id },
        data: { title: n.title, body: n.body, count: n.count, roles: n.roles, updatedAt: n.at },
      }),
      // A changed count is news again, except when the queue is now clear.
      ...(n.count > 0 ? [this.prisma.deskNotificationRead.deleteMany({ where: { notificationId: old.id } })] : []),
    ]);
  }

  async page(userId: string, roles: string[], q: NoticeQuery) {
    const readIds = (await this.prisma.deskNotificationRead.findMany({ where: { userId }, select: { notificationId: true } })).map((r) => r.notificationId);
    const base = {
      ...visible(roles),
      ...(q.type ? { type: q.type } : {}),
      ...(q.from || q.to ? { updatedAt: { ...(q.from ? { gte: q.from } : {}), ...(q.to ? { lte: q.to } : {}) } } : {}),
    };
    const where = {
      ...base,
      ...(q.state === "unread" ? { id: { notIn: readIds }, count: { gt: 0 } } : q.state === "read" ? { id: { in: readIds } } : {}),
    };
    const [rows, total, unread] = await Promise.all([
      this.prisma.deskNotification.findMany({ where, orderBy: [{ updatedAt: "desc" }, { id: "desc" }], skip: q.offset, take: q.limit }),
      this.prisma.deskNotification.count({ where }),
      this.prisma.deskNotification.count({ where: { ...visible(roles), id: { notIn: readIds }, count: { gt: 0 } } }),
    ]);
    const read = new Set(readIds);
    const items: NoticeRow[] = rows.map((r) => ({
      id: r.id,
      type: r.type,
      title: r.title,
      body: r.body,
      section: r.section,
      count: r.count,
      // A cleared queue has nothing left to do, so it reads as read.
      read: read.has(r.id) || r.count === 0,
      createdAt: r.createdAt,
      updatedAt: r.updatedAt,
    }));
    return { items, total, unread };
  }

  async unread(userId: string, roles: string[]) {
    const readIds = (await this.prisma.deskNotificationRead.findMany({ where: { userId }, select: { notificationId: true } })).map((r) => r.notificationId);
    return this.prisma.deskNotification.count({ where: { ...visible(roles), id: { notIn: readIds }, count: { gt: 0 } } });
  }

  async markRead(userId: string, roles: string[], ids: string[] | null, at: Date) {
    const readIds = (await this.prisma.deskNotificationRead.findMany({ where: { userId }, select: { notificationId: true } })).map((r) => r.notificationId);
    const rows = await this.prisma.deskNotification.findMany({
      where: { ...visible(roles), id: { notIn: readIds, ...(ids ? { in: ids } : {}) } },
      select: { id: true },
      take: 1000,
    });
    if (!rows.length) return 0;
    const r = await this.prisma.deskNotificationRead.createMany({
      data: rows.map((x) => ({ userId, notificationId: x.id, readAt: at })),
      skipDuplicates: true,
    });
    return r.count;
  }

  async toursSeen(userId: string) {
    return (await this.prisma.deskTourSeen.findMany({ where: { userId }, select: { tour: true } })).map((t) => t.tour);
  }

  async markTour(userId: string, tour: string, at: Date) {
    await this.prisma.deskTourSeen.upsert({ where: { userId_tour: { userId, tour } }, update: {}, create: { userId, tour, seenAt: at } });
  }
}
