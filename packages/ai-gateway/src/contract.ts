/** Shared gateway types: tasks, routes, requests. Kept apart from index.ts so guard modules can import them without a cycle. */

export const AI_TASKS = [
  "explain_question", // offline, bulk, once per question
  "verify_answer", // offline, different model family from the writer
  "doubt_help", // live, streamed (Free 3/month, Pro 30/day)
  "moderate_text", // live, small fast model
  "weekly_report", // nightly batch
] as const;
export type AiTask = (typeof AI_TASKS)[number];

export interface ModelRoute {
  task: AiTask;
  models: [primary: string, ...fallbacks: string[]];
  maxOutputTokens: number;
  temperature: number;
  /** Writer and verifier must differ; enforced when routes are saved from the Desk. */
  modelFamily: string;
}

export interface AiRequest {
  task: AiTask;
  /** Already redacted. Question + context only. */
  messages: { role: "system" | "user" | "assistant"; content: string }[];
  /** Stable key for shareable outputs, e.g. `explain:<questionVersionId>`. */
  cacheKey?: string;
  /** Pseudonymous id for per-user limits. Never sent to the provider. */
  subjectId?: string;
}

export interface AiResponse {
  text: string;
  model: string;
  cached: boolean;
  costMicroUsd: number;
}

export interface AiGateway {
  complete(req: AiRequest): Promise<AiResponse>;
  stream(req: AiRequest): AsyncIterable<string>;
}
