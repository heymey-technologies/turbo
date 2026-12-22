# HeyMey Desk: screen list and UI prompts

This file lists every Desk screen and gives a prompt for generating a reference design for each one. Desk is the staff tool at
`desk.heymey.app`. It is used on laptops first and tablets second.

How to use it: paste **Section 1 (the shared style block)** first, then the prompt for one screen. When the reference images
are ready, put them in `design/desk/` as `desk-<number>.png` (for example `desk-05.png`) and the build will match them.

Honesty rule for every mock-up: stats, names and lists in a design are **sample placeholders only**. The built screens show
live data from the API, and an empty state when there is none. No screen ever shows invented users or counts.

---

## 1. Shared style block (paste before every screen prompt)

> Design a premium, modern **staff dashboard** web app called **HeyMey Desk**, for the team behind HeyMey, a TNPSC exam-prep
> app for Tamil Nadu. Desktop canvas 1440 × 900, which must also reflow cleanly to a 1024 px tablet.
>
> **Brand feel:** warm and friendly like a learning app, but calm and efficient like a pro tool (think Linear meets Duolingo).
> The mascot **Mey**, a small round friendly character, appears in the hero banners, empty states and success moments, never
> as clutter. The theme is lamps that light up: use warm amber glows as the accent motif.
>
> **Typography:** Nunito throughout. Page titles 28 px / 900 weight, section titles 18 px / 800, body 14–15 px / 600, numbers
> in stat tiles 32 px / 900 with tabular figures.
>
> **Colour, dark theme (primary):** background #15130F, surface #1F1C17, raised surface #2A261F, border #3A342A at 60 %,
> text #F5EFE4, muted text #A89F8F, accent amber #F5A524, success #3DBE7A, warning #F2C14E, danger #F0645A, info #5AA9F0.
> **Light theme variant:** background #FBF7F0, surface #FFFFFF, text #2B2418, same accents.
>
> **Layout shell (identical on every screen):**
> - **Left sidebar, 248 px, collapsible to a 72 px icon rail.** At the top: the HeyMey logo plus the word "Desk". Nav groups:
>   *Overview* (Home), *Stall* (Stall, Sticker codes), *People* (Support, Moderation), *Content* (Review, Studio),
>   *Operations* (Ops, Institution, Partner), *Admin* (Staff and roles, Audit log). The active item is an amber pill with a soft
>   glow. Counts in small badges (for example open tickets). Items the signed-in role cannot open are **hidden, not greyed**.
>   At the bottom: the user card (avatar, email, role chips) and a theme toggle.
> - **Top header, 64 px:** a breadcrumb on the left; a global search box in the middle ("Search tickets, users, questions…",
>   ⌘K hint); a notification bell with a count, an environment pill ("Production" in red or "Staging" in blue) and the user
>   avatar menu on the right.
> - **Hero banner** under the header on every main section page: 160–180 px tall, rounded 24 px, a warm gradient (amber to
>   deep brown), the page title, a one-line description, 1–2 primary actions, and a Mey illustration on the right in a pose
>   that fits the page.
> - **Stats row** under the hero: 3–5 bento stat tiles (icon, label, big number, a small trend or sub-label).
> - **Content area:** bento grid cards, radius 20 px, 1 px border, subtle inner highlight, 24 px gaps, generous padding.
>
> **Components:** chunky primary buttons with a 3 px bottom shadow (game-like but tasteful), ghost secondary buttons, status
> chips, data tables with sticky headers and zebra hover, side drawers for details, toasts at the bottom right, and
> confirmation dialogs for anything destructive.
>
> **Motion:** 150–300 ms ease-out, stat numbers count up once, and nothing loops forever.
> **Accessibility:** WCAG AA contrast, visible focus rings, keyboard-navigable tables.
>
> **Avoid:** generic AI dashboard look, purple gradients, glassmorphism overload, stock photos, fake charts with no axis labels.

---

## 2. Screen list

