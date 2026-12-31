import type { PrismaClient } from "@heymey/db";
import type { AdminRow, BulkCandidate, QuestionAdminStore, StoreFilter } from "../application/question-admin.js";

/** The filter's own status, narrowed to the statuses an action can start from. */
const statusClause = (f: StoreFilter, statuses?: readonly string[]) =>
  statuses
    ? f.status
      ? { status: statuses.includes(f.status) ? f.status : { in: [] as string[] } }
      : { status: { in: [...statuses] } }
    : f.status
      ? { status: f.status }
      : {};

/** Prisma where for a catalogue filter. Source kind goes through Source ids, because the version holds only the id. */
async function whereOf(prisma: PrismaClient, f: StoreFilter, statuses?: readonly string[]) {
  const versionSome: Record<string, unknown>[] = [];
  if (f.q?.trim()) versionSome.push({ stem: { contains: f.q.trim(), mode: "insensitive" } });
  if (f.hasImage === "yes") versionSome.push({ imageUrl: { not: null } });
  if (f.sourceKind) {
    const sources = await prisma.source.findMany({ where: { kind: f.sourceKind }, select: { id: true }, take: 50_000 });
    versionSome.push({ sourceId: { in: sources.map((s) => s.id) } });
  }
  return {
    ...(f.topicIds ? { topicId: { in: f.topicIds } } : f.topicId ? { topicId: f.topicId } : {}),
    ...statusClause(f, statuses),
    ...(f.difficulty ? { difficulty: f.difficulty } : {}),
    ...(f.language ? { language: f.language } : {}),
    ...(f.year ? { pyqYear: f.year } : {}),
    ...(f.createdBy ? { createdBy: f.createdBy } : {}),
    ...(f.notVerified ? { NOT: { status: "published", versions: { some: { status: "published", reviewedBy: { not: null } } } } } : {}),
    ...(versionSome.length ? { AND: versionSome.map((v) => ({ versions: { some: v } })) } : {}),
    ...(f.hasImage === "no" ? { versions: { none: { imageUrl: { not: null } } } } : {}),
  };
}

const hasPicture = (options: unknown) =>
  Array.isArray(options) && options.some((o) => o && typeof o === "object" && "imageUrl" in o && typeof o.imageUrl === "string");

export class PrismaQuestionAdminStore implements QuestionAdminStore {
  constructor(private readonly prisma: PrismaClient) {}

  async page(f: StoreFilter, offset: number, limit: number) {
    const where = await whereOf(this.prisma, f);
    const [rows, total] = await Promise.all([
      this.prisma.question.findMany({
        where,
        orderBy: [{ createdAt: "desc" }, { id: "desc" }],
        skip: offset,
        take: limit,
        include: { versions: true },
      }),
      this.prisma.question.count({ where }),
    ]);
    const sourceIds = rows.flatMap((q) => q.versions.map((v) => v.sourceId)).filter((s): s is string => !!s);
    const sources = sourceIds.length ? await this.prisma.source.findMany({ where: { id: { in: sourceIds } } }) : [];
    const source = new Map(sources.map((s) => [s.id, s]));
    const items: AdminRow[] = rows.map((q) => {
      const v = q.versions.find((x) => x.version === q.currentVersion) ?? q.versions.at(-1);
      const s = v?.sourceId ? source.get(v.sourceId) : undefined;
      return {
        id: q.id,
        topicId: q.topicId,
        stem: v?.stem ?? "",
        status: q.status,
        difficulty: q.difficulty,
        language: q.language,
        sourceKind: s?.kind ?? null,
        sourceCitation: s?.citation ?? null,
        year: q.pyqYear,
        hasImage: !!v?.imageUrl || hasPicture(v?.options),
        reviewNote: q.reviewNote,
        createdAt: q.createdAt,
      };
    });
    return { items, total };
  }

  async statusCounts(f: StoreFilter) {
    const where = await whereOf(this.prisma, f);
    const groups = await this.prisma.question.groupBy({ by: ["status"], where, _count: { _all: true } });
    return Object.fromEntries(groups.map((g) => [g.status, g._count._all]));
  }

  async idsAfter(f: StoreFilter, statuses: readonly string[], afterId: string | null, limit: number) {
    const where = await whereOf(this.prisma, f, statuses);
    const rows = await this.prisma.question.findMany({
      where: { ...where, ...(afterId ? { id: { gt: afterId } } : {}) },
      orderBy: { id: "asc" },
      take: limit,
      select: { id: true },
    });
    return rows.map((r) => r.id);
  }

  async count(f: StoreFilter, statuses: readonly string[]) {
    return this.prisma.question.count({ where: await whereOf(this.prisma, f, statuses) });
  }

  async candidates(ids: string[]): Promise<BulkCandidate[]> {
    if (!ids.length) return [];
    const rows = await this.prisma.question.findMany({ where: { id: { in: ids } }, include: { versions: true } });
    return rows.map((q) => {
      const v = q.versions.find((x) => x.version === q.currentVersion) ?? q.versions.at(-1);
      return { id: q.id, status: q.status, topicId: q.topicId, hasSource: !!v?.sourceId, hasKey: (v?.correctOptionIds.length ?? 0) > 0, verified: !!v?.reviewedBy };
    });
  }

  async apply(a: Parameters<QuestionAdminStore["apply"]>[0]) {
    const statuses = [...a.statuses];
    return this.prisma.$transaction(async (tx) => {
      if (a.action === "retrack") {
        const r = await tx.question.updateMany({ where: { id: { in: a.ids }, status: { in: statuses } }, data: { topicId: a.targetTopicId as string } });
        return r.count;
      }
      const verify = a.action === "verify";
      const versionStatus = verify ? "published" : "superseded";
      // Versions first, while the questions still have the status that makes them eligible.
      await tx.$executeRaw`
        UPDATE "QuestionVersion" v
        SET "status" = ${versionStatus}, "reviewedBy" = ${a.by}::uuid, "publishedAt" = CASE WHEN ${verify} THEN coalesce(v."publishedAt", ${a.at}) END
        FROM "Question" q
        WHERE v."questionId" = q."id" AND v."version" = q."currentVersion"
          AND q."id" = ANY(${a.ids}::uuid[]) AND q."status" = ANY(${statuses})`;
      const r = await tx.question.updateMany({
        where: { id: { in: a.ids }, status: { in: statuses } },
        data: { status: verify ? "published" : "retired", reviewNote: a.note },
      });
      return r.count;
    });
  }
}
