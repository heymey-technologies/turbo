import type { PrismaClient } from "@heymey/db";
import type { ChallengeInput, ChallengeRow, ChallengeStatus, ChallengeStore } from "../application/challenges.js";

type Db = Awaited<ReturnType<PrismaClient["challenge"]["findFirstOrThrow"]>>;
const toRow = (r: Db): ChallengeRow => ({ ...r, status: (["draft", "live", "archived"].includes(r.status) ? r.status : "draft") as ChallengeStatus });

export class PrismaChallengeStore implements ChallengeStore {
  constructor(private readonly prisma: PrismaClient) {}

  async list(): Promise<ChallengeRow[]> {
    return (await this.prisma.challenge.findMany({ orderBy: { startsAt: "desc" }, take: 200 })).map(toRow);
  }

  async get(id: string): Promise<ChallengeRow | null> {
    const r = await this.prisma.challenge.findUnique({ where: { id } });
    return r ? toRow(r) : null;
  }

  async insert(row: Omit<ChallengeRow, "id" | "createdAt" | "updatedAt" | "perExamSets"> & { createdBy: string | null; at: Date }): Promise<ChallengeRow> {
    const { at, ...data } = row;
    return toRow(await this.prisma.challenge.create({ data: { ...data, createdAt: at, updatedAt: at } }));
  }

  async update(id: string, patch: Partial<ChallengeInput> & { status?: ChallengeStatus }, at: Date): Promise<ChallengeRow> {
    return toRow(await this.prisma.challenge.update({ where: { id }, data: { ...patch, updatedAt: at } }));
  }

  async prefixTakenBy(prefix: string): Promise<string | null> {
    const r = await this.prisma.challenge.findFirst({ where: { codePrefix: prefix, status: { not: "archived" } }, select: { id: true } });
    return r?.id ?? null;
  }

  async slugTaken(slug: string): Promise<boolean> {
    return (await this.prisma.challenge.count({ where: { slug } })) > 0;
  }

  async liveAt(now: Date): Promise<ChallengeRow | null> {
    const r = await this.prisma.challenge.findFirst({ where: { status: "live", startsAt: { lte: now }, endsAt: { gte: now } }, orderBy: { startsAt: "desc" } });
    return r ? toRow(r) : null;
  }
}
