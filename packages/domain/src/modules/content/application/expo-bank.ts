import type { ExpoQuestion, ExpoQuestionInput, ExpoQuestionList, z } from "@heymey/contracts";
import { DomainError } from "../../../shared/errors.js";

/**
 * Expo Challenge question bank, edited in Desk (release 2.1, CLAUDE.md 10a item 5). Content owns the rows; practice
 * draws from them by set name. Every set is a Source with setName "expo-challenge-...". An edit is a new published
 * version (the old one is superseded), so the Correction Log rules for versions still hold.
 */
export type ExpoQuestionDto = z.infer<typeof ExpoQuestion>;
export type ExpoQuestionInputDto = z.infer<typeof ExpoQuestionInput>;
export type ExpoQuestionListDto = z.infer<typeof ExpoQuestionList>;

/** Desk roles that may edit the bank. */
export const EXPO_BANK_ROLES = ["OPS", "ADMIN", "PUBLISHER"] as const;

export function canEditExpoBank(roles: readonly string[]): boolean {
  return roles.some((r) => (EXPO_BANK_ROLES as readonly string[]).includes(r));
}

/** Rules the schema cannot express. Returns the first problem as a field + message, or null. */
export function expoQuestionProblem(input: ExpoQuestionInputDto): { path: string; message: string } | null {
  const ids = input.options.map((o) => o.id);
  if (new Set(ids).size !== ids.length) return { path: "options", message: "Each option needs its own letter." };
  if (!ids.includes(input.correctOptionId)) return { path: "correctOptionId", message: "The right answer must be one of the options." };
  if (input.imageUrl && !input.imageAlt) return { path: "imageAlt", message: "Describe the picture for screen readers." };
  const bad = input.options.findIndex((o) => (o.imageUrl ? !o.imageAlt : !o.text));
  if (bad >= 0) return { path: `options.${bad}`, message: "Each option needs text, or a picture with a description." };
  return null;
}

export interface ExpoBankStore {
  list(setName: string | undefined): Promise<ExpoQuestionDto[]>;
  setCounts(): Promise<{ setName: string; active: number }[]>;
  /** Creates or edits; throws NOT_FOUND for an unknown id or one outside the expo sets. */
  save(input: ExpoQuestionInputDto, reviewerId: string, at: Date): Promise<ExpoQuestionDto>;
}

export async function listExpoBank(store: ExpoBankStore, setName: string | undefined): Promise<ExpoQuestionListDto> {
  const [items, sets] = await Promise.all([store.list(setName), store.setCounts()]);
  return { items, sets };
}

export async function saveExpoQuestion(store: ExpoBankStore, input: ExpoQuestionInputDto, reviewerId: string, at: Date): Promise<ExpoQuestionDto> {
  const problem = expoQuestionProblem(input);
  if (problem) throw new DomainError("VALIDATION_FAILED", { issues: [problem] });
  return store.save(input, reviewerId, at);
}
