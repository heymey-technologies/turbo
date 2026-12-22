# Guardians and under-18 accounts: DPDP controls

Scope: plan v2 Phase 7, decision D-2026-11-30-11. Code: `packages/domain/src/modules/guardian`, enforcement in
`apps/api/src/platform/platform.guard.ts` and `packages/contracts/src/http/minors.ts`. This document is for the
founder and the lawyer. It is not legal advice, and the notice text needs the lawyer's approval before launch.

## Who can do what

| Age | Result |
| --- | --- |
| Under 13 | Waitlist only. Nothing is stored and no email is sent (`UNDER_13`). |
| 13 to 17 | Needs a guardian's approval first. Then a restricted account until the 18th birthday. |
| 18 and over | Normal account. An approved minor turns adult automatically on the 18th birthday (`users.minorUntil`), and the guardian loses control that day. |

## What is collected, and when

Before approval (pending record, table `GuardianRequest`):

- HMAC-SHA256 of the guardian's normalised email, keyed with the server pepper. The address itself is never stored; it
  exists in memory only to send one email.
- The child's date of birth (needed to fix the 18th birthday and check the 13 to 17 band).
- HMAC of the secret half of the approval code, HMAC of the pairing secret kept on the child's device, a public lookup
  reference, an attempt counter and timestamps.
- No account, no child email, no name and no IP address in this table.

After approval and sign-in:

- The child's own account (email, nickname, study data) as for an adult, plus `User.minorUntil`.
- `GuardianLink`: guardian id, child id, status, consent version, consent time, pause and revoke times. No email.
- Audit rows (ids, actions, consent version, and the Desk revoke reason). No guardian email.

## Consent record

- The notice is versioned in code (`GUARDIAN_NOTICE`, now `2026-11-g1`) and served by `GET /v1/guardian/notice`.
- Approval needs the current notice version, the code, a signed-in email that matches the stored hash, and the guardian's
  statement (never pre-ticked) that they are 18 or older and the parent or legal guardian. The version and time are stored
  on the link.
- A changed notice gets a new version. Existing links keep the version they consented to.

## Abuse and enumeration controls

- Approval code: a 6-character public reference plus a 6-character secret from an alphabet without look-alike letters.
  It works once, lasts 7 days, locks after 5 wrong tries and is compared in constant time. A wrong code, a wrong email
  and an unknown code give the same error.
- The request endpoint answers the same whether or not the guardian email has an account. At most 3 emails per guardian
  address per day and 5 requests per IP per hour. Disposable email domains are refused.
- A guardian cannot use the child's address and a minor cannot be a guardian.
- The pairing secret is shown once, stored only as a hash, and works once. The idempotency store keeps no copy of it.

## Restrictions enforced on the server

`isMinor` comes from the live user row on every request, not from the token, so turning 18, pausing and erasure take
effect at once. `PlatformGuard` refuses the operations in `MINOR_BLOCKED_OPERATIONS` with `MINOR_RESTRICTED`; modules
enforce the rest. There is one test per restriction in `apps/api/test/minor-enforcement.spec.ts` and
`packages/domain/test/modules/guardian.spec.ts`.

| Restriction | Where |
| --- | --- |
| No feed posting, commenting, reposting, sharing, liking or following | PlatformGuard |
| No search by name, no public profile | PlatformGuard |
| No nearby or public group discovery, no creating groups; groups only by invite code | PlatformGuard and squads module |
| No payments, no Sparks purchase (the guardian pays on their own account) | PlatformGuard |
| No referral claim or code | PlatformGuard |
| No rankings opt-in, no public leaderboards or statewide rank | PlatformGuard, plus `hideFromLeaderboards` forced on |
| No offers or research consent | users module (`MINOR_BLOCKED_CONSENTS`) |
| Only exams with audience=minor | exams module (`setMyExams`) |
| Profile date of birth must match the approved age | users module |
| No behavioural analytics | The app turns it off when `Me.isMinor` is true. No client analytics SDK is wired yet; when PostHog is added it must read `Me.isMinor`. The server has no analytics ingestion route. |

