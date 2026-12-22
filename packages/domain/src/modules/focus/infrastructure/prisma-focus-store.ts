import type { PrismaClient } from "@heymey/db";
import type { FocusStore, SessionRow, TaskRow } from "../application/focus-service.js";

const taskSelect = { id: true, day: true, title: true, subject: true, plannedMinutes: true, done: true, doneAt: true, createdAt: true } as const;

/** Study Timer over focus-owned tables (BOLT-0134). */
export class PrismaFocusStore implements FocusStore {
  constructor(private readonly prisma: PrismaClient) {}

  running(userId: string): Promise<SessionRow | null> {
    return this.prisma.focusSession.findFirst({ where: { userId, status: "running" }, orderBy: { startedAt: "desc" } });
  }

  start(s: { userId: string; subject: string; mode: string; plannedMinutes: number; at: Date }): Promise<SessionRow> {
    return this.prisma.focusSession.create({
      data: { userId: s.userId, subject: s.subject, mode: s.mode, plannedMinutes: s.plannedMinutes, startedAt: s.at, status: "running" },
    });
  }

  async finish(id: string, r: { status: "done" | "abandoned"; endedAt: Date; focusSeconds: number; breakSeconds: number; interruptions: number }) {
    const u = await this.prisma.focusSession.updateMany({ where: { id, status: "running" }, data: r });
    return u.count > 0;
  }

  get(id: string): Promise<SessionRow | null> {
    return this.prisma.focusSession.findUnique({ where: { id } });
  }

  sessions(userId: string, from: Date, to: Date): Promise<SessionRow[]> {
    return this.prisma.focusSession.findMany({ where: { userId, startedAt: { gte: from, lt: to } }, orderBy: { startedAt: "asc" } });
  }

  async totals(userIds: string[], from: Date, to: Date) {
    if (!userIds.length) return new Map<string, number>();
    const rows = await this.prisma.focusSession.groupBy({
      by: ["userId"],
      where: { userId: { in: userIds }, status: { not: "running" }, startedAt: { gte: from, lt: to } },
      _sum: { focusSeconds: true },
    });
    return new Map(rows.map((r) => [r.userId, r._sum.focusSeconds ?? 0]));
  }

  async runningFor(userIds: string[]) {
    if (!userIds.length) return new Map<string, { subject: string; startedAt: Date }>();
    const rows = await this.prisma.focusSession.findMany({
      where: { userId: { in: userIds }, status: "running" },
      select: { userId: true, subject: true, startedAt: true },
    });
    return new Map(rows.map((r) => [r.userId, { subject: r.subject, startedAt: r.startedAt }]));
  }

  tasks(userId: string, day: string): Promise<TaskRow[]> {
    return this.prisma.studyTask.findMany({ where: { userId, day }, orderBy: { createdAt: "asc" }, select: taskSelect });
  }

  addTask(userId: string, t: { day: string; title: string; subject: string | null; plannedMinutes: number | null }, at: Date): Promise<TaskRow> {
    return this.prisma.studyTask.create({ data: { userId, ...t, createdAt: at }, select: taskSelect });
  }

  async setTask(userId: string, id: string, patch: { done?: boolean; title?: string }, at: Date): Promise<TaskRow | null> {
    const r = await this.prisma.studyTask.updateMany({
      where: { id, userId },
      data: {
        ...(patch.title !== undefined ? { title: patch.title } : {}),
        ...(patch.done !== undefined ? { done: patch.done, doneAt: patch.done ? at : null } : {}),
      },
    });
    if (!r.count) return null;
    return this.prisma.studyTask.findUnique({ where: { id }, select: taskSelect });
  }

  async deleteTask(userId: string, id: string) {
    const r = await this.prisma.studyTask.deleteMany({ where: { id, userId } });
    return r.count > 0;
  }

  async goal(userId: string) {
    const r = await this.prisma.focusSettings.findUnique({ where: { userId }, select: { dailyGoalMinutes: true } });
    return r?.dailyGoalMinutes ?? 600;
  }

  async setGoal(userId: string, minutes: number) {
    await this.prisma.focusSettings.upsert({ where: { userId }, update: { dailyGoalMinutes: minutes }, create: { userId, dailyGoalMinutes: minutes } });
  }
}
