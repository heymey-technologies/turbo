/**
 * Questions read from official papers (r21 bolt D). The papers service reports DRAFTS; Desk edits and approves them;
 * learners see only approved ones. Pictures of figures are shown to learners only when the setting
 * papers.publish_figures is 1. While it is 0, or when a question has more than one picture, a question with a picture is not
 * published for practice: nobody can answer it without the picture.
 */
import type { Prisma, PrismaClient } from "@heymey/db";
import { DomainError } from "../../../shared/errors.js";
import type { Actor } from "../../../shared/ports.js";
import type { SettingsPort } from "../../../shared/settings.js";
import { reviewDto, type PipelineStore, type ReviewSort, type ReviewState } from "./paper-pipeline.js";
import { isCloudinaryUrl, isOfficialPaperUrl, OFFICIAL_PAPER_HOSTS } from "./past-papers.js";

export type OptionId = "A" | "B" | "C" | "D" | "E"; // banking and other papers print five options
export type PaperOption = { id: OptionId; text: string };
export const AUTO_LABEL = "Auto-checked from the official paper";
export type PaperQuestionStatus = "pending" | "approved" | "rejected";

export type PaperQuestionKind = "single_choice" | "descriptive";
export type PaperPart = { label: string; text: string; marks: number | null };

export interface IngestQuestion {
  examCode: string;
  year: number | null;
  questionNo: number;
  /** Defaults to single_choice. Descriptive (CA, CS) questions have no options. */
  kind?: PaperQuestionKind | undefined;
  marks?: number | null | undefined;
  parts?: PaperPart[] | undefined;
  suggestedAnswer?: string | null | undefined;
  suggestedAnswerSource?: string | null | undefined;
  stem: string;
  options: PaperOption[];
  correctOptionId: OptionId | null;
  answerKeySource: string | null;
  sourceUrl: string;
  sourceTitle: string;
  retrievedAt: string;
  imageUrls: string[];
}

export interface PaperQuestionsDeps {
  prisma: PrismaClient;
  settings: SettingsPort;
  /** Allowlist of official hosts; defaults to the static list. */
  hosts?: () => Promise<readonly string[]>;
  /** Review facts from the papers pipeline; without it Desk lists carry no `review`. */
  pipeline?: PipelineStore;
  audit: { record(e: { actor: Actor; action: string; target: string; before?: unknown; after?: unknown }): Promise<void> };
}

type Row = {
  id: string; examCode: string; year: number | null; questionNo: number; stem: string; options: unknown;
  correctOptionId: string | null; answerKeySource: string | null; sourceUrl: string; sourceTitle: string;
  retrievedAt: Date; imageUrls: string[]; status: string; reviewNote: string | null;
  kind?: string; marks?: number | null; parts?: unknown; suggestedAnswer?: string | null; suggestedAnswerSource?: string | null; questionId?: string | null;
};

const descFields = (r: Row) => ({
  kind: (r.kind === "descriptive" ? "descriptive" : "single_choice") as PaperQuestionKind,
  marks: r.marks ?? null,
  parts: Array.isArray(r.parts) ? (r.parts as PaperPart[]) : [],
  suggestedAnswer: r.suggestedAnswer ?? null,
  suggestedAnswerSource: r.suggestedAnswerSource ?? null,
});

const deskDto = (r: Row) => ({
  id: r.id, examCode: r.examCode, year: r.year, questionNo: r.questionNo, stem: r.stem,
  options: r.options as PaperOption[], correctOptionId: r.correctOptionId, answerKeySource: r.answerKeySource,
  sourceUrl: r.sourceUrl, sourceTitle: r.sourceTitle, retrievedAt: r.retrievedAt.toISOString(), imageUrls: r.imageUrls,
  status: r.status as PaperQuestionStatus, reviewNote: r.reviewNote, ...descFields(r), questionId: r.questionId ?? null,
});

