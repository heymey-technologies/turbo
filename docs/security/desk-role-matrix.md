# Desk role matrix and least-privilege review

Reviewed by Kaaval, 2026-12-08. Founder and lawyer approve. The founder's team shares one Admin account today; this review
sets what each separate staff account may do once the team has its own.

## Rule

- ADMIN is for the founder or whoever the founder names. Nobody else gets admin power.
- Every Desk route checks the role in the handler, before the body is parsed. `PlatformGuard` only proves "a Desk session with
  some Desk role". The route checks are asserted by `apps/api/test/desk-role-matrix.spec.ts` (each route, each role) and
  `apps/api/test/staff-roles.spec.ts` (staff management).
- Admin-only means the handler tests `roles.includes("ADMIN")`. Permission-keyed routes use the editable role-permission matrix
  (`RolePermission` table, defaults in `infra/supabase/sql/014_seed_settings.sql`) and ADMIN always passes.
- Roles ride in the access token. Removing a role therefore also ends that person's sessions.

## Roles and what each is for

| Role | Daily work | Never |
| --- | --- | --- |
| SUPPORT_AGENT | Support tickets, user lookup, guardian cases, challenge codes | Finance, moderation decisions, content, settings |
| MODERATOR | Moderation queue, feed hide/restore, study room close | Support, finance, content |
| REVIEWER | Review queue, paper-question review, bulk verify | Studio authoring, ops settings |
| CREATOR | Studio (lessons, questions), syllabus topics, media signing | Publishing decisions, ops |
| PUBLISHER | Nothing in Desk now. Its Expo tools were retired in December 2026 (D-2026-12-23-01). | Everything |
| OPS | Tracks, syllabus, papers, coverage, exam alerts, mocks, switches, growth, cosmetics | Feature flags, platform settings, staff, finance, audit |
| FINANCE | Payments, refunds, finance summary and export, Sparks overview, AI usage | Everything outside money |
| INSTITUTION_ADMIN | Their own institution (membership checked in the database) | Any other institution, all Desk areas |
| ADMIN | Everything below, plus the admin-only list | |

Admin-only today: staff list, grant, revoke, switch off, lookup by email, reset authenticator, role definitions, audit log
read and export, feature flags, platform settings, billing products and promos, institution onboarding.

## Findings

Severity is the harm if a non-admin or a compromised account used the gap.

| # | Sev | Finding | Status |
| --- | --- | --- | --- |
| 1 | High | Any Admin could give ADMIN to any account with no reason, and from a Desk session of any age. The `role.grant` audit row carried no reason. | Fixed: reason of 10+ characters required for ADMIN, kept in the audit row; the Desk sign-in must be at most 30 minutes old (`DESK_REAUTH_REQUIRED`). |
| 2 | High | Giving a role by email created an account for an email that had never signed in. A typo, or a stranger who later signed up with that address, would hold the role. | Fixed: grant never creates an account (`USER_NOT_FOUND`); the teammate signs up first. Under-18 accounts are refused (`ROLE_NOT_ALLOWED`). |
| 3 | High | An Admin could change their own roles, and re-key their own authenticator (a stolen Admin session could swap the second factor). | Fixed: `SELF_ROLE_EDIT` on own grant, own non-ADMIN revoke and own authenticator reset; own ADMIN removal stays `SELF_LOCKOUT`. |
| 4 | Medium | The staff-management use cases trusted the controller. A token that still said ADMIN after the role was removed (up to the access-token lifetime) could still grant roles. | Fixed: grant, revoke and lookup re-read the caller's roles from the database (`FORBIDDEN`). Revoke also ends the person's sessions. |
| 5 | Medium | `FINANCE` is a Desk role with its own permissions, but was missing from the roles an Admin may give, so the team could not create a separate finance account and was pushed toward sharing Admin. | Fixed: `StaffRole` now lists every Desk role. `staff-roles.spec.ts` fails if `StaffRole`, `DESK_ROLES` and the editable role list drift apart. |
| 6 | Medium | A role-permission edit could hand `staff.manage`, `audit.view` or `audit.export` to another role. Today the routes check the ADMIN role so the keys do nothing, but one later change to a handler would have made the edit an escalation. | Fixed: those three keys can only belong to ADMIN (`PERMISSION_INVALID`). |
| 7 | Medium | Role changes were not guaranteed to be tied to a fresh authenticator sign-in. | Fixed for ADMIN grant, ADMIN revoke, authenticator reset and role-permission edits. |
| 8 | Low | Revoke accepted any role name, including learner roles. | Fixed: Desk roles only (`ROLE_NOT_ALLOWED`). |
| 9 | Low | Admins found people only by scrolling the staff list, which lists staff only. A new teammate is not on it. | Added `POST /v1/desk/admin/staff/lookup`: exact email, 20 per 10 minutes per Admin, audit row without the email address. |
| 10 | Info | Last Admin: already refused (`LAST_ADMIN`), disabled Admins do not count. Kept and tested. | Kept. |
| 11 | Info | The `ops.flags` permission is ticked for OPS in the seed matrix but no route uses it; feature flags are Admin-only by role. Ticking it does nothing. | Open, UI should not show it as an OPS ability. |
| 12 | Info | Two-person approval for ADMIN grants is not built. The controls are: live Admin, fresh authenticator sign-in, written reason, audit row, and the audit log is Admin-only. | Open, founder decision. A pending-grant table needs a new SQL file and a second Admin to confirm. |
| 13 | Low | Ops could unmask learner email addresses in the Users directory, which Ops work does not need. | Fixed: `reveal-email` is Support and Admin only. |

