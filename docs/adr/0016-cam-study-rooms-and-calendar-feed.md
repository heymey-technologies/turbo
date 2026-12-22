# ADR 0016: Cam study rooms over peer-to-peer WebRTC, and a calendar subscription feed without OAuth

- Status: proposed (pending founder review in the daily approval list)
- Date: 2026-11-30
- Module: `focus` (extends ADR 0015)

## Context

Plan v2 section 4 asks for cam study rooms and calendar sync. The founder's rule is that the product stays free and
open source: no paid video service, and it must run on Vercel Hobby and the Supabase free tier. Vercel Functions cannot
hold websockets, and a media server (LiveKit, Daily) costs money or a server we would have to run.

## Decision

1. **Cam study rooms are a WebRTC mesh of at most 6 people.** Each phone connects directly to every other phone with
   the `flutter_webrtc` package (MIT). With 6 people each phone sends 5 low-resolution streams (320x240, 15 fps), which
   is the practical limit for a budget phone; that is why the cap is 6.
2. **Signalling goes through the API, with Postgres as the source of truth.** Tables `Room`, `RoomPeer` and
   `RoomSignal` (in `focus.prisma`, because a schema file must match its owning module). The app polls
   `GET /v1/rooms/{id}/signals` every 1.5 seconds only while the room screen is open, and posts offers, answers and ICE
   candidates to `POST /v1/rooms/{id}/signals` (at most 8 KB, 240 a minute per person per room). Reading a signal marks
   it read; the cleanup job deletes signals 10 minutes after they are sent and closes rooms past their end time.
3. **NAT traversal uses free public STUN servers** (Google and Cloudflare by default, setting `rooms.stun_urls`).
   A TURN relay is optional (settings `rooms.turn_url`, `rooms.turn_username`, `rooms.turn_credential`, blank by
   default). Without TURN some strict networks (some mobile carriers, some college Wi-Fi) will not connect; the app
   then shows the person as "connecting". Adding TURN is a founder decision because a relay is not free.
4. **Server-timed and honest.** The room's `endsAt` is set by the server when it opens; the app shows the timer against
   the server's clock. A person counts as present only while they keep polling (30 seconds), so the room never shows
   people who are not there.
5. **Safety.** Adults only: every learner room route is in `MINOR_BLOCKED_OPERATIONS` and the focus module refuses
   minors again. Squad rooms are for squad members; other rooms need the invite code (knowing the room id is not
   enough). Camera and microphone are off by default and each has its own reason screen before the Android permission.
   Nothing is recorded and no media passes through HeyMey. People can mute others on their own phone, report the room
   (moderation target kind `room`; a room a moderator acts on is hidden and closed to joins), and leave. The owner can
   remove a person (who cannot rejoin) or end the room. Desk can close any room (audited, role MODERATOR or ADMIN).
6. **Calendar sync is a private subscription feed, not OAuth.** `POST /v1/me/calendar-feed` makes a 256-bit random
   token, shown once; only its SHA-256 hash is stored (`CalendarFeed`). `GET /v1/calendar/{token}.ics` is public, finds
   the hash by a unique index, compares in constant time, and returns exam dates and the next 14 days of open planner
   tasks (laid out from 18:00 India time). It is cached privately for 15 minutes, never indexed, and the token is never
   logged. A new link replaces the old one; the learner can turn it off.

## Consequences

- No paid service and no Google Cloud project are needed. The cost is polling load: about 40 requests a minute per
  person in a room. The IP-wide default rate limit (300 a minute) can be hit when many people in one room share one
  public IP; measure before wide release.
- Mesh does not scale past a handful of people; larger rooms would need a media server and a new ADR.
- Anyone holding a calendar link can read the exam dates and task names in it; the app says so plainly.
