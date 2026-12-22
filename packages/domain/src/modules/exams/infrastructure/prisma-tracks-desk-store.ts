import type { PrismaClient } from "@heymey/db";
import type { TrackPatch, TrackRow, TracksDeskStore } from "../application/tracks-desk.js";

const select = {
  code: true,
  name: true,
  category: true,
  audience: true,
  conductingBody: true,
  officialUrl: true,
  notificationUrl: true,
  status: true,
  fullPrep: true,
  patternMode: true,
  patternQuestions: true,
  patternMinutes: true,
  negativeMarking: true,
  verifiedAt: true,
  sortOrder: true,
} as const;

export class PrismaTracksDeskStore implements TracksDeskStore {
  constructor(private readonly prisma: PrismaClient) {}

  all(): Promise<TrackRow[]> {
    return this.prisma.exam.findMany({ where: { status: { not: "archived" } }, orderBy: [{ category: "asc" }, { sortOrder: "asc" }], select });
  }

  get(code: string): Promise<TrackRow | null> {
    return this.prisma.exam.findUnique({ where: { code }, select });
  }

  update(code: string, data: Omit<TrackPatch, "verified"> & { verifiedBy?: string | null; verifiedAt?: Date | null; lastCheckedAt?: Date }): Promise<TrackRow> {
    return this.prisma.exam.update({ where: { code }, data, select });
  }
}