/** A question is accepted only when it comes from an official exam-body paper, its answer (if any) is one of its options, and pictures are on Cloudinary. */
export function refusal(q: IngestQuestion, hosts: readonly string[] = OFFICIAL_PAPER_HOSTS): string | null {
  if (!isOfficialPaperUrl(q.sourceUrl, hosts)) return "source is not an official exam-body site";
  if (q.answerKeySource !== null && !isOfficialPaperUrl(q.answerKeySource, hosts)) return "answer key is not on an official exam-body site";
  if (q.imageUrls.some((u) => !isCloudinaryUrl(u))) return "pictures must be on Cloudinary";
  if (q.kind === "descriptive") {
    if (q.options.length > 0 || q.correctOptionId !== null) return "a descriptive question has no options";
    if (q.suggestedAnswer && (!q.suggestedAnswerSource || !isOfficialPaperUrl(q.suggestedAnswerSource, hosts))) {
      return "a suggested answer needs its official file address";
    }
    return null;
  }
  const ids = new Set(q.options.map((o) => o.id));
  if (ids.size !== q.options.length) return "duplicate option letters";
  if (q.correctOptionId !== null && !ids.has(q.correctOptionId)) return "the answer is not one of the options";
  if (q.correctOptionId !== null && q.answerKeySource === null) return "an answer needs its official key address";
  return null;
}

export async function ingest(d: PaperQuestionsDeps, items: IngestQuestion[]) {
  let created = 0;
  let updated = 0;
  let unchanged = 0;
  const refused: string[] = [];
  const hosts = await (d.hosts?.() ?? OFFICIAL_PAPER_HOSTS);
  for (const q of items) {
    const why = refusal(q, hosts);
    if (why) {
      refused.push(`${q.sourceUrl}#${q.questionNo}: ${why}`);
      continue;
    }
    const where = { sourceUrl_questionNo: { sourceUrl: q.sourceUrl, questionNo: q.questionNo } };
    const existing = await d.prisma.paperQuestionDraft.findUnique({ where });
    const data = {
      examCode: q.examCode, year: q.year, stem: q.stem, options: q.options as unknown as Prisma.InputJsonValue, correctOptionId: q.correctOptionId,
      answerKeySource: q.answerKeySource, sourceTitle: q.sourceTitle, retrievedAt: new Date(q.retrievedAt), imageUrls: q.imageUrls,
      kind: q.kind ?? "single_choice", marks: q.marks ?? null,
      parts: (q.parts ?? []) as unknown as Prisma.InputJsonValue,
      suggestedAnswer: q.suggestedAnswer ?? null, suggestedAnswerSource: q.suggestedAnswerSource ?? null,
    };
    if (!existing) {
      await d.prisma.paperQuestionDraft.create({ data: { ...data, sourceUrl: q.sourceUrl, questionNo: q.questionNo } });
      created++;
    } else if (existing.status !== "pending") {
      unchanged++; // a person has decided: a new run never overwrites it
    } else if (JSON.stringify(deskDto({ ...existing, ...data })) === JSON.stringify(deskDto(existing))) {
      unchanged++;
    } else {
      await d.prisma.paperQuestionDraft.update({ where, data });
      updated++;
    }
  }
  return { created, updated, unchanged, refused };
}

export async function list(
  d: PaperQuestionsDeps,
  q: {
    status: PaperQuestionStatus; examCode?: string | undefined; limit: number; cursor?: string | undefined; sort?: ReviewSort | undefined;
    maxConfidence?: number | undefined; duplicatesOnly?: boolean | undefined; reviewState?: ReviewState | undefined;
  },
) {
  const pipeline = d.pipeline;
  const byFacts = pipeline !== undefined
    && ((q.sort ?? "default") !== "default" || q.maxConfidence !== undefined || q.duplicatesOnly === true || q.reviewState !== undefined);
  let page: Awaited<ReturnType<PrismaClient["paperQuestionDraft"]["findMany"]>>;
  let nextCursor: string | null;
  if (byFacts) {
    // Sorted or filtered by review facts: offset paging over ids ranked in the database.
    const offset = Math.max(0, Number.parseInt(q.cursor ?? "0", 10) || 0);
    const ranked = await pipeline.rankedDrafts({ status: q.status, examCode: q.examCode, sort: q.sort ?? "default", maxConfidence: q.maxConfidence, duplicatesOnly: q.duplicatesOnly, reviewState: q.reviewState }, offset, q.limit);
    const found = await d.prisma.paperQuestionDraft.findMany({ where: { id: { in: ranked.ids } } });
    page = [];
    for (const id of ranked.ids) {
      const hit = found.find((r) => r.id === id);
      if (hit) page.push(hit);
    }
    nextCursor = offset + q.limit < ranked.total ? String(offset + q.limit) : null;
  } else {
    const rows = await d.prisma.paperQuestionDraft.findMany({
      where: { status: q.status, ...(q.examCode ? { examCode: q.examCode } : {}) },
      orderBy: [{ examCode: "asc" }, { year: "desc" }, { questionNo: "asc" }, { id: "asc" }],
      take: q.limit + 1,
      ...(q.cursor ? { cursor: { id: q.cursor }, skip: 1 } : {}),
    });
    const more = rows.length > q.limit;
    page = more ? rows.slice(0, q.limit) : rows;
    nextCursor = more ? (page[page.length - 1]?.id ?? null) : null;
  }
  const grouped = await d.prisma.paperQuestionDraft.groupBy({ by: ["status"], _count: { _all: true } });
  const count = (s: string) => grouped.find((g) => g.status === s)?._count._all ?? 0;
  const reviews = pipeline ? await pipeline.reviewFor(page.map((r) => r.id)) : new Map();
  const autoChecked = (await pipeline?.autoCheckedPending?.()) ?? 0;
  return {
    items: page.map((r) => ({ ...deskDto(r), review: ((v) => (v ? reviewDto(v) : null))(reviews.get(r.id)) })),
    nextCursor,
    counts: { pending: count("pending"), approved: count("approved"), rejected: count("rejected"), autoChecked },
  };
}

