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

export const EXAMS = data as SiteExam[];

export const CATEGORIES: { key: SiteExam["category"]; label: string; blurb: string }[] = [
  { key: "government", label: "Government jobs", blurb: "UPSC, SSC, banking, railways, TNPSC and other state PSCs, defence, teaching and judiciary." },
  { key: "professional", label: "Professional courses", blurb: "CA, CS and CMA at every level, UGC NET and CSIR NET." },
];

export function examByCode(code: string): SiteExam | undefined {
  return EXAMS.find((e) => e.code === code);
}
