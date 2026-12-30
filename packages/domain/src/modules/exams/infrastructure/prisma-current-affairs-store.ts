import type { CurrentAffairsCard, Prisma, PrismaClient } from "@heymey/db";
import { DomainError } from "../../../shared/errors.js";
import type { CardInput, CardLog, CardRow, CardStatus, CurrentAffairsStore } from "../application/current-affairs.js";

const day = (iso: string) => new Date(`${iso}T00:00:00.000Z`);

const toRow = (c: CurrentAffairsCard): CardRow => ({
  ...c,
  eventDate: c.eventDate.toISOString().slice(0, 10),
  category: c.category as CardInput["category"],
  status: c.status as CardStatus,
});

/** Prisma P2021: the table is missing, so run_2026_12_30/01_current_affairs.sql has not been run on this database. */
const tableMissing = (e: unknown) => (e as { code?: unknown } | null)?.code === "P2021";

async function needsTable<T>(work: () => Promise<T>): Promise<T> {
  try {
    return await work();
  } catch (e) {
    if (tableMissing(e)) throw new DomainError("FEATURE_PAUSED", { reason: "sql_not_run" });
    throw e;
  }
}

export class PrismaCurrentAffairsStore implements CurrentAffairsStore {
  constructor(private readonly prisma: PrismaClient) {}

  async examCodesOf(userId: string) {
    return (await this.prisma.userExamChoice.findMany({ where: { userId }, select: { examCode: true } })).map((c) => c.examCode);
  }

  async knownExams(codes: string[]) {
    return (await this.prisma.exam.findMany({ where: { code: { in: codes }, status: "published" }, select: { code: true } })).map((e) => e.code);
  }

  async list(q: Parameters<CurrentAffairsStore["list"]>[0]) {
    const and: Prisma.CurrentAffairsCardWhereInput[] = [];
    if (q.forExams) and.push({ OR: [{ examCodes: { isEmpty: true } }, { examCodes: { hasSome: q.forExams } }] });
    if (q.after) and.push({ OR: [{ eventDate: { lt: day(q.after.eventDate) } }, { eventDate: day(q.after.eventDate), id: { lt: q.after.id } }] });
    if (q.since) and.push({ eventDate: { gte: day(q.since) } });
    if (q.status) and.push({ status: q.status });
    if (q.category) and.push({ category: q.category });
    if (q.createdBy) and.push({ createdBy: q.createdBy });
    try {
      const rows = await this.prisma.currentAffairsCard.findMany({ where: { AND: and }, orderBy: [{ eventDate: "desc" }, { id: "desc" }], take: q.limit });
      return rows.map(toRow);
    } catch (e) {
      if (tableMissing(e)) return null;
      throw e;
    }
  }

  async find(id: string) {
    const row = await needsTable(() => this.prisma.currentAffairsCard.findUnique({ where: { id } }));
    return row && toRow(row);
  }

  create(data: Parameters<CurrentAffairsStore["create"]>[0], log: CardLog) {
    return needsTable(() =>
      this.prisma.$transaction(async (tx) => {
        const row = await tx.currentAffairsCard.create({ data: { ...data, eventDate: day(data.eventDate) } });
        await log(tx, row.id);
        return toRow(row);
      }),
    );
  }

  change(id: string, from: { status: CardStatus[]; updatedAt?: Date }, data: Partial<Omit<CardRow, "id">>, log: CardLog) {
    const { eventDate, ...rest } = data;
    return needsTable(() =>
      this.prisma.$transaction(async (tx) => {
        const claimed = await tx.currentAffairsCard.updateMany({
          where: { id, status: { in: from.status }, ...(from.updatedAt ? { updatedAt: from.updatedAt } : {}) },
          data: { ...rest, ...(eventDate ? { eventDate: day(eventDate) } : {}) },
        });
        if (claimed.count !== 1) return null;
        await log(tx, id);
        return toRow(await tx.currentAffairsCard.findUniqueOrThrow({ where: { id } }));
      }),
    );
  }
}
