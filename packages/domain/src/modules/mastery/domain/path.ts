/**
 * The linear learning path (R22). Topics are ordered by subject, then level (basics first), then order. Since R29 nothing is locked:
 * any topic opens at any time and progress is kept. Pure: callers pass the Lit set.
 */
export interface PathTopic {
  id: string;
  code: string;
  name: string;
  order: number;
  level: "basics" | "core" | "advanced" | "practice";
  subjectCode: string;
  subjectName: string;
  subjectOrder: number;
}

export type PathStatus = "done" | "current" | "locked";

export interface PathItem {
  topicId: string;
  name: string;
  subjectCode: string;
  subjectName: string;
  status: PathStatus;
  blockedBy: { topicId: string; name: string } | null;
}

const LEVEL_RANK = { basics: 0, core: 1, advanced: 2, practice: 3 } as const;

export function pathOrder(a: PathTopic, b: PathTopic): number {
  return (
    a.subjectOrder - b.subjectOrder ||
    a.subjectCode.localeCompare(b.subjectCode) ||
    LEVEL_RANK[a.level] - LEVEL_RANK[b.level] ||
    a.order - b.order ||
    a.code.localeCompare(b.code)
  );
}

/** Every topic is open (founder, R29): a learner may start anywhere. Lit topics are done, the rest are current. */
export function learningPathOf(topics: readonly PathTopic[], lit: ReadonlySet<string>): { items: PathItem[] } {
  const items: PathItem[] = [...topics].sort(pathOrder).map((t) => ({
    topicId: t.id,
    name: t.name,
    subjectCode: t.subjectCode,
    subjectName: t.subjectName,
    status: lit.has(t.id) ? "done" : "current",
    blockedBy: null,
  }));
  return { items };
}
