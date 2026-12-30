# Desk roles and navigation

Written for: the founder, Admins and anyone setting up the HeyMey team in Desk (`desk.heymey.app`).
The server checks the role on every action. The sidebar only shows what the server would accept, so a missing page
means "your role does not do this work", not a fault. The sidebar list lives in `DeskSection` in
`dart/hm_desk/lib/src/home/presentation/desk_home.dart`; the in-app "Who can do what" dialog (Staff and roles) is built
from the same list.

## Why nobody should share Admin

Admin can change staff, roles, switches, prices and read the whole audit log. When five people share one Admin account the
audit log cannot say who did what, and one lost phone locks out the team. Give each person their own account and the
smallest role that covers their work. Keep Admin to the founder and at most one backup.

## The roles in plain English

| Role | In one line | Typical person |
| --- | --- | --- |
| Content editor (`CREATOR`) | Writes lessons and questions in Studio. Cannot publish them. | Content writer |
| Reviewer (`REVIEWER`) | Checks questions, lessons and past-paper questions against the official source, then approves or sends back. | Paper checker |
| Publisher (`PUBLISHER`) | Retired role: it only edited Expo Challenge questions, and those tools were retired in December 2026. | Event helper |
| Support agent (`SUPPORT_AGENT`) | Answers help tickets, looks up a learner. (Sticker-code checks were retired in December 2026.) | Support |
| Moderator (`MODERATOR`) | Works reported posts, squad chat and the feed. | Community moderator |
| Ops (`OPS`) | Runs exam data: papers, tracks, mocks, Exam Alerts. | Exam data lead |
| Finance (`FINANCE`) | Sees payments, invoices and revenue, and refunds a payment. | Accounts |
| Institution admin (`INSTITUTION_ADMIN`) | Runs one institution's batches and seats. Sees nothing else. | A partner school or college contact |
| Admin (`ADMIN`) | Everything, including staff, role definitions, switches and the audit log. | Founder |

## Sidebar groups, in order

Overview, Content and papers, Review and quality, People and support, Moderation, Operations, Money, Admin.
Every role also opens **Home** and **Notifications**.

## Who opens which page

`A` = Admin always. A dot means the role opens the page. Pages are listed in sidebar order.

| Group | Page | CREATOR | REVIEWER | PUBLISHER | SUPPORT | MODERATOR | OPS | FINANCE | INST_ADMIN |
| --- | --- | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: |
| Content and papers | Studio | . | | | | | | | |
| Content and papers | Questions | . | . | | | | . | | |
| Content and papers | Current affairs | . | . | | | | | | |
| Content and papers | Tracks | | | | | | . | | |
| Content and papers | Question papers | | | | | | . | | |
| Content and papers | Paper sources | | | | | | . | | |
| Content and papers | Paper coverage | | | | | | . | | |
| Content and papers | Content coverage | | | | | | . | | |
| Content and papers | Mock tests | | | | | | . | | |
| Review and quality | Review | | . | | | | | | |
| Review and quality | Paper questions | | . | | | | . | | |
| Review and quality | Correction log | | . | | | | | | |
| Review and quality | Automation log | | | | | | . | | |
| People and support | Support | | | | . | | | | |
| People and support | Users | | | | . | | . | | |
| Moderation | Reports and cases | | | | | . | | | |
| Moderation | Feed | | | | | . | | | |
| Operations | Ops | | | | | | . | | |
| Operations | Exam changes | | | | | | . | | |
| Operations | Exam Alerts | | | | | | . | | |
| Operations | Growth | | | | | | . | | |
| Operations | Distracting apps | | | | | | . | | |
| Operations | Flags and switches (see note 1) | | | | | | . | | |
| Operations | Institutions | | | | | | | | . |
| Money | Finance | | | | | | | . | |
| Money | Sparks and skins | | | | . | | . | . | |
| Admin | Staff and roles | | | | | | | | |
| Admin | Role definitions | | | | | | | | |
| Admin | Audit log | | | | | | | | |

The three Admin pages are **Admin only**, on purpose. Institutions is open to Admin and Institution admin.

Note 1: Ops can open Flags and switches because the server lets Ops read the list and flip an emergency switch, which an
on-call exam-day person needs. Changing a feature flag, a setting or an app-update message is Admin only on the server,
and the page shows those controls read-only to anyone else. If the founder wants the whole page Admin only, the server
rule must change first (see "Mismatches"), then one line in `DeskSection.flags`.

## What each role does day to day

