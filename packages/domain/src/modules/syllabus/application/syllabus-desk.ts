import { createHash } from "node:crypto";
import type { PrismaClient } from "@heymey/db";
import { DomainError } from "../../../shared/errors.js";
import type { Actor } from "../../../shared/ports.js";
import type { SettingsPort } from "../../../shared/settings.js";

export type Level = "basics" | "core" | "advanced" | "practice";

export interface SyllabusDeskDeps {
  prisma: PrismaClient;
  audit: { record(e: { actor: Actor; action: string; target: string; before?: unknown; after?: unknown }): Promise<void> };
  settings: SettingsPort;
  /**
   * Port to the AI gateway (free models first). Optional: when absent or the setting is off, drafting is refused.
   * The prompt carries the topic name and subject only, never personal data.
   */
  draftLesson?: (input: { topicName: string; subjectName: string; level: Level }) => Promise<{ title: string; body: string; model: string }>;
}

const LEVEL_RANK: Record<Level, number> = { basics: 0, core: 1, advanced: 2, practice: 3 };
const slug = (s: string) => s.toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/^-|-$/g, "");

/** Stable UUIDv7-shaped id from the code, the same rule as tools/gen-syllabi-v2.mjs. */
export function topicIdFor(code: string): string {
  const h = createHash("sha256").update(`heymey-topic:${code}`).digest("hex");
  return `${h.slice(0, 8)}-${h.slice(8, 12)}-7${h.slice(13, 16)}-8${h.slice(17, 20)}-${h.slice(20, 32)}`;
}

type TopicWith = { id: string; code: string; name: string; level: string; order: number; retiredAt: Date | null; examTags: { examCode: string }[] };
const topicDto = (t: TopicWith) => ({
  id: t.id, code: t.code, name: t.name, level: t.level as Level, order: t.order, retired: t.retiredAt !== null,
  examCodes: t.examTags.map((x) => x.examCode).sort(),
});

async function requireExams(d: SyllabusDeskDeps, codes: string[]) {
  const found = await d.prisma.exam.findMany({ where: { code: { in: codes } }, select: { code: true } });
  const have = new Set(found.map((e) => e.code));
  const missing = codes.find((c) => !have.has(c));
  if (missing) throw new DomainError("EXAM_NOT_FOUND", { code: missing });
}

export async function getSyllabus(d: SyllabusDeskDeps, examCode: string) {
  await requireExams(d, [examCode]);
  const topics = await d.prisma.topic.findMany({
    where: { examTags: { some: { examCode } } },
    include: { subject: true, examTags: true },
  });
  topics.sort((a, b) => LEVEL_RANK[a.level as Level] - LEVEL_RANK[b.level as Level] || a.order - b.order || a.code.localeCompare(b.code));
  const subjects = new Map<string, { code: string; name: string; order: number; topics: ReturnType<typeof topicDto>[] }>();
  for (const t of topics) {
    const s = subjects.get(t.subject.code) ?? { code: t.subject.code, name: t.subject.name, order: t.subject.order, topics: [] };
    s.topics.push(topicDto(t));
    subjects.set(t.subject.code, s);
  }
  return { examCode, subjects: [...subjects.values()].sort((a, b) => a.order - b.order || a.code.localeCompare(b.code)) };
}

export async function createSubject(d: SyllabusDeskDeps, actor: Actor, b: { code: string; name: string; order?: number | undefined }) {
  if (await d.prisma.subject.findUnique({ where: { code: b.code } })) throw new DomainError("SUBJECT_CODE_TAKEN");
  const s = await d.prisma.subject.create({ data: { code: b.code, name: b.name, order: b.order ?? 50 } });
  const out = { code: s.code, name: s.name, order: s.order };
  await d.audit.record({ actor, action: "syllabus.subject_created", target: `subject:${s.code}`, after: out });
  return out;
}

export async function updateSubject(d: SyllabusDeskDeps, actor: Actor, code: string, b: { name?: string | undefined; order?: number | undefined }) {
  const before = await d.prisma.subject.findUnique({ where: { code } });
  if (!before) throw new DomainError("SUBJECT_NOT_FOUND");
  const s = await d.prisma.subject.update({
    where: { code },
    data: { ...(b.name !== undefined ? { name: b.name } : {}), ...(b.order !== undefined ? { order: b.order } : {}) },
  });
  const out = { code: s.code, name: s.name, order: s.order };
  await d.audit.record({ actor, action: "syllabus.subject_updated", target: `subject:${code}`, before: { name: before.name, order: before.order }, after: out });
  return out;
}

