# r30: WhatsApp-style squad chat

Owner: Koottam (squads module). Reviewed by Kaaval (moderation, privacy) and Vizhi.

## What it does

Squad chat now behaves like a WhatsApp group.

- **Ticks.** One grey tick: sent. Two grey ticks: every member has fetched it. Two yellow ticks (`HmPalette.gold`): every
  member who has read receipts on has opened the chat since the message. "Message info" lists who has it and who has seen it.
- **Long-press.** The message is selected and a quick reaction bar appears (six emoji and a "+" for more). The app bar is
  replaced by a selection bar: reply, forward, star, delete, copy and a 3-dot menu (pin for admins, report for other
  people's messages, message info for mine). Tapping more messages selects several. Swiping a bubble right replies.
- **Reply quote, forwarded label, reactions under the bubble, starred messages screen, pinned banner** (one pinned message,
  admins only).
- **Delete.** For me hides it from my view only. For everyone: the sender for 48 hours (`DELETE_FOR_EVERYONE_MS`), an admin
  at any time. The bubble becomes "This message was deleted" and its text and photo are no longer sent by the server.
- **Squad info.** Description (admins edit), group icon (picked from the in-app gallery of 16, never an uploaded photo; a
  default is assigned at creation), members with an Admin badge, add members (admins; people who follow each other, never
  under-18 accounts), remove member (admins; only the captain removes another admin), make or remove admin, leave, delete
  squad (admins, with confirm), mute, who is studying now.
- **System lines.** "X created this squad", "X added Y", "X removed Y", "X left", "X made Y an admin", "X changed the group
  icon", "X changed the group description", "X is now an admin".
- **Last admin leaves.** The member who has been here longest becomes admin (and captain, so the squad keeps an owner).
  **Last member leaves:** the squad, its messages and its photos are deleted.
- **Photos.** Input bar: emoji, text, clip, and a camera that turns into send once there is text. The phone resizes to
  1600 px, turns the photo upright, re-encodes as JPEG with no EXIF and uploads it straight to the private `chat-images`
  bucket with a signed URL. Text (and the caption) still goes through `chatProblem` and moderation.
- **Presence.** A green dot and "N active" for people who are active now (seen in the last 90 seconds), and "Last seen" in
  the member list, according to each person's setting.
- **Share cards.** Any object can be shared into a squad or a one-to-one chat as a preview card that opens the object.

Nothing here touches Sparks, Points or money. The firewall is not involved.

## Privacy settings (Chat privacy screen, `/v1/chats/privacy`)

| Setting | Values | Default |
| --- | --- | --- |
| Last seen and active | `everyone`, `contacts` (mutual follows), `nobody` | `contacts` |
| Read receipts | on, off | on |

- Like WhatsApp the last seen setting is mutual: if you choose `nobody`, you do not see anyone else's last seen.
- Read receipts off: you do not send "seen" (your `lastSeenReceiptAt` is never written), and your own messages never show
  yellow ticks or the "read by" list.
- `lastSeenAt` is written from signed-in activity by `PresenceInterceptor`, at most once a minute (an in-memory guard plus a
  conditional update). Under-18 accounts are never written, never shown and never shown anything.
- Deviation to confirm with Kaaval and the founder: rule "privacy toggles default to private" is applied to last seen
  (`contacts`, not `everyone`). Read receipts default to on, because without it nobody ever sees the second tick.

Under-18 accounts (CLAUDE.md rule 3): `getChatPrivacy`, `setChatPrivacy`, `getChatPresence` and `shareToChat` are in
`MINOR_BLOCKED_OPERATIONS`. A minor cannot add members, cannot share, and is never added by name (invite code only, as
before). Squad membership, ticks and replies for a minor are unchanged.

## Endpoints

All writes need `Idempotency-Key` and are rate limited per user. Contract: `packages/contracts/src/http/chat.ts`,
`routes-chat.ts`, `squads.ts`.

| Method and path | operationId | Who |
| --- | --- | --- |
| `GET /v1/squads/{id}/messages` | `squadMessages` | member. Returns `{items, pinned}` and marks the chat delivered for me. Poll about every 5 s. |
| `POST /v1/squads/{id}/messages` | `postSquadMessage` | member. `{body, replyToId?, imageId?}` |
| `POST /v1/squads/{id}/images` | `createChatImageUpload` | member. Signed upload URL for one photo; send the returned `imageId` in the message. 503 `IMAGE_UPLOADS_DISABLED` without storage settings. |
| `POST /v1/squads/{id}/read` | `markSquadRead` | member. Read up to now; sends "seen" only with receipts on. |
| `POST /v1/squads/messages/{id}/react` | `reactToSquadMessage` | member. `{emoji}` or null; the same emoji again removes it. |
| `POST /v1/squads/messages/{id}/star` | `starSquadMessage` | member. Private to me. |
| `POST /v1/squads/messages/{id}/delete` | `deleteSquadMessage` | `{scope: me or everyone}` |
| `GET /v1/squads/messages/{id}/info` | `squadMessageInfo` | sender only |
| `POST /v1/squads/messages/{id}/report` | `reportSquadMessage` | unchanged |
| `GET /v1/chats/starred` | `starredChatMessages` | me |
| `POST /v1/squads/{id}/pin` | `pinSquadMessage` | admin |
| `POST /v1/squads/{id}/info` | `updateSquadInfo` | admin. `{description?, iconKey?}` |
| `POST /v1/squads/{id}/members` | `addSquadMembers` | admin. Returns who was added and who was skipped, with a reason. |
| `POST /v1/squads/{id}/members/{userId}/remove` | `removeSquadMember` | admin |
| `POST /v1/squads/{id}/members/{userId}/admin` | `setSquadAdmin` | admin |
| `POST /v1/squads/{id}/leave` | `leaveSquad` | member. Returns `{ok, squadDeleted}`. |
| `POST /v1/squads/{id}/delete` | `deleteSquad` | admin |
| `POST /v1/squads/{id}/mute` | `muteSquad` | member |
| `POST /v1/chats/forward` | `forwardChatMessages` | up to 5 messages to up to 5 squads or people. Text and share cards only; photos are skipped. |
| `POST /v1/chats/share` | `shareToChat` | see below |
| `GET` and `POST /v1/chats/privacy` | `getChatPrivacy`, `setChatPrivacy` | me |
| `GET /v1/chats/presence?userIds=a,b` | `getChatPresence` | up to 50 ids, as far as each person allows |

New error codes: `CHAT_NOT_ADMIN` (403), `CHAT_DELETE_EXPIRED` (403).

## Sharing into a chat (for the feed agent)

`POST /v1/chats/share`

```json
{
  "targetType": "squad | direct | person",
  "targetId": "squad id | one-to-one chat id | user id",
  "objectType": "post",
  "objectId": "the object's id",
  "title": "Preview title, up to 80 characters",
  "subtitle": "Optional, up to 140 characters",
  "note": "Optional message, up to 300 characters"
}
```

- `objectType` is a short lowercase word (`post`, `doubt`, `topic`, `lesson`, `mock`, or your own); `objectId` is
  letters, digits, `_` or `-`, up to 64 characters.
- `person` opens (or creates) the one-to-one chat first, under the normal direct message rules (`DM_NOT_ALLOWED` when
  they do not follow each other and do not take messages from anyone). `direct` needs an existing chat id.
- `note`, `title` and `subtitle` go through the same text filter as chat (no phone numbers, links, emails or handles); a
  failure is `422 SQUAD_MESSAGE_BLOCKED`. Under-18 accounts get `403` (`shareToChat` is in `MINOR_BLOCKED_OPERATIONS`).
- Response: `{targetType: "squad" | "direct", targetId, messageId}`.
- The preview is drawn by `ChatShareCard`. Tapping it calls `chatShareOpenerProvider` (a `Provider` that holds
  `Future<bool> Function(BuildContext, ChatShare)`). **The app shell must override it** with navigation per `objectType`
  (return false for an unknown type; the card then says it cannot be opened from here). The squads module never imports
  the feed.
- One-to-one chats carry a share as a message whose text starts with `[[hm-share]]` followed by JSON; the thread screen
  and the chat list decode it (`parseDirectShare`). It is encrypted at rest like any other direct message.

Flutter helper for callers: `HmApi.shareToChat(targetType:, targetId:, objectType:, objectId:, title:, subtitle:, note:)`.

## Where it lives

- SQL: `041_chat_squad_features.sql`, `042_chat_privacy.sql`, `043_chat_images_bucket.sql`. 012 and the reset script
  also know the `chat-images` bucket and its restrictive policy.
- Prisma: `packages/db/prisma/schema/squads.prisma` (new columns on `Squad`, `SquadMember`, `ChatMessage`; new tables
  `ChatMessageReaction`, `ChatMessageStar`, `ChatMessageHidden`, `ChatPrivacy`).
- Domain: `packages/domain/src/modules/squads/application/chat-service.ts` (rules), `infrastructure/prisma-chat-store.ts`,
  `createChatModule` in `index.ts`; tests in `packages/domain/test/modules/chat-features.spec.ts`.
- API: `apps/api/src/http/squads/chat.controller.ts`, `presence.interceptor.ts`, `squads.http-module.ts` (`CHAT_API`).
- Flutter: `dart/hm_features/lib/src/squad/` (`application/chat_models.dart`, `squad_chat_controller.dart`,
  `presentation/chat/*`); API calls in `dart/hm_core/lib/src/net/hm_api.dart`.

## Run and configure

Run in the Supabase SQL editor (staging first), in order: `041`, `042`, `043`, then re-run `012_rls_grants.sql` so the
new tables are locked down with the rest. Each ends with a verification select.

Environment: nothing new. Photos need the existing `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` (the same ones the feed
uses). Without them photo sending is switched off and the app says so; text still works.

## Known limits

- No sockets: the chat polls every 5 seconds while open. Ticks and reactions arrive on the next poll.
- Photos cannot be forwarded, and photos in one-to-one chats are not supported (direct messages are text only).
- Moderation applies to text. Photos are not scanned; members report them and moderators act on the message.
- Squad "delivered" means the member's app fetched the chat; there is no push receipt.
- Muted squads still count in the unread badge total (only the list row is dimmed).
