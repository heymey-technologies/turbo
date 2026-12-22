import { AiInputTooLargeError } from "../errors.js";
import type { ChatMessage } from "./types.js";

export interface ContextLimits {
  /** Hard cap on estimated input tokens per request. */
  maxInputTokens: number;
  /** Cap on non-system turns kept (newest win). */
  maxTurns: number;
  /** Cap on characters in any one message. */
  maxMessageChars: number;
  charsPerToken: number;
}

export const DEFAULT_CONTEXT_LIMITS: ContextLimits = {
  maxInputTokens: 6000,
  maxTurns: 12,
  maxMessageChars: 4000,
  charsPerToken: 4,
};

const PER_MESSAGE_OVERHEAD = 4;

export function estimateTokens(text: string, charsPerToken = DEFAULT_CONTEXT_LIMITS.charsPerToken): number {
  return Math.ceil(text.length / charsPerToken);
}

export function estimateMessages(messages: ChatMessage[], charsPerToken = DEFAULT_CONTEXT_LIMITS.charsPerToken): number {
  return messages.reduce((n, m) => n + estimateTokens(m.content, charsPerToken) + PER_MESSAGE_OVERHEAD, 0);
}

export interface FittedContext {
  messages: ChatMessage[];
  estimatedInputTokens: number;
  trimmed: boolean;
}

/**
 * Bound the context a client can force on us. Only a leading system message is trusted as the system prompt; other
 * system-role turns are dropped. The last turn must be a user turn and is never trimmed (too long is rejected).
 * Older turns are truncated per message, limited in number, then dropped oldest-first until the estimate fits.
 */
export function fitContext(messages: ChatMessage[], limits: Partial<ContextLimits> = {}): FittedContext {
  const l = { ...DEFAULT_CONTEXT_LIMITS, ...limits };
  const system = messages[0]?.role === "system" ? messages[0] : undefined;
  const turns = messages.filter((m) => m.role !== "system");
  const last = turns[turns.length - 1];
  if (!last || last.role !== "user" || messages[messages.length - 1] !== last) {
    throw new AiInputTooLargeError("no_user_turn", l.maxTurns);
  }
  if (system && system.content.length > l.maxMessageChars) throw new AiInputTooLargeError("message_too_long", l.maxMessageChars);
  if (last.content.length > l.maxMessageChars) throw new AiInputTooLargeError("message_too_long", l.maxMessageChars);

  let trimmed = system !== undefined ? messages.length - 1 !== turns.length : messages.length !== turns.length;
  const older = turns.slice(0, -1).map((m) => {
    if (m.content.length <= l.maxMessageChars) return m;
    trimmed = true;
    return { ...m, content: m.content.slice(0, l.maxMessageChars) };
  });
  let keep = older.slice(Math.max(0, older.length - (l.maxTurns - 1)));
  if (keep.length !== older.length) trimmed = true;

  const head = system ? [system] : [];
  const build = (): ChatMessage[] => [...head, ...keep, last];
  while (keep.length > 0 && estimateMessages(build(), l.charsPerToken) > l.maxInputTokens) {
    keep = keep.slice(1);
    trimmed = true;
  }
  const out = build();
  const est = estimateMessages(out, l.charsPerToken);
  if (est > l.maxInputTokens) throw new AiInputTooLargeError("too_large", l.maxInputTokens);
  return { messages: out, estimatedInputTokens: est, trimmed };
}