| # | Screen | Section | Who can open it |
|---|---|---|---|
| 01 | Sign in: email | Auth | Everyone with a Desk role |
| 02 | Sign in: email code | Auth | Same |
| 03 | Set up authenticator (QR) | Auth | First sign-in or after a reset |
| 04 | Authenticator code | Auth | Every sign-in |
| 05 | No access | Auth | Signed in without a Desk role |
| 06 | Home dashboard | Overview | All staff |
| 07 | Stall overview | Stall | Admin, Ops |
| 08 | Stall leaderboard (full) | Stall | Admin, Ops |
| 09 | Sticker code check | Stall | Admin, Ops, Support agent |
| 10 | Support inbox | Support | Admin, Support agent |
| 11 | Ticket detail and reply | Support | Admin, Support agent |
| 12 | Saved replies | Support | Admin, Support agent |
| 13 | Moderation queue | Moderation | Admin, Moderator |
| 14 | Report detail and action | Moderation | Admin, Moderator |
| 15 | User safety record | Moderation | Admin, Moderator |
| 16 | Appeals | Moderation | Admin, Moderator |
| 17 | Review queue | Content | Admin, Reviewer |
| 18 | Question review | Content | Admin, Reviewer |
| 19 | Lesson review | Content | Admin, Reviewer |
| 20 | Correction log ("Report a mistake") | Content | Admin, Reviewer |
| 21 | Studio: my drafts | Content | Admin, Creator |
| 22 | Studio: question editor | Content | Admin, Creator |
| 23 | Studio: lesson editor | Content | Admin, Creator |
| 24 | Studio: bulk import | Content | Admin, Creator |
| 25 | Ops home | Operations | Admin, Ops |
| 26 | Exam data changes (watcher) | Operations | Admin, Ops |
| 27 | Exam Alerts: list and compose | Operations | Admin, Ops |
| 28 | Events and feature flags | Operations | Admin, Ops |
| 29 | Institution home | Operations | Admin, Institution admin |
| 30 | Institution students and seats | Operations | Admin, Institution admin |
| 31 | Institution mocks and results | Operations | Admin, Institution admin |
| 32 | Partner catalogue | Operations | Admin, Publisher partner |
| 33 | Partner orders | Operations | Admin, Publisher partner |
| 34 | Staff and roles | Admin | Admin |
| 35 | Add staff (dialog) | Admin | Admin |
| 36 | Audit log | Admin | Admin |
| 37 | Notifications drawer | Global | All staff |
| 38 | Command search (⌘K) | Global | All staff |
| 39 | Shared states: loading, empty, error, offline | Global | All staff |

---

## 3. Prompts per screen

### Auth

**01 Sign in: email.** Split screen, no sidebar. The left 55 % is a full-height warm gradient panel with a large Mey waving,
the line "HeyMey Desk" and "For the HeyMey team only." The right side is a centred card with the title "Sign in", an email
field, a chunky "Send code" button, and small print: "We email a 6-digit code. Desk also asks for your authenticator app."
States to show: default, invalid email (inline red helper text), and sending (button spinner).

**02 Email code.** Same split layout. The card shows "Check your email", the masked email (h•••@gmail.com), six large
separate digit boxes, a "Resend in 0:45" countdown that becomes a link when it reaches zero, and "Use a different email".
Error state: "That code didn't match. 4 tries left."

**03 Set up authenticator.** Same layout, a wider card. Three numbered steps: 1) install Google or Microsoft Authenticator,
2) scan this QR code (a large QR on a white tile with the HeyMey logo in the centre), 3) enter the 6-digit code. Under the
QR: a "Can't scan? Copy setup key" link that reveals the key in monospace with a copy button. Mey is on the left holding a
phone. Note in small text: "If you leave and come back within 10 minutes, this same QR still works."

**04 Authenticator code.** A compact card: "Enter the code from your authenticator app", six digit boxes, and a "Lost your
phone? Ask an Admin to reset your authenticator." helper. Locked state: "Too many tries. Try again in 15 minutes."

**05 No access.** Centred, with Mey in a worried pose. Title "This account isn't on the Desk team", the signed-in email, the
text "Ask an Admin to add you from Staff and roles.", a "Sign out" button and a "Use another email" link.

### Overview