## What the role-definition screen does and does not control

The editable role-permission matrix (`POST /v1/desk/admin/role-permissions`) is read only by the routes that call
`requirePermission`: finance (view, export, refund), the Growth screens (`growth.view`), Exam Alert and track editing keys,
challenge and code redemption keys, and the AI usage screen. Studio, Review, Ops, Support, Moderation, Papers, Syllabus and
the other content areas use roles written in the handlers. Ticking or unticking a permission for a role does not change those
areas; their roles change only in code, and `desk-role-matrix.spec.ts` pins them. This was left as is on purpose (no refactor in
this change). The keys `staff.manage`, `audit.view` and `audit.export` cannot be given to any role but ADMIN, and `ops.flags`
is ticked for OPS in the seed but no route reads it: flag and platform-setting writes are Admin only by role.

Growth: FINANCE holds `growth.view` in the seed, and it does grant `GET /v1/desk/growth/engagement` and
`/v1/desk/growth/insights` (money and engagement numbers). It does not reach `GET /v1/desk/growth`, which is Ops and Admin.
Removing the key would take those two screens from Finance, so it stays; an Admin can untick it.

Read access kept deliberately: CREATOR reads `GET /v1/desk/syllabus/:examCode` (it must pick a topic for a lesson) and
`GET /v1/desk/studio/topics` is shared with Reviewer and Ops (question filters). Studio items, summary and drafts are
Creator and Admin only; Reviewer and Ops do not list them.

## Routes that are broader than the name suggests (reviewed, kept)

- `POST /v1/desk/ops/content-publish` (Ops, Admin): bulk publish of lessons and questions from the coverage screen. Part of
  Ops' coverage work. Content still needs `verified` items; the Automation log (Ops) can undo in bulk.
- `POST /v1/desk/questions/bulk`, `POST /v1/desk/paper-questions/bulk-verify`, `bulk-unpublish` (Reviewer, Ops, Admin): review work.
- `POST /v1/desk/ops/switches` (Ops, Admin): emergency kill switches, so Ops can act at night. Feature flags stay Admin-only.
- `POST /v1/desk/finance/payments/:id/refund` (Finance, Admin): `finance.refund` key; Admin passes an extra override flag to the
  finance use case for the larger amounts.
- `POST /v1/desk/guardian/:childId/revoke` (Support, Admin): withdrawing guardian consent is a DPDP request Support handles.
- `GET /v1/desk/users...` (Support, Ops, Admin): masked emails. `reveal-email` (reason required, audited) is now Support and
  Admin only; Ops no longer unmasks learner emails (finding 13).

## Giving a teammate a role

1. The teammate signs up in the app with their own email.
2. An Admin opens Staff, looks the person up by exact email (`POST /v1/desk/admin/staff/lookup`), and gives the role
   (`POST /v1/desk/admin/staff/grant`).