| Job | Role | Where |
| --- | --- | --- |
| Write a lesson or question | Content editor | Studio, then Submit for review |
| Question paper checking (compare an extracted past-paper question with the official PDF and key) | Reviewer, Ops | Review and quality, Paper questions |
| Check a lesson or question before learners see it | Reviewer | Review and quality, Review |
| Write a current affairs card from an official page | Content editor, Reviewer | Content and papers, Current affairs |
| Publish or withdraw a current affairs card | Reviewer | Content and papers, Current affairs |
| Handle "Report a mistake" from learners | Reviewer | Review and quality, Correction log |
| Load papers, fix paper placement, run the paper sources | Ops | Content and papers |
| Check a syllabus and publish held topics | Ops | Tracks, Content coverage |
| Build and check a mock | Ops | Content and papers, Mock tests |
| Approve an official-page change or an Exam Alert | Ops | Operations, Exam changes and Exam Alerts |
| Undo a bulk step | Ops | Review and quality, Automation log |
| Answer a help ticket, reveal an email with a reason | Support agent | People and support |
| Decide a report, lift a sanction, hide a post | Moderator | Moderation |
| Look at payments, refund, export | Finance | Money, Finance |
| Run the Expo Challenge question set | Publisher, Ops | Run an institution's seats | Institution admin | Operations, Institutions |
| Add or remove staff, edit role definitions, read the audit log | Admin | Admin group |

## Recommended team setup

| Person | Role | Why |
| --- | --- | --- |
| Founder | Admin | Needs everything. Use it for staff and settings, not for daily work. |
| Backup founder or technical lead | Admin | One backup, so the last Admin can never be locked out. |
| Paper checker(s) | Reviewer | Their whole job is checking against official sources. |
| Content writer(s) | Content editor | Writes in Studio. A Reviewer approves, so nobody approves their own work. |
| Exam data and stall lead | Ops | Papers, mocks, alerts, stall. |
| Support person | Support agent | Tickets and the stall desk. |
| Community moderator | Moderator | Reports and feed. |
| Accounts person | Finance | Payments and refunds. |

Rules of thumb: one person, one account; one role unless the work really spans two; the person who writes is not the person
who approves.

## Onboarding a new team member

1. They sign up in the HeyMey app with their own email. Desk cannot create an account for them.
2. An Admin opens **Admin, Staff and roles**, chooses **Add staff**, enters that email and picks a role (or a quick start such
   as "Paper checker").
3. The person opens `desk.heymey.app`, signs in with the emailed code and sets up an authenticator app (TOTP) the first time.
4. Lost phone: an Admin uses **Reset authenticator**. Leaving the team: **Switch off** (ends their sessions at once).

Add staff looks the email up first. With no account it says "No account with this email yet. Ask them to sign up in the app
first."; an under-18 account cannot hold a staff role; a found account shows its current roles.

Rules the server enforces and the Desk screens now follow (`docs/security/desk-role-matrix.md`):

- **Admin needs a reason.** Granting or removing Admin shows a warning, a tick box and a reason box (10 to 300 characters,
  kept in the audit log).
- **Fresh sign-in.** Giving or removing Admin and resetting an authenticator need a Desk sign-in from the last 30 minutes.
  Otherwise Desk asks the admin to sign in again and returns to the sign-in page.
- **No self edits.** Nobody changes their own roles or resets their own authenticator; another admin does it. Those actions
  are hidden on your own row.
- **Ops cannot reveal emails.** Reveal email in Users is for Support and Admin. Ops sees the masked address only.

## Mismatches found between the old sidebar, the Desk screens and the server

1. **PUBLISHER had no label** in `deskRoleLabels`, so a Publisher saw no role chip. Fixed.
2. **FINANCE and PUBLISHER could not be given from Staff and roles**: the Dart role list omitted them. Fixed in the UI, and
   the server's `StaffRole` now includes `FINANCE`, so the Finance preset works.
3. **Role permission matrix is not what the routes check.** Many routes hard-code roles (Studio: CREATOR or ADMIN; Review:
   REVIEWER or ADMIN; Ops: OPS or ADMIN) instead of reading the editable matrix, so the seeded `PUBLISHER` permissions
   `studio.edit` and `review.queue` do nothing, and edits on Role definitions do not change those pages. Only finance, growth
   insights, challenges and institution onboarding use the matrix. Desk mirrors the real checks.
4. **Finance holds `growth.view`** in the seed, but the Growth page first calls `/v1/desk/growth`, which is OPS or ADMIN only.
   Finance cannot use Growth today. Either drop `growth.view` from Finance or open `/v1/desk/growth` to it.
5. **Flags and switches**: `GET /v1/desk/ops/flags` and `POST /v1/desk/ops/switches` allow OPS, while flag and setting
   writes are ADMIN. The founder asked for flags and switches to be Admin only; to do that, tighten both to ADMIN.
6. **Creator can read syllabus topics** (`/v1/desk/syllabus/*` allows CREATOR) but has no Tracks page. Harmless; Studio lists
   topics through its own endpoint.
7. **Studio items list** also allows REVIEWER and OPS on the server, while the Studio page is CREATOR and ADMIN. Stricter in
   the UI than the server; harmless.
8. **Stall and expo group (retired, December 2026).** The Stall, Sticker codes, Challenges and Challenge questions pages were removed from Desk because the expo ended (D-2026-12-23-01).
