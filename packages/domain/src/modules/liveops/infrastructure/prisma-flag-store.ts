import type { PrismaClient } from "@heymey/db";
import type { FlagRow, FlagStore, SwitchRow } from "../application/flags.js";

export class PrismaFlagStore implements FlagStore {
  constructor(private readonly prisma: PrismaClient) {}

  flags(): Promise<FlagRow[]> {
    return this.prisma.featureFlag.findMany({ select: { key: true, enabled: true, updatedBy: true, updatedAt: true } });
  }

  async setFlag(key: string, enabled: boolean, by: string) {
    await this.prisma.featureFlag.upsert({ where: { key }, update: { enabled, updatedBy: by }, create: { key, enabled, updatedBy: by } });
  }

  switches(): Promise<SwitchRow[]> {
    return this.prisma.emergencySwitch.findMany({ select: { key: true, on: true, reason: true, updatedBy: true, updatedAt: true } });
  }

  async setSwitch(key: string, on: boolean, reason: string | null, by: string) {
    await this.prisma.emergencySwitch.upsert({ where: { key }, update: { on, reason, updatedBy: by }, create: { key, on, reason, updatedBy: by } });
  }
}
