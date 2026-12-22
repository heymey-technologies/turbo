import { Prisma, type PrismaClient } from "@heymey/db";
import type { AddPaperRow, CoverageRow, DraftReviewRow, PipelineStore, RankFilter, SourceRow, UnplacedRow } from "../application/paper-pipeline.js";

/** The pipeline tables belong to services/papers (sql 36) and are not Prisma models, so they are read with raw SQL. */
export class PrismaPaperPipelineStore implements PipelineStore {
  constructor(private readonly prisma: PrismaClient) {}

  async enabledHosts() {
    const rows = await this.prisma.$queryRaw<{ h: string }[]>`SELECT unnest("hosts") AS h FROM "PaperSource" WHERE "enabled"`;
    return rows.map((r) => r.h);
  }

  async sources(): Promise<SourceRow[]> {
    const rows = await this.prisma.$queryRaw<
      (Omit<SourceRow, "candidates" | "files" | "drafts"> & { candidates: bigint; files: bigint; drafts: bigint })[]
    >`
      SELECT s."id", s."body", s."hosts", s."enabled", s."crawlEveryHours", s."lastCrawlAt", s."nextCrawlAt", s."lastStatus", s."lastError",
             s."robotsStatus",
             (SELECT count(*) FROM "PaperCandidate" c WHERE c."sourceId" = s."id") AS candidates,
             (SELECT count(*) FROM "PaperFile" f WHERE f."sourceId" = s."id") AS files,
             (SELECT count(*) FROM "PaperDraftMeta" m JOIN "PaperFile" f ON f."id" = m."fileId" WHERE f."sourceId" = s."id") AS drafts
      FROM "PaperSource" s ORDER BY s."id"`;
    return rows.map((r) => ({ ...r, robotsStatus: r.robotsStatus ?? {}, candidates: Number(r.candidates), files: Number(r.files), drafts: Number(r.drafts) }));
  }

  async setSourceEnabled(id: string, enabled: boolean) {
    return (await this.prisma.$executeRaw`UPDATE "PaperSource" SET "enabled" = ${enabled} WHERE "id" = ${id}`) > 0;
  }

  async enqueueCrawl(sourceId: string, dedupeKey: string) {
    const n = await this.prisma.$executeRaw`
      INSERT INTO "PaperJob" ("kind", "sourceId", "ref", "payload", "priority", "dedupeKey")
      VALUES ('crawl', ${sourceId}, ${sourceId}, '{}'::jsonb, 2, ${dedupeKey})
      ON CONFLICT ("dedupeKey") DO NOTHING`;
    return n > 0;
  }

  async reviewFor(draftIds: string[]) {
    const out = new Map<string, DraftReviewRow>();
    if (draftIds.length === 0) return out;
    const rows = await this.prisma.$queryRaw<
      {
        draftId: string; confidence: number; needsReview: boolean; reviewState: string; autoCheckReasons: string[]; ocr: boolean; flags: string[]; duplicateOfId: string | null; duplicateScore: number | null;
        topicId: string | null; topicName: string | null; mapConfidence: number | null; mapMethod: string | null;
        altScript: string; altStem: string; altOptions: Record<string, string>;
        fileId: string | null; fStatus: string | null; hasTextLayer: boolean | null; parseConfidence: number | null; questionCount: number | null; expectedCount: number | null; fFlags: string[] | null;
      }[]
    >`
      SELECT m."draftId"::text AS "draftId", m."confidence", m."needsReview", coalesce(to_jsonb(m)->>'reviewState', 'manual') AS "reviewState",
             ARRAY(SELECT jsonb_array_elements_text(coalesce(to_jsonb(m)->'autoCheckReasons', '[]'::jsonb))) AS "autoCheckReasons", m."ocr", m."flags", m."duplicateOfId"::text AS "duplicateOfId", m."duplicateScore",
             m."topicId"::text AS "topicId", t."name" AS "topicName", m."mapConfidence", m."mapMethod", m."altScript", m."altStem", m."altOptions",
             f."id"::text AS "fileId", f."status" AS "fStatus", f."hasTextLayer", f."parseConfidence", f."questionCount", f."expectedCount", f."flags" AS "fFlags"
      FROM "PaperDraftMeta" m
      LEFT JOIN "PaperFile" f ON f."id" = m."fileId"
      LEFT JOIN "Topic" t ON t."id" = m."topicId"
      WHERE m."draftId"::text IN (${Prisma.join(draftIds)})`;
    for (const r of rows) {
      out.set(r.draftId, {
        confidence: r.confidence, needsReview: r.needsReview, ocr: r.ocr, flags: r.flags ?? [],
        reviewState: r.reviewState === "auto_checked" ? "auto_checked" : "manual", autoCheckReasons: r.autoCheckReasons ?? [],
        duplicateOfId: r.duplicateOfId, duplicateScore: r.duplicateScore,
        topic: r.topicId ? { id: r.topicId, name: r.topicName ?? "", confidence: r.mapConfidence, method: r.mapMethod } : null,
        altScript: r.altScript, altStem: r.altStem, altOptions: r.altOptions ?? {},
        file: r.fileId
          ? { id: r.fileId, status: r.fStatus ?? "downloaded", hasTextLayer: r.hasTextLayer, parseConfidence: r.parseConfidence, questionCount: r.questionCount ?? 0, expectedCount: r.expectedCount ?? 0, flags: r.fFlags ?? [] }
          : null,
      });
    }
    return out;
  }