**06 Home dashboard.** Hero: "Good evening, {name}" with today's date and a Mey cheering, plus actions "Check a sticker code"
and "Open review queue". Stats row with 5 tiles: Open tickets, Reports waiting, Questions to review, Exam changes to approve,
Stickers given today. Each tile is clickable and shows "0 · all clear" in green when empty. Bento grid below:
- a large "Your queue" card listing the next 5 items across the role's sections, each with a type chip, age and an "Open"
  arrow;
- a "Stall today" card with visitors started, passed and stickers given, plus a mini bar by hour (only for Ops and Admin);
- a "Content health" card with verified / in review / draft counts as a stacked bar, by exam (Group 4, Group 2/2A);
- a "Recent activity" card that is the latest 8 audit entries ("Ops verified sticker code", time ago);
- a "System" card showing API status, the last nightly backup time, and the environment.
Show only the cards for the signed-in roles.

### Stall

**07 Stall overview.** Hero: "Stall A130 · CODISSIA" with the expo dates (Dec 9–13) and a Mey with a ticket, plus the action
"Check a sticker code". Stats: Challenges started, Passed (6+/10), Stickers given, Codes withheld (left app or low score),
Pass rate %. Bento:
- a day-by-day chart for the 5 days (grouped bars: started / passed / stickers) with axis labels;
- an hour-of-day heatmap for today;
- a "Withheld and why" card with counts by reason (low score, left the app);
- a top-10 leaderboard preview (rank, display name, score, time), with a link to the full board.

**08 Stall leaderboard.** Full-width table: rank medal for the top 3, display name, best score /10, time taken, day, sticker
status chip (Given / Not claimed / Withheld). Filters: day, sticker status. Search by display name. Export CSV button.
Footer note: "Display names only. Players who opted out are not listed."

**09 Sticker code check.** Focused, kiosk-friendly layout for use at the stall counter. Hero is small. The centre has one
huge code input (6–8 characters, monospace, auto-uppercase, groups of 4) and a big "Check" button. Results appear as a large
card:
- ✅ Valid: green, "Give one sticker", the player's display name, score and time, and a "Mark as given" button;
- ⚠ Already used: amber, "Given at 3:42 pm by abc@…", no action;
- ❌ Not found or expired: red.
Right column: "Given in the last hour" list. Keyboard first: Enter checks, Enter again marks as given.

### Support

**10 Support inbox.** Hero: "Support" with a Mey wearing a headset, and the action "Saved replies". Stats: Open, Waiting on
us, Waiting on user, Median first reply, Solved this week. A three-pane layout:
- left: filter list (All open, Mine, Unassigned, Billing, Account, Content mistake, Solved);
- middle: ticket list rows with subject, user display name, category chip, age, and a priority dot;
- right: a preview of the selected ticket.
Bulk select to assign or close.

**11 Ticket detail.** Conversation thread in chat bubbles: user on the left, staff on the right, internal notes in a yellow
"Note: only staff see this" style. Right drawer: user card (display name, join date, plan, app version, device), linked
items (an order, a question ID), an assign-to dropdown, and a status selector. The composer at the bottom has a reply /
internal note toggle, an "Insert saved reply" button, attachments, and "Send and solve". Personal data is masked by default
behind a "Show email" reveal that is recorded in the audit log.

**12 Saved replies.** A table of reply templates (title, category, last edited, times used) and an editor drawer with
variables such as {display_name}. Preview pane.

### Moderation

**13 Moderation queue.** Hero: "Moderation" with a Mey with a shield. Stats: Waiting, Auto-flagged, Actioned today, Appeals
open. Queue cards each show: the reported content inline (a chat message with 2 messages of context above and below), the
reason chips and number of reporters, the squad name, and quick actions: Dismiss, Hide message, Warn, Mute 24 h. Tabs:
Waiting / Auto-flagged / Done.

**14 Report detail.** Two columns. Left: the full context thread, reporters' notes, and the previous reports on this content.
Right: an action panel with radio choices (Dismiss, Hide, Warn, Mute 24 h / 7 days, Remove from squad, Suspend account), a
required "Reason shown to the user" field picked from the Community Guidelines list, an optional internal note, and a
"Apply action" button with a confirm step for suspensions.

