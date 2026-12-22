# Pro conversion: earned moments and honest plan framing

Goal: help a free learner who has got used to HeyMey see what Pro adds, once, calmly, and never push. Every figure is real,
every nudge answers one thing the learner just did, and "Not now" is always one tap and is remembered.

Code: `dart/hm_features/lib/src/growth/` (engine and copy in `domain/`, storage and providers in `application/`, widgets in
`presentation/`). Tests: `dart/hm_features/test/pro_nudge_engine_test.dart`, `pro_nudge_card_test.dart`.

## The switch (live from 2026-12-08)

The feature is **on**. Desk flag **`growth.pro_nudges`** (Desk > Operations > Flags and switches) defaults to on. The server
returns it on the public `GET /v1/app/version` response as `flags["growth.pro_nudges"]`, for every platform. If the flag read
fails, the server uses the flag's default (on) and the update check still works. The app opens with the same call, so a
change reaches a phone the next time it opens or comes back to the front.

To switch it off for everyone: Desk > Operations > Flags and switches > `growth.pro_nudges` > off. Learners then see the older
quiet Pro tile on Today, no inline "See Pro" rows, no value line and no "Before you pay" step. The app treats a missing key
(an older server) or an unreachable server as off, so a fault never switches nudges on.

## Who never sees it

Pro learners, guests, under-18 accounts (CLAUDE.md rule 3: no targeted promotion), Calm Mode, and anyone inside a game, focus
session, Exam Hall or Lit check. The card only appears on Today, and only counts as shown while Today is the screen in front.
The focus timer, every Exam Hall screen and the Lit/recall/Gold check wrap themselves in `StudyBusyScope`
(`limits/pro_upsell.dart`), which sets the same `gameActiveProvider` that games use, so the nudge engine and the post-win Pro
sheets see "busy" for as long as one of those screens is open.

## Hard caps

| Rule | Value |
| --- | --- |
| No nudge after install | first 7 days |
| Most per day (India day) | 1 |
| After "Not now" | none for 3 days |
| After 3 "Not now" taps | none for 30 days, then the count starts again |
| Each trigger | shown once, ever |
| "See Pro" | opens the Pro screen; never counted as a dismissal |

## Triggers (real behaviour only)

Priority runs top to bottom; only one shows.

| Trigger | Real condition |
| --- | --- |
| Practice cap | server limit `practice` reached |
| Mock allowance | server limit `mocks` reached |
| AI doubt | server limit `ai_doubt` reached |
| Mock analysis | one mock finished and the locked analysis was on screen in the last 7 days |
| Sunday Report | the locked Pro trend was on screen in the last 7 days |
| Older PYQ years | a locked paper year was on screen in the last 7 days |
| Mistakes cap | server limit `mistakes` reached |
| Stats weeks | the "free plan shows N weeks" line was on screen in the last 7 days |
| Five lamps | 5 or more lamps lit |
| Three lamps | 3 or 4 lamps lit |
| Five study days | opened Today on 5 or more different India days |

"Seen" markers are kept on this phone only. All five are wired: older PYQ years, stats weeks, the Sunday Report trend and
the mock analysis. Under the locked part of the Sunday Report and of the mock report, a free adult learner (flag on) sees a
small non-blocking "See Pro" row (`ProInlineRow`, using `ProLockedHint`): a lock, one plain sentence (the same words as the
matching nudge) and a tap to the Pro screen. It opens no sheet, covers nothing and is hidden for Pro learners, guests,
under-18 accounts and when the flag is off. Showing it is what records "seen".

## Copy (approved by the founder, 2026-12-08)

Card (eyebrow "HeyMey Pro", then title, sentence, "Your Study Map and plan stay free.", buttons "Not now" and "See Pro"):

| Trigger | Title | Sentence |
| --- | --- | --- |
| Five study days | You keep showing up | You have studied on N different days. Pro lifts the daily practice limit for days when you want to do more. |
| Three lamps | Three lamps lit | You have lit N lamps. Pro has no daily practice limit, so you can light the next one in one sitting. |
| Five lamps | Five lamps lit | You have lit N lamps. Pro adds the readiness trend, so you can see how they add up week by week. |
| Practice cap | That was today's free practice | You answered all N free questions today. Pro has no daily limit. |
| Older PYQ years | Older papers are in Pro | You reached the oldest paper year that is free. Pro opens every year. |
| Mistakes cap | Older mistakes are kept | Your latest N mistakes are open and the older ones are safe. Pro opens all of them so you can relight them. |
| Stats weeks | More history is waiting | The free plan shows your latest N weeks. Pro shows your full study history. |
| Mock allowance | You used this month's free mock | Your next free full mock opens next month. Pro has every full mock. |
| AI doubt | That was your free AI doubt help | You used all of the free AI doubt questions for this month. Pro gives you more every day. |
| Mock analysis | Your first mock is done | Pro adds the section-wise report and the time you spent on each question. |
| Sunday Report | Your Sunday Report is ready | Pro adds the trend across weeks to this report. |

N is always the learner's real number from their data or the server's limit. No price, timer or count the learner did not earn.

## Plan screen

1. **Value line** (top of the plans, only when the real one-month price is below the comparison price):
   "All Pro features for ₹129 a month. A single chicken biryani costs more. Your preparation is worth more than one biryani a
   month." The price is the catalogue price of the one-month plan; it follows any price change. The comparison item, its
   price and the closing sentence live in one place, `ProComparison` in `domain/pro_value.dart`. The ₹150 comparison price
   (`typicalPaise: 15000`) stays as the one editable constant; if the one-month price rises to that or above, the line hides
   by itself so the sentence "costs more" is never false.
2. **Own progress**: already on the screen ("Your study so far", real numbers, dashes when unknown). Unchanged.
3. **Before you pay** (sheet, once per app session, only when the learner taps pay on the one-month plan and a longer
   Pro plan really costs less per month; Exam Pass is never used):
   - Title: Before you pay
   - Line: The 3-month plan costs ₹100 a month. You save ₹88.
   - Detail: You pay ₹299 once for 3 months, instead of paying the monthly price 3 times.
   - Buttons: Choose 3 months, Keep 1 month. Closing the sheet buys nothing.
   "Choose" only changes the selection; the learner taps pay again, so nothing is charged by surprise. The figures above are
   examples from test prices; real ones come from the catalogue. "Not now" stays on the pay bar as before.

No Razorpay or payment code changed. The pay button still calls `buyProduct` unchanged.

Covered by `test/pro_plan_screen_test.dart`: a fake catalogue (₹129 a month, 3 months ₹299, 12 months ₹999) on the real Pro
screen at 100% and 200% text shows the value line and, on pay, the "Before you pay" sheet with ₹100 a month and ₹88 saved.

## Analytics

Events go through the existing consent-gated client (no event without consent, none for minors, no personal data, only a
`kind` property naming the trigger): `pro_nudge_shown`, `pro_nudge_opened`, `pro_nudge_dismissed`, `pro_downsell_shown`,
`pro_downsell_taken`, `pro_downsell_kept`.

## Guardrails

No countdown, no scarcity, no fake discount, no testimonial or user count, no guilt about the learner's future. Money and
game firewall untouched: nothing here touches Sparks, games or prizes, and no price or legal text changed.