async function pending(d: PaperQuestionsDeps, id: string) {
  const row = await d.prisma.paperQuestionDraft.findUnique({ where: { id } });
  if (!row) throw new DomainError("NOT_FOUND");
  if (row.status !== "pending") throw new DomainError("PAPER_QUESTION_DECIDED");
  return row;
}

export async function patch(
  d: PaperQuestionsDeps, actor: Actor, id: string,
  b: { stem?: string | undefined; options?: PaperOption[] | undefined; correctOptionId?: OptionId | null | undefined; imageUrls?: string[] | undefined },
) {
  const before = await pending(d, id);
  const options = b.options ?? (before.options as PaperOption[]);
  const correct = b.correctOptionId === undefined ? before.correctOptionId : b.correctOptionId;
  if (correct !== null && !options.some((o) => o.id === correct)) throw new DomainError("VALIDATION_FAILED", { reason: "the answer is not one of the options" });
  if (new Set(options.map((o) => o.id)).size !== options.length) throw new DomainError("VALIDATION_FAILED", { reason: "duplicate option letters" });
  if (b.imageUrls && b.imageUrls.some((u) => !isCloudinaryUrl(u))) throw new DomainError("VALIDATION_FAILED", { reason: "pictures must be on Cloudinary" });
  const row = await d.prisma.paperQuestionDraft.update({
    where: { id },
    data: {
      ...(b.stem !== undefined ? { stem: b.stem } : {}), options: options as unknown as Prisma.InputJsonValue, correctOptionId: correct,
      ...(b.imageUrls !== undefined ? { imageUrls: b.imageUrls } : {}),
    },
  });
  await d.audit.record({ actor, action: "paper_question.edited", target: `paper_question:${id}`, before: deskDto(before), after: deskDto(row) });
  return deskDto(row);
}

export async function decide(d: PaperQuestionsDeps, actor: Actor, id: string, b: { decision: "approve" | "reject"; note?: string | undefined }) {
  const before = await pending(d, id);
  // Approving needs an answer from the official key or typed by the reviewer: learners must never see a question with no answer.
  const descriptive = before.kind === "descriptive";
  if (b.decision === "approve" && !descriptive && before.correctOptionId === null) {
    throw new DomainError("VALIDATION_FAILED", { reason: "set the correct answer from the official key before approving" });
  }
  if (b.decision === "approve" && descriptive && !before.suggestedAnswer) {
    throw new DomainError("VALIDATION_FAILED", { reason: "a descriptive question needs the official suggested answer before approving" });
  }
  let row = await d.prisma.paperQuestionDraft.update({
    where: { id },
    data: { status: b.decision === "approve" ? "approved" : "rejected", reviewedBy: actor.userId, reviewedAt: new Date(), reviewNote: b.note ?? null },
  });
  if (b.decision === "approve") {
    const questionId = await publishAsQuestion(d, row, actor.userId);
    if (questionId) row = await d.prisma.paperQuestionDraft.update({ where: { id }, data: { questionId } });
  }
  await d.audit.record({ actor, action: `paper_question.${b.decision}`, target: `paper_question:${id}`, before: deskDto(before), after: deskDto(row) });
  return deskDto(row);
}

