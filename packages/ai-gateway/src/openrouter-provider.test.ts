import { describe, expect, it } from "vitest";
import { createOpenRouterProvider } from "./openrouter-provider.js";
import { ProviderHttpError } from "./guard/types.js";

const req = { model: "m/one", messages: [{ role: "user" as const, content: "hi" }], maxOutputTokens: 100, temperature: 0.2, signal: new AbortController().signal };

describe("OpenRouter provider adapter", () => {
  it("sends one model, denies provider data collection, and maps usage and cost", async () => {
    let sent: { url: string; body: Record<string, unknown>; auth: string } | undefined;
    const fetchFn = (async (url: string, init: RequestInit) => {
      sent = { url, body: JSON.parse(String(init.body)), auth: (init.headers as Record<string, string>).Authorization as string };
      return new Response(JSON.stringify({ choices: [{ message: { content: "hello" } }], usage: { prompt_tokens: 7, completion_tokens: 3, cost: 0.000012 } }), { status: 200 });
    }) as unknown as typeof fetch;
    const out = await createOpenRouterProvider({ apiKey: "k", fetch: fetchFn }).complete(req);
    expect(out).toEqual({ text: "hello", inputTokens: 7, outputTokens: 3, costMicroUsd: 12 });
    expect(sent?.auth).toBe("Bearer k");
    expect(sent?.body).toMatchObject({ model: "m/one", max_tokens: 100, provider: { data_collection: "deny" }, usage: { include: true } });
  });
  it("throws ProviderHttpError with the Retry-After on a non-2xx answer", async () => {
    const fetchFn = (async () => new Response("{}", { status: 429, headers: { "retry-after": "3" } })) as unknown as typeof fetch;
    await expect(createOpenRouterProvider({ apiKey: "k", fetch: fetchFn }).complete(req)).rejects.toMatchObject({ status: 429, retryAfterMs: 3000 });
  });
  it("treats a 200 with no text as a retryable provider error", async () => {
    const fetchFn = (async () => new Response(JSON.stringify({ choices: [] }), { status: 200 })) as unknown as typeof fetch;
    await expect(createOpenRouterProvider({ apiKey: "k", fetch: fetchFn }).complete(req)).rejects.toBeInstanceOf(ProviderHttpError);
  });
});