  async autoUnverified(draftIds: string[]) {
    if (draftIds.length === 0) return new Set<string>();
    const rows = await this.prisma.$queryRaw<{ id: string }[]>`
      SELECT m."draftId"::text AS id FROM "PaperDraftMeta" m
      WHERE m."draftId"::text IN (${Prisma.join(draftIds)})
        AND to_jsonb(m)->>'autoPublishedAt' IS NOT NULL AND to_jsonb(m)->>'verifiedAt' IS NULL`;
    return new Set(rows.map((r) => r.id));
  }

  /** Reads reviewState through to_jsonb so Desk keeps working before sql 022 has been run (everything is then manual). */
  async autoCheckedPending() {
    const [row] = await this.prisma.$queryRaw<{ n: bigint }[]>`
      SELECT count(*) AS n FROM "PaperDraftMeta" m JOIN "PaperQuestionDraft" d ON d."id" = m."draftId"
      WHERE d."status" = 'pending' AND to_jsonb(m)->>'reviewState' = 'auto_checked'`;
    return Number(row?.n ?? 0);
  }

  async rankedDrafts(f: RankFilter, offset: number, limit: number) {
    const where = Prisma.sql`d."status" = ${f.status}
      ${f.examCode ? Prisma.sql`AND d."examCode" = ${f.examCode}` : Prisma.empty}
      ${f.maxConfidence !== undefined ? Prisma.sql`AND m."confidence" <= ${f.maxConfidence}` : Prisma.empty}
      ${f.duplicatesOnly ? Prisma.sql`AND m."duplicateOfId" IS NOT NULL` : Prisma.empty}
      ${f.reviewState ? Prisma.sql`AND coalesce(to_jsonb(m)->>'reviewState', 'manual') = ${f.reviewState}` : Prisma.empty}`;
    const order = f.sort === "confidence_desc" ? Prisma.sql`m."confidence" DESC, d."id"` : Prisma.sql`m."confidence" ASC, d."id"`;
    const [rows, total] = await Promise.all([
      this.prisma.$queryRaw<{ id: string }[]>`
        SELECT d."id"::text AS id FROM "PaperQuestionDraft" d JOIN "PaperDraftMeta" m ON m."draftId" = d."id"
        WHERE ${where} ORDER BY ${order} LIMIT ${limit} OFFSET ${offset}`,
      this.prisma.$queryRaw<{ n: bigint }[]>`
        SELECT count(*) AS n FROM "PaperQuestionDraft" d JOIN "PaperDraftMeta" m ON m."draftId" = d."id" WHERE ${where}`,
    ]);
    return { ids: rows.map((r) => r.id), total: Number(total[0]?.n ?? 0) };
  }

  async confirmTopic(draftId: string, topicId: string | null) {
    const n =
      topicId === null
        ? await this.prisma.$executeRaw`UPDATE "PaperDraftMeta" SET "topicId" = NULL, "mapConfidence" = NULL, "mapMethod" = 'reviewer', "updatedAt" = now() WHERE "draftId"::text = ${draftId}`
        : await this.prisma.$executeRaw`UPDATE "PaperDraftMeta" SET "topicId" = ${topicId}::uuid, "mapConfidence" = 1, "mapMethod" = 'reviewer', "updatedAt" = now() WHERE "draftId"::text = ${draftId}`;
    return n > 0;
  }

  async topicOf(draftId: string) {
    const r = await this.prisma.$queryRaw<{ t: string | null }[]>`SELECT "topicId"::text AS t FROM "PaperDraftMeta" WHERE "draftId"::text = ${draftId}`;
    return r[0]?.t ?? null;
  }

  async coverage(): Promise<CoverageRow[]> {
    return this.prisma.$queryRaw<CoverageRow[]>`
      SELECT "examCode", "found", "papersFound", "keysFound", "downloaded", "parsed", "drafted", "approved", "live" FROM "PaperCoverage"`;
  }