## Accounts with no saved date of birth

An email sign-in creates the account before the date of birth is saved, so the 18+ check has not run yet. Such an
account (not a guest, not an approved minor, not a Desk session) is marked `profileRequired` by `verifyAccessToken`,
from the live user row on every request (`User.profile` exists or not). `PlatformGuard` refuses every operation in
`MINOR_BLOCKED_OPERATIONS` with `PROFILE_REQUIRED` (HTTP 403, "Add your date of birth to unlock this."). Studying,
practice, reading the feed, reporting and `PUT /v1/me/profile` stay open. The profile route stores an adult date of
birth and lifts the restriction on the next request; under 18 it answers `UNDER_18` and stores nothing, so the
restriction stays. Accounts that already have a profile row are not affected.

In the app, a `PROFILE_REQUIRED` answer opens a sheet (`ProfileRequiredSheet`) that asks for the date of birth and
highest qualification (the profile needs both) and saves them. On `UNDER_18` it explains that a 13 to 17 account needs a
parent or guardian's approval and offers sign-out. Tests: `apps/api/test/minor-enforcement.spec.ts`,
`packages/domain/test/modules/users.unprofiled.spec.ts`, `dart/hm_features/test/profile_required_sheet_test.dart`.

## Guardian powers

- See study minutes this week, lamps lit and total, and last active. Never messages, posts or answers.
- Pause and resume: signs the child out and blocks sign-in until resumed.
- Withdraw consent and delete: needs a code emailed to the guardian (OTP purpose `guardian_action`). The account closes
  immediately and erasure follows the existing 7-day deletion job.
- Desk Support can see the link state (no emails) and revoke on request. The action and the reason are audited.

## Retention

| Data | Kept |
| --- | --- |
| Pending request | 7 days at most. Erased when used, declined, or by the `cleanup` job. |
| Child account data | Until deletion. Erased 7 days after a guardian withdraws consent or the child deletes. |
| `GuardianLink` row | Kept after erasure as evidence that consent was given and withdrawn (ids, version, times). The period is to be set with the lawyer. |
| Audit rows | Under the existing audit retention. |

## Open engineering items

- Study rooms have no API routes yet. When the `focus` rooms routes land, add them to `MINOR_BLOCKED_OPERATIONS` (or a
  finer rule) so minors and accounts with no saved date of birth are covered the same way.
- An account with no saved date of birth whose user answers `UNDER_18` keeps its email account (restricted, study
  only). Only a brand-new email can become a guardian-approved account, so the user must sign out and start again; the
  existing account is left for the inactive-account and deletion flows. Decide with the lawyer whether it should be
  closed automatically.
- The Flutter widget tests could not run here: two generated models in `dart/hm_api` (`set_setting_body_value.dart` and
  `setting_view_value.dart`) do not compile at the base commit. `flutter analyze` is clean.

## Open legal questions for the lawyer

1. Is email OTP of a self-declared adult enough as verifiable consent of a parent or lawful guardian under the DPDP
   Rules, or is a stronger check needed (for example a government-issued virtual token, or a small verified payment)?
   The approval step can take a stronger check without changing the rest.
2. Is it acceptable to hold the child's date of birth in the pending record for up to 7 days before consent?
3. How long must the `GuardianLink` consent record be kept after erasure, and may it be kept at all (ids and times only)?
4. Is the plain-language notice complete enough (purposes, rights, grievance route)? The wording needs the lawyer.
5. Do the restrictions satisfy the DPDP ban on tracking, behavioural monitoring and targeted advertising directed at
   children, and does any exemption apply to an education service?
6. Is a progress summary the right scope for a guardian, and must a child aged 16 or 17 be told that the guardian can
   see it? The app does not tell the child yet.
7. When a guardian asks Support by phone to revoke a link, is Support's identity check enough?
