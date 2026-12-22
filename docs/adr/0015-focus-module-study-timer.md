# ADR 0015: `focus` module for the Study Timer, and app blocking on Android only

- Status: accepted (pending founder review in the daily approval list)
- Date: 2026-11-29
- Bolts: BOLT-0133 (squads), BOLT-0134 (focus)

## Context

Aspirants asked for a study timer with subject-wise hours, a daily planner, and accountability with friends.
CLAUDE.md section 4 asks for a `focus` module (Study Rooms) with an ADR first.

## Decision

1. **New `focus` module** owns `FocusSession`, `StudyTask` and `FocusSettings`. It has no dependencies on other modules.
   The API controller joins focus data with squads (studying now, weekly hours) and with exams (D-day countdown),
   so modules stay independent.
2. **Server timing.** The server records each session's start. A finished session's focus time is the phone's
   count, capped at the real elapsed time and at 4 hours. Starting a new session closes any running one.
3. **Honesty and the firewall.** The timer gives no Sparks, Points or anything worth money. Missing a day resets
   nothing. Rankings are by squad, using only the hours of members who chose to share them (on by default, can be turned
   off per squad).
4. **App blocking is Android only.** It uses Usage Access to see the app in front, and "display over other apps" to
   bring HeyMey back when a non-allowed app opens during a session. This runs as a foreground service with a visible
   notification and stops when the session ends. The allow-list stays on the phone. The web app and iPhone (web app)
   cannot block apps; they show this plainly.
5. **Chat delivery** uses short polling (every few seconds while the chat is open) until Supabase Realtime is added;
   the server stays authoritative either way.

## Consequences

- Sideloaded APK only: Google Play would need a policy review for Usage Access before store release.
- Push for wake-up nudges waits for live FCM; nudges show in the app until then.
