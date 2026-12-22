# r30 feed, profiles and avatars

Branch `feat/r30-feed`. This file records what shipped, what the design is for what did not, and why.

## Shipped

- **Follow state, one source of truth.** `followStatesProvider` (Riverpod, keyed by user id) in
  `dart/hm_features/lib/src/social/application/follow_state_provider.dart`. Search results, suggested accounts and the
  public profile all read and write it, so a tap shows everywhere at once. The tap shows Following straight away; the
  server's answer then settles it (Following for a public account, Requested for a private one); a failure rolls back and
  the caller shows a calm toast. A server value from a list only fills people the learner has not acted on this session.
- **Undo repost.** `DELETE /v1/posts/{postId}/repost` (`unrepost`). Hides the learner's own repost, lowers the count on
  the original through the existing `hide` path, and is safe when there is nothing to undo. Tapping Repost again calls it.
- **Share sheet.** Tapping Share (or Share in the three-dot menu) opens an in-app sheet: squads and mates to send to, plus
  Share via (system share sheet with a `heymey.app/try?src=share&post=<id>` link). The sheet works for any `ShareObject`
  (`post`, `doubt`, others), so doubts reuse it. It talks to a `ShareToChatRepository` interface; the adapter
  `PendingChatShareRepository` is a named TODO until `POST /v1/chats/share` (feat/r30-chat) is merged, and shows a calm
  empty state until then.
- **Post menu.** Share, Save or Remove from saved, Edit post and Boost post (author), Delete post (author), Report post,
  View profile.
- **Avatars.** See below.
- **SQL 044.** See below.

## Avatars: cause and fix

Avatars are not fetched from DiceBear. The 28 catalogue pictures are bundled WebP assets (`Image.asset`, decoded at the
display size with `cacheWidth`), so they cost no network requests. Findings:

- The "?" came from `HmAvatar.initials`, which returned `?` for an empty name. Rows where the author name had not arrived,
  or was blank, drew a question mark on a flat tile. It now returns `H` and the tile colour is deterministic
  (`HmAvatar.tileColour`, a hash of the name, or the avatar key when there is no name), so the same person is always the
  same colour.
- Catalogue pictures added in Desk are fetched with `Image.network`, which keeps only the in-memory image cache and shows
  nothing while loading. A `frameBuilder` now shows the initials badge until the first frame arrives, so a list never
  shows a blank circle.
- Request count: bundled avatars, 0 per list. Remote ones, 1 per distinct picture per app run (the memory cache is keyed by
  URL and size), instead of one per row.

Not done: a disk cache (the project has no `cached_network_image`, and adding a dependency was out of scope) and prefetch
for visible lists. Both are small follow-ups if remote avatars become common.

## SQL 044: public by default

`UserSocial` has no row for an account that never touched social settings, and the app reads a missing row as public. The
column default is already `false`. A row is only written when the learner saves a bio or flips a privacy switch, and the
client sends only the field that changed. There is no "chosen" marker and `updatedAt` defaults to the insert time, so a
row that deliberately chose private cannot be told apart from anything else. `044_public_by_default.sql` therefore changes
no existing account. It pins the column default to public and prints a read-only preview of private and public counts.
Re-run 012 afterwards as usual.

## Activity inbox (notifications)

- Rows: `new_follower`, `follow_request`, `follow_accepted` (already there) plus `post_reaction`, `post_comment` and
  `post_repost`. The feed module calls the `onPostActivity` hook; the API wires it to
  `notifications.notifyPostActivity`. Each row is idempotent through its dedupe key (`post_reaction:<post>:<actor>`,
  `post_comment:<post>:<comment>`, `post_repost:<post>:<actor>`), so react, unreact, react again tells the author once.
  Nothing is written for your own posts. No push for these three kinds (the inbox is the place).
- Collapsing: `collapse()` in the notifications service folds rows of the same kind on the same post into one line
  ("Asha and 4 others reacted to your post"), read only when every one is read. `Notice.count` carries the number. A group
  split across two pages shows as two lines; the second page loads on "Show older".