3. The teammate signs in to Desk with their email code and sets up an authenticator.
4. For ADMIN, the Admin signs in to Desk again first if their session is older than 30 minutes, and writes a reason.

## Route matrix

Admin passes every route. Roles listed are the others that pass; every role not listed gets `FORBIDDEN`. Institution routes
(`/v1/desk/institutions/...`, `/v1/institutes/...`) check "Admin, or INSTITUTION_ADMIN of that institution" in the domain and
are covered by `desk-role-gate.spec.ts`. `/v1/desk/notifications` and `/v1/desk/tours` return only the caller's own data.

### ai

| Route | Roles besides Admin |
| --- | --- |
| `GET /v1/desk/ai/usage` | Finance |

### payments

| Route | Roles besides Admin |
| --- | --- |
| `GET /v1/desk/payments` | Finance |

### billing

| Route | Roles besides Admin |
| --- | --- |
| `GET /v1/desk/billing/products` | Finance |
| `POST /v1/desk/billing/products/:productId` | none (Admin only) |
| `POST /v1/desk/billing/products/:productId/promo` | none (Admin only) |
| `POST /v1/desk/billing/products/:productId/promo/end` | none (Admin only) |

### finance

| Route | Roles besides Admin |
| --- | --- |
| `GET /v1/desk/finance/payments` | Finance |
| `GET /v1/desk/finance/payments/:purchaseId` | Finance |
| `POST /v1/desk/finance/payments/:purchaseId/refund` | Finance |
| `GET /v1/desk/finance/summary` | Finance |
| `GET /v1/desk/finance/attention` | Finance |
| `GET /v1/desk/finance/reconciliation` | Finance |
| `GET /v1/desk/finance/export` | Finance |

### questions

| Route | Roles besides Admin |
| --- | --- |
| `GET /v1/desk/questions` | Reviewer, Creator, Ops |
| `POST /v1/desk/questions/bulk` | Reviewer, Ops |

### media

| Route | Roles besides Admin |
| --- | --- |
| `POST /v1/desk/media/sign` | Reviewer, Creator, Ops |

### ops

| Route | Roles besides Admin |
| --- | --- |
| `GET /v1/desk/ops/changes` | Ops |
| `GET /v1/desk/ops/content-coverage` | Ops |
| `POST /v1/desk/ops/content-publish` | Ops |
| `GET /v1/desk/ops/mocks` | Ops |
| `POST /v1/desk/ops/mocks/build` | Ops |
| `GET /v1/desk/ops/summary` | Ops |
| `GET /v1/desk/ops/alert-drafts` | Ops |
| `POST /v1/desk/ops/alert-drafts` | Ops |
| `POST /v1/desk/ops/alert-drafts/:draftId/approve` | Ops |
| `POST /v1/desk/ops/alert-drafts/:draftId/discard` | Ops |
| `GET /v1/desk/ops/alerts` | Ops |
| `GET /v1/desk/ops/flags` | Ops |
| `POST /v1/desk/ops/flags` | none (Admin only) |
| `POST /v1/desk/ops/switches` | Ops |
| `GET /v1/desk/ops/settings` | Ops |
| `POST /v1/desk/ops/settings` | none (Admin only) |
| `GET /v1/desk/ops/distracting-apps` | Ops |
| `POST /v1/desk/ops/distracting-apps` | Ops |
| `POST /v1/desk/ops/distracting-apps/remove` | Ops |

### paper-questions

| Route | Roles besides Admin |
| --- | --- |
| `POST /v1/desk/paper-questions/bulk-verify` | Reviewer, Ops |
| `POST /v1/desk/paper-questions/bulk-unpublish` | Reviewer, Ops |
| `GET /v1/desk/paper-questions` | Reviewer, Ops |
| `POST /v1/desk/paper-questions/approve-auto-checked` | Reviewer, Ops |
| `PATCH /v1/desk/paper-questions/:id` | Reviewer, Ops |
| `POST /v1/desk/paper-questions/:id/decision` | Reviewer, Ops |
| `POST /v1/desk/paper-questions/:id/topic` | Reviewer, Ops |

### automation-log

| Route | Roles besides Admin |
| --- | --- |
| `GET /v1/desk/automation-log` | Ops |
| `POST /v1/desk/automation-log/undo` | Ops |

