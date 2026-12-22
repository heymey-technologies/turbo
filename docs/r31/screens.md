# R31 screen sweep

Partial audit by code search (no device run). CI is final.

## Fixed in this bolt
| Screen | Problem | Fix |
| --- | --- | --- |
| Share sheet (post, doubt) | `PendingChatShareRepository` was a stub: "No chats yet", Send always failed | Real `ApiChatShareRepository` over `POST /v1/chats/share` (squads and one-to-one chats). After sending: success toast and an "Open chat" action that opens the squad chat or the direct thread. |
| PYQ Vault | No way to ask for a missing paper | "Request this paper" card and sheet. No dedicated API route exists, so it opens a support ticket (category `other`) that staff see in Desk Support. Has "Not now". |
| Activity | Follow requests were one tap away on another screen | Follow requests strip at the top (first 3, Accept and Reject, "See all"). Grouping Today, This week, Earlier already existed. |
| Help ticket thread | Replies could not carry photos | Reply composer uses the same photo field (up to 3), sent as `imageIds`. |
| Avatars | Remote avatars popped in | `HmAvatars.prefetch` warms Flutter's image cache; initials fallback (never "?") already existed. No new dependency. |

## Checked, already fine
- Study Map "Lesson coming soon" is an honest state with a toast, not a dead tap.
- Passkey sign-in on unsupported devices shows plain copy.
- Public profile has follower and following counts, one shared follow-state provider, posts grid and suggested accounts.
- Own profile shows follower counts.

## Not done (needs a follow-up bolt)
- Reposts tab on profiles: the profile API returns `recentPosts` only; no reposts list route found.
- Reply and mention notifications: depends on the notices API kinds; not checked against the server.
- Whole-app audit of every route for overflow at 200% text, large empty space and app bar consistency.
- Goldens for the changed screens (no PNGs can be generated here).
- DiceBear fallback: initials tile is the fallback.

## Second pass
Method: code search over `dart/hm_features` (no device run).

| Check | Result |
| --- | --- |
| Raw error text (`e.toString()`, `$e`) shown to learners | None found; every screen goes through `messageOf` |
| Dead taps (`onPressed: () {}`, null handlers) | None found |
| `.when` / `switch` on async data without an error branch | None found; the checked loading fallbacks (Expo checklist, sticker code, squad chat, store numbers, my posts) all have an error and retry state |
| Today | One hero, then recall and readiness, then "More for today" (opens on the first visit each day). One overlap: the Study Map shortcut inside "More for today" repeats the hero when the hero is the Study Map. Left as is. |
| Own profile | Header card already opens the public profile, and `MyFollowCounts` sits under the XP bar. No change. |
| Public profile | Already uses the one shared `followStatesProvider` for Follow / Requested / Following, posts grid, folded suggested accounts. Added a **Reposts** tab (shown only when the person has reposts). |
| Study Map "Lesson coming soon" | Honest state with a toast. No change. |

### API answers
- Reposts listing: there is no `GET` route for a person's reposts. The profile route `GET /v1/people/{userId}` returns `recentPosts`, which includes reposts (`repostOf` set), so the tab filters that list. A full, paged reposts list would need a new route such as `GET /v1/people/{userId}/posts?kind=repost`.
- Reply and mention notifications: the server only creates `comment`, `reaction` and `repost` activity (`onPostActivity` in `packages/domain/src/modules/feed/application/feed-service.ts`) plus follows. There are no comment-reply or mention kinds and no mention parsing. Both are missing server work, so nothing was added in the app.

### Still not done
- A shared scaffold / section header pass (item 3): `HmScreen`, `HmCard`, `HmEmptyView`, `HmErrorView` and `HmBentoHero` already exist and the screens above use them. I did not find a second system to remove.
- Goldens: `test/r31_golden_test.dart` covers the request-paper card, follow strip and share sheet at 100% and 200% text in light and dark. PNGs are not committed; generate them on Linux with `--update-goldens`. A 200% overflow check runs inside each golden test.
