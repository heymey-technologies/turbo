# Flame Dash (R31)

A 60-second daily arcade run with Mey the lamp. Gates arrive with two or three lanes, each lane a short answer; the
player taps a lane. Skill only: there is no chance element, no stake, nothing to pay. The finish prize is a small number
of Points (Desk setting `flame_dash.finish_points`, default 10, clamped 0 to 50). Never Sparks, never XP.

## Rules in code

- Domain: `packages/domain/src/modules/games/domain/flame-dash.ts` (pure) and `application/flame-dash.ts` (use cases, ports).
- API: `GET /v1/games/flame-dash`, `POST .../start`, `POST .../submit`, `POST .../practice`, `PUT .../board`.
  Every write has `PlatformGuard`, a rate limit and an `Idempotency-Key` (from the contract).
- SQL: `infra/supabase/sql/055_flame_dash.sql` (tables), `056_flame_dash_settings.sql` (Desk settings).
- Client: `dart/hm_games` (run engine and player), `dart/hm_features/lib/src/play` (screen, card, repository).

## The daily course

Same course for every player of the same exam on the same IST day. Seed = `fnv1a(day + "|" + examCode)`. The question
pool is sorted by id before a seeded shuffle, so the order the pool arrives in never changes the course. The course is
built on the first request of the day and cached in `FlameDashCourse`, so later changes in the question bank do not
change today's course for anyone.

A question fits a gate when it is single choice, has no image, has a stem of at most 90 characters, exactly one right
option of at most 32 characters, and at least one short wrong option. A course needs at least 12 fitting questions
(Desk can raise this, never lower it below 12), otherwise the state is `not_enough_questions` and the app shows a
friendly message. 12 to 20 gates; each has 2 or 3 lanes.

## Threat model

Assets: the daily Points prize (small, one a day), the friends board, and the integrity of "same course for everyone".

| Threat | Defence |
| --- | --- |
| Reading the right lanes from the response | The course sent to the client has no right lane and no explanation. The server stores them in `FlameDashCourse` and shows them only in the result, after the run is scored. |
| Inventing a score | The client never sends a score. It sends lane choices and in-run timestamps; the server scores them against the stored course. |
| Replaying or repeating a run | One scored run per (user, day): the primary key is the replay guard. A second `start` or `submit` returns `DASH_ALREADY_PLAYED`. `finishRun` only updates an open run. Points use the source key `flame_dash:<user>:<day>`, so they cannot pay twice. |
| Submitting an answer set for another course | The submit carries the course digest (hash of layout, texts and right lanes). A mismatch returns `DASH_COURSE_CHANGED`. |
| Bots with perfect or instant answers | Every tap must be at least 250 ms after its gate opened and inside its gate window. Timestamps may not run ahead of the server clock by more than 2 s. A run must last at least 58 s on the server clock (so an instant submit is not a run), and at most 70 s (60 s plus 10 s for a slow network). Anything outside these bounds is shown but is **not counted**: score 0, no Points, not on the board. The one run for the day is used. |
| Learning the answers from practice, then playing the scored run | Practice opens only after the day's scored run is finished. Practice is never recorded and never pays. |
| Abandoning a run to retry | A started run that is not submitted in time is closed as not counted the next time the day's state is read. |
| Malformed input (unknown gate, unknown lane, duplicate gate) | Rejected with `VALIDATION_FAILED`; the run stays open. |
| Many accounts on one device to farm the prize | Not solved here. The prize is a small amount once a day per account. Duplicate-device checks belong to Kaaval's account-integrity work; the cap and the setting make the exposure small and adjustable. |
| Leaking scores to strangers | The friends board shows only the player, mutual follows and squad mates, each opted in, display names only, never a public list. It is empty unless the viewer opted in. Deleted accounts and accounts that hide from leaderboards are left out. |

Known limit: during the run the app cannot colour the flame by "right" or "wrong", because the right lane is not on the
phone. The player shows "locked in" and the results screen shows each right answer. A live reveal would need a
per-gate answer endpoint that tells the player only the gate they just answered; it leaks nothing about later gates and
can be added if the founder wants it.

## Pro

The games module may not read entitlements (FW-008, firewall rule 4). So nothing in Flame Dash depends on a plan:
practice runs are open to everyone after the scored run, and there is no Pro-only score, reward or limit. Pro-only
cosmetic skins and trails would have to arrive through the cosmetics system with its own review, not through this module.

## Firewall

Permanent test FW-034 in `packages/domain/test/firewall/games-firewall.spec.ts`: Flame Dash pays Points only through the
economy API, with a clamped whole amount, nothing for practice or a run that did not count, no Sparks, no XP, no
entitlement or billing reference in the games module, and rules that say `chanceElement: "none"` and `stake: "none"`.
FW-008 and FW-028 also cover it (no request field names a stake, fee or payment).

## Desk settings (SQL 056)

`flame_dash.finish_points` (0 to 50, default 10) and `flame_dash.min_gates` (default 12, never below 12).