### paper-sources

| Route | Roles besides Admin |
| --- | --- |
| `GET /v1/desk/paper-sources` | Ops |
| `POST /v1/desk/paper-sources/:id/enabled` | Ops |
| `POST /v1/desk/paper-sources/:id/run` | Ops |

### papers

| Route | Roles besides Admin |
| --- | --- |
| `GET /v1/desk/papers/coverage` | Ops |
| `GET /v1/desk/papers/unplaced` | Ops |
| `POST /v1/desk/papers/assign` | Ops |
| `POST /v1/desk/papers/add` | Ops |
| `GET /v1/desk/papers` | Ops |
| `POST /v1/desk/papers/bulk` | Ops |
| `POST /v1/desk/papers/:paperId/status` | Ops |
| `GET /v1/desk/papers/service` | Ops |
| `POST /v1/desk/papers/run` | Ops |
| `POST /v1/desk/papers/rekey` | Ops |

### review

| Route | Roles besides Admin |
| --- | --- |
| `GET /v1/desk/review/summary` | Reviewer |
| `GET /v1/desk/review/queue` | Reviewer |
| `GET /v1/desk/review/questions/:questionId` | Reviewer |
| `GET /v1/desk/review/lessons/:lessonId` | Reviewer |
| `POST /v1/desk/review/decisions` | Reviewer |
| `GET /v1/desk/review/reports` | Reviewer |
| `POST /v1/desk/review/reports/:reportId/status` | Reviewer |

### studio

| Route | Roles besides Admin |
| --- | --- |
| `GET /v1/desk/studio/summary` | Creator |
| `GET /v1/desk/studio/items` | Creator |
| `GET /v1/desk/studio/topics` | Reviewer, Creator, Ops |
| `GET /v1/desk/studio/questions/:questionId` | Creator |
| `GET /v1/desk/studio/lessons/:lessonId` | Creator |
| `POST /v1/desk/studio/questions` | Creator |
| `POST /v1/desk/studio/lessons` | Creator |
| `POST /v1/desk/studio/submit` | Creator |
| `POST /v1/desk/studio/import` | Creator |

### cosmetics

| Route | Roles besides Admin |
| --- | --- |
| `GET /v1/desk/cosmetics` | Ops |
| `POST /v1/desk/cosmetics` | Ops |
| `POST /v1/desk/cosmetics/artwork-ticket` | Ops |

### sparks

| Route | Roles besides Admin |
| --- | --- |
| `GET /v1/desk/sparks/overview` | Finance |
| `GET /v1/desk/sparks/ledger` | Support, Finance |

### growth

| Route | Roles besides Admin |
| --- | --- |
| `GET /v1/desk/growth/engagement` | Ops, Finance |
| `GET /v1/desk/growth/insights` | Ops, Finance |
| `GET /v1/desk/growth` | Ops |

### exam-changes

| Route | Roles besides Admin |
| --- | --- |
| `GET /v1/desk/exam-changes` | Ops |
| `POST /v1/desk/exam-changes/:changeId/approve` | Ops |
| `POST /v1/desk/exam-changes/:changeId/reject` | Ops |

### challenges

| Route | Roles besides Admin |
| --- | --- |
| `GET /v1/desk/challenges` | Publisher, Ops |
| `POST /v1/desk/challenges` | Ops |
| `POST /v1/desk/challenges/:challengeId` | Ops |
| `POST /v1/desk/challenges/:challengeId/publish` | Ops |
| `POST /v1/desk/challenges/:challengeId/archive` | Ops |

### expo (retired December 2026; Desk no longer calls these routes)

| Route | Roles besides Admin |
| --- | --- |
| `GET /v1/desk/expo/questions` | Publisher, Ops |
| `POST /v1/desk/expo/questions` | Publisher, Ops |

### sticker-codes (retired December 2026; Desk no longer calls these routes)

| Route | Roles besides Admin |
| --- | --- |
| `GET /v1/desk/sticker-codes/:code` | Support, Ops |
| `POST /v1/desk/sticker-codes/redeem` | Support, Ops |

### stall

| Route | Roles besides Admin |
| --- | --- |
| `GET /v1/desk/stall` | Support, Ops |

### feed

