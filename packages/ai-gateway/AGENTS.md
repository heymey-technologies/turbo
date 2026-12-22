# AGENTS.md: packages/ai-gateway

Owner: `ai-gateway`. Root rules apply.

- The ONLY place that talks to OpenRouter. dependency-cruiser forbids AI SDK imports anywhere else.
- `redact()` before every request; no personal data leaves the server. Cache shareable outputs by `cacheKey`.
- Model routes come from the database (`ai` module), with fallbacks; writer and verifier tasks use different model families.
- Enforce per-user limits and the monthly budget; degrade with `AiUnavailableError` → API returns `AI_BUSY`.

## Guard layer (`createGuardedGateway`)

`createGuardedGateway(provider, deps)` wraps any `AiProvider` (OpenRouter or Gemini adapter). Order: `redact()`, route,
answer cache, abuse check, context cap, budget reservation, then per model: circuit breaker, retry, timeout. The older
`createOpenRouterClient` keeps working unchanged. Everything is injectable (clock, random, sleep, stores, recorder), so
persistence is supplied by the `ai` module through the ports `BudgetStore`, `AnswerStore`, `UsageRecorder` and
`AbuseSignalPort`. In-memory defaults exist for tests and single-instance use only: serverless instances do not share
memory, so production needs database-backed stores.

Typed errors: `AiBudgetExceededError(scope user|global, period day|month, unit)`, `AiAbuseBlockedError(signal,
retryAfterMs)`, `AiInputTooLargeError`, and `AiUnavailableError` (maps to `AI_BUSY`, reason `circuit_open` or
`all_models_failed`). Caller cancellation surfaces as an `AbortError`.

Environment (all optional; unset means no cap, or the default shown). The API never runs uncapped: the `ai` module's
`safeBudgetLimits` fills every unset cap with a finite default (`SAFE_BUDGET_DEFAULTS`, see docs/DEPLOYMENT_SECRETS.md).
The table below is what the gateway alone does:

| Variable | Default | Meaning |
| --- | --- | --- |
| `AI_DAILY_TOKEN_BUDGET` | none | global tokens per UTC day |
| `AI_MONTHLY_TOKEN_BUDGET` | none | global tokens per UTC month |
| `AI_USER_DAILY_TOKEN_LIMIT`, `AI_USER_MONTHLY_TOKEN_LIMIT` | none | per-user tokens |
| `AI_USER_DAILY_COST_MICRO_USD`, `AI_USER_MONTHLY_COST_MICRO_USD` | none | per-user cost cap |
| `AI_GLOBAL_DAILY_COST_MICRO_USD`, `AI_GLOBAL_MONTHLY_COST_MICRO_USD` | none | global cost cap |
| `AI_TIMEOUT_LIVE_MS`, `AI_TIMEOUT_BATCH_MS` | 20000, 60000 | whole-request deadline (live = doubt_help, moderate_text) |
| `AI_MAX_RETRIES` | 2 | retries after the first try, hard max 5 |
| `AI_MAX_INPUT_TOKENS`, `AI_MAX_TURNS`, `AI_MAX_MESSAGE_CHARS` | 6000, 12, 4000 | context caps (chars/4 estimate) |
| `AI_CACHE_TTL_MS`, `AI_CACHE_MAX_ENTRIES` | 7 days, 500 | answer cache for explain_question, verify_answer, weekly_report |

Persistence: `BudgetStore.tryAdd` is the preferred atomic path (one UPSERT with the limit inside). The Postgres adapters
(SQL 080) live in `packages/domain/src/modules/ai/infrastructure`. `createOpenRouterProvider` is the OpenRouter
`AiProvider` for the guard layer.

Plan limits (Free 3 doubts per month, Pro 30 per day) are request counts and stay in the `ai` module; this layer
enforces tokens, cost, rate and abuse. Prompts are never logged; abuse detection and usage records hold hashes and counts only.

## Agent and tool loops (`src/agent-guard.ts`)

Any agent or tool-calling loop MUST run through `AgentRunGuard`. Do not write a bare `while` loop around a model.

- Create one `new AgentRunGuard(limits, { signal })` per request. Defaults: 6 iterations, 12 tool calls, recursion depth 2.
- Reserve a slot first with `acquireRun(counter, subjectId, max)` and call the returned release in `finally`.
- Call `guard.beforeModelCall()` before every model call and `guard.beforeToolCall(name, args)` before every tool call.
  They throw `AgentLimitError` with a `reason` code (iteration, tool, token, cost, time, repeat, cycle, failure, cancel).
  Treat any `AgentLimitError` as the end of the run and return the written fallback (`AI_BUSY` where user-facing).
- After each call use `recordUsage({ tokens, costMicroUsd })`, then `recordSuccess()` or `recordFailure()`.
- Wrap every awaited model or tool call in `guard.race(promise, { timeoutMs })` so cancel and the wall clock are observed.
- Sub-agents use `guard.child()`. Children share the parent budget and depth, so recursion cannot reset limits.
- Retries go through `retryWithBackoff` only (hard cap 5 attempts, total time cap, retries only errors with `retryable: true`).
- Never log tool arguments or prompt text. Log `canonicalHash(...)`, reason codes and `guard.snapshot()` only.
