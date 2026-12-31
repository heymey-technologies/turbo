# content/

Study content is data, not code. It flows **in one direction**:

```
official source (textbook page, answer key, gazette, TNPSC site)
  -> syllabus/<exam>.yaml            subjects -> topics (lamps) -> textbook refs   (human-authored, reviewed)
  -> AI draft                        lessons/fx-*.yaml, questions/fx-*.yaml
  -> second AI pass                  solves every question without the key (tools/content-batch.mjs blind, check)
  -> SQL files                       tools/content-batch.mjs build; the founder runs them in Supabase and they go live
  -> the founder reads it live       marks it checked in Desk; learner reports take bad items down
  -> content pack (versioned zip, SHA-256) -> cdn.heymey.app
```

| Folder | What |
|---|---|
| `syllabus/` | One YAML per exam. Topic ids are stable UUIDs: never reuse or renumber, the app's lamps point at them. |
| `inbox/` | What the founder hands over for the next batch. Git-ignored: this repository is public. |
| `checks/` | One record per questions file: the second pass agreed with every answer. Written by the tool, never by hand. |
| `pipeline/` | Scripts (import, draft, verify, pack). They call the API / ai-gateway; they never write to the database directly. |

Rules for agents:
- Every question cites a `source` (exam, year, question number or textbook page). No source, no question.
- Interface copy is English. **Tamil Language paper content stays in Tamil** and is written by Tamil experts, not translated.
- No person's click is needed before content goes live (D-2026-12-30-02), but the second pass is: it must not see the answer key.
- Never write `verified` or a reviewer's name. Only a person who has read the item can do that, in Desk.
- Copied third-party material is not allowed; explanations are our own writing.