**15 User safety record.** A user header (display name, avatar, join date, squads). A timeline of reports, actions,
warnings and appeals. Current restrictions shown as removable chips with an end time. Actions: lift a restriction, add a
note.

**16 Appeals.** A list of appeals with the original action, the user's message, who decided, and Uphold / Overturn buttons.
Overturn undoes the restriction and notifies the user.

### Content

**17 Review queue.** Hero: "Review" with a Mey holding a magnifier, and the actions "Start reviewing" (opens the next item)
and "Correction log". Stats: Questions waiting, Lessons waiting, Verified this week, Rejected this week, Reports of mistakes
open. Filter bar: exam (Group 4, Group 2/2A), unit, type (question / lesson), source (official paper, original), status
(sample, in review, needs changes). Table columns: ID, preview text, exam · unit, source chip, author, age, status.
Clicking a row opens the review screen.

**18 Question review.** Focus layout, one item at a time.
- Left 60 %: the question as the aspirant sees it (stem, 4 options, the marked correct answer highlighted, explanation),
  with a Tamil/English toggle if the question has both.
- Right 40 %: a "Source check" card with source_title, a source_url link, retrieved_at, exam, year, question number, and
  answer_key_source with a link. Then a checklist: answer matches the official key, options are distinct, explanation is
  correct and original, no copied coaching text, syllabus unit is correct.
- Bottom bar: "Needs changes" (opens a comment box), "Reject", and a big green "Verify" that is enabled only when all
  checklist items are ticked.
- Keyboard shortcuts shown (V verify, N needs changes, J/K next/previous) and a progress counter "12 of 48".

**19 Lesson review.** The same layout with a lesson preview in a phone-width frame (headings, bullet points, a Listen
button preview), plus a source references list and a checklist: facts traceable, written originally, reads well at 200 %
text, Tamil content correct.

**20 Correction log.** A table of "Report a mistake" reports from aspirants: item ID, what they said, report count, status
(New, Confirmed, Not a mistake, Fixed), and the fixer. The detail drawer shows the item, the reports and a "Fix in Studio"
link. Fixed items record the change in the item's history.

**21 Studio: my drafts.** Hero: "Studio" with a Mey holding a pencil, and the actions "New question", "New lesson" and
"Import". Stats: Drafts, Sent for review, Needs changes, Verified. A card grid or table toggle of drafts with a status chip
and the reviewer's comment preview.

**22 Studio: question editor.** Split editor and live preview.
- Left: exam/unit/topic pickers, stem (rich text, Tamil support), 4 option fields with a correct-answer radio, explanation,
  difficulty (easy / medium / hard), and **required** source fields: source_url, source_title, exam, year, question_no,
  answer_key_source.
- Validation messages inline.
- Right: a phone-frame preview in light/dark.
- Footer: "Save draft", "Send for review".

**23 Studio: lesson editor.** Block editor (heading, paragraph, bullet list, key fact, table, image), references list,
estimated reading time, a Listen preview button, and the phone preview.

**24 Studio: bulk import.** A drag-and-drop zone for content YAML/CSV, then a validation report table (row, field, error)
and a preview of valid items. "Import N as drafts". Nothing is ever published by import.

### Operations

**25 Ops home.** Hero: "Ops" with a Mey holding a calendar. Stats: Exam changes to approve, Alerts scheduled, Alerts sent
this week, Active events, Flags on. Bento cards link to 26, 27 and 28, and an "Official sources watched" card listing each
watched page with its last-checked time and status (OK / changed / failed).

**26 Exam data changes (watcher).** A list of detected changes on official TNPSC pages: page, detected at, change type
(new notification, date change, syllabus change). The detail is a side-by-side diff (old vs new, with highlights), a link to
the official page, and the affected app data (for example "Group 4 exam date"). Actions: "Approve and update" (with an
optional "Also draft an Exam Alert" checkbox), "Ignore", "Needs a look". Approved changes store the notification URL and
date.

**27 Exam Alerts.** A list with tabs (Drafts, Waiting approval, Scheduled, Sent). Each row has the title, audience (exam,
district), send time, and status. A compose drawer has: title, body (character counter), a link to the official source
(required), an audience picker with an estimated recipients count from the API, a send now / schedule choice, and a push +
in-app preview on a phone mock. Approval requires a second Ops or Admin; the author cannot approve their own alert.

