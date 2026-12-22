# r32: one chat for squads and one-to-one

Owner: Koottam (squads module). Reviewed by Kaaval (moderation, privacy) and Vizhi.

## Layout (both chats)

Own messages sit on the right in the brand colour, other people's on the left in a neutral colour. A bubble is at most
78% of the row width. Consecutive messages from one sender form a run: 2 dp apart inside a run, 10 dp between runs, a
small tail on the first bubble, and in squads the sender name and picture only on the first bubble of another person's
run. Date lines say Today, Yesterday, then the date. System lines are centred. `ChatTimeline` (`chat_timeline.dart`)
builds the rows and `ChatBubble` draws them, so both chats look the same.

## One-to-one parity

The one-to-one thread now uses the same controller, bubble, input bar, selection bar and sheets as the squad chat
(`ChatBackend`: `SquadChatBackend`, `DirectChatBackend`). It has ticks (sent, delivered, yellow when seen), reply,
reactions, star, delete for me or for everyone (sender, 48 hours), copy, forward (text only), pin (either person),
photos with the clip and camera, emoji, report, and last seen and active as both people allow. The disappearing timer
is unchanged.

## Endpoints (all writes: PlatformGuard, `Idempotency-Key`, per-user rate limit, blocked for under-18)

| Method and path | operationId |
| --- | --- |
| `POST /v1/chats/direct/{chatId}/messages` | `sendDirectMessage` now takes `replyToId?`, `imageId?`, `forwarded?` |
| `POST /v1/chats/direct/{chatId}/images` | `createDirectChatImageUpload` |
| `POST /v1/chats/direct/{chatId}/pin` | `pinDirectMessage` |
| `POST /v1/chats/direct/messages/{id}/react` | `reactToDirectMessage` |
| `POST /v1/chats/direct/messages/{id}/star` | `starDirectMessage` |
| `POST /v1/chats/direct/messages/{id}/delete` | `deleteDirectMessage` |

`GET .../messages` returns `{items, pinned, presence, muted, disappearSeconds, person}`. Each item has `kind`, `tick`,
`replyTo`, `forwarded`, `reactions`, `starred`, `deleted`, `imageUrl`.

## Privacy and security

- Text and captions stay AES-256-GCM encrypted; they pass the same text rules and moderation as before. Message text is
  never logged.
- Photos live in the private `chat-images` bucket under `direct/<chatId>/`, uploaded with a signed URL and read through
  signed URLs. The server checks the object exists, its type and size (5 MB), and that it was not used before.
- Only the two people in a chat can read, react to, star, delete, pin or report its messages (`NOT_FOUND` otherwise).
- Seen (yellow) needs read receipts on for both people. Last seen and active follow each person's setting and are
  mutual: if I hide mine, I do not see theirs.
- Reactions, stars and "delete for me" reuse the squad chat tables (no foreign key, ids are unique).

## SQL

`infra/supabase/sql/064_direct_chat_parity.sql` (columns), `065_direct_chat_image_index.sql` (unique photo path).
Both are idempotent. Run 064 before deploying the API.
