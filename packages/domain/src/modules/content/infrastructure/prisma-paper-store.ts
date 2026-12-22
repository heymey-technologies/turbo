import type { PrismaClient } from "@heymey/db";
import type { PaperFilter, PaperInput, PaperRow, PaperStore } from "../application/past-papers.js";

const select = {
  id: true,
  examCode: true,
  title: true,
  year: true,
  kind: true,
  language: true,
  sourceUrl: true,
  sourcePage: true,
  fileUrl: true,
  bytes: true,
  sha256: true,
  status: true,
  reviewedAt: true,
  fetchedAt: true,
} as const;

const whereOf = (f: PaperFilter) => ({
  ...(f.status ? { status: f.status } : {}),
  ...(f.examCode ? { examCode: f.examCode } : {}),
  ...(f.year ? { year: f.year } : {}),
  ...(f.kind ? { kind: f.kind } : {}),
  ...(f.q?.trim() ? { title: { contains: f.q.trim(), mode: "insensitive" as const } } : {}),
});

export class PrismaPaperStore implements PaperStore {
  constructor(private readonly prisma: PrismaClient) {}

  list(f: { status: string | null; examCode: string | null; year: number | null }, limit: number): Promise<PaperRow[]> {
    return this.prisma.pastPaper.findMany({
      where: {
        ...(f.status ? { status: f.status } : {}),
        ...(f.examCode ? { examCode: f.examCode } : {}),
        ...(f.year ? { year: f.year } : {}),
      },
      orderBy: [{ year: { sort: "desc", nulls: "last" } }, { examCode: "asc" }, { title: "asc" }],
      take: limit,
      select,
    });
  }

  async upsert(p: PaperInput, at: Date) {
    const existing = await this.prisma.pastPaper.findUnique({ where: { sourceUrl: p.sourceUrl }, select: { sha256: true } });
    if (!existing) {
      await this.prisma.pastPaper.create({ data: { ...p, status: "hidden", fetchedAt: at } });
      return "created" as const;
    }
    if (existing.sha256 === p.sha256) return "unchanged" as const;
    await this.prisma.pastPaper.update({
      where: { sourceUrl: p.sourceUrl },
      data: { fileUrl: p.fileUrl, bytes: p.bytes, sha256: p.sha256, title: p.title, fetchedAt: at },
    });
    return "updated" as const;
  }

  async setStatus(id: string, status: "hidden" | "published", by: string | null = null, at: Date = new Date()) {
    const r = await this.prisma.pastPaper.updateMany({
      where: { id },
      data: status === "published" ? { status, reviewedBy: by, reviewedAt: at } : { status },
    });
    return r.count > 0;
  }

  async page(f: PaperFilter, offset: number, limit: number) {
    const where = whereOf(f);
    const [items, total] = await Promise.all([
      this.prisma.pastPaper.findMany({
        where,
        orderBy: [{ year: { sort: "desc", nulls: "last" } }, { examCode: "asc" }, { title: "asc" }, { id: "asc" }],
        skip: offset,
        take: limit,
        select,
      }),
      this.prisma.pastPaper.count({ where }),
    ]);
    return { items, total };
  }

  async facets() {
    const [codes, years] = await Promise.all([
      this.prisma.pastPaper.groupBy({ by: ["examCode"], _count: { _all: true }, orderBy: { examCode: "asc" } }),
      this.prisma.pastPaper.findMany({ where: { year: { not: null } }, distinct: ["year"], select: { year: true }, orderBy: { year: "desc" } }),
    ]);
    return {
      examCodes: codes.map((c) => ({ code: c.examCode, count: c._count._all })),
      years: years.flatMap((y) => (y.year === null ? [] : [y.year])),
    };
  }

  async idsAfter(f: PaperFilter, afterId: string | null, limit: number) {
    const rows = await this.prisma.pastPaper.findMany({
      where: { ...whereOf(f), ...(afterId ? { id: { gt: afterId } } : {}) },
      orderBy: { id: "asc" },
      take: limit,
      select: { id: true },
    });
    return rows.map((r) => r.id);
  }

  async count(f: PaperFilter): Promise<number> {
    return this.prisma.pastPaper.count({ where: whereOf(f) });
  }

  async byIds(ids: string[]): Promise<PaperRow[]> {
    return ids.length ? this.prisma.pastPaper.findMany({ where: { id: { in: ids } }, select }) : [];
  }

  async setStatuses(ids: string[], status: "hidden" | "published", by: string | null, at: Date) {
    const r = await this.prisma.pastPaper.updateMany({
      where: { id: { in: ids }, status: status === "published" ? "hidden" : "published" },
      data: status === "published" ? { status, reviewedBy: by, reviewedAt: at } : { status },
    });
    return r.count;
  }

  async counts() {
    const [published, hidden] = await Promise.all([
      this.prisma.pastPaper.count({ where: { status: "published" } }),
      this.prisma.pastPaper.count({ where: { status: "hidden" } }),
    ]);
    return { published, hidden };
  }
}