| Route | Roles besides Admin |
| --- | --- |
| `GET /v1/desk/feed` | Moderator |
| `POST /v1/desk/feed/bulk` | Moderator |
| `POST /v1/desk/feed/hide` | Moderator |

### guardian

| Route | Roles besides Admin |
| --- | --- |
| `GET /v1/desk/guardian/:childId` | Support |
| `POST /v1/desk/guardian/:childId/revoke` | Support |

### institutions

| Route | Roles besides Admin |
| --- | --- |
| `POST /v1/desk/institutions/onboard` | none (Admin only) |

### moderation

| Route | Roles besides Admin |
| --- | --- |
| `GET /v1/desk/moderation/summary` | Moderator |
| `GET /v1/desk/moderation/cases` | Moderator |
| `GET /v1/desk/moderation/cases/:caseId` | Moderator |
| `POST /v1/desk/moderation/cases/:caseId/decide` | Moderator |
| `GET /v1/desk/moderation/users/:userId` | Moderator |
| `POST /v1/desk/moderation/lookup` | Moderator |
| `POST /v1/desk/moderation/sanctions/:sanctionId/lift` | Moderator |
| `GET /v1/desk/moderation/appeals` | Moderator |
| `POST /v1/desk/moderation/appeals/:appealId/decide` | Moderator |

### admin

| Route | Roles besides Admin |
| --- | --- |
| `GET /v1/desk/admin/audit` | none (Admin only) |
| `GET /v1/desk/admin/audit/export` | none (Admin only) |
| `GET /v1/desk/admin/staff` | none (Admin only) |
| `POST /v1/desk/admin/staff/grant` | none (Admin only) |
| `POST /v1/desk/admin/staff/lookup` | none (Admin only) |
| `POST /v1/desk/admin/staff/reset-authenticator` | none (Admin only) |
| `POST /v1/desk/admin/staff/revoke` | none (Admin only) |
| `POST /v1/desk/admin/staff/status` | none (Admin only) |
| `GET /v1/desk/admin/role-permissions` | none (Admin only) |
| `POST /v1/desk/admin/role-permissions` | none (Admin only) |

### rooms

| Route | Roles besides Admin |
| --- | --- |
| `POST /v1/desk/rooms/:roomId/close` | Moderator |

### support

| Route | Roles besides Admin |
| --- | --- |
| `GET /v1/desk/support/summary` | Support |
| `GET /v1/desk/support/tickets` | Support |
| `GET /v1/desk/support/tickets/:ticketId` | Support |
| `POST /v1/desk/support/tickets/:ticketId/reveal-email` | Support |
| `POST /v1/desk/support/tickets/:ticketId/replies` | Support |
| `POST /v1/desk/support/tickets/update` | Support |
| `GET /v1/desk/support/saved-replies` | Support |
| `POST /v1/desk/support/saved-replies` | Support |
| `POST /v1/desk/support/saved-replies/:replyId/delete` | Support |

### users

| Route | Roles besides Admin |
| --- | --- |
| `GET /v1/desk/users` | Support, Ops |
| `GET /v1/desk/users/:userId` | Support, Ops |
| `POST /v1/desk/users/:userId/reveal-email` | Support |

### syllabus

| Route | Roles besides Admin |
| --- | --- |
| `GET /v1/desk/syllabus/:examCode` | Creator, Ops |
| `POST /v1/desk/syllabus/subjects` | Ops |
| `PATCH /v1/desk/syllabus/subjects/:code` | Ops |
| `POST /v1/desk/syllabus/topics` | Creator, Ops |
| `PATCH /v1/desk/syllabus/topics/:topicId` | Creator, Ops |
| `POST /v1/desk/syllabus/topics/:topicId/lesson-draft` | Creator |

### tracks

| Route | Roles besides Admin |
| --- | --- |
| `GET /v1/desk/tracks` | Ops |
| `PATCH /v1/desk/tracks/:code` | Ops |

## Email and OTP usage (Admin only)

`GET /v1/desk/admin/email-usage` is ADMIN only. The role is checked before anything is read, and the response is
`Cache-Control: private, no-store`. It returns send counts per provider and purpose, abuse-guard numbers, error codes
and whether each provider is configured. It never returns an email address, a code or a key.