/**
 * Desk's "Approve all auto-checked": approves, one by one through `decide`, the pending drafts the papers pipeline
 * marked auto_checked (official key answer, 4-5 options, no OCR damage, figure present, no duplicate). A person's
 * click is the approval; nothing is approved without it. Each question keeps its own audit record, and the batch gets
 * one more. A draft that cannot be approved (for example no answer after all) is reported and left pending.
 */
export async function approveAutoChecked(d: PaperQuestionsDeps, actor: Actor, b: { examCode?: string | undefined; limit: number }) {
  const { approved, failed, remaining } = await approveAutoCheckedBatch(d, actor, b);
  return { approved, failed, remaining };
}

/** Same as `approveAutoChecked` and also returns the approved draft ids, so the caller can log the batch for bulk undo (R30). */
export async function approveAutoCheckedBatch(d: PaperQuestionsDeps, actor: Actor, b: { examCode?: string | undefined; limit: number }) {
  const pipeline = d.pipeline;
  if (!pipeline) return { approved: 0, failed: [] as { id: string; reason: string }[], remaining: 0, ids: [] as string[] };
  const filter = { status: "pending", examCode: b.examCode, sort: "confidence_desc" as const, reviewState: "auto_checked" as const };
  const { ids } = await pipeline.rankedDrafts(filter, 0, b.limit);
  const approvedIds: string[] = [];
  const failed: { id: string; reason: string }[] = [];
  for (const id of ids) {
    try {
      await decide(d, actor, id, { decision: "approve", note: "Approved with the auto-checked batch" });
      approvedIds.push(id);
    } catch (e) {
      failed.push({ id, reason: e instanceof DomainError ? e.code : "ERROR" });
    }
  }
  const approved = approvedIds.length;
  const remaining = (await pipeline.rankedDrafts(filter, 0, 1)).total;
  await d.audit.record({ actor, action: "paper_question.batch_approved", target: "paper_questions:auto_checked", after: { approved, failed: failed.length, examCode: b.examCode ?? null } });
  return { approved, failed, remaining, ids: approvedIds };
}

/**
 * An approved draft with a topic becomes a published Question (PYQ facts set), so it shows in the PYQ Vault for that
 * topic, in practice sets filtered by exam and year, and in "attempt this paper as a mock". Without a topic it stays
 * approved but not live; Desk coverage shows the gap. Idempotent: a draft is published once.
 */
export async function publishAsQuestion(d: PaperQuestionsDeps, r: Row, reviewerId: string | null): Promise<string | null> {
  if (r.questionId) {
    // Approved again after a take-down (D-2026-12-02-02): the same learner question goes live again.
    await d.prisma.question.updateMany({ where: { id: r.questionId, status: "in_review" }, data: { status: "published" } });
    return r.questionId;
  }
  const topicId = d.pipeline ? await d.pipeline.topicOf(r.id) : null;
  if (!topicId) return null;
  const descriptive = r.kind === "descriptive";
  const picture = descriptive ? undefined : r.imageUrls[0];
  if (picture && (r.imageUrls.length > 1 || (await d.settings.int("papers.publish_figures", 0)) !== 1)) return null;
  const source = await d.prisma.source.create({
    data: { citation: r.sourceTitle, url: r.sourceUrl, kind: "pyq", answerKeySource: descriptive ? (r.suggestedAnswerSource ?? null) : r.answerKeySource, retrievedAt: r.retrievedAt },
  });
  const q = await d.prisma.question.create({
    data: {
      topicId, kind: descriptive ? "descriptive" : "single_choice", status: "published",
      pyqExamCode: r.examCode, pyqYear: r.year, pyqNumber: r.questionNo,
      versions: {
        create: {
          version: 1, stem: r.stem,
          ...(picture ? { imageUrl: picture, imageAlt: `Picture printed with question ${r.questionNo} in the official paper` } : {}),
          options: (r.options ?? []) as Prisma.InputJsonValue,
          correctOptionIds: r.correctOptionId ? [r.correctOptionId] : [],
          explanationMarkdown: descriptive ? (r.suggestedAnswer ?? "") : "",
          sourceId: source.id, status: "published", reviewedBy: reviewerId, publishedAt: new Date(),
        },
      },
    },
  });
  return q.id;
}