**28 Events and feature flags.** Two tabs.
- Events: liveops events (name, start/end, status, what it changes), with a create/edit drawer.
- Flags: a table of flags (key, description, value per environment, last changed by), with a toggle. Risky flags (for
  example `billing.live`) show a lock and a "Founder approval required" note, and cannot be switched from here.

**29 Institution home.** Hero with the institution's name, a Mey with a graduation cap, and the action "Invite students".
Stats: Seats used / total, Active this week, Mocks taken, Average readiness. Cards: a readiness spread histogram, upcoming
assigned mocks, and the students needing attention (no activity for 7 days). Uses display names only.

**30 Students and seats.** A table: display name, joined, last active, readiness %, lamps lit, seat status. Actions: invite
by email or link (with a CSV upload), remove a seat, resend an invite. A seat usage bar at the top.

**31 Mocks and results.** Assign an Exam Hall mock to a batch (choose mock, batch, window). The results table has score
distribution, per-unit accuracy as a heatmap, and an export.

**32 Partner catalogue.** Hero for the publisher with a Mey holding books. A product grid (cover, title, price, stock, status)
and an editor drawer (title, description, cover upload, price, stock, related exam). Submissions go to review before they
appear in the store.

**33 Partner orders.** An orders table (order ID, item, quantity, amount, status: Paid / Packed / Shipped / Delivered /
Refunded, date). The detail drawer has a status timeline and an "Add tracking" field. Shipping addresses are shown only for
orders that need shipping.

### Admin

**34 Staff and roles.** Hero: "Staff and roles" with a Mey with a key, and the action "Add staff". Stats: Staff, Admins,
With authenticator set up, Added this month. Table: avatar + email, role chips (each chip has a remove ×), date added,
authenticator status (Set up / Pending), last sign-in, and a row menu (Add role, Reset authenticator, Remove all roles).
Removing the last Admin is blocked with the message "Desk needs at least one Admin."

**35 Add staff dialog.** A modal: email field, then the roles as selectable cards (icon, name, one-line description of what
they open). Multi-select is allowed. A footer note: "They sign in at desk.heymey.app with this email and set up an
authenticator the first time." Buttons: Cancel / Add.

**36 Audit log.** A filterable table: time, actor, action (for example `role.grant`, `sticker.redeem`,
`auth.desk_totp_reset`), target, and an expandable before/after JSON diff. Filters: actor, action type, date range. Export
CSV. Read-only, with no edit or delete anywhere.

### Global

**37 Notifications drawer.** A right drawer from the bell: grouped by Today / Earlier, with items like "3 new reports" or
"Exam change detected on tnpsc.gov.in", each with a deep link. "Mark all read".

**38 Command search (⌘K).** A centred palette: a search input, results grouped (Pages, Tickets, Questions, Users by display
name, Staff), keyboard hints, and recent searches.

**39 Shared states.** One board showing:
- skeleton loading for a stats row and a table;
- an empty state with a Mey relaxing and "All clear. Nothing waiting.";
- an error card with a Mey looking oops, "Couldn't load this. Try again", and a request ID;
- an offline banner;
- a session expired dialog;
- a permission-denied state inside a section;
- toasts for success, warning and error.

---

## 4. Rules the build will follow (so the screens work without logic errors)

- Every section and nav item checks the server role. The server enforces it, and the UI only hides what it cannot open.
- Every number on a screen comes from an API call. Empty data shows the empty state and never a made-up value.
- Destructive actions (remove role, suspend, reject, reset authenticator) always confirm and are written to the audit log.
- Two-person rule: an Exam Alert and an exam-data change cannot be approved by the person who drafted them.
- Content becomes visible to aspirants only when it is `verified`. Import and Studio only make drafts.
- Personal data (emails, addresses) is masked by default. Revealing it is audited. Leaderboards use display names.
- `billing.live` and other money flags cannot be switched from Desk.
- Light and dark themes, 200 % text and keyboard navigation work on every screen.
