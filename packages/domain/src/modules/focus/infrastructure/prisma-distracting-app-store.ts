import type { PrismaClient } from "@heymey/db";
import type { DistractingAppRow, DistractingAppStore } from "../application/distracting-apps.js";

/** The distracting apps list over the focus-owned DistractingApp table. */
export class PrismaDistractingAppStore implements DistractingAppStore {
  constructor(private readonly prisma: PrismaClient) {}

  all(): Promise<DistractingAppRow[]> {
    return this.prisma.distractingApp.findMany();
  }

  get(packageName: string): Promise<DistractingAppRow | null> {
    return this.prisma.distractingApp.findUnique({ where: { packageName } });
  }

  upsert(row: Omit<DistractingAppRow, "updatedAt">): Promise<DistractingAppRow> {
    const { packageName, ...rest } = row;
    return this.prisma.distractingApp.upsert({ where: { packageName }, create: row, update: rest });
  }

  async remove(packageName: string): Promise<boolean> {
    const r = await this.prisma.distractingApp.deleteMany({ where: { packageName } });
    return r.count > 0;
  }
}