/** Approved questions for learners. Pictures only when papers.publish_figures is 1. */
export async function forLearners(d: PaperQuestionsDeps, q: { examCode: string; year?: number | undefined; kind?: PaperQuestionKind | undefined; limit: number }) {
  const figures = (await d.settings.int("papers.publish_figures", 0)) === 1;
  const rows = await d.prisma.paperQuestionDraft.findMany({
    where: { status: "approved", examCode: q.examCode, ...(q.year ? { year: q.year } : {}), ...(q.kind ? { kind: q.kind } : {}) },
    orderBy: [{ year: "desc" }, { questionNo: "asc" }],
    take: q.limit,
  });
  const auto = (await d.pipeline?.autoUnverified?.(rows.map((r) => r.id))) ?? new Set<string>();
  return {
    items: rows.map((r) => ({
      id: r.id, examCode: r.examCode, year: r.year, questionNo: r.questionNo, stem: r.stem, options: r.options as PaperOption[],
      correctOptionId: r.correctOptionId, imageUrls: figures ? r.imageUrls : [], sourceUrl: r.sourceUrl, sourceTitle: r.sourceTitle,
      ...descFields(r),
      // Published automatically and not yet checked by staff (D-2026-12-02-02); the app shows the label with "Report a mistake".
      autoChecked: auto.has(r.id),
      label: auto.has(r.id) ? AUTO_LABEL : null,
    })),
  };
}

// ---- Descriptive papers (UPSC Mains and similar): read-only question-paper sets, never a timed mock on a phone
//      (founder, 2026-12-02). Every sub-paper of one year: Essay, General Studies I-IV, qualifying papers, optionals.

const ROMAN: Record<string, number> = { i: 1, ii: 2, iii: 3, iv: 4, "1": 1, "2": 2, "3": 3, "4": 4 };
const GS_LABEL = ["", "I", "II", "III", "IV"];

/** Which Mains sub-paper a file is, from its official title or file name. */
export function mainsPart(title: string): { code: string; order: number; label: string } {
  const t = title.replace(/[_-]+/g, " ").replace(/\s+/g, " ").trim();
  if (/\bessay\b/i.test(t)) return { code: "essay", order: 0, label: "Essay" };
  const gs = /\b(?:general studies|gs)\b(?: paper)?\s*(iv|iii|ii|i|[1-4])\b/i.exec(t);
  if (gs) {
    const n = ROMAN[(gs[1] ?? "").toLowerCase()] ?? 0;
    return { code: `gs${n}`, order: n, label: `General Studies ${GS_LABEL[n] ?? ""}`.trim() };
  }
  const name = t.replace(/\b(qp|csm|upsc|mains?)\b|\b\d{2,6}\b/gi, "").replace(/\s+/g, " ").trim();
  if (/compulsory|qualifying|indian language|\benglish\b(?! literature)/i.test(t)) return { code: "qualifying", order: 5, label: name };
  return { code: "optional", order: 6, label: `Optional: ${name}` };
}

const MAINS = /\bcs[\s_-]?m\b|csm|\bmains?\b|\bessay\b/i;

export async function paperSet(d: PaperQuestionsDeps, q: { examCode: string; stage: "mains"; year?: number | undefined }) {
  const all = await d.prisma.pastPaper.findMany({
    where: { examCode: q.examCode, status: "published", kind: "question_paper" },
    orderBy: [{ year: "desc" }, { title: "asc" }],
  });
  const rows = all.filter((r) => MAINS.test(`${r.title} ${r.sourceUrl}`));
  const years = [...new Set(rows.map((r) => r.year).filter((y): y is number => y !== null))].sort((a, b) => b - a);
  const year = q.year ?? years[0] ?? null;
  const papers = rows
    .filter((r) => r.year === year)
    .map((r) => {
      const part = mainsPart(r.title);
      return { id: r.id, part: part.code, order: part.order, title: part.label, fileUrl: r.fileUrl, sourceUrl: r.sourceUrl, language: r.language ?? null };
    })
    .sort((a, b) => a.order - b.order || a.title.localeCompare(b.title))
    .map(({ order: _order, ...p }) => p);
  return { examCode: q.examCode, stage: q.stage, year, years, mock: false as const, papers };
}
