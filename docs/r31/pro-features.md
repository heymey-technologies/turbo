# Pro feature lines (default)

The Pro screen shows the lines Desk saves in the catalogue (`proFeatures`). When Desk has saved none, the app shows
these. They are in `defaultProFeatures` in
`dart/hm_features/lib/src/store/presentation/pricing/pro_plan_carousel.dart`. Keep this file and that list the same.

If `docs/r31/pro-policy.md` exists on the Pro agent's branch, it wins: change the lines here and in code to match it.

1. Unlimited daily practice
2. Every full mock with a section report and percentile
3. All previous-year papers with explanations
4. Readiness trend and weak topics
5. Up to 3 exam tracks
6. Listen audio lessons
7. A bigger AI doubt allowance
8. Full study statistics
9. Avatar backgrounds, premium frames and skins

Rules for these lines

- No numbers we cannot back up. "Bigger" is fine, "5x bigger" is not.
- A line is only listed as missing (with a cross) when Desk adds it to the excluded list. The app never invents one.
- "Best value" on a plan is computed in the app from the stored prices (lowest price per month, and only when it is
  cheaper than paying month by month). It is not a server badge and cannot be set by hand.