  async coverageSources() {
    return this.prisma.$queryRaw<{ examCode: string; sourceId: string }[]>`SELECT "examCode", "sourceId" FROM "PaperCoverageSource" ORDER BY 1, 2`;
  }

  async unplaced(sourceId: string | undefined, offset: number, limit: number) {
    const where = Prisma.sql`"examCode" IN ('tnpsc-other', 'trb-tn-other') ${sourceId ? Prisma.sql`AND "sourceId" = ${sourceId}` : Prisma.empty}`;
    const [items, total] = await Promise.all([
      this.prisma.$queryRaw<UnplacedRow[]>`
        SELECT "url", "sourceId", "title", "linkText", "examCode", "kind", "year", "suggestedExam", "suggestedConfidence"
        FROM "PaperCandidate" WHERE ${where} ORDER BY "suggestedExam" NULLS LAST, "url" LIMIT ${limit} OFFSET ${offset}`,
      this.prisma.$queryRaw<{ n: bigint }[]>`SELECT count(*) AS n FROM "PaperCandidate" WHERE ${where}`,
    ]);
    return { items, total: Number(total[0]?.n ?? 0) };
  }

  async assign(url: string, examCode: string, actorId: string | null) {
    return this.prisma.$transaction(async (tx) => {
      const n = await tx.$executeRaw`
        UPDATE "PaperCandidate" SET "examCode" = ${examCode}, "assignedBy" = ${actorId}::uuid, "assignedAt" = now(),
               "state" = CASE WHEN "state" = 'skipped' THEN 'new' ELSE "state" END, "reason" = NULL
        WHERE "url" = ${url} AND "examCode" IN ('tnpsc-other', 'trb-tn-other')`;
      if (n === 0) return { assigned: false, queued: false };
      await tx.$executeRaw`UPDATE "PaperFile" SET "examCode" = ${examCode}, "updatedAt" = now() WHERE "sourceUrl" = ${url}`;
      await tx.$executeRaw`UPDATE "PaperQuestionDraft" SET "examCode" = ${examCode}, "updatedAt" = now() WHERE "sourceUrl" = ${url} AND "status" = 'pending'`;
      const q = await tx.$executeRaw`
        INSERT INTO "PaperJob" ("kind", "sourceId", "ref", "payload", "priority", "dedupeKey")
        SELECT 'download', c."sourceId", c."url", '{}'::jsonb, 3, 'download:assigned:' || md5(c."url")
        FROM "PaperCandidate" c WHERE c."url" = ${url} AND c."fileId" IS NULL
        ON CONFLICT ("dedupeKey") DO NOTHING`;
      if (q > 0) await tx.$executeRaw`UPDATE "PaperCandidate" SET "state" = 'queued' WHERE "url" = ${url}`;
      return { assigned: true, queued: q > 0 };
    });
  }

  async addPaper(p: AddPaperRow, upload: { sha256: string; data: Buffer } | null, actorId: string | null) {
    return this.prisma.$transaction(async (tx) => {
      if (upload) {
        await tx.$executeRaw`
          INSERT INTO "PaperUpload" ("sha256", "data", "bytes", "sourceId", "officialUrl", "uploadedBy")
          VALUES (${upload.sha256}, ${upload.data}, ${upload.data.length}, ${p.sourceId}, ${p.url}, ${actorId}::uuid)
          ON CONFLICT ("sha256") DO NOTHING`;
      }
      await tx.$executeRaw`
        INSERT INTO "PaperCandidate" ("url", "sourceId", "page", "linkText", "title", "examCode", "kind", "year", "language", "confidence", "state", "addedBy")
        VALUES (${p.url}, ${p.sourceId}, ${p.url}, 'added in Desk', ${p.title}, ${p.examCode}, ${p.kind}, ${p.year}, ${p.language}, 1, 'queued', ${actorId}::uuid)
        ON CONFLICT ("url") DO UPDATE SET "examCode" = EXCLUDED."examCode", "kind" = EXCLUDED."kind", "year" = EXCLUDED."year",
          "title" = EXCLUDED."title", "language" = EXCLUDED."language", "addedBy" = EXCLUDED."addedBy", "lastSeenAt" = now()`;
      const payload = JSON.stringify(upload ? { upload: upload.sha256 } : { human: true });
      const key = `download:desk:${upload ? upload.sha256 : p.url}`;
      const n = await tx.$executeRaw`
        INSERT INTO "PaperJob" ("kind", "sourceId", "ref", "payload", "priority", "dedupeKey")
        VALUES ('download', ${p.sourceId}, ${p.url}, ${payload}::jsonb, 1, ${key})
        ON CONFLICT ("dedupeKey") DO NOTHING`;
      return n > 0;
    });
  }
}
