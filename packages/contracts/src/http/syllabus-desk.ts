import { z } from "../zod.js";
import { ExamCode } from "./exams.js";

/** Where a lamp sits on the path from first steps to exam practice (r21 bolt B). */
export const TopicLevel = z.enum(["basics", "core", "advanced", "practice"]).openapi("TopicLevel");

const SubjectCode = z.string().regex(/^[a-z0-9-]{2,40}$/);
const TopicName = z.string().trim().min(2).max(120);

export const DeskSyllabusTopic = z
  .object({
    id: z.uuid(),
    code: z.string(),
    name: z.string(),
    level: TopicLevel,
    order: z.int(),
    retired: z.boolean(),
    examCodes: z.array(ExamCode),
  })
  .openapi("DeskSyllabusTopic");

export const DeskSyllabusSubject = z
  .object({ code: z.string(), name: z.string(), order: z.int(), topics: z.array(DeskSyllabusTopic) })
  .openapi("DeskSyllabusSubject");

/** One exam's syllabus for Desk, retired topics included. */
export const DeskSyllabus = z
  .object({ examCode: ExamCode, subjects: z.array(DeskSyllabusSubject) })
  .openapi("DeskSyllabus");

export const DeskSubjectCreate = z
  .object({ code: SubjectCode, name: TopicName, order: z.int().min(0).max(1000).optional() })
  .strict()
  .openapi("DeskSubjectCreate");

export const DeskSubjectPatch = z
  .object({ name: TopicName.optional(), order: z.int().min(0).max(1000).optional() })
  .strict()
  .openapi("DeskSubjectPatch");

export const DeskSubject = z
  .object({ code: z.string(), name: z.string(), order: z.int() })
  .openapi("DeskSubject");

export const DeskTopicCreate = z
  .object({
    subjectCode: SubjectCode,
    name: TopicName,
    level: TopicLevel,
    /** The exams whose syllabus lists this topic. At least one. */
    examCodes: z.array(ExamCode).min(1).max(60),
  })
  .strict()
  .openapi("DeskTopicCreate");

export const DeskTopicPatch = z
  .object({
    name: TopicName.optional(),
    level: TopicLevel.optional(),
    order: z.int().min(1).max(10000).optional(),
    /** true retires the topic (it leaves every Study Map, progress is kept); false brings it back. */
    retired: z.boolean().optional(),
    examCodes: z.array(ExamCode).min(1).max(60).optional(),
  })
  .strict()
  .openapi("DeskTopicPatch");

export const DeskLessonDraft = z
  .object({ topicId: z.uuid(), lessonId: z.uuid(), status: z.enum(["draft"]), model: z.string() })
  .openapi("DeskLessonDraft");
