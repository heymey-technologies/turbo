import type { PrismaClient } from "@heymey/db";
import type { SyllabusRepository, TextbookRefDto } from "../application/ports.js";
import type { GlossaryListDto, GlossaryQuerySpec } from "../domain/glossary.js";
import type { TopicRow } from "../domain/study-map.js";

interface ExamTopicRecord {
  id: string;
  code: string;
  name: string;
  order: number;
  level: string;
  priority: number;
  subjectCode: string;
  subjectName: string;
  subjectOrder: number;
  examCodes: string[];
}

export class PrismaSyllabusRepository implements SyllabusRepository {
  constructor(private readonly prisma: PrismaClient) {}

  async topicsForExam(examCode: string): Promise<TopicRow[]> {
    // One row per topic. Loading every tag of every topic as its own row was the largest part of the database's egress.
    const rows = await this.prisma.$queryRaw<ExamTopicRecord[]>`
      SELECT t."id"::text AS "id", t."code", t."name", t."order", t."level"::text AS "level", mine."priority",
             s."code" AS "subjectCode", s."name" AS "subjectName", s."order" AS "subjectOrder",
             ARRAY(SELECT x."examCode" FROM "TopicExamTag" x WHERE x."topicId" = t."id" ORDER BY x."examCode") AS "examCodes"
      FROM "TopicExamTag" mine JOIN "Topic" t ON t."id" = mine."topicId" JOIN "Subject" s ON s."id" = t."subjectId"
      WHERE mine."examCode" = ${examCode} AND t."retiredAt" IS NULL
      ORDER BY t."order", t."code"`;
    return rows.map((t) => ({
      id: t.id,
      code: t.code,
      name: t.name,
      order: t.order,
      level: t.level as TopicRow["level"],
      subject: { code: t.subjectCode, name: t.subjectName, order: t.subjectOrder },
      examCodes: t.examCodes,
      priorities: { [examCode]: t.priority },
    }));
  }

  async searchGlossary(spec: GlossaryQuerySpec): Promise<GlossaryListDto["items"]> {
    const rows = await this.prisma.glossaryTerm.findMany({
      where: spec.contains ? { term: { contains: spec.contains, mode: "insensitive" } } : {},
      orderBy: { term: "asc" },
      take: spec.take,
    });
    return rows.map((r) => ({ term: r.term, meaning: r.meaning }));
  }

  async textbookRefs(topicId: string): Promise<TextbookRefDto[]> {
    const rows = await this.prisma.textbookRef.findMany({
      where: { topicId },
      orderBy: [{ classLevel: "asc" }, { book: "asc" }, { chapter: "asc" }],
    });
    return rows.map((r) => ({ book: r.book, classLevel: r.classLevel, chapter: r.chapter, pages: r.pages, url: r.url }));
  }

  async topicById(topicId: string): Promise<TopicRow | null> {
    const t = await this.prisma.topic.findUnique({ where: { id: topicId }, include: { subject: true, examTags: true } });
    if (!t) return null;
    return {
      id: t.id,
      code: t.code,
      name: t.name,
      order: t.order,
      level: t.level as TopicRow["level"],
      subject: { code: t.subject.code, name: t.subject.name, order: t.subject.order },
      examCodes: t.examTags.map((tag) => tag.examCode),
      priorities: Object.fromEntries(t.examTags.map((tag) => [tag.examCode, tag.priority])),
    };
  }
}
