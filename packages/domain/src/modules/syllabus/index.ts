/**
 * Public API of the `syllabus` module. Subjects, topics (lamps), textbook mapping, glossary.
 * Export use cases and types only. Never export repositories or Prisma models.
 * syllabus is a leaf: it never imports exams or content. Cross-module data reaches it through StudyMapPorts.
 * Design: aidlc/construction/units/U-syllabus/.
 */
import type { PrismaClient } from "@heymey/db";
import { getStudyMap } from "./application/get-study-map.js";
import type { StudyMapPorts, SyllabusRepository, TextbookRefDto } from "./application/ports.js";
import { searchGlossary } from "./application/search-glossary.js";
import type { GlossaryListDto } from "./domain/glossary.js";
import type { StudyMapDto, TopicRow } from "./domain/study-map.js";
import { PrismaSyllabusRepository } from "./infrastructure/prisma-syllabus-repository.js";

import * as desk from "./application/syllabus-desk.js";
import type { Clock } from "../../shared/clock.js";
import type { Actor } from "../../shared/ports.js";
import { ttlCache } from "../../shared/ttl-cache.js";

export const SyllabusModule = { name: "syllabus" } as const;

export type { StudyMapPorts, SyllabusRepository, TextbookRefDto } from "./application/ports.js";
export type { StudyMapDto, TopicRow, LampRingDto } from "./domain/study-map.js";
export type { GlossaryListDto, GlossaryQuerySpec } from "./domain/glossary.js";
export { buildStudyMap, UNLIT_RING } from "./domain/study-map.js";
export { glossaryQuery, GLOSSARY_BROWSE_LIMIT, GLOSSARY_SEARCH_LIMIT } from "./domain/glossary.js";

export interface SyllabusApi {
  studyMap(examCode: string, ports: StudyMapPorts): Promise<StudyMapDto>;
  glossary(q?: string | null): Promise<GlossaryListDto>;
  textbookRefs(topicId: string): Promise<TextbookRefDto[]>;
  /** BOLT-0009 (mastery): lamps of one exam, and one lamp by id (null if unknown). */
  topicsForExam(examCode: string): Promise<TopicRow[]>;
  topic(topicId: string): Promise<TopicRow | null>;
}

/** `cache`: keep each exam's topic list in this process that long. It is read by nearly every screen and changes only in Desk. */
export function createSyllabusModule(
  deps: ({ prisma: PrismaClient } | { repository: SyllabusRepository }) & { cache?: { clock: Clock; ttlMs: number } },
): SyllabusApi {
  const store = "repository" in deps ? deps.repository : new PrismaSyllabusRepository(deps.prisma);
  const cached = deps.cache ? ttlCache<TopicRow[]>(deps.cache) : null;
  const repo: SyllabusRepository = {
    topicsForExam: (examCode) => (cached ? cached(examCode, () => store.topicsForExam(examCode)) : store.topicsForExam(examCode)),
    topicById: (topicId) => store.topicById(topicId),
    searchGlossary: (spec) => store.searchGlossary(spec),
    textbookRefs: (topicId) => store.textbookRefs(topicId),
  };
  return {
    studyMap: (examCode, ports) => getStudyMap(repo, ports, examCode),
    glossary: (q) => searchGlossary(repo, q),
    textbookRefs: (topicId) => repo.textbookRefs(topicId),
    topicsForExam: (examCode) => repo.topicsForExam(examCode),
    topic: (topicId) => repo.topicById(topicId),
  };
}

export type { SyllabusDeskDeps, Level } from "./application/syllabus-desk.js";
export interface SyllabusDeskApi {
  syllabus(examCode: string): ReturnType<typeof desk.getSyllabus>;
  createSubject(actor: Actor, b: Parameters<typeof desk.createSubject>[2]): ReturnType<typeof desk.createSubject>;
  updateSubject(actor: Actor, code: string, b: Parameters<typeof desk.updateSubject>[3]): ReturnType<typeof desk.updateSubject>;
  createTopic(actor: Actor, b: Parameters<typeof desk.createTopic>[2]): ReturnType<typeof desk.createTopic>;
  updateTopic(actor: Actor, id: string, b: Parameters<typeof desk.updateTopic>[3]): ReturnType<typeof desk.updateTopic>;
  draftLesson(actor: Actor, id: string): ReturnType<typeof desk.draftLesson>;
}
export function createSyllabusDesk(d: desk.SyllabusDeskDeps): SyllabusDeskApi {
  return {
    syllabus: (e) => desk.getSyllabus(d, e),
    createSubject: (a, b) => desk.createSubject(d, a, b),
    updateSubject: (a, c, b) => desk.updateSubject(d, a, c, b),
    createTopic: (a, b) => desk.createTopic(d, a, b),
    updateTopic: (a, i, b) => desk.updateTopic(d, a, i, b),
    draftLesson: (a, i) => desk.draftLesson(d, a, i),
  };
}
