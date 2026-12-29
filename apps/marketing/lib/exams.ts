import data from "./exams.generated.json";

/** The exam catalogue (generated from the app's catalogue by tools/gen-tracks-sql.mts). */
export interface SiteExam {
  code: string;
  name: string;
  category: "school" | "entrance" | "university" | "government" | "professional" | "others";
  conductingBody: string;
  officialUrl: string;
  description: string;
  fullCourse: boolean;
  audience?: "adult" | "minor";
  pattern?: { mode: "omr" | "cbt"; questions: number; minutes: number; negative: boolean } | null;
}

/** The exams learners can study now (D-2026-12-29-02). Keep in step with infra/supabase/sql/run_2026_12_29/24. */
const READY = ["tnpsc-group-4", "tnpsc-group-2", "tnpsc-group-2a", "ca-foundation", "cs-executive", "tn-tet"];

export const EXAMS = (data as SiteExam[]).filter((e) => READY.includes(e.code));

/** True for an exam HeyMey plans to add later: its old page address sends people to the exam list. */
export const isLaterExam = (code: string) => !READY.includes(code) && (data as SiteExam[]).some((e) => e.code === code);

export const CATEGORIES: { key: SiteExam["category"]; label: string; blurb: string }[] = [
  { key: "government", label: "Government jobs", blurb: "TNPSC Group 4, Group 2 and Group 2A, and TN TET for teachers." },
  { key: "professional", label: "Professional courses", blurb: "CA Foundation and CS Executive." },
];

export function examByCode(code: string): SiteExam | undefined {
  return EXAMS.find((e) => e.code === code);
}
