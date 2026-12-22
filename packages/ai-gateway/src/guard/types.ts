/** Ports and small shared types for the guard layer. Everything here is framework-free and injectable. */

export interface Clock {
  now(): number;
}

export type ChatRole = "system" | "user" | "assistant";
export interface ChatMessage {
  role: ChatRole;
  content: string;
}

export interface ProviderRequest {
  model: string;
  messages: ChatMessage[];
  maxOutputTokens: number;
  temperature: number;
  /** Aborts the HTTP request (and any stream) on timeout or caller cancellation. */
  signal: AbortSignal;
}

export interface ProviderResult {
  text: string;
  inputTokens: number;
  outputTokens: number;
  costMicroUsd: number;
}

/** What the guard layer wraps. The OpenRouter and Gemini adapters implement this. */
export interface AiProvider {
  complete(req: ProviderRequest): Promise<ProviderResult>;
  stream?(req: ProviderRequest): AsyncIterable<string>;
}

/** Throw this from a provider adapter for any non-2xx response. */
export class ProviderHttpError extends Error {
  constructor(
    readonly status: number,
    /** Parsed Retry-After header in milliseconds, when the provider sent one. */
    readonly retryAfterMs?: number,
  ) {
    super(`provider_http_${status}`);
    this.name = "ProviderHttpError";
  }
}

/** Parse a Retry-After header (seconds or HTTP date) into milliseconds. */
export function parseRetryAfter(value: string | null | undefined, nowMs: number): number | undefined {
  if (!value) return undefined;
  const t = value.trim();
  if (/^\d+(\.\d+)?$/.test(t)) return Math.round(Number(t) * 1000);
  const date = Date.parse(t);
  return Number.isNaN(date) ? undefined : Math.max(0, date - nowMs);
}

/** A deadline passed. Never retried. */
export class AiTimeoutError extends Error {
  constructor() {
    super("ai_timeout");
    this.name = "AiTimeoutError";
  }
}

export function isAbortError(e: unknown): boolean {
  return e instanceof Error && e.name === "AbortError";
}