export async function createTopic(
  d: SyllabusDeskDeps, actor: Actor,
  b: { subjectCode: string; name: string; level: Level; examCodes: string[] },
) {
  const subject = await d.prisma.subject.findUnique({ where: { code: b.subjectCode } });
  if (!subject) throw new DomainError("SUBJECT_NOT_FOUND");
  await requireExams(d, b.examCodes);
  const code = `${subject.code}.${slug(b.name)}`;
  if (await d.prisma.topic.findUnique({ where: { code } })) throw new DomainError("TOPIC_CODE_TAKEN");
  const last = await d.prisma.topic.findFirst({ where: { subjectId: subject.id, level: b.level }, orderBy: { order: "desc" } });
  const order = (last?.order ?? (await d.prisma.topic.count({ where: { subjectId: subject.id } }))) + 1;
  const t = await d.prisma.topic.create({
    data: {
      id: topicIdFor(code), subjectId: subject.id, code, name: b.name, level: b.level, order,
      examTags: { create: [...new Set(b.examCodes)].map((examCode) => ({ examCode })) },
    },
    include: { examTags: true },
  });
  await d.audit.record({ actor, action: "syllabus.topic_created", target: `topic:${t.id}`, after: topicDto(t) });
  return topicDto(t);
}

export async function updateTopic(
  d: SyllabusDeskDeps, actor: Actor, topicId: string,
  b: { name?: string | undefined; level?: Level | undefined; order?: number | undefined; retired?: boolean | undefined; examCodes?: string[] | undefined },
) {
  const before = await d.prisma.topic.findUnique({ where: { id: topicId }, include: { examTags: true } });
  if (!before) throw new DomainError("TOPIC_NOT_FOUND");
  if (b.examCodes) await requireExams(d, b.examCodes);
  const data = {
    ...(b.name !== undefined ? { name: b.name } : {}),
    ...(b.level !== undefined ? { level: b.level } : {}),
    ...(b.order !== undefined ? { order: b.order } : {}),
    ...(b.retired !== undefined ? { retiredAt: b.retired ? (before.retiredAt ?? new Date()) : null } : {}),
  };
  const after = await d.prisma.$transaction(async (tx) => {
    if (b.examCodes) {
      const keep = [...new Set(b.examCodes)];
      await tx.topicExamTag.deleteMany({ where: { topicId, examCode: { notIn: keep } } });
      await tx.topicExamTag.createMany({ data: keep.map((examCode) => ({ topicId, examCode })), skipDuplicates: true });
    }
    return tx.topic.update({ where: { id: topicId }, data, include: { examTags: true } });
  });
  await d.audit.record({ actor, action: "syllabus.topic_updated", target: `topic:${topicId}`, before: topicDto(before), after: topicDto(after) });
  return topicDto(after);
}

/** A lesson DRAFT from the AI gateway. Never published: a reviewer must approve it in Desk Review first. */
export async function draftLesson(d: SyllabusDeskDeps, actor: Actor, topicId: string) {
  if ((await d.settings.int("ai.lesson_drafts_enabled", 0)) !== 1) throw new DomainError("AI_DRAFTS_OFF");
  const topic = await d.prisma.topic.findUnique({ where: { id: topicId }, include: { subject: true } });
  if (!topic) throw new DomainError("TOPIC_NOT_FOUND");
  if (!d.draftLesson) throw new DomainError("AI_BUSY");
  let res;
  try {
    res = await d.draftLesson({ topicName: topic.name, subjectName: topic.subject.name, level: topic.level as Level });
  } catch {
    throw new DomainError("AI_BUSY");
  }
  const last = await d.prisma.lesson.findFirst({ where: { topicId }, orderBy: { version: "desc" } });
  const lesson = await d.prisma.lesson.create({
    data: {
      topicId, version: (last?.version ?? 0) + 1, title: res.title, bodyMarkdown: res.body,
      readingMinutes: Math.max(1, Math.round(res.body.split(/\s+/).length / 200)),
      sourceCitation: `AI draft (${res.model}); not yet checked against an official source`,
      status: "draft", createdBy: actor.userId,
    },
  });
  await d.audit.record({ actor, action: "syllabus.lesson_draft_created", target: `topic:${topicId}`, after: { lessonId: lesson.id, model: res.model } });
  return { topicId, lessonId: lesson.id, status: "draft" as const, model: res.model };
}
