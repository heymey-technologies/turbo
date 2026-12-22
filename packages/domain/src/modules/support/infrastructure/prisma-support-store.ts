import type { PrismaClient } from "@heymey/db";
import type { InboxFilter, MessageRow, SavedReplyRow, SupportStore, TicketImageRow, TicketRow } from "../application/support-service.js";

const OPEN = ["waiting_on_us", "waiting_on_user"];

export class PrismaSupportStore implements SupportStore {
  constructor(private readonly prisma: PrismaClient) {}

  async create(input: { userId: string; subject: string; category: string; priority: string; body: string }, at: Date): Promise<TicketRow> {
    return this.prisma.ticket.create({
      data: {
        userId: input.userId,
        subject: input.subject,
        category: input.category,
        priority: input.priority,
        status: "waiting_on_us",
        createdAt: at,
        messages: { create: { authorId: input.userId, kind: "user", body: input.body, createdAt: at } },
      },
    });
  }

  async createImage(row: TicketImageRow): Promise<void> {
    await this.prisma.ticketImage.create({ data: row });
  }

  imagesByIds(userId: string, ids: string[]): Promise<TicketImageRow[]> {
    return this.prisma.ticketImage.findMany({ where: { userId, id: { in: ids } } });
  }

  async claimImages(ticketId: string, ids: string[]): Promise<void> {
    await this.prisma.ticketImage.updateMany({ where: { id: { in: ids }, ticketId: null }, data: { ticketId } });
  }

  async imagePathsOfUser(userId: string): Promise<string[]> {
    const rows = await this.prisma.ticketImage.findMany({ where: { userId }, select: { path: true } });
    return rows.map((r) => r.path);
  }

  async deleteImagesOfUser(userId: string): Promise<number> {
    return (await this.prisma.ticketImage.deleteMany({ where: { userId } })).count;
  }

  imagesOfTicket(ticketId: string): Promise<TicketImageRow[]> {
    return this.prisma.ticketImage.findMany({ where: { ticketId }, orderBy: { createdAt: "asc" } });
  }

  get(id: string): Promise<TicketRow | null> {
    return this.prisma.ticket.findUnique({ where: { id } });
  }

  async messages(ticketId: string, includeNotes: boolean): Promise<MessageRow[]> {
    const rows = await this.prisma.ticketMessage.findMany({
      where: { ticketId, ...(includeNotes ? {} : { kind: { not: "note" } }) },
      orderBy: { createdAt: "asc" },
    });
    return rows.map((m) => ({ id: m.id, authorId: m.authorId, kind: m.kind as MessageRow["kind"], body: m.body, createdAt: m.createdAt }));
  }

  async addMessage(ticketId: string, authorId: string | null, kind: MessageRow["kind"], body: string, at: Date) {
    await this.prisma.ticketMessage.create({ data: { ticketId, authorId, kind, body, createdAt: at } });
    await this.prisma.ticket.update({ where: { id: ticketId }, data: { updatedAt: at } });
  }

  async update(id: string, patch: Partial<Pick<TicketRow, "status" | "assigneeId" | "priority" | "firstReplyAt" | "solvedAt">>) {
    await this.prisma.ticket.update({ where: { id }, data: patch });
  }

  async inbox(f: InboxFilter) {
    const where = {
      ...(f.view === "solved" ? { status: "solved" } : { status: { in: OPEN } }),
      ...(f.view === "mine" ? { assigneeId: f.me } : {}),
      ...(f.view === "unassigned" ? { assigneeId: null } : {}),
      ...(f.category ? { category: f.category } : {}),
    };
    const [items, total] = await Promise.all([
      this.prisma.ticket.findMany({
        where,
        orderBy: f.view === "solved" ? [{ solvedAt: "desc" }] : [{ updatedAt: "asc" }],
        skip: f.offset,
        take: f.limit,
      }),
      this.prisma.ticket.count({ where }),
    ]);
    return { items, total };
  }

  async counts(me: string, weekStart: Date) {
    const open = { status: { in: OPEN } };
    const [o, us, user, solved, mine, unassigned, cats, firsts] = await Promise.all([
      this.prisma.ticket.count({ where: open }),
      this.prisma.ticket.count({ where: { status: "waiting_on_us" } }),
      this.prisma.ticket.count({ where: { status: "waiting_on_user" } }),
      this.prisma.ticket.count({ where: { status: "solved", solvedAt: { gte: weekStart } } }),
      this.prisma.ticket.count({ where: { ...open, assigneeId: me } }),
      this.prisma.ticket.count({ where: { ...open, assigneeId: null } }),
      this.prisma.ticket.groupBy({ by: ["category"], where: open, _count: { _all: true } }),
      this.prisma.ticket.findMany({
        where: { firstReplyAt: { not: null, gte: weekStart } },
        select: { createdAt: true, firstReplyAt: true },
        take: 2000,
      }),
    ]);
    return {
      open: o,
      waitingOnUs: us,
      waitingOnUser: user,
      solvedThisWeek: solved,
      mine,
      unassigned,
      byCategory: Object.fromEntries(cats.map((c) => [c.category, c._count._all])),
      firstReplyMinutes: firsts.map((t) => Math.round(((t.firstReplyAt as Date).getTime() - t.createdAt.getTime()) / 60000)),
    };
  }

  mine(userId: string): Promise<TicketRow[]> {
    return this.prisma.ticket.findMany({ where: { userId }, orderBy: { updatedAt: "desc" }, take: 50 });
  }

  replies(): Promise<SavedReplyRow[]> {
    return this.prisma.savedReply.findMany({
      orderBy: [{ usageCount: "desc" }, { title: "asc" }],
      select: { id: true, title: true, category: true, body: true, usageCount: true, updatedAt: true },
    });
  }

  async saveReply(id: string | null, input: { title: string; category: string; body: string }, by: string | null, at: Date) {
    const select = { id: true, title: true, category: true, body: true, usageCount: true, updatedAt: true };
    return id
      ? this.prisma.savedReply.update({ where: { id }, data: { ...input, updatedAt: at }, select })
      : this.prisma.savedReply.create({ data: { ...input, createdBy: by, updatedAt: at }, select });
  }

  async deleteReply(id: string) {
    const r = await this.prisma.savedReply.deleteMany({ where: { id } });
    return r.count > 0;
  }

  async useReply(id: string) {
    await this.prisma.savedReply.updateMany({ where: { id }, data: { usageCount: { increment: 1 } } });
  }
}
