"""OpenRouter client for the papers service. Keys come from the environment only (set in Render, never in the repo).

  OPENROUTER_API_KEY     server-side key
  AI_MODEL_PRIMARY       the one paid model tried first
  AI_MODEL_FALLBACKS     up to 5 model ids, comma separated, tried in order on an error or a 429
  AI_DAILY_TOKEN_BUDGET  optional override of the Setting `ai.daily_token_budget` (tokens per UTC day)

The same names are read by packages/ai-gateway (TypeScript). Prompts are redacted before they leave the process, and
providers are asked not to retain or train on the data.
"""

from __future__ import annotations

import os
import re
from collections.abc import Callable, Mapping
from dataclasses import dataclass
from typing import Any, Protocol

import requests

ENDPOINT = "https://openrouter.ai/api/v1/chat/completions"
MAX_FALLBACKS = 5
DEFAULT_DAILY_TOKENS = 200_000
_EMAIL = re.compile(r"[\w.+-]+@[\w-]+\.[\w.-]+")
_PHONE = re.compile(r"(?:\+91[\s-]?)?[6-9]\d{9}\b")


class LlmUnavailable(Exception):
    def __init__(self, reason: str) -> None:
        super().__init__(reason)
        self.reason = reason  # not_configured | budget_exhausted | all_models_failed


class Ledger(Protocol):
    def tokens_today(self) -> int: ...
    def add_tokens(self, model: str, prompt: int, completion: int) -> None: ...
    def daily_budget(self) -> int | None: ...


@dataclass
class LlmResult:
    text: str
    model: str
    prompt_tokens: int
    completion_tokens: int


def redact(text: str) -> str:
    return _PHONE.sub("[phone]", _EMAIL.sub("[email]", text))


def parse_models(primary: str | None, fallbacks: str | None) -> list[str]:
    out: list[str] = []
    for m in [primary or "", *(fallbacks or "").split(",")]:
        m = m.strip()
        if m and m not in out:
            out.append(m)
    return out[: MAX_FALLBACKS + 1]


class OpenRouterClient:
    def __init__(
        self,
        env: Mapping[str, str] | None = None,
        ledger: Ledger | None = None,
        post: Callable[..., Any] | None = None,
    ) -> None:
        e = env if env is not None else os.environ
        self.key = e.get("OPENROUTER_API_KEY", "")
        self.models = parse_models(e.get("AI_MODEL_PRIMARY"), e.get("AI_MODEL_FALLBACKS"))
        self.env_budget = int(e["AI_DAILY_TOKEN_BUDGET"]) if e.get("AI_DAILY_TOKEN_BUDGET", "").isdigit() else None
        self.ledger = ledger
        self._post = post or requests.post

    @property
    def configured(self) -> bool:
        return bool(self.key and self.models)

    def _budget(self) -> int:
        if self.env_budget is not None:
            return self.env_budget
        b = self.ledger.daily_budget() if self.ledger else None
        return b if b is not None else DEFAULT_DAILY_TOKENS

    def complete(self, system: str, user: str, max_tokens: int = 800) -> LlmResult:
        if not self.configured:
            raise LlmUnavailable("not_configured")
        if self.ledger and self.ledger.tokens_today() >= self._budget():
            raise LlmUnavailable("budget_exhausted")
        body = {
            "messages": [{"role": "system", "content": redact(system)}, {"role": "user", "content": redact(user)}],
            "max_tokens": max_tokens,
            "temperature": 0,
            "response_format": {"type": "json_object"},
            "provider": {"data_collection": "deny"},
        }
        for model in self.models:
            try:
                r = self._post(
                    ENDPOINT, json={**body, "model": model}, timeout=60,
                    headers={"Authorization": f"Bearer {self.key}", "X-Title": "HeyMey papers cleanup"},
                )
                if r.status_code == 429 or r.status_code >= 500 or r.status_code in (402, 404):
                    continue
                r.raise_for_status()
                data = r.json()
                text = data["choices"][0]["message"]["content"]
                usage = data.get("usage") or {}
                p, c = int(usage.get("prompt_tokens") or 0), int(usage.get("completion_tokens") or 0)
                if self.ledger:
                    self.ledger.add_tokens(model, p, c)
                return LlmResult(text or "", model, p, c)
            except (requests.RequestException, KeyError, IndexError, ValueError, TypeError):
                continue
        raise LlmUnavailable("all_models_failed")
