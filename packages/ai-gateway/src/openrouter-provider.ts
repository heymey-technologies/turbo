import { ProviderHttpError, parseRetryAfter, type AiProvider } from "./guard/types.js";
import { OPENROUTER_ENDPOINT } from "./openrouter.js";

interface ChatResponse {
  choices?: { message?: { content?: string } }[];
  usage?: { prompt_tokens?: number; completion_tokens?: number; cost?: number };
}

/**
 * The OpenRouter adapter for `createGuardedGateway`: one request, one model. The guard layer owns retries, fallbacks,
 * timeouts and the abort signal. Providers are asked not to retain or train on the prompt.
 */
export function createOpenRouterProvider(opts: { apiKey: string; fetch?: typeof fetch; endpoint?: string; now?: () => number }): AiProvider {
  const doFetch = opts.fetch ?? fetch;
  return {
    async complete(req) {
      const res = await doFetch(opts.endpoint ?? OPENROUTER_ENDPOINT, {
        method: "POST",
        headers: { Authorization: `Bearer ${opts.apiKey}`, "Content-Type": "application/json", "X-Title": "HeyMey" },
        body: JSON.stringify({
          model: req.model,
          messages: req.messages,
          max_tokens: req.maxOutputTokens,
          temperature: req.temperature,
          provider: { data_collection: "deny" },
          usage: { include: true },
        }),
        signal: req.signal,
      });
      if (!res.ok) throw new ProviderHttpError(res.status, parseRetryAfter(res.headers.get("retry-after"), opts.now?.() ?? 0));
      const data = (await res.json()) as ChatResponse;
      const text = data.choices?.[0]?.message?.content;
      // An empty 200 is a provider fault: 502 is retried and then falls to the next model.
      if (typeof text !== "string" || text === "") throw new ProviderHttpError(502);
      return {
        text,
        inputTokens: data.usage?.prompt_tokens ?? 0,
        outputTokens: data.usage?.completion_tokens ?? 0,
        costMicroUsd: Math.round((data.usage?.cost ?? 0) * 1_000_000),
      };
    },
  };
}
