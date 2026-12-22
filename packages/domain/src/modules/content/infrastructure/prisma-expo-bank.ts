import type { PrismaClient } from "@heymey/db";
import { DomainError } from "../../../shared/errors.js";
import type { ExpoBankStore, ExpoQuestionDto, ExpoQuestionInputDto } from "../application/expo-bank.js";
import { parseOptions, stemMedia } from "../domain/question.js";

const PREFIX = "expo-challenge-";
const GENERAL = "expo-challenge-1";

type Row = {
  id: string;
  status: string;
  versions: {
    stem: string;
    imageUrl: string | null;
    imageAlt: string | null;
    options: unknown;
    correctOptionIds: string[];
    explanationMarkdown: string;
    sourceId: string | null;
    createdAt: Date;
  }[];
};

function toDto(q: Row, setName: string): ExpoQuestionDto | null {
  const v = q.versions[0];
  if (!v) return null;
  return {
    id: q.id,
    setName,
    stem: v.stem,
    ...stemMedia(v),
    options: parseOptions(v.options).map((o) => ({ ...o, id: o.id.toUpperCase() })),
    correctOptionId: (v.correctOptionIds[0] ?? "").toUpperCase(),
    explanation: v.explanationMarkdown,
    active: q.status === "published",
    updatedAt: v.createdAt.toISOString(),
  };
}

const LATEST = { orderBy: { version: "desc" as const }, take: 1 };

/** Prisma adapter for the Desk Expo Challenge bank (content-owned tables: Source, Question, QuestionVersion). */
export class PrismaExpoBank implements ExpoBankStore {
  constructor(private readonly prisma: PrismaClient) {}

  private async sets(): Promise<Map<string, string>> {
    const rows = await this.prisma.source.findMany({ where: { setName: { startsWith: PREFIX } }, select: { id: true, setName: true } });
    return new Map(rows.flatMap((r) => (r.setName ? [[r.id, r.setName] as [string, string]] : [])));
  }

  async list(setName: string | undefined): Promise<ExpoQuestionDto[]> {
    const sets = await this.sets();
    const sourceIds = [...sets].filter(([, name]) => !setName || name === setName).map(([id]) => id);
    if (!sourceIds.length) return [];
    const rows = await this.prisma.question.findMany({
      where: { versions: { some: { sourceId: { in: sourceIds } } } },
      include: { versions: LATEST },
      orderBy: { createdAt: "desc" },
      take: 500,
    });
    return rows.flatMap((q) => {
      const name = sets.get(q.versions[0]?.sourceId ?? "");
      const dto = name ? toDto(q, name) : null;
      return dto ? [dto] : [];
    });
  }

  async setCounts(): Promise<{ setName: string; active: number }[]> {
    const sets = await this.sets();
    const out: { setName: string; active: number }[] = [];
    for (const [id, setName] of sets) {
      const active = await this.prisma.question.count({
        where: { status: "published", versions: { some: { sourceId: id, status: "published" } } },
      });
      out.push({ setName, active });
    }
    return out.sort((a, b) => a.setName.localeCompare(b.setName));
  }

  /** The set's topic for a new question: an existing question of the set, else the exam's first tagged topic. */
  private async topicFor(sourceId: string, setName: string): Promise<string> {
    const sibling = await this.prisma.questionVersion.findFirst({ where: { sourceId }, select: { question: { select: { topicId: true } } } });
    if (sibling) return sibling.question.topicId;
    const examCode = setName.slice(PREFIX.length);
    const tag = await this.prisma.topicExamTag.findFirst({ where: { examCode }, orderBy: { topicId: "asc" }, select: { topicId: true } });
    if (tag) return tag.topicId;
    const generalSet = await this.prisma.source.findUnique({ where: { setName: GENERAL }, select: { id: true } });
    const general = generalSet
      ? await this.prisma.questionVersion.findFirst({ where: { sourceId: generalSet.id }, select: { question: { select: { topicId: true } } } })
      : null;
    if (general) return general.question.topicId;
    throw new DomainError("VALIDATION_FAILED", { issues: [{ path: "setName", message: "This exam has no syllabus topics yet." }] });
  }

  async save(input: ExpoQuestionInputDto, reviewerId: string, at: Date): Promise<ExpoQuestionDto> {
    const source = await this.prisma.source.upsert({
      where: { setName: input.setName },
      update: {},
      create: { setName: input.setName, citation: "HeyMey original question (Expo Challenge)", kind: "original" },
    });
    const options = input.options.map((o) => ({
      id: o.id,
      text: o.text,
      ...(o.imageUrl ? { imageUrl: o.imageUrl, imageAlt: o.imageAlt ?? "" } : {}),
    }));
    const version = {
      stem: input.stem,
      imageUrl: input.imageUrl ?? null,
      imageAlt: input.imageUrl ? (input.imageAlt ?? null) : null,
      options,
      correctOptionIds: [input.correctOptionId],
      explanationMarkdown: input.explanation,
      sourceId: source.id,
      status: "published",
      reviewedBy: reviewerId,
      publishedAt: at,
      createdAt: at,
    };
    const status = input.active ? "published" : "retired";
    const id = await this.prisma.$transaction(async (tx) => {
      if (!input.id) {
        const q = await tx.question.create({
          data: { topicId: await this.topicFor(source.id, input.setName), status, difficulty: 2, versions: { create: { version: 1, ...version } } },
        });
        return q.id;
      }
      const current = await tx.question.findUnique({ where: { id: input.id }, include: { versions: LATEST } });
      const inExpoSet = current?.versions[0]?.sourceId ? (await this.sets()).has(current.versions[0].sourceId) : false;
      if (!current || !inExpoSet) throw new DomainError("NOT_FOUND", { id: input.id });
      const next = (current.versions[0]?.version ?? 0) + 1;
      await tx.questionVersion.updateMany({ where: { questionId: current.id, status: "published" }, data: { status: "superseded" } });
      await tx.questionVersion.create({ data: { questionId: current.id, version: next, ...version } });
      await tx.question.update({ where: { id: current.id }, data: { status, currentVersion: next } });
      return current.id;
    });
    const saved = await this.prisma.question.findUnique({ where: { id }, include: { versions: LATEST } });
    /* c8 ignore next */ // just written in the transaction above.
    const dto = saved ? toDto(saved, input.setName) : null;
    if (!dto) throw new DomainError("INTERNAL_ERROR");
    return dto;
  }
}
