# Analytics events

First-party product analytics. Route: `POST /v1/me/events` (up to 50 events per batch, 60 requests per 10 minutes per
user, `Idempotency-Key` required). Stored in `AnalyticsEvent` (raw, deleted after 30 days) and rolled up daily into
`AnalyticsDaily` by the `analytics-rollup` job. Tables: `infra/supabase/sql/008_engagement.sql`.

## Rules the server enforces

- The account must be signed in, an adult, and have granted the "product research" analytics consent. Otherwise every
  event is dropped and nothing is stored (`accepted: 0`). Under-18 and accounts without a saved date of birth are refused.
- Event names come from a fixed list. Unknown names are dropped.
- Only these prop keys are kept: `screen`, `kind`, `step`, `count`, `minutes`, `source`, `result`, `category`, `exam`,
  `feature`, `level`. Values must be short codes or numbers; anything that looks like an email, phone number or free text
  is dropped. At most 8 props per event.
- Events older than 2 days are dropped; a phone clock in the future is clamped to server time.
- Account deletion removes the learner's events (`forgetUser`).

## Event names

| Name | Meaning | Props |
| --- | --- | --- |
| `app_first_open` | First launch after install or sign-in on a new device (once) | `source` |
| `app_open`, `session_start` | App opened, session began | none |
| `screen_view` | A screen was shown | `screen` |
| `onboarding_step`, `onboarding_done` | Onboarding progress | `step` |
| `lesson_start`, `lesson_complete` | Lesson opened, finished | `level` |
| `first_lesson_complete` | The learner's first finished lesson (once) | none |
| `lit_check_pass`, `practice_done`, `mock_start`, `mock_submit` | Core study actions | `kind`, `count` |
| `focus_start`, `focus_done` | Focus timer | `minutes` |
| `feature_open` | A feature was opened | `feature` |
| `notification_open`, `notify_prompt` | Push opened, push prompt shown | `kind`, `result` |
| `next_action_tap`, `next_chosen` | Next best action tapped | `kind` |
| `action_start`, `activity_done`, `done_for_today`, `milestone` | App engagement events | `kind`, `count` |
| `paywall_view` | The Pro screen was viewed | `source` |

`search` is deliberately not accepted: search text is personal.

## Desk Growth view (`GET /v1/desk/growth/engagement`)

Role OPS, FINANCE or ADMIN. Aggregates only, no user ids.

- `engagement_active`: daily active learners, weekly active, sessions per active learner.
- `engagement_screens`: top 10 screens by learners.
- `engagement_conversion`: learners at `app_first_open`, `first_lesson_complete`, `paywall_view`, and the share of
  installs that reached each later step. These are learner-days summed over the range, not unique people.
- Also retention, onboarding, core actions, features, notification open rate.

Minimum group size is 5: a daily count under 5 is shown as `null` or left out of the sum, so a figure never points at
one person. Counts only cover learners who consented, so they are a floor, not the whole user base.

## Not yet on the app side

The Dart app must emit `app_first_open` and `first_lesson_complete` (not sent today), and the `Ev.search` event is
dropped by the server. The Dart client (`dart/hm_api`) is unchanged and needs regenerating only if the contract
operation changes; this bolt changed only the route summary text.