- Mark read: the existing `POST /v1/me/notices/read` (all) and the per-row open endpoint.
- App: `NoticeTile` (social/presentation/notice_tile.dart) groups rows into Today / This week / Earlier, shows an unread
  dot, and puts Accept and Reject on a follow request and Follow back on a new follower, right on the row (follow state
  from the shared provider). A tap opens the post or the person. Exam alerts stay behind the existing All / Exam alerts /
  Activity chips on the Alerts screen.
- Replies and mentions: not built. The data model has no reply threading and no mention parsing, so there is nothing real
  to notify about. Adding them is a separate bolt.

## Profiles

- My profile card now shows followers and following next to the level and opens my public profile (posts and suggested
  accounts, exactly what others see) with an Edit profile button instead of Follow and Message.
- Public profile: cover with the avatar overlapping it, counts that open their lists, Follow / Following / Requested and
  Message, suggested accounts folded behind a chevron, Posts as grid or list, content width capped at 720 for tablets.
- Not built: a Reposts tab (profile reads exclude reposts and there is no endpoint that lists a person's reposts) and
  highlights.

## Edit post

`PATCH /v1/posts/{postId}`, author only, text / doubt / question only. Always allowed, always marked: the post shows
"edited" next to the time. It runs the same length rules as creating a post. `Post.editedAt` is SQL 046.

## Boost

A boost lets an author spend Sparks to lift one post to the top of For you for a few hours.

- Off by default. `boost.enabled` is 0; the founder sets the price and switches it on in Desk (Settings group "Post
  boost"). The menu shows Boost only when the server says it is on and the learner can afford it.
- Settings (all in Desk): `boost.enabled`, `boost.cost_sparks` (default 50), `boost.hours` (default 24, max 72),
  `boost.max_live_slots` (default 2, max 5). The name `boost.cost_sparks_24h` from the brief was shortened because the
  settings seed test only allows letters in a key; the hours are their own setting.
- Reach: not a score multiplier. For you is a newest-first list per exam track, so a multiplier has nothing to multiply. A
  running boost instead lifts its post into the first page for learners on the same exam, at most `max_live_slots` posts,
  never a repost. The server decides; the app sends nothing. Capped by construction.
- Firewall: Sparks are only bought. A boost is a `spend` row in `SparksLedger` (reference `boost:<postId>`, idempotent per
  `Idempotency-Key`). There is no cash-out and no transfer. A refund is a `reversal` row for exactly what was spent,
  written once (`refundedAt` on `PostBoost`), and only when moderation removed the post; the author deleting their own post
  never refunds. `SparksLedger` is a signed single-entry ledger (that is how the economy module already works), not
  double-entry. `pnpm firewall:check` is green and no firewall test changed.
- Refund timing: moderation removal is read from the moderation actions, not from a hook. The refund is written the next
  time the author's boost status is read (`GET /v1/posts/{postId}/boost`). Moderation itself is untouched: a boost never
  changes it, and a removed post stops being shown and stops being lifted straight away.
- Label: "Boosted" next to the time while it runs.
- SQL 045 creates `PostBoost` and seeds the four settings; run 012 again afterwards.

## Not done in this branch

- Replies and mentions in the inbox (no data model for them).
- A Reposts tab and highlights on profiles.
- Wiring the share sheet to `POST /v1/chats/share`: `feat/r30-chat` was not on origin when this was written, so the named
  `PendingChatShareRepository` TODO adapter stays.
- Disk cache and prefetch for remote avatars.

## Tests

- `packages/domain/test/modules/feed-unrepost.spec.ts`, `feed-boost-edit.spec.ts`, `notifications-collapse.spec.ts` (new).
- `dart/hm_features/test/follow_state_provider_test.dart`, `notice_tile_test.dart`, `post_edit_boost_test.dart`, `follow_counts_compact_test.dart` (new). `release21_shell_test.dart` now expects `H` for an empty
  name.
- Goldens: `r22_notices_*` (light and dark, 100% and 200%) will change because the activity list now has group headings and
  a new row layout; regenerate them on the CI Linux runner. The golden harness now wraps the screen in a `ProviderScope`.
