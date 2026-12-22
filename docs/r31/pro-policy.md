# Free vs Pro policy (R31)

Free users get real value, not everything. Limits start after a level gate. Pro removes them. Every number below is a
Desk setting (Admin > Settings > Plans and limits), seeded by `infra/supabase/sql/052_r31_plan_limits.sql` (also in 014
for a clean rebuild). Changes take effect within a minute, with no release.

Code: pure rules in `packages/domain/src/modules/billing/domain/limits.ts`; use case in
`billing/application/limits-service.ts`; route `GET /v1/me/limits`; the Flutter pieces are in
`dart/hm_features/lib/src/limits/`.

## Free never loses

Study Map, text lessons, the daily practice allowance, focus timer, plan, mates and the feed. Nothing already earned is
taken away. After a downgrade all data stays; limits only gate new use. Someone who already follows more tracks, or
leads a bigger squad, than the free plan allows keeps them.

## Settings

| Key | Default | Meaning |
| --- | --- | --- |
| `limits.level_gate` | 10 | Last level with the larger free daily practice allowance. |
| `limits.practice_daily_early` | 30 | Free practice questions per IST day, level 1 up to the gate. |
| `limits.practice_daily_later` | 15 | Free practice questions per IST day from the next level. Pro: no limit. |
| `limits.tracks_free` | 1 | Exams a free learner can follow. |
| `limits.tracks_pro` | 3 | Exams a Pro learner can follow. |
| `limits.mocks_per_month_free` | 1 | Free full mocks per exam per IST month. Pro: every full mock. |
| `limits.free_pyq_years` | 2 | Latest paper years open for free. Older years show as locked cards. Pro: all years. |
| `limits.mistakes_free` | 20 | Latest mistakes a free learner can open. Older ones are kept. Pro: all. |
| `limits.stats_free_weeks` | 2 | Weeks of practice history in free study statistics. Pro: the full 8 weeks. |
| `limits.ai_doubt_free` | 3 | AI doubt help questions per month, free (IST calendar). |
| `limits.ai_doubt_pro` | 30 | AI doubt help questions per day, Pro (IST calendar). |
| `limits.squad_size_free` | 10 | Members in a squad a free learner starts. |
| `limits.squad_size_pro` | 50 | Members in a squad a Pro learner starts. Existing squads keep their size. |

Pro-only (no number): readiness trend, the full Sunday Report, post impressions for the author, Lesson Listen (audio),
and the mock analysis (section-wise report, time per question, accuracy trend).

## Where each limit is enforced

| Feature | Server | App |
| --- | --- | --- |
| Practice daily cap, level aware | `practice` via `PracticeLimitsPort` (`PRACTICE_DAILY_LIMIT`) | Usage line, level-gate banner, Pro sheet with Not now then See Pro |
| Mocks, 1 per exam per month | `exam-hall` start (`MOCK_FREE_LIMIT`), allowance keys `M<month>:<exam>#n` | Allowance line on the mock list |
| Tracks, 1 free / 3 Pro | `exams.setMyExams` with `trackCap` (`LIMIT_REACHED`, existing choices kept) | Pro sheet when saving a second exam |
| PYQ years | `practice` locks older years (no text sent) | Locked cards stay visible with See Pro |
| Mistakes, latest 20 | `practice.listMistakes` | Note under "Your mistakes" |
| Readiness trend, Sunday Report tier | `readiness` (`PRO_REQUIRED`, short or full tier) | existing locked bars |
| Study statistics | `practice.trend` returns the latest weeks for free, `limitedToWeeks` says so | One line under the chart |
| Squad size | `squads.create` sets capacity from the owner's plan | none yet |
| Post impressions | `feed` returns `impressions: null` unless the author is Pro | none yet |
| Lesson Listen | on-device audio, gated in the lesson screen once the plan is known | Pro sheet |
| AI doubt help | `POST` doubt route in the `ai` module; the count lives in `AiBudgetCounter` (SQL 080). The limit view reads that counter. `AiDoubtDay` (SQL 054) is no longer written. | none |

The structured error for new gates is `LIMIT_REACHED` (HTTP 429) with details
`{ feature, limit, used, resetsAt, proFeature }`. Practice keeps its own `PRACTICE_DAILY_LIMIT`, which the app already handles.

## Not done

- Percentile in the Pro mock report: the report has section-wise results, time per question and the accuracy trend, but
  no percentile is computed by the server yet.
- PYQ explanations for Pro only: free learners still see explanations on the years they can open; taking that away
  would remove something already shown.
- App teasers: no readiness-trend teaser, impressions teaser or squad-size message yet.
