import type { PrismaClient } from "@heymey/db";
import type { SettingRow, SettingStore } from "../application/settings.js";

export class PrismaSettingStore implements SettingStore {
  constructor(private readonly prisma: PrismaClient) {}

  all(): Promise<SettingRow[]> {
    return this.prisma.setting.findMany({ select: { key: true, value: true, updatedBy: true, updatedAt: true } });
  }

  async set(key: string, value: unknown, by: string, at: Date) {
    const v = value as string | number;
    await this.prisma.setting.upsert({ where: { key }, update: { value: v, updatedBy: by, updatedAt: at }, create: { key, value: v, updatedBy: by, updatedAt: at } });
  }
}
