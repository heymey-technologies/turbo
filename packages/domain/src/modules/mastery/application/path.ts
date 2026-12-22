import type { LearningPath } from "@heymey/contracts";
import type { z } from "@heymey/contracts";
import { DomainError } from "../../../shared/errors.js";
import type { TopicRow } from "../../syllabus/index.js";
import { nextCheck } from "../domain/lamp.js";
import { emptyLamp } from "../domain/lamp.js";
import { learningPathOf, type PathTopic } from "../domain/path.js";
import type { MasteryDeps } from "./ports.js";

export type LearningPathDto = z.infer<typeof LearningPath>;

const toPathTopic = (t: TopicRow): PathTopic => ({
  id: t.id,
  code: t.code,
  name: t.name,
  order: t.order,
  level: t.level ?? "core",
  subjectCode: t.subject.code,
  subjectName: t.subject.name,
  subjectOrder: t.subject.order,
});

/** GET /v1/me/learning-path: the exam's topics in order with their lock state and where to continue. */
export async function learningPath(deps: MasteryDeps, userId: string, examCode: string): Promise<LearningPathDto> {
  const now = deps.clock.now();
  if (!(await deps.learner.publishedExamCodes()).has(examCode)) throw new DomainError("EXAM_NOT_FOUND", { code: examCode });
  const topics = await deps.syllabus.topicsForExam(examCode);
  const states = new Map((await deps.repo.statesFor(userId, topics.map((t) => t.id))).map((s) => [s.topicId, s]));
  const lit = new Set([...states.values()].filter((s) => s.litAt).map((s) => s.topicId));
  const { items } = learningPathOf(topics.map(toPathTopic), lit);
  const withStep = items.map((i) => ({ ...i, nextCheck: nextCheck(states.get(i.topicId) ?? emptyLamp(userId, i.topicId, now), now) }));
  // Continue: a current topic with a lesson already read first (the learner stopped halfway), else the first current one.
  const current = withStep.filter((i) => i.status === "current");
  const halfway = current.find((i) => states.get(i.topicId)?.lessonCompletedAt);
  const next = halfway ?? current[0] ?? null;
  return { examCode, items: withStep, continueTopicId: next ? next.topicId : null, serverNow: now.toISOString() };
}

/**
 * A topic is open when every earlier topic of its subject (in the learner's exam) is Lit. Throws 409 TOPIC_LOCKED
 * with the topic to finish first. Lit topics stay open (re-reading, recall). Unknown topic -> TOPIC_NOT_FOUND.
 */
export async function assertTopicOpen(deps: MasteryDeps, userId: string, topicId: string): Promise<void> {
  const topic = await deps.syllabus.topic(topicId);
  if (!topic) throw new DomainError("TOPIC_NOT_FOUND", { topicId });
  const mine = await deps.learner.examCodes(userId);
  const examCode = mine.find((c) => topic.examCodes.includes(c)) ?? topic.examCodes[0];
  if (!examCode) return; // a topic no exam tests has no path to wait on
  const inSubject = (await deps.syllabus.topicsForExam(examCode)).filter((t) => t.subject.code === topic.subject.code);
  const states = await deps.repo.statesFor(userId, inSubject.map((t) => t.id));
  const lit = new Set(states.filter((s) => s.litAt).map((s) => s.topicId));
  const item = learningPathOf(inSubject.map(toPathTopic), lit).items.find((i) => i.topicId === topicId);
  if (item?.status === "locked") throw new DomainError("TOPIC_LOCKED", { topicId, blockedBy: item.blockedBy });
}

/**
 * Of these topics, the ones the learner may open now. One pass: the exams are read once each and the lamp states once,
 * however many topics are asked about (Today asks about a handful per request).
 */
export async function openTopicIds(deps: MasteryDeps, userId: string, topicIds: readonly string[]): Promise<Set<string>> {
  const ids = [...new Set(topicIds)];
  if (!ids.length) return new Set();
  const [mine, published] = await Promise.all([deps.learner.examCodes(userId), deps.learner.publishedExamCodes()]);
  const exams = [...new Set(mine)].filter((c) => published.has(c));
  const perExam = new Map(await Promise.all(exams.map(async (c) => [c, await deps.syllabus.topicsForExam(c)] as const)));
  const subjectsOf = new Map<string, { examCode: string; subject: string }>();
  for (const [examCode, topics] of perExam) for (const t of topics) if (ids.includes(t.id) && !subjectsOf.has(t.id)) subjectsOf.set(t.id, { examCode, subject: t.subject.code });
  const open = new Set(ids.filter((id) => !subjectsOf.has(id))); // a topic outside the learner's exams has no path to wait on
  const needed = new Map<string, TopicRow[]>();
  for (const { examCode, subject } of subjectsOf.values()) {
    const key = `${examCode}|${subject}`;
    if (!needed.has(key)) needed.set(key, (perExam.get(examCode) ?? []).filter((t) => t.subject.code === subject));
  }
  const all = [...new Set([...needed.values()].flat().map((t) => t.id))];
  const lit = new Set((await deps.repo.statesFor(userId, all)).filter((s) => s.litAt).map((s) => s.topicId));
  const status = new Map<string, string>();
  for (const topics of needed.values()) for (const i of learningPathOf(topics.map(toPathTopic), lit).items) status.set(i.topicId, i.status);
  for (const id of ids) if (subjectsOf.has(id) && status.get(id) !== "locked") open.add(id);
  return open;
}
