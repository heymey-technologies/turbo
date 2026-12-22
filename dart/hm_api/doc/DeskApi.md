# hm_api.api.DeskApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**addDeskInstitutionAdmin**](DeskApi.md#adddeskinstitutionadmin) | **POST** /v1/desk/institutions/{institutionId}/admins | Role ADMIN. Make a person an admin of this institution only. Audited.
[**addDeskPaper**](DeskApi.md#adddeskpaper) | **POST** /v1/desk/papers/add | Add one official paper by its address, or upload the PDF when the site refuses automated downloads. The download is queued; the papers service fetches it with a browser agent only because a person asked. Role OPS or ADMIN. Audited.
[**alertDrafts**](DeskApi.md#alertdrafts) | **GET** /v1/desk/ops/alert-drafts | Exam Alert drafts. Role OPS or ADMIN.
[**approveAlertDraft**](DeskApi.md#approvealertdraft) | **POST** /v1/desk/ops/alert-drafts/{draftId}/approve | Publish a draft to everyone following the exam. The author cannot approve. Role OPS or ADMIN. Audited.
[**approveAutoCheckedPaperQuestions**](DeskApi.md#approveautocheckedpaperquestions) | **POST** /v1/desk/paper-questions/approve-auto-checked | Approve the pending questions that passed every automatic check, up to `limit`. Role REVIEWER, OPS or ADMIN. Each approval is audited.
[**approveExamChange**](DeskApi.md#approveexamchange) | **POST** /v1/desk/exam-changes/{changeId}/approve | Human-approved: publishes an Exam Alert (exams.notification_published) to followers. Audited.
[**archiveSeasonChallenge**](DeskApi.md#archiveseasonchallenge) | **POST** /v1/desk/challenges/{challengeId}/archive | Archive a challenge: learners can no longer start it. Role OPS or ADMIN. Audited.
[**assignDeskPapers**](DeskApi.md#assigndeskpapers) | **POST** /v1/desk/papers/assign | Put papers on an exam (or accept each suggestion) and queue their download. Role OPS or ADMIN. Audited.
[**bulkDeskFeed**](DeskApi.md#bulkdeskfeed) | **POST** /v1/desk/feed/bulk | Hide or restore up to 100 posts. Hiding needs a community-guideline reason. Role MODERATOR or ADMIN. Audited.
[**bulkDeskPapers**](DeskApi.md#bulkdeskpapers) | **POST** /v1/desk/papers/bulk | Publish or unpublish many papers: chosen ids, or everything matching a filter in chunks of up to 200. Publishing needs confirmReviewed; papers without a year, an official source or a stored file are skipped. Role OPS or ADMIN. Audited.
[**bulkDeskQuestions**](DeskApi.md#bulkdeskquestions) | **POST** /v1/desk/questions/bulk | Verify and activate, reject or move many questions at once: a chosen page of ids, or every question matching a filter in chunks of up to 200 (send the returned nextAfterId until done). Verify and reject need REVIEWER or ADMIN; move needs REVIEWER, OPS or ADMIN. Items that are not ready are skipped with a reason. A dry run only counts. Audited.
[**bulkUnpublishPaperQuestions**](DeskApi.md#bulkunpublishpaperquestions) | **POST** /v1/desk/paper-questions/bulk-unpublish | Take auto-published questions off learners and back to the review queue. Role REVIEWER, OPS or ADMIN. Audited.
[**bulkVerifyPaperQuestions**](DeskApi.md#bulkverifypaperquestions) | **POST** /v1/desk/paper-questions/bulk-verify | Mark auto-published questions as checked by staff (removes the learner label). Role REVIEWER, OPS or ADMIN. Audited.
[**cancelDeskSeatPlan**](DeskApi.md#canceldeskseatplan) | **POST** /v1/desk/institutions/{institutionId}/seat-plans/{planId}/cancel | Role ADMIN. Cancel a seat plan: its seats are removed and their Pro from the seat is revoked. Audited.
[**confirmDeskPaperQuestionTopic**](DeskApi.md#confirmdeskpaperquestiontopic) | **POST** /v1/desk/paper-questions/{id}/topic | Confirm, change or clear the topic of a draft question. Role REVIEWER, OPS or ADMIN. Audited.
[**cosmeticArtworkTicket**](DeskApi.md#cosmeticartworkticket) | **POST** /v1/desk/cosmetics/artwork-ticket | A short-lived signed upload for one artwork image on Cloudinary. 503 ARTWORK_UPLOADS_DISABLED when uploads are not set up. Role OPS or ADMIN.
[**createAlertDraft**](DeskApi.md#createalertdraft) | **POST** /v1/desk/ops/alert-drafts | Write an Exam Alert. It must link an official page. A second person publishes it. Role OPS or ADMIN. Audited.
[**createDeskBatch**](DeskApi.md#createdeskbatch) | **POST** /v1/desk/institutions/{institutionId}/batches | Create a batch with its first invite code. ADMIN, or an INSTITUTION_ADMIN of this institution. Audited.
[**createDeskInstitution**](DeskApi.md#createdeskinstitution) | **POST** /v1/desk/institutions | Role ADMIN. Create an institution. Audited.
[**createDeskSeatPlan**](DeskApi.md#createdeskseatplan) | **POST** /v1/desk/institutions/{institutionId}/seat-plans | Role ADMIN. Record a seat plan after an invoice or offline payment. Audited. Price falls back to seats x the Desk default seat price.
[**createDeskSubject**](DeskApi.md#createdesksubject) | **POST** /v1/desk/syllabus/subjects | Add a subject. Audited.
[**createDeskTopic**](DeskApi.md#createdesktopic) | **POST** /v1/desk/syllabus/topics | Add a topic to a subject at a level, tagged to one or more exams. It goes to the end of its level. Audited.
[**createSeasonChallenge**](DeskApi.md#createseasonchallenge) | **POST** /v1/desk/challenges | Create a draft challenge for any season, event or venue. Role OPS or ADMIN. Audited.
[**decideDeskPaperQuestion**](DeskApi.md#decidedeskpaperquestion) | **POST** /v1/desk/paper-questions/{id}/decision | Approve or reject a pending question. Only approved questions reach learners. Audited.
[**deleteSavedReply**](DeskApi.md#deletesavedreply) | **POST** /v1/desk/support/saved-replies/{replyId}/delete | Delete a saved reply. Audited. Role SUPPORT_AGENT or ADMIN.
[**deskBuildMocks**](DeskApi.md#deskbuildmocks) | **POST** /v1/desk/ops/mocks/build | Build or top up auto mocks from published questions, for one exam or all. done=false means call again. Role OPS or ADMIN. Audited.
[**deskCloseRoom**](DeskApi.md#deskcloseroom) | **POST** /v1/desk/rooms/{roomId}/close | Close a study room from Desk (for example after a report). Audited. Role MODERATOR or ADMIN.
[**deskContentCoverage**](DeskApi.md#deskcontentcoverage) | **GET** /v1/desk/ops/content-coverage | Per exam: topics, topics with lessons, topics with three or more published questions, official paper drafts (pending, auto-checked, approved) and published previous-year questions, sorted by the largest gap. Role OPS or ADMIN.
[**deskContentPublish**](DeskApi.md#deskcontentpublish) | **POST** /v1/desk/ops/content-publish | Publish, for one exam and in chunks, official-syllabus topics held for review (OPS or ADMIN), or lessons and practice questions waiting in review (ADMIN only). Questions stay labelled \"Practice set, not official\". The changed ids go to the Automation log, which can undo them. Audited.
[**deskCosmetics**](DeskApi.md#deskcosmetics) | **GET** /v1/desk/cosmetics | The whole catalogue, hidden items too, filtered and paged. Role OPS or ADMIN.
[**deskDistractingApps**](DeskApi.md#deskdistractingapps) | **GET** /v1/desk/ops/distracting-apps | Every entry of the distracting apps list, hidden ones too. Role OPS or ADMIN.
[**deskGuardianLink**](DeskApi.md#deskguardianlink) | **GET** /v1/desk/guardian/{childId} | Guardian link state for a child account (SUPPORT_AGENT or ADMIN). No guardian email or name.
[**deskGuardianRevoke**](DeskApi.md#deskguardianrevoke) | **POST** /v1/desk/guardian/{childId}/revoke | Revoke a guardian link on the guardian's request: the child's account is closed and scheduled for deletion. Audited with the reason.
[**deskMockCoverage**](DeskApi.md#deskmockcoverage) | **GET** /v1/desk/ops/mocks | Per published exam: the paper pattern against the published question pool, live mocks and what is missing. Role OPS or ADMIN.
[**deskPapers**](DeskApi.md#deskpapers) | **GET** /v1/desk/papers | All fetched papers with their status. Role OPS or ADMIN.
[**deskSparksLedger**](DeskApi.md#desksparksledger) | **GET** /v1/desk/sparks/ledger | One learner's Sparks ledger by user id or email, for support. Read-only. Every lookup is audited. Role SUPPORT_AGENT, FINANCE or ADMIN.
[**deskSparksOverview**](DeskApi.md#desksparksoverview) | **GET** /v1/desk/sparks/overview | Read-only Sparks totals: sold, spent, reversed, outstanding, and the items bought with Sparks. Role FINANCE or ADMIN.
[**deskUser**](DeskApi.md#deskuser) | **GET** /v1/desk/users/{userId} | One learner: profile, progress, activity and recent events. Email masked. Writes an audit row for every view. Role SUPPORT_AGENT, OPS or ADMIN.
[**deskUserRevealEmail**](DeskApi.md#deskuserrevealemail) | **POST** /v1/desk/users/{userId}/reveal-email | Show the learner's email to staff. A reason is required and the reveal is audited. Role SUPPORT_AGENT, OPS or ADMIN.
[**deskUsers**](DeskApi.md#deskusers) | **GET** /v1/desk/users | Search and list learners: by display name or email prefix, with track, plan and activity filters. Email is never returned. Role SUPPORT_AGENT, OPS or ADMIN.
[**discardAlertDraft**](DeskApi.md#discardalertdraft) | **POST** /v1/desk/ops/alert-drafts/{draftId}/discard | Discard a draft. Role OPS or ADMIN. Audited.
[**draftDeskLesson**](DeskApi.md#draftdesklesson) | **POST** /v1/desk/syllabus/topics/{topicId}/lesson-draft | Ask the AI gateway (free models first) for a lesson DRAFT for this topic. Saved as a Studio draft; never shown to learners until a reviewer approves it. Off unless the setting ai.lesson_drafts_enabled is 1. Role CREATOR or ADMIN.
[**endDeskProductPromo**](DeskApi.md#enddeskproductpromo) | **POST** /v1/desk/billing/products/{productId}/promo/end | End a promo now: the product returns to its list price. Role ADMIN. Audited.
[**enrollDeskTotp**](DeskApi.md#enrolldesktotp) | **POST** /v1/auth/desk/totp/enroll | First Desk sign-in: create the authenticator secret for this staff/partner account.
[**exportAudit**](DeskApi.md#exportaudit) | **GET** /v1/desk/admin/audit/export | CSV of audit entries matching the filters (up to 5,000, newest first). Role ADMIN. The export itself is audited.
[**exportDeskBatchProgress**](DeskApi.md#exportdeskbatchprogress) | **GET** /v1/desk/institutions/{institutionId}/batches/{batchId}/export | The same progress as plain-text CSV: consenting learners only, display names only. Audited.
[**exportFinancePayments**](DeskApi.md#exportfinancepayments) | **GET** /v1/desk/finance/export | CSV of paid and refunded payments in a date range. Role FINANCE or ADMIN. Audited.
[**getAiUsage**](DeskApi.md#getaiusage) | **GET** /v1/desk/ai/usage | AI tokens and cost per feature per day, top consumers by pseudonym (only with 5 or more users), spend against the monthly cap, and circuit breaker state. Role FINANCE or ADMIN.
[**getDeskBatchProgress**](DeskApi.md#getdeskbatchprogress) | **GET** /v1/desk/institutions/{institutionId}/batches/{batchId}/progress | This week's batch totals and one row per learner who agreed to share. Display names only. Audited.
[**getDeskGrowth**](DeskApi.md#getdeskgrowth) | **GET** /v1/desk/growth | Desk Growth (plan v2 Phase 4): per-day aggregates for the last 30 IST days. Counts only, no person is named. Role OPS or ADMIN.
[**getDeskGrowthEngagement**](DeskApi.md#getdeskgrowthengagement) | **GET** /v1/desk/growth/engagement | Desk Growth engagement cards for 7, 30 or 90 days: DAU and WAU, D1/D3/D7/D30 retention, sessions per active learner, core action completion, onboarding funnel, feature use, top screens, install to first lesson to Pro screen counts and notification open rate per template. Aggregates only, consenting adults only; any group under 5 learners is hidden (null or left out). Role OPS, FINANCE or ADMIN.
[**getDeskGrowthInsights**](DeskApi.md#getdeskgrowthinsights) | **GET** /v1/desk/growth/insights | Desk Growth cards for 7, 30 or 90 days: sign-ups, activation, active learners by track, mocks, retention cohorts, referrals, Pro conversion, feed. Aggregates only; a card that cannot be read comes back with ok=false and the rest still load. Role OPS, FINANCE or ADMIN.
[**getDeskInstitution**](DeskApi.md#getdeskinstitution) | **GET** /v1/desk/institutions/{institutionId} | Batches, seat plans, seat usage and admins. ADMIN, or an INSTITUTION_ADMIN of this institution.
[**getDeskInstitutionOnboarding**](DeskApi.md#getdeskinstitutiononboarding) | **GET** /v1/desk/institutions/{institutionId}/onboarding | Onboarding status (invited, accepted, active) and the invitations of one institution.
[**getDeskPaperCoverage**](DeskApi.md#getdeskpapercoverage) | **GET** /v1/desk/papers/coverage | Per exam: papers found, downloaded, parsed, drafted, approved and live, with the sources that feed it. Role OPS or ADMIN.
[**getDeskSyllabus**](DeskApi.md#getdesksyllabus) | **GET** /v1/desk/syllabus/{examCode} | One exam's syllabus by subject and level, retired topics included.
[**getDeskUnread**](DeskApi.md#getdeskunread) | **GET** /v1/desk/notifications/unread | How many unread notices the signed-in staff member has (the bell).
[**getEmailUsage**](DeskApi.md#getemailusage) | **GET** /v1/desk/admin/email-usage | Emails and codes sent today and over 7 days per provider (Brevo, SMTP), quota used and left, split by purpose, the code abuse guard numbers and the last 20 failures (error codes only). Never an address, a code or a key. Role ADMIN. Response is Cache-Control: private, no-store.
[**getFinanceAttention**](DeskApi.md#getfinanceattention) | **GET** /v1/desk/finance/attention | Payments that need a person: stuck pending, recently failed, refunds Razorpay did not accept. Role FINANCE or ADMIN.
[**getFinancePayment**](DeskApi.md#getfinancepayment) | **GET** /v1/desk/finance/payments/{purchaseId} | One payment with its invoice, access, subscription and refunds. Role FINANCE or ADMIN.
[**getFinanceReconciliation**](DeskApi.md#getfinancereconciliation) | **GET** /v1/desk/finance/reconciliation | Compares recorded Razorpay payments with the access learners hold: paid without access, refunded still active, stuck. Role FINANCE or ADMIN.
[**getFinanceSummary**](DeskApi.md#getfinancesummary) | **GET** /v1/desk/finance/summary | Revenue for a date range: gross, refunded, kept, and by product. Default: last 30 days. Role FINANCE or ADMIN.
[**getRoleMatrix**](DeskApi.md#getrolematrix) | **GET** /v1/desk/admin/role-permissions | Role definitions: the catalogue of permissions and what each role holds. Role ADMIN.
[**getStallStats**](DeskApi.md#getstallstats) | **GET** /v1/desk/stall | Stall dashboard: challenges started, submitted and passed, sticker codes issued and redeemed. Role OPS, ADMIN or SUPPORT_AGENT.
[**grantStaffRole**](DeskApi.md#grantstaffrole) | **POST** /v1/desk/admin/staff/grant | Admin Desk: give a Desk role by email to an account that already exists (the teammate signs up in the app first). Role ADMIN. Giving ADMIN also needs a reason and a Desk sign-in from the last 30 minutes. Never to yourself. Audited.
[**hideDeskFeedItem**](DeskApi.md#hidedeskfeeditem) | **POST** /v1/desk/feed/hide | Hide a post or comment a moderator found. Files a moderation case decided as hide, so learners stop seeing it and the author sees the guideline reason. Audited. Role MODERATOR or ADMIN.
[**inviteDeskInstitutionPerson**](DeskApi.md#invitedeskinstitutionperson) | **POST** /v1/desk/institutions/{institutionId}/invites | Invite an administrator (ADMIN only) or a mentor by email. Audited.
[**lessonForReview**](DeskApi.md#lessonforreview) | **GET** /v1/desk/review/lessons/{lessonId} | One lesson with its source. Role REVIEWER or ADMIN.
[**listAutomationLog**](DeskApi.md#listautomationlog) | **GET** /v1/desk/automation-log | Everything the automation did (questions and alerts published, take-downs, topic tags), newest first. Role OPS or ADMIN.
[**listDeskChanges**](DeskApi.md#listdeskchanges) | **GET** /v1/desk/ops/changes | Who changed a flag, switch or setting, when, and from what to what (from the audit log). Role OPS or ADMIN.
[**listDeskFeed**](DeskApi.md#listdeskfeed) | **GET** /v1/desk/feed | Desk Feed (plan v2 Phase 4): newest learner posts, read-only, display names only, with whether a moderator hid each. Role MODERATOR or ADMIN.
[**listDeskInstitutions**](DeskApi.md#listdeskinstitutions) | **GET** /v1/desk/institutions | ADMIN: every institution. INSTITUTION_ADMIN: only the institutions they administer.
[**listDeskNotifications**](DeskApi.md#listdesknotifications) | **GET** /v1/desk/notifications | The signed-in staff member's notices (queues their roles can work) with read state, filters and paging.
[**listDeskPaperQuestions**](DeskApi.md#listdeskpaperquestions) | **GET** /v1/desk/paper-questions | Questions read from official papers, by review status. Role REVIEWER, OPS or ADMIN.
[**listDeskPaperSources**](DeskApi.md#listdeskpapersources) | **GET** /v1/desk/paper-sources | Official sources the papers service crawls, with robots status, last result and counts. Role OPS or ADMIN.
[**listDeskPayments**](DeskApi.md#listdeskpayments) | **GET** /v1/desk/payments | Desk Finance: payments, newest first, with totals. Role FINANCE or ADMIN.
[**listDeskProducts**](DeskApi.md#listdeskproducts) | **GET** /v1/desk/billing/products | Desk Finance plans and prices: every product, switched off ones too, with the price note. Role FINANCE or ADMIN.
[**listDeskQuestions**](DeskApi.md#listdeskquestions) | **GET** /v1/desk/questions | Every question in the bank with filters (track, subject, topic, status, difficulty, language, source, year, picture, text) and paging. Content editors see their own. Roles CREATOR, REVIEWER, OPS, ADMIN.
[**listDeskToursSeen**](DeskApi.md#listdesktoursseen) | **GET** /v1/desk/tours | Guided tours this staff member has already seen.
[**listDeskTracks**](DeskApi.md#listdesktracks) | **GET** /v1/desk/tracks | Desk Tracks (plan v2): every exam in the catalogue with its review state. Role OPS or ADMIN.
[**listDeskUnplacedPapers**](DeskApi.md#listdeskunplacedpapers) | **GET** /v1/desk/papers/unplaced | Papers the crawler could not place on an exam (tnpsc-other, trb-tn-other) with a suggested exam. Role OPS or ADMIN.
[**listExamChanges**](DeskApi.md#listexamchanges) | **GET** /v1/desk/exam-changes | Ops queue of official-site changes waiting for a human check. Role OPS or ADMIN (checked in the handler).
[**listExpoQuestions**](DeskApi.md#listexpoquestions) | **GET** /v1/desk/expo/questions | Expo Challenge question bank, newest first, with active counts per set. Role OPS, ADMIN or PUBLISHER.
[**listFinancePayments**](DeskApi.md#listfinancepayments) | **GET** /v1/desk/finance/payments | Razorpay payments, newest first, filtered by status, plan and date, paged by cursor. Role FINANCE or ADMIN.
[**listFlags**](DeskApi.md#listflags) | **GET** /v1/desk/ops/flags | Feature flags and emergency switches. Money flags are shown locked. Role OPS or ADMIN.
[**listSeasonChallenges**](DeskApi.md#listseasonchallenges) | **GET** /v1/desk/challenges | Seasonal challenges with live attempt, pass and code counts. Role OPS, PUBLISHER or ADMIN.
[**listSettings**](DeskApi.md#listsettings) | **GET** /v1/desk/ops/settings | Runtime settings (referral rewards, check-in reward, feed limits, price note) with defaults and ranges. Role OPS or ADMIN.
[**listStaff**](DeskApi.md#liststaff) | **GET** /v1/desk/admin/staff | Admin Desk: everyone with a Desk role and when each role was given. Role ADMIN.
[**lookupStaffByEmail**](DeskApi.md#lookupstaffbyemail) | **POST** /v1/desk/admin/staff/lookup | Admin Desk: find one account by its exact email, to give it a role. Not a search. Role ADMIN. Audited without the email.
[**lookupStickerCode**](DeskApi.md#lookupstickercode) | **GET** /v1/desk/sticker-codes/{code} | Staff see a code's checklist (challenge, post preview by display name) before redeeming. Role OPS, ADMIN or SUPPORT_AGENT.
[**markDeskNotificationsRead**](DeskApi.md#markdesknotificationsread) | **POST** /v1/desk/notifications/read | Mark chosen notices, or all of them, as read.
[**markDeskTourSeen**](DeskApi.md#markdesktourseen) | **POST** /v1/desk/tours/seen | Remember that this staff member has seen a guided tour.
[**moderationAppeals**](DeskApi.md#moderationappeals) | **GET** /v1/desk/moderation/appeals | Appeals, oldest first. Role MODERATOR or ADMIN.
[**moderationCase**](DeskApi.md#moderationcase) | **GET** /v1/desk/moderation/cases/{caseId} | One case with reports and the earlier cases of its author. Role MODERATOR or ADMIN.
[**moderationCases**](DeskApi.md#moderationcases) | **GET** /v1/desk/moderation/cases | Report queue: waiting, auto-flagged or done. Role MODERATOR or ADMIN.
[**moderationDecide**](DeskApi.md#moderationdecide) | **POST** /v1/desk/moderation/cases/{caseId}/decide | Dismiss, hide, warn, mute, remove from squad or suspend. A Community Guidelines reason is required except to dismiss. Audited. Role MODERATOR or ADMIN.
[**moderationDecideAppeal**](DeskApi.md#moderationdecideappeal) | **POST** /v1/desk/moderation/appeals/{appealId}/decide | Uphold or overturn (overturn lifts the limit). The moderator who decided the case cannot decide its appeal. Audited. Role MODERATOR or ADMIN.
[**moderationLift**](DeskApi.md#moderationlift) | **POST** /v1/desk/moderation/sanctions/{sanctionId}/lift | Lift a limit early. Audited. Role MODERATOR or ADMIN.
[**moderationLookup**](DeskApi.md#moderationlookup) | **POST** /v1/desk/moderation/lookup | Find a user by email for their safety record. Audited. Role MODERATOR or ADMIN.
[**moderationSummary**](DeskApi.md#moderationsummary) | **GET** /v1/desk/moderation/summary | Moderation counts. Role MODERATOR or ADMIN.
[**moderationUserRecord**](DeskApi.md#moderationuserrecord) | **GET** /v1/desk/moderation/users/{userId} | Safety record of one user: cases, sanctions and appeals (display name only). Role MODERATOR or ADMIN.
[**onboardDeskInstitution**](DeskApi.md#onboarddeskinstitution) | **POST** /v1/desk/institutions/onboard | Role ADMIN. Create an institution with its administrator contact, optional first seat plan and mentors, and email each invitation with a single-use, expiring set-up link. Audited.
[**opsSummary**](DeskApi.md#opssummary) | **GET** /v1/desk/ops/summary | Ops home: exam changes waiting, alert drafts waiting, alerts sent this week, flags on, watched official pages. Role OPS or ADMIN.
[**papersServiceStatus**](DeskApi.md#papersservicestatus) | **GET** /v1/desk/papers/service | Whether the papers service is set up and awake, and its last run. Role OPS or ADMIN.
[**publishSeasonChallenge**](DeskApi.md#publishseasonchallenge) | **POST** /v1/desk/challenges/{challengeId}/publish | Publish: needs enough active questions in its set. Role OPS or ADMIN. Audited.
[**questionForReview**](DeskApi.md#questionforreview) | **GET** /v1/desk/review/questions/{questionId} | One question with its marked answer and source. Role REVIEWER or ADMIN.
[**redeemStickerCode**](DeskApi.md#redeemstickercode) | **POST** /v1/desk/sticker-codes/redeem | Staff check a visitor's code and mark it used (one sticker per code). Role OPS, ADMIN or SUPPORT_AGENT. Audited.
[**refundFinancePayment**](DeskApi.md#refundfinancepayment) | **POST** /v1/desk/finance/payments/{purchaseId}/refund | Refund a payment through Razorpay (server side). Follows the documented rule: double charge or not delivered in full; Sparks only when the law requires; other reasons are Admin only. Audited.
[**rejectExamChange**](DeskApi.md#rejectexamchange) | **POST** /v1/desk/exam-changes/{changeId}/reject | 
[**rekeyPapersService**](DeskApi.md#rekeypapersservice) | **POST** /v1/desk/papers/rekey | Ask the papers service to read stuck answer keys again and pair them with their papers. Role OPS or ADMIN. Audited.
[**removeDeskInstitutionAdmin**](DeskApi.md#removedeskinstitutionadmin) | **POST** /v1/desk/institutions/{institutionId}/admins/{userId}/remove | Role ADMIN. Take away a person's admin access to this institution. Audited.
[**removeDeskSeat**](DeskApi.md#removedeskseat) | **POST** /v1/desk/institutions/{institutionId}/seats/{seatId}/remove | Remove a learner's seat. ADMIN, or an INSTITUTION_ADMIN of this institution. Sharing stops and the seat's Pro is revoked. Audited.
[**removeDistractingApp**](DeskApi.md#removedistractingapp) | **POST** /v1/desk/ops/distracting-apps/remove | Remove one entry. Role OPS or ADMIN. Audited.
[**resendDeskInstitutionInvite**](DeskApi.md#resenddeskinstitutioninvite) | **POST** /v1/desk/institutions/{institutionId}/invites/{inviteId}/resend | Send the invitation again with a fresh link. The earlier link stops working. Audited.
[**resetStaffAuthenticator**](DeskApi.md#resetstaffauthenticator) | **POST** /v1/desk/admin/staff/reset-authenticator | Admin Desk: a staff member lost their phone. Removes their authenticator and signs them out; they set up a new one at next sign-in. Role ADMIN. Audited.
[**reviewDecide**](DeskApi.md#reviewdecide) | **POST** /v1/desk/review/decisions | Verify (publishes), send back with a note, or reject with a note. Role REVIEWER or ADMIN. Audited.
[**reviewQueue**](DeskApi.md#reviewqueue) | **GET** /v1/desk/review/queue | Questions and lessons waiting for review, oldest first. Role REVIEWER or ADMIN.
[**reviewReports**](DeskApi.md#reviewreports) | **GET** /v1/desk/review/reports | Correction log: aspirants' Report a mistake, newest first. Role REVIEWER or ADMIN.
[**reviewSummary**](DeskApi.md#reviewsummary) | **GET** /v1/desk/review/summary | Review Desk counts. Role REVIEWER or ADMIN.
[**revokeDeskInstitutionInvite**](DeskApi.md#revokedeskinstitutioninvite) | **POST** /v1/desk/institutions/{institutionId}/invites/{inviteId}/revoke | Cancel an invitation; its link stops working. Audited.
[**revokeStaffRole**](DeskApi.md#revokestaffrole) | **POST** /v1/desk/admin/staff/revoke | Admin Desk: take a Desk role away and end that person's sessions. Never your own role. The last Admin cannot be removed. Removing ADMIN needs a reason and a Desk sign-in from the last 30 minutes. Role ADMIN. Audited.
[**rotateDeskBatchInvite**](DeskApi.md#rotatedeskbatchinvite) | **POST** /v1/desk/institutions/{institutionId}/batches/{batchId}/invite | Make a new invite code for a batch. The old one stops working. Audited.
[**runDeskPaperSource**](DeskApi.md#rundeskpapersource) | **POST** /v1/desk/paper-sources/{id}/run | Queue a crawl of one source now. Role OPS or ADMIN. Audited. Refused for a disabled source.
[**runPapersService**](DeskApi.md#runpapersservice) | **POST** /v1/desk/papers/run | Ask the papers service to fetch new official papers from tnpsc.gov.in now. Role OPS or ADMIN. Audited.
[**saveCosmetic**](DeskApi.md#savecosmetic) | **POST** /v1/desk/cosmetics | Add or edit one item, including its unlock rule, price and artwork. Disable an item with active=false. Role OPS or ADMIN. Audited.
[**saveDistractingApp**](DeskApi.md#savedistractingapp) | **POST** /v1/desk/ops/distracting-apps | Add or edit one entry. Essential apps (phone, messages, maps, banking, HeyMey) are refused. Role OPS or ADMIN. Audited.
[**saveExpoQuestion**](DeskApi.md#saveexpoquestion) | **POST** /v1/desk/expo/questions | Create or edit one Expo Challenge question (audited). Saving publishes it when active; inactive questions are never drawn.
[**saveSavedReply**](DeskApi.md#savesavedreply) | **POST** /v1/desk/support/saved-replies | Create or edit a saved reply. Audited. Role SUPPORT_AGENT or ADMIN.
[**savedReplies**](DeskApi.md#savedreplies) | **GET** /v1/desk/support/saved-replies | Saved replies, most used first. Role SUPPORT_AGENT or ADMIN.
[**searchAudit**](DeskApi.md#searchaudit) | **GET** /v1/desk/admin/audit | Audit log, newest first. Read-only. Role ADMIN.
[**sentAlerts**](DeskApi.md#sentalerts) | **GET** /v1/desk/ops/alerts | Exam Alerts already sent, newest first. Role OPS or ADMIN.
[**setDeskPaperSourceEnabled**](DeskApi.md#setdeskpapersourceenabled) | **POST** /v1/desk/paper-sources/{id}/enabled | Turn a source on or off. Role OPS or ADMIN. Audited.
[**setDeskProductPromo**](DeskApi.md#setdeskproductpromo) | **POST** /v1/desk/billing/products/{productId}/promo | Start or change a real promo: list price, current price, optional label and end time. Role ADMIN. Needs `confirm` = the product code. Audited.
[**setFlag**](DeskApi.md#setflag) | **POST** /v1/desk/ops/flags | Turn a flag on or off. Money flags are refused. Role ADMIN. Audited.
[**setPaperStatus**](DeskApi.md#setpaperstatus) | **POST** /v1/desk/papers/{paperId}/status | Publish or hide a paper. Role OPS or ADMIN. Audited.
[**setReportStatus**](DeskApi.md#setreportstatus) | **POST** /v1/desk/review/reports/{reportId}/status | Mark a report triaged, fixed or not a mistake. Role REVIEWER or ADMIN. Audited.
[**setRolePermissions**](DeskApi.md#setrolepermissions) | **POST** /v1/desk/admin/role-permissions | Replace what one role may do. Admin always keeps staff management and audit access. Role ADMIN. Audited with before and after.
[**setSetting**](DeskApi.md#setsetting) | **POST** /v1/desk/ops/settings | Change one setting inside its range. Unknown keys are refused. Role ADMIN. Audited with before and after.
[**setStaffEnabled**](DeskApi.md#setstaffenabled) | **POST** /v1/desk/admin/staff/status | Switch a staff member off or on. Switching off ends their Desk sessions. Never yourself, never the last Admin. Role ADMIN. Audited.
[**setSwitch**](DeskApi.md#setswitch) | **POST** /v1/desk/ops/switches | Turn an emergency switch on (reason required) or off. Role OPS or ADMIN. Audited.
[**signDeskMediaUpload**](DeskApi.md#signdeskmediaupload) | **POST** /v1/desk/media/sign | A short-lived signed Cloudinary upload for a question or option picture (compressed to WebP, longest side 1280). The API secret never leaves the server. Roles CREATOR, REVIEWER, OPS, ADMIN.
[**studioImport**](DeskApi.md#studioimport) | **POST** /v1/desk/studio/import | Bulk import up to 200 questions as drafts. Invalid rows are skipped and reported. Never publishes. Role CREATOR or ADMIN. Audited.
[**studioItems**](DeskApi.md#studioitems) | **GET** /v1/desk/studio/items | My questions and lessons, newest first. Role CREATOR or ADMIN.
[**studioLesson**](DeskApi.md#studiolesson) | **GET** /v1/desk/studio/lessons/{lessonId} | One of my lessons for editing. Role CREATOR or ADMIN.
[**studioQuestion**](DeskApi.md#studioquestion) | **GET** /v1/desk/studio/questions/{questionId} | One of my questions for editing. Role CREATOR or ADMIN.
[**studioSaveLesson**](DeskApi.md#studiosavelesson) | **POST** /v1/desk/studio/lessons | Create or edit a lesson draft; submit=true sends it for review. Role CREATOR or ADMIN. Audited.
[**studioSaveQuestion**](DeskApi.md#studiosavequestion) | **POST** /v1/desk/studio/questions | Create (no id) or edit (id, drafts only) a question draft; submit=true sends it for review. Role CREATOR or ADMIN. Audited.
[**studioSubmit**](DeskApi.md#studiosubmit) | **POST** /v1/desk/studio/submit | Send a draft for review. Role CREATOR or ADMIN. Audited.
[**studioSummary**](DeskApi.md#studiosummary) | **GET** /v1/desk/studio/summary | Studio counts for my items (all items for Admin). Role CREATOR or ADMIN.
[**studioTopics**](DeskApi.md#studiotopics) | **GET** /v1/desk/studio/topics | Topics of an exam, for the editor's topic picker. Role CREATOR or ADMIN.
[**supportInbox**](DeskApi.md#supportinbox) | **GET** /v1/desk/support/tickets | Support inbox. Role SUPPORT_AGENT or ADMIN.
[**supportReply**](DeskApi.md#supportreply) | **POST** /v1/desk/support/tickets/{ticketId}/replies | Reply to the user, or add an internal note. Can solve the ticket. Audited. Role SUPPORT_AGENT or ADMIN.
[**supportRevealEmail**](DeskApi.md#supportrevealemail) | **POST** /v1/desk/support/tickets/{ticketId}/reveal-email | Show the user's email to the agent. Audited. Role SUPPORT_AGENT or ADMIN.
[**supportSummary**](DeskApi.md#supportsummary) | **GET** /v1/desk/support/summary | Support counts and median first reply this week. Role SUPPORT_AGENT or ADMIN.
[**supportTicket**](DeskApi.md#supportticket) | **GET** /v1/desk/support/tickets/{ticketId} | One ticket with internal notes; the user's email is masked. Role SUPPORT_AGENT or ADMIN.
[**supportUpdate**](DeskApi.md#supportupdate) | **POST** /v1/desk/support/tickets/update | Assign, unassign, set status or priority on one or more tickets. Audited. Role SUPPORT_AGENT or ADMIN.
[**undoAutomation**](DeskApi.md#undoautomation) | **POST** /v1/desk/automation-log/undo | Undo listed automatic actions (each at most once). Role OPS or ADMIN. Audited.
[**updateDeskBatch**](DeskApi.md#updatedeskbatch) | **POST** /v1/desk/institutions/{institutionId}/batches/{batchId} | Rename, change the exam date, or archive a batch. Archiving revokes its invite code. Audited.
[**updateDeskInstitution**](DeskApi.md#updatedeskinstitution) | **POST** /v1/desk/institutions/{institutionId} | Role ADMIN. Edit contact details or suspend or reactivate. Suspending ends no seat; it stops new joins. Audited.
[**updateDeskPaperQuestion**](DeskApi.md#updatedeskpaperquestion) | **PATCH** /v1/desk/paper-questions/{id} | Fix the text, options, answer or pictures of a pending question. Audited.
[**updateDeskProduct**](DeskApi.md#updatedeskproduct) | **POST** /v1/desk/billing/products/{productId} | Edit a product's title, description, badge, price or on/off. Role ADMIN. A price change needs `confirm` = the product code. Audited.
[**updateDeskSubject**](DeskApi.md#updatedesksubject) | **PATCH** /v1/desk/syllabus/subjects/{code} | Rename or reorder a subject. Audited.
[**updateDeskTopic**](DeskApi.md#updatedesktopic) | **PATCH** /v1/desk/syllabus/topics/{topicId} | Rename, move to another level, reorder, retire or restore a topic, or change its exams. The id never changes. Audited.
[**updateDeskTrack**](DeskApi.md#updatedesktrack) | **PATCH** /v1/desk/tracks/{code} | Publish or hide an exam, mark it verified, set its pattern and notification link. Audited.
[**updateSeasonChallenge**](DeskApi.md#updateseasonchallenge) | **POST** /v1/desk/challenges/{challengeId} | Change a challenge's settings. An archived challenge is locked; a live one keeps its code prefix. Role OPS or ADMIN. Audited with before and after.
[**verifyDeskTotp**](DeskApi.md#verifydesktotp) | **POST** /v1/auth/desk/totp/verify | Complete Desk sign-in with the authenticator code.


# **addDeskInstitutionAdmin**
> InstitutionOk addDeskInstitutionAdmin(institutionId, idempotencyKey, addInstitutionAdminBody)

Role ADMIN. Make a person an admin of this institution only. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final addInstitutionAdminBody = AddInstitutionAdminBody(); // AddInstitutionAdminBody | 

try {
    final result = api_instance.addDeskInstitutionAdmin(institutionId, idempotencyKey, addInstitutionAdminBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->addDeskInstitutionAdmin: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **addInstitutionAdminBody** | [**AddInstitutionAdminBody**](AddInstitutionAdminBody.md)|  | [optional] 

### Return type

[**InstitutionOk**](InstitutionOk.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **addDeskPaper**
> DeskPaperAddResult addDeskPaper(idempotencyKey, deskPaperAddBody)

Add one official paper by its address, or upload the PDF when the site refuses automated downloads. The download is queued; the papers service fetches it with a browser agent only because a person asked. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskPaperAddBody = DeskPaperAddBody(); // DeskPaperAddBody | 

try {
    final result = api_instance.addDeskPaper(idempotencyKey, deskPaperAddBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->addDeskPaper: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskPaperAddBody** | [**DeskPaperAddBody**](DeskPaperAddBody.md)|  | [optional] 

### Return type

[**DeskPaperAddResult**](DeskPaperAddResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **alertDrafts**
> AlertDrafts alertDrafts(status)

Exam Alert drafts. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final status = status_example; // String | 

try {
    final result = api_instance.alertDrafts(status);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->alertDrafts: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **status** | **String**|  | [optional] [default to 'waiting']

### Return type

[**AlertDrafts**](AlertDrafts.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **approveAlertDraft**
> AlertDraftDecided approveAlertDraft(draftId, idempotencyKey)

Publish a draft to everyone following the exam. The author cannot approve. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final draftId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.approveAlertDraft(draftId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->approveAlertDraft: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **draftId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**AlertDraftDecided**](AlertDraftDecided.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **approveAutoCheckedPaperQuestions**
> DeskPaperAutoApproveResult approveAutoCheckedPaperQuestions(idempotencyKey, deskPaperAutoApproveBody)

Approve the pending questions that passed every automatic check, up to `limit`. Role REVIEWER, OPS or ADMIN. Each approval is audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskPaperAutoApproveBody = DeskPaperAutoApproveBody(); // DeskPaperAutoApproveBody | 

try {
    final result = api_instance.approveAutoCheckedPaperQuestions(idempotencyKey, deskPaperAutoApproveBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->approveAutoCheckedPaperQuestions: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskPaperAutoApproveBody** | [**DeskPaperAutoApproveBody**](DeskPaperAutoApproveBody.md)|  | [optional] 

### Return type

[**DeskPaperAutoApproveResult**](DeskPaperAutoApproveResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **approveExamChange**
> ExamChange approveExamChange(changeId, idempotencyKey, approveExamChangeBody)

Human-approved: publishes an Exam Alert (exams.notification_published) to followers. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final changeId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final approveExamChangeBody = ApproveExamChangeBody(); // ApproveExamChangeBody | 

try {
    final result = api_instance.approveExamChange(changeId, idempotencyKey, approveExamChangeBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->approveExamChange: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **changeId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **approveExamChangeBody** | [**ApproveExamChangeBody**](ApproveExamChangeBody.md)|  | [optional] 

### Return type

[**ExamChange**](ExamChange.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **archiveSeasonChallenge**
> SeasonChallenge archiveSeasonChallenge(challengeId, idempotencyKey)

Archive a challenge: learners can no longer start it. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final challengeId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.archiveSeasonChallenge(challengeId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->archiveSeasonChallenge: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **challengeId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**SeasonChallenge**](SeasonChallenge.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **assignDeskPapers**
> DeskPaperAssignResult assignDeskPapers(idempotencyKey, deskPaperAssignBody)

Put papers on an exam (or accept each suggestion) and queue their download. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskPaperAssignBody = DeskPaperAssignBody(); // DeskPaperAssignBody | 

try {
    final result = api_instance.assignDeskPapers(idempotencyKey, deskPaperAssignBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->assignDeskPapers: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskPaperAssignBody** | [**DeskPaperAssignBody**](DeskPaperAssignBody.md)|  | [optional] 

### Return type

[**DeskPaperAssignResult**](DeskPaperAssignResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **bulkDeskFeed**
> DeskFeedBulkResult bulkDeskFeed(idempotencyKey, deskFeedBulkBody)

Hide or restore up to 100 posts. Hiding needs a community-guideline reason. Role MODERATOR or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskFeedBulkBody = DeskFeedBulkBody(); // DeskFeedBulkBody | 

try {
    final result = api_instance.bulkDeskFeed(idempotencyKey, deskFeedBulkBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->bulkDeskFeed: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskFeedBulkBody** | [**DeskFeedBulkBody**](DeskFeedBulkBody.md)|  | [optional] 

### Return type

[**DeskFeedBulkResult**](DeskFeedBulkResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **bulkDeskPapers**
> BulkResult bulkDeskPapers(idempotencyKey, deskPaperBulkBody)

Publish or unpublish many papers: chosen ids, or everything matching a filter in chunks of up to 200. Publishing needs confirmReviewed; papers without a year, an official source or a stored file are skipped. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskPaperBulkBody = DeskPaperBulkBody(); // DeskPaperBulkBody | 

try {
    final result = api_instance.bulkDeskPapers(idempotencyKey, deskPaperBulkBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->bulkDeskPapers: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskPaperBulkBody** | [**DeskPaperBulkBody**](DeskPaperBulkBody.md)|  | [optional] 

### Return type

[**BulkResult**](BulkResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **bulkDeskQuestions**
> BulkResult bulkDeskQuestions(idempotencyKey, deskQuestionBulkBody)

Verify and activate, reject or move many questions at once: a chosen page of ids, or every question matching a filter in chunks of up to 200 (send the returned nextAfterId until done). Verify and reject need REVIEWER or ADMIN; move needs REVIEWER, OPS or ADMIN. Items that are not ready are skipped with a reason. A dry run only counts. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskQuestionBulkBody = DeskQuestionBulkBody(); // DeskQuestionBulkBody | 

try {
    final result = api_instance.bulkDeskQuestions(idempotencyKey, deskQuestionBulkBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->bulkDeskQuestions: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskQuestionBulkBody** | [**DeskQuestionBulkBody**](DeskQuestionBulkBody.md)|  | [optional] 

### Return type

[**BulkResult**](BulkResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **bulkUnpublishPaperQuestions**
> DeskPaperBulkResult bulkUnpublishPaperQuestions(idempotencyKey, deskPaperBulkFilter)

Take auto-published questions off learners and back to the review queue. Role REVIEWER, OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskPaperBulkFilter = DeskPaperBulkFilter(); // DeskPaperBulkFilter | 

try {
    final result = api_instance.bulkUnpublishPaperQuestions(idempotencyKey, deskPaperBulkFilter);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->bulkUnpublishPaperQuestions: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskPaperBulkFilter** | [**DeskPaperBulkFilter**](DeskPaperBulkFilter.md)|  | [optional] 

### Return type

[**DeskPaperBulkResult**](DeskPaperBulkResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **bulkVerifyPaperQuestions**
> DeskPaperBulkResult bulkVerifyPaperQuestions(idempotencyKey, deskPaperBulkFilter)

Mark auto-published questions as checked by staff (removes the learner label). Role REVIEWER, OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskPaperBulkFilter = DeskPaperBulkFilter(); // DeskPaperBulkFilter | 

try {
    final result = api_instance.bulkVerifyPaperQuestions(idempotencyKey, deskPaperBulkFilter);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->bulkVerifyPaperQuestions: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskPaperBulkFilter** | [**DeskPaperBulkFilter**](DeskPaperBulkFilter.md)|  | [optional] 

### Return type

[**DeskPaperBulkResult**](DeskPaperBulkResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **cancelDeskSeatPlan**
> InstitutionOk cancelDeskSeatPlan(institutionId, planId, idempotencyKey)

Role ADMIN. Cancel a seat plan: its seats are removed and their Pro from the seat is revoked. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final planId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.cancelDeskSeatPlan(institutionId, planId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->cancelDeskSeatPlan: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **planId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**InstitutionOk**](InstitutionOk.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **confirmDeskPaperQuestionTopic**
> DeskPaperTopicResult confirmDeskPaperQuestionTopic(id, idempotencyKey, deskPaperTopicBody)

Confirm, change or clear the topic of a draft question. Role REVIEWER, OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskPaperTopicBody = DeskPaperTopicBody(); // DeskPaperTopicBody | 

try {
    final result = api_instance.confirmDeskPaperQuestionTopic(id, idempotencyKey, deskPaperTopicBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->confirmDeskPaperQuestionTopic: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **deskPaperTopicBody** | [**DeskPaperTopicBody**](DeskPaperTopicBody.md)|  | [optional] 

### Return type

[**DeskPaperTopicResult**](DeskPaperTopicResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **cosmeticArtworkTicket**
> ArtworkTicket cosmeticArtworkTicket(idempotencyKey, artworkTicketBody)

A short-lived signed upload for one artwork image on Cloudinary. 503 ARTWORK_UPLOADS_DISABLED when uploads are not set up. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final artworkTicketBody = ArtworkTicketBody(); // ArtworkTicketBody | 

try {
    final result = api_instance.cosmeticArtworkTicket(idempotencyKey, artworkTicketBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->cosmeticArtworkTicket: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **artworkTicketBody** | [**ArtworkTicketBody**](ArtworkTicketBody.md)|  | [optional] 

### Return type

[**ArtworkTicket**](ArtworkTicket.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createAlertDraft**
> AlertDraft createAlertDraft(idempotencyKey, alertDraftBody)

Write an Exam Alert. It must link an official page. A second person publishes it. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final alertDraftBody = AlertDraftBody(); // AlertDraftBody | 

try {
    final result = api_instance.createAlertDraft(idempotencyKey, alertDraftBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->createAlertDraft: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **alertDraftBody** | [**AlertDraftBody**](AlertDraftBody.md)|  | [optional] 

### Return type

[**AlertDraft**](AlertDraft.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createDeskBatch**
> InstituteBatch createDeskBatch(institutionId, idempotencyKey, createBatchBody)

Create a batch with its first invite code. ADMIN, or an INSTITUTION_ADMIN of this institution. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final createBatchBody = CreateBatchBody(); // CreateBatchBody | 

try {
    final result = api_instance.createDeskBatch(institutionId, idempotencyKey, createBatchBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->createDeskBatch: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **createBatchBody** | [**CreateBatchBody**](CreateBatchBody.md)|  | [optional] 

### Return type

[**InstituteBatch**](InstituteBatch.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createDeskInstitution**
> InstitutionDetail createDeskInstitution(idempotencyKey, createInstitutionBody)

Role ADMIN. Create an institution. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final createInstitutionBody = CreateInstitutionBody(); // CreateInstitutionBody | 

try {
    final result = api_instance.createDeskInstitution(idempotencyKey, createInstitutionBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->createDeskInstitution: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **createInstitutionBody** | [**CreateInstitutionBody**](CreateInstitutionBody.md)|  | [optional] 

### Return type

[**InstitutionDetail**](InstitutionDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createDeskSeatPlan**
> SeatPlanRow createDeskSeatPlan(institutionId, idempotencyKey, createSeatPlanBody)

Role ADMIN. Record a seat plan after an invoice or offline payment. Audited. Price falls back to seats x the Desk default seat price.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final createSeatPlanBody = CreateSeatPlanBody(); // CreateSeatPlanBody | 

try {
    final result = api_instance.createDeskSeatPlan(institutionId, idempotencyKey, createSeatPlanBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->createDeskSeatPlan: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **createSeatPlanBody** | [**CreateSeatPlanBody**](CreateSeatPlanBody.md)|  | [optional] 

### Return type

[**SeatPlanRow**](SeatPlanRow.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createDeskSubject**
> DeskSubject createDeskSubject(idempotencyKey, deskSubjectCreate)

Add a subject. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskSubjectCreate = DeskSubjectCreate(); // DeskSubjectCreate | 

try {
    final result = api_instance.createDeskSubject(idempotencyKey, deskSubjectCreate);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->createDeskSubject: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskSubjectCreate** | [**DeskSubjectCreate**](DeskSubjectCreate.md)|  | [optional] 

### Return type

[**DeskSubject**](DeskSubject.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createDeskTopic**
> DeskSyllabusTopic createDeskTopic(idempotencyKey, deskTopicCreate)

Add a topic to a subject at a level, tagged to one or more exams. It goes to the end of its level. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskTopicCreate = DeskTopicCreate(); // DeskTopicCreate | 

try {
    final result = api_instance.createDeskTopic(idempotencyKey, deskTopicCreate);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->createDeskTopic: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskTopicCreate** | [**DeskTopicCreate**](DeskTopicCreate.md)|  | [optional] 

### Return type

[**DeskSyllabusTopic**](DeskSyllabusTopic.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createSeasonChallenge**
> SeasonChallenge createSeasonChallenge(idempotencyKey, challengeBody)

Create a draft challenge for any season, event or venue. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final challengeBody = ChallengeBody(); // ChallengeBody | 

try {
    final result = api_instance.createSeasonChallenge(idempotencyKey, challengeBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->createSeasonChallenge: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **challengeBody** | [**ChallengeBody**](ChallengeBody.md)|  | [optional] 

### Return type

[**SeasonChallenge**](SeasonChallenge.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **decideDeskPaperQuestion**
> DeskPaperQuestion decideDeskPaperQuestion(id, idempotencyKey, deskPaperQuestionDecision)

Approve or reject a pending question. Only approved questions reach learners. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskPaperQuestionDecision = DeskPaperQuestionDecision(); // DeskPaperQuestionDecision | 

try {
    final result = api_instance.decideDeskPaperQuestion(id, idempotencyKey, deskPaperQuestionDecision);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->decideDeskPaperQuestion: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **deskPaperQuestionDecision** | [**DeskPaperQuestionDecision**](DeskPaperQuestionDecision.md)|  | [optional] 

### Return type

[**DeskPaperQuestion**](DeskPaperQuestion.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deleteSavedReply**
> ReplyDeleted deleteSavedReply(replyId, idempotencyKey)

Delete a saved reply. Audited. Role SUPPORT_AGENT or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final replyId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.deleteSavedReply(replyId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->deleteSavedReply: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **replyId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**ReplyDeleted**](ReplyDeleted.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deskBuildMocks**
> BuildMocksResult deskBuildMocks(idempotencyKey, buildMocksBody)

Build or top up auto mocks from published questions, for one exam or all. done=false means call again. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final buildMocksBody = BuildMocksBody(); // BuildMocksBody | 

try {
    final result = api_instance.deskBuildMocks(idempotencyKey, buildMocksBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->deskBuildMocks: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **buildMocksBody** | [**BuildMocksBody**](BuildMocksBody.md)|  | [optional] 

### Return type

[**BuildMocksResult**](BuildMocksResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deskCloseRoom**
> RoomDone deskCloseRoom(roomId, idempotencyKey)

Close a study room from Desk (for example after a report). Audited. Role MODERATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final roomId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.deskCloseRoom(roomId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->deskCloseRoom: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **roomId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**RoomDone**](RoomDone.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deskContentCoverage**
> ContentCoverage deskContentCoverage()

Per exam: topics, topics with lessons, topics with three or more published questions, official paper drafts (pending, auto-checked, approved) and published previous-year questions, sorted by the largest gap. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();

try {
    final result = api_instance.deskContentCoverage();
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->deskContentCoverage: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**ContentCoverage**](ContentCoverage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deskContentPublish**
> ContentPublishResult deskContentPublish(idempotencyKey, contentPublishBody)

Publish, for one exam and in chunks, official-syllabus topics held for review (OPS or ADMIN), or lessons and practice questions waiting in review (ADMIN only). Questions stay labelled \"Practice set, not official\". The changed ids go to the Automation log, which can undo them. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final contentPublishBody = ContentPublishBody(); // ContentPublishBody | 

try {
    final result = api_instance.deskContentPublish(idempotencyKey, contentPublishBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->deskContentPublish: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **contentPublishBody** | [**ContentPublishBody**](ContentPublishBody.md)|  | [optional] 

### Return type

[**ContentPublishResult**](ContentPublishResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deskCosmetics**
> DeskCosmeticPage deskCosmetics(kind, rule, active, q, page, pageSize)

The whole catalogue, hidden items too, filtered and paged. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final kind = ; // CosmeticKind | 
final rule = ; // CosmeticUnlockRule | 
final active = active_example; // String | 
final q = q_example; // String | 
final page = 56; // int | 
final pageSize = 56; // int | 

try {
    final result = api_instance.deskCosmetics(kind, rule, active, q, page, pageSize);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->deskCosmetics: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **kind** | [**CosmeticKind**](.md)|  | [optional] 
 **rule** | [**CosmeticUnlockRule**](.md)|  | [optional] 
 **active** | **String**|  | [optional] 
 **q** | **String**|  | [optional] 
 **page** | **int**|  | [optional] [default to 1]
 **pageSize** | **int**|  | [optional] [default to 25]

### Return type

[**DeskCosmeticPage**](DeskCosmeticPage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deskDistractingApps**
> DeskDistractingAppList deskDistractingApps()

Every entry of the distracting apps list, hidden ones too. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();

try {
    final result = api_instance.deskDistractingApps();
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->deskDistractingApps: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**DeskDistractingAppList**](DeskDistractingAppList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deskGuardianLink**
> DeskGuardianLink deskGuardianLink(childId)

Guardian link state for a child account (SUPPORT_AGENT or ADMIN). No guardian email or name.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final childId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.deskGuardianLink(childId);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->deskGuardianLink: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **childId** | **String**|  | 

### Return type

[**DeskGuardianLink**](DeskGuardianLink.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deskGuardianRevoke**
> DeskGuardianLink deskGuardianRevoke(childId, idempotencyKey, deskGuardianRevokeBody)

Revoke a guardian link on the guardian's request: the child's account is closed and scheduled for deletion. Audited with the reason.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final childId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskGuardianRevokeBody = DeskGuardianRevokeBody(); // DeskGuardianRevokeBody | 

try {
    final result = api_instance.deskGuardianRevoke(childId, idempotencyKey, deskGuardianRevokeBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->deskGuardianRevoke: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **childId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **deskGuardianRevokeBody** | [**DeskGuardianRevokeBody**](DeskGuardianRevokeBody.md)|  | [optional] 

### Return type

[**DeskGuardianLink**](DeskGuardianLink.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deskMockCoverage**
> MockCoverage deskMockCoverage()

Per published exam: the paper pattern against the published question pool, live mocks and what is missing. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();

try {
    final result = api_instance.deskMockCoverage();
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->deskMockCoverage: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**MockCoverage**](MockCoverage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deskPapers**
> DeskPaperList deskPapers(status, examCode, year, kind, q, offset, limit)

All fetched papers with their status. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final status = status_example; // String | 
final examCode = examCode_example; // String | 
final year = 56; // int | 
final kind = kind_example; // String | 
final q = q_example; // String | 
final offset = 56; // int | 
final limit = 56; // int | 

try {
    final result = api_instance.deskPapers(status, examCode, year, kind, q, offset, limit);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->deskPapers: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **status** | **String**|  | [optional] 
 **examCode** | **String**|  | [optional] 
 **year** | **int**|  | [optional] 
 **kind** | **String**|  | [optional] 
 **q** | **String**|  | [optional] 
 **offset** | **int**|  | [optional] [default to 0]
 **limit** | **int**|  | [optional] [default to 25]

### Return type

[**DeskPaperList**](DeskPaperList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deskSparksLedger**
> SparksLedger deskSparksLedger(userId, email, limit)

One learner's Sparks ledger by user id or email, for support. Read-only. Every lookup is audited. Role SUPPORT_AGENT, FINANCE or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final userId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final email = email_example; // String | 
final limit = 56; // int | 

try {
    final result = api_instance.deskSparksLedger(userId, email, limit);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->deskSparksLedger: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **userId** | **String**|  | [optional] 
 **email** | **String**|  | [optional] 
 **limit** | **int**|  | [optional] [default to 50]

### Return type

[**SparksLedger**](SparksLedger.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deskSparksOverview**
> SparksOverview deskSparksOverview()

Read-only Sparks totals: sold, spent, reversed, outstanding, and the items bought with Sparks. Role FINANCE or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();

try {
    final result = api_instance.deskSparksOverview();
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->deskSparksOverview: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**SparksOverview**](SparksOverview.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deskUser**
> DeskUserDetail deskUser(userId)

One learner: profile, progress, activity and recent events. Email masked. Writes an audit row for every view. Role SUPPORT_AGENT, OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final userId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.deskUser(userId);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->deskUser: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **userId** | **String**|  | 

### Return type

[**DeskUserDetail**](DeskUserDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deskUserRevealEmail**
> DeskUserRevealedEmail deskUserRevealEmail(userId, idempotencyKey, deskUserRevealBody)

Show the learner's email to staff. A reason is required and the reveal is audited. Role SUPPORT_AGENT, OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final userId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskUserRevealBody = DeskUserRevealBody(); // DeskUserRevealBody | 

try {
    final result = api_instance.deskUserRevealEmail(userId, idempotencyKey, deskUserRevealBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->deskUserRevealEmail: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **userId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **deskUserRevealBody** | [**DeskUserRevealBody**](DeskUserRevealBody.md)|  | [optional] 

### Return type

[**DeskUserRevealedEmail**](DeskUserRevealedEmail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deskUsers**
> DeskUserPage deskUsers(q, track, plan, active, sort, cursor, limit)

Search and list learners: by display name or email prefix, with track, plan and activity filters. Email is never returned. Role SUPPORT_AGENT, OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final q = q_example; // String | 
final track = track_example; // String | 
final plan = plan_example; // String | 
final active = active_example; // String | 
final sort = sort_example; // String | 
final cursor = cursor_example; // String | 
final limit = 56; // int | 

try {
    final result = api_instance.deskUsers(q, track, plan, active, sort, cursor, limit);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->deskUsers: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **q** | **String**|  | [optional] 
 **track** | **String**|  | [optional] 
 **plan** | **String**|  | [optional] 
 **active** | **String**|  | [optional] 
 **sort** | **String**|  | [optional] [default to 'last_active']
 **cursor** | **String**|  | [optional] 
 **limit** | **int**|  | [optional] [default to 25]

### Return type

[**DeskUserPage**](DeskUserPage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **discardAlertDraft**
> AlertDraftDecided discardAlertDraft(draftId, idempotencyKey)

Discard a draft. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final draftId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.discardAlertDraft(draftId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->discardAlertDraft: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **draftId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**AlertDraftDecided**](AlertDraftDecided.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **draftDeskLesson**
> DeskLessonDraft draftDeskLesson(topicId, idempotencyKey)

Ask the AI gateway (free models first) for a lesson DRAFT for this topic. Saved as a Studio draft; never shown to learners until a reviewer approves it. Off unless the setting ai.lesson_drafts_enabled is 1. Role CREATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final topicId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.draftDeskLesson(topicId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->draftDeskLesson: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **topicId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**DeskLessonDraft**](DeskLessonDraft.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **endDeskProductPromo**
> DeskProduct endDeskProductPromo(productId, idempotencyKey)

End a promo now: the product returns to its list price. Role ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final productId = productId_example; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.endDeskProductPromo(productId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->endDeskProductPromo: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **productId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**DeskProduct**](DeskProduct.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **enrollDeskTotp**
> DeskTotpEnrollResponse enrollDeskTotp(idempotencyKey, deskTotpEnrollBody)

First Desk sign-in: create the authenticator secret for this staff/partner account.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskTotpEnrollBody = DeskTotpEnrollBody(); // DeskTotpEnrollBody | 

try {
    final result = api_instance.enrollDeskTotp(idempotencyKey, deskTotpEnrollBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->enrollDeskTotp: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskTotpEnrollBody** | [**DeskTotpEnrollBody**](DeskTotpEnrollBody.md)|  | [optional] 

### Return type

[**DeskTotpEnrollResponse**](DeskTotpEnrollResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **exportAudit**
> AuditExport exportAudit(action, actorId, entityType, severity, q, from, to)

CSV of audit entries matching the filters (up to 5,000, newest first). Role ADMIN. The export itself is audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final action = action_example; // String | 
final actorId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final entityType = entityType_example; // String | 
final severity = severity_example; // String | 
final q = q_example; // String | 
final from = 2013-10-20T19:20:30+01:00; // DateTime | 
final to = 2013-10-20T19:20:30+01:00; // DateTime | 

try {
    final result = api_instance.exportAudit(action, actorId, entityType, severity, q, from, to);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->exportAudit: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **action** | **String**|  | [optional] 
 **actorId** | **String**|  | [optional] 
 **entityType** | **String**|  | [optional] 
 **severity** | **String**|  | [optional] 
 **q** | **String**|  | [optional] 
 **from** | **DateTime**|  | [optional] 
 **to** | **DateTime**|  | [optional] 

### Return type

[**AuditExport**](AuditExport.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **exportDeskBatchProgress**
> BatchProgressExport exportDeskBatchProgress(institutionId, batchId)

The same progress as plain-text CSV: consenting learners only, display names only. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final batchId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.exportDeskBatchProgress(institutionId, batchId);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->exportDeskBatchProgress: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **batchId** | **String**|  | 

### Return type

[**BatchProgressExport**](BatchProgressExport.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **exportFinancePayments**
> FinanceExport exportFinancePayments(from, to)

CSV of paid and refunded payments in a date range. Role FINANCE or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final from = 2013-10-20T19:20:30+01:00; // DateTime | 
final to = 2013-10-20T19:20:30+01:00; // DateTime | 

try {
    final result = api_instance.exportFinancePayments(from, to);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->exportFinancePayments: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **from** | **DateTime**|  | [optional] 
 **to** | **DateTime**|  | [optional] 

### Return type

[**FinanceExport**](FinanceExport.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getAiUsage**
> AiUsageOverview getAiUsage(days)

AI tokens and cost per feature per day, top consumers by pseudonym (only with 5 or more users), spend against the monthly cap, and circuit breaker state. Role FINANCE or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final days = 56; // int | 

try {
    final result = api_instance.getAiUsage(days);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->getAiUsage: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **days** | **int**|  | [optional] [default to 7]

### Return type

[**AiUsageOverview**](AiUsageOverview.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getDeskBatchProgress**
> BatchProgress getDeskBatchProgress(institutionId, batchId)

This week's batch totals and one row per learner who agreed to share. Display names only. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final batchId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.getDeskBatchProgress(institutionId, batchId);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->getDeskBatchProgress: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **batchId** | **String**|  | 

### Return type

[**BatchProgress**](BatchProgress.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getDeskGrowth**
> DeskGrowth getDeskGrowth()

Desk Growth (plan v2 Phase 4): per-day aggregates for the last 30 IST days. Counts only, no person is named. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();

try {
    final result = api_instance.getDeskGrowth();
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->getDeskGrowth: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**DeskGrowth**](DeskGrowth.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getDeskGrowthEngagement**
> DeskGrowthInsights getDeskGrowthEngagement(days)

Desk Growth engagement cards for 7, 30 or 90 days: DAU and WAU, D1/D3/D7/D30 retention, sessions per active learner, core action completion, onboarding funnel, feature use, top screens, install to first lesson to Pro screen counts and notification open rate per template. Aggregates only, consenting adults only; any group under 5 learners is hidden (null or left out). Role OPS, FINANCE or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final days = 56; // int | 

try {
    final result = api_instance.getDeskGrowthEngagement(days);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->getDeskGrowthEngagement: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **days** | **int**|  | [optional] 

### Return type

[**DeskGrowthInsights**](DeskGrowthInsights.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getDeskGrowthInsights**
> DeskGrowthInsights getDeskGrowthInsights(days)

Desk Growth cards for 7, 30 or 90 days: sign-ups, activation, active learners by track, mocks, retention cohorts, referrals, Pro conversion, feed. Aggregates only; a card that cannot be read comes back with ok=false and the rest still load. Role OPS, FINANCE or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final days = 56; // int | 

try {
    final result = api_instance.getDeskGrowthInsights(days);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->getDeskGrowthInsights: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **days** | **int**|  | [optional] 

### Return type

[**DeskGrowthInsights**](DeskGrowthInsights.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getDeskInstitution**
> InstitutionDetail getDeskInstitution(institutionId)

Batches, seat plans, seat usage and admins. ADMIN, or an INSTITUTION_ADMIN of this institution.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.getDeskInstitution(institutionId);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->getDeskInstitution: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 

### Return type

[**InstitutionDetail**](InstitutionDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getDeskInstitutionOnboarding**
> InstitutionOnboarding getDeskInstitutionOnboarding(institutionId)

Onboarding status (invited, accepted, active) and the invitations of one institution.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.getDeskInstitutionOnboarding(institutionId);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->getDeskInstitutionOnboarding: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 

### Return type

[**InstitutionOnboarding**](InstitutionOnboarding.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getDeskPaperCoverage**
> DeskPaperCoverage getDeskPaperCoverage()

Per exam: papers found, downloaded, parsed, drafted, approved and live, with the sources that feed it. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();

try {
    final result = api_instance.getDeskPaperCoverage();
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->getDeskPaperCoverage: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**DeskPaperCoverage**](DeskPaperCoverage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getDeskSyllabus**
> DeskSyllabus getDeskSyllabus(examCode)

One exam's syllabus by subject and level, retired topics included.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final examCode = examCode_example; // String | 

try {
    final result = api_instance.getDeskSyllabus(examCode);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->getDeskSyllabus: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **examCode** | **String**|  | 

### Return type

[**DeskSyllabus**](DeskSyllabus.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getDeskUnread**
> DeskUnread getDeskUnread()

How many unread notices the signed-in staff member has (the bell).

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();

try {
    final result = api_instance.getDeskUnread();
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->getDeskUnread: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**DeskUnread**](DeskUnread.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getEmailUsage**
> EmailUsage getEmailUsage()

Emails and codes sent today and over 7 days per provider (Brevo, SMTP), quota used and left, split by purpose, the code abuse guard numbers and the last 20 failures (error codes only). Never an address, a code or a key. Role ADMIN. Response is Cache-Control: private, no-store.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();

try {
    final result = api_instance.getEmailUsage();
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->getEmailUsage: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**EmailUsage**](EmailUsage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getFinanceAttention**
> FinanceAttention getFinanceAttention()

Payments that need a person: stuck pending, recently failed, refunds Razorpay did not accept. Role FINANCE or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();

try {
    final result = api_instance.getFinanceAttention();
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->getFinanceAttention: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**FinanceAttention**](FinanceAttention.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getFinancePayment**
> FinanceDetail getFinancePayment(purchaseId)

One payment with its invoice, access, subscription and refunds. Role FINANCE or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final purchaseId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.getFinancePayment(purchaseId);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->getFinancePayment: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **purchaseId** | **String**|  | 

### Return type

[**FinanceDetail**](FinanceDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getFinanceReconciliation**
> FinanceReconciliation getFinanceReconciliation(from, to)

Compares recorded Razorpay payments with the access learners hold: paid without access, refunded still active, stuck. Role FINANCE or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final from = 2013-10-20T19:20:30+01:00; // DateTime | 
final to = 2013-10-20T19:20:30+01:00; // DateTime | 

try {
    final result = api_instance.getFinanceReconciliation(from, to);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->getFinanceReconciliation: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **from** | **DateTime**|  | [optional] 
 **to** | **DateTime**|  | [optional] 

### Return type

[**FinanceReconciliation**](FinanceReconciliation.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getFinanceSummary**
> FinanceSummary getFinanceSummary(from, to)

Revenue for a date range: gross, refunded, kept, and by product. Default: last 30 days. Role FINANCE or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final from = 2013-10-20T19:20:30+01:00; // DateTime | 
final to = 2013-10-20T19:20:30+01:00; // DateTime | 

try {
    final result = api_instance.getFinanceSummary(from, to);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->getFinanceSummary: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **from** | **DateTime**|  | [optional] 
 **to** | **DateTime**|  | [optional] 

### Return type

[**FinanceSummary**](FinanceSummary.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getRoleMatrix**
> RoleMatrix getRoleMatrix()

Role definitions: the catalogue of permissions and what each role holds. Role ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();

try {
    final result = api_instance.getRoleMatrix();
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->getRoleMatrix: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**RoleMatrix**](RoleMatrix.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getStallStats**
> StallStats getStallStats()

Stall dashboard: challenges started, submitted and passed, sticker codes issued and redeemed. Role OPS, ADMIN or SUPPORT_AGENT.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();

try {
    final result = api_instance.getStallStats();
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->getStallStats: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**StallStats**](StallStats.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **grantStaffRole**
> StaffRoleChanged grantStaffRole(idempotencyKey, grantStaffRoleBody)

Admin Desk: give a Desk role by email to an account that already exists (the teammate signs up in the app first). Role ADMIN. Giving ADMIN also needs a reason and a Desk sign-in from the last 30 minutes. Never to yourself. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final grantStaffRoleBody = GrantStaffRoleBody(); // GrantStaffRoleBody | 

try {
    final result = api_instance.grantStaffRole(idempotencyKey, grantStaffRoleBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->grantStaffRole: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **grantStaffRoleBody** | [**GrantStaffRoleBody**](GrantStaffRoleBody.md)|  | [optional] 

### Return type

[**StaffRoleChanged**](StaffRoleChanged.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **hideDeskFeedItem**
> DeskFeedHidden hideDeskFeedItem(idempotencyKey, deskFeedHideBody)

Hide a post or comment a moderator found. Files a moderation case decided as hide, so learners stop seeing it and the author sees the guideline reason. Audited. Role MODERATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskFeedHideBody = DeskFeedHideBody(); // DeskFeedHideBody | 

try {
    final result = api_instance.hideDeskFeedItem(idempotencyKey, deskFeedHideBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->hideDeskFeedItem: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskFeedHideBody** | [**DeskFeedHideBody**](DeskFeedHideBody.md)|  | [optional] 

### Return type

[**DeskFeedHidden**](DeskFeedHidden.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **inviteDeskInstitutionPerson**
> InstitutionInviteSent inviteDeskInstitutionPerson(institutionId, idempotencyKey, institutionInviteBody)

Invite an administrator (ADMIN only) or a mentor by email. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final institutionInviteBody = InstitutionInviteBody(); // InstitutionInviteBody | 

try {
    final result = api_instance.inviteDeskInstitutionPerson(institutionId, idempotencyKey, institutionInviteBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->inviteDeskInstitutionPerson: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **institutionInviteBody** | [**InstitutionInviteBody**](InstitutionInviteBody.md)|  | [optional] 

### Return type

[**InstitutionInviteSent**](InstitutionInviteSent.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **lessonForReview**
> LessonForReview lessonForReview(lessonId)

One lesson with its source. Role REVIEWER or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final lessonId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.lessonForReview(lessonId);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->lessonForReview: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **lessonId** | **String**|  | 

### Return type

[**LessonForReview**](LessonForReview.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listAutomationLog**
> DeskAutomationList listAutomationLog(kind, undone, limit, offset)

Everything the automation did (questions and alerts published, take-downs, topic tags), newest first. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final kind = ; // AutomationKind | 
final undone = undone_example; // String | 
final limit = 56; // int | 
final offset = 56; // int | 

try {
    final result = api_instance.listAutomationLog(kind, undone, limit, offset);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->listAutomationLog: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **kind** | [**AutomationKind**](.md)|  | [optional] 
 **undone** | **String**|  | [optional] 
 **limit** | **int**|  | [optional] [default to 50]
 **offset** | **int**|  | [optional] [default to 0]

### Return type

[**DeskAutomationList**](DeskAutomationList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDeskChanges**
> DeskChanges listDeskChanges(kind, key, limit)

Who changed a flag, switch or setting, when, and from what to what (from the audit log). Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final kind = kind_example; // String | 
final key = key_example; // String | 
final limit = 56; // int | 

try {
    final result = api_instance.listDeskChanges(kind, key, limit);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->listDeskChanges: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **kind** | **String**|  | 
 **key** | **String**|  | 
 **limit** | **int**|  | [optional] [default to 10]

### Return type

[**DeskChanges**](DeskChanges.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDeskFeed**
> DeskFeedPage listDeskFeed(cursor, limit, offset, from, to, kind, trackCode, status, author, q)

Desk Feed (plan v2 Phase 4): newest learner posts, read-only, display names only, with whether a moderator hid each. Role MODERATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final cursor = cursor_example; // String | 
final limit = 56; // int | 
final offset = 56; // int | 
final from = 2013-10-20T19:20:30+01:00; // DateTime | 
final to = 2013-10-20T19:20:30+01:00; // DateTime | 
final kind = kind_example; // String | 
final trackCode = trackCode_example; // String | 
final status = status_example; // String | 
final author = author_example; // String | 
final q = q_example; // String | 

try {
    final result = api_instance.listDeskFeed(cursor, limit, offset, from, to, kind, trackCode, status, author, q);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->listDeskFeed: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **cursor** | **String**|  | [optional] 
 **limit** | **int**|  | [optional] [default to 20]
 **offset** | **int**|  | [optional] 
 **from** | **DateTime**|  | [optional] 
 **to** | **DateTime**|  | [optional] 
 **kind** | **String**|  | [optional] 
 **trackCode** | **String**|  | [optional] 
 **status** | **String**|  | [optional] 
 **author** | **String**|  | [optional] 
 **q** | **String**|  | [optional] 

### Return type

[**DeskFeedPage**](DeskFeedPage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDeskInstitutions**
> InstitutionList listDeskInstitutions()

ADMIN: every institution. INSTITUTION_ADMIN: only the institutions they administer.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();

try {
    final result = api_instance.listDeskInstitutions();
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->listDeskInstitutions: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**InstitutionList**](InstitutionList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDeskNotifications**
> DeskNoticePage listDeskNotifications(state, type, from, to, offset, limit)

The signed-in staff member's notices (queues their roles can work) with read state, filters and paging.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final state = state_example; // String | 
final type = type_example; // String | 
final from = 2013-10-20T19:20:30+01:00; // DateTime | 
final to = 2013-10-20T19:20:30+01:00; // DateTime | 
final offset = 56; // int | 
final limit = 56; // int | 

try {
    final result = api_instance.listDeskNotifications(state, type, from, to, offset, limit);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->listDeskNotifications: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **state** | **String**|  | [optional] [default to 'all']
 **type** | **String**|  | [optional] 
 **from** | **DateTime**|  | [optional] 
 **to** | **DateTime**|  | [optional] 
 **offset** | **int**|  | [optional] [default to 0]
 **limit** | **int**|  | [optional] [default to 25]

### Return type

[**DeskNoticePage**](DeskNoticePage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDeskPaperQuestions**
> DeskPaperQuestionList listDeskPaperQuestions(status, examCode, limit, cursor, sort, maxConfidence, duplicatesOnly, reviewState)

Questions read from official papers, by review status. Role REVIEWER, OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final status = ; // PaperQuestionStatus | 
final examCode = examCode_example; // String | 
final limit = 56; // int | 
final cursor = cursor_example; // String | 
final sort = sort_example; // String | 
final maxConfidence = 8.14; // num | 
final duplicatesOnly = duplicatesOnly_example; // String | 
final reviewState = ; // PaperReviewState | 

try {
    final result = api_instance.listDeskPaperQuestions(status, examCode, limit, cursor, sort, maxConfidence, duplicatesOnly, reviewState);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->listDeskPaperQuestions: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **status** | [**PaperQuestionStatus**](.md)|  | [optional] 
 **examCode** | **String**|  | [optional] 
 **limit** | **int**|  | [optional] [default to 30]
 **cursor** | **String**|  | [optional] 
 **sort** | **String**|  | [optional] [default to 'default']
 **maxConfidence** | **num**|  | [optional] 
 **duplicatesOnly** | **String**|  | [optional] 
 **reviewState** | [**PaperReviewState**](.md)|  | [optional] 

### Return type

[**DeskPaperQuestionList**](DeskPaperQuestionList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDeskPaperSources**
> DeskPaperSourceList listDeskPaperSources()

Official sources the papers service crawls, with robots status, last result and counts. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();

try {
    final result = api_instance.listDeskPaperSources();
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->listDeskPaperSources: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**DeskPaperSourceList**](DeskPaperSourceList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDeskPayments**
> DeskPaymentList listDeskPayments()

Desk Finance: payments, newest first, with totals. Role FINANCE or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();

try {
    final result = api_instance.listDeskPayments();
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->listDeskPayments: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**DeskPaymentList**](DeskPaymentList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDeskProducts**
> DeskProductList listDeskProducts()

Desk Finance plans and prices: every product, switched off ones too, with the price note. Role FINANCE or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();

try {
    final result = api_instance.listDeskProducts();
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->listDeskProducts: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**DeskProductList**](DeskProductList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDeskQuestions**
> DeskQuestionPage listDeskQuestions(examCode, subjectCode, topicId, status, difficulty, language, sourceKind, year, hasImage, q, offset, limit)

Every question in the bank with filters (track, subject, topic, status, difficulty, language, source, year, picture, text) and paging. Content editors see their own. Roles CREATOR, REVIEWER, OPS, ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final examCode = examCode_example; // String | 
final subjectCode = subjectCode_example; // String | 
final topicId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final status = ; // DeskQuestionStatus | 
final difficulty = 56; // int | 
final language = language_example; // String | 
final sourceKind = sourceKind_example; // String | 
final year = 56; // int | 
final hasImage = hasImage_example; // String | 
final q = q_example; // String | 
final offset = 56; // int | 
final limit = 56; // int | 

try {
    final result = api_instance.listDeskQuestions(examCode, subjectCode, topicId, status, difficulty, language, sourceKind, year, hasImage, q, offset, limit);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->listDeskQuestions: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **examCode** | **String**|  | [optional] 
 **subjectCode** | **String**|  | [optional] 
 **topicId** | **String**|  | [optional] 
 **status** | [**DeskQuestionStatus**](.md)|  | [optional] 
 **difficulty** | **int**|  | [optional] 
 **language** | **String**|  | [optional] 
 **sourceKind** | **String**|  | [optional] 
 **year** | **int**|  | [optional] 
 **hasImage** | **String**|  | [optional] 
 **q** | **String**|  | [optional] 
 **offset** | **int**|  | [optional] [default to 0]
 **limit** | **int**|  | [optional] [default to 25]

### Return type

[**DeskQuestionPage**](DeskQuestionPage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDeskToursSeen**
> DeskToursSeen listDeskToursSeen()

Guided tours this staff member has already seen.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();

try {
    final result = api_instance.listDeskToursSeen();
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->listDeskToursSeen: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**DeskToursSeen**](DeskToursSeen.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDeskTracks**
> DeskTrackList listDeskTracks()

Desk Tracks (plan v2): every exam in the catalogue with its review state. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();

try {
    final result = api_instance.listDeskTracks();
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->listDeskTracks: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**DeskTrackList**](DeskTrackList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDeskUnplacedPapers**
> DeskUnplacedList listDeskUnplacedPapers(sourceId, offset, limit)

Papers the crawler could not place on an exam (tnpsc-other, trb-tn-other) with a suggested exam. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final sourceId = sourceId_example; // String | 
final offset = 56; // int | 
final limit = 56; // int | 

try {
    final result = api_instance.listDeskUnplacedPapers(sourceId, offset, limit);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->listDeskUnplacedPapers: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **sourceId** | **String**|  | [optional] 
 **offset** | **int**|  | [optional] [default to 0]
 **limit** | **int**|  | [optional] [default to 50]

### Return type

[**DeskUnplacedList**](DeskUnplacedList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listExamChanges**
> ExamChangePage listExamChanges(status, cursor, limit)

Ops queue of official-site changes waiting for a human check. Role OPS or ADMIN (checked in the handler).

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final status = ; // ExamChangeStatus | 
final cursor = cursor_example; // String | 
final limit = 56; // int | 

try {
    final result = api_instance.listExamChanges(status, cursor, limit);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->listExamChanges: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **status** | [**ExamChangeStatus**](.md)|  | [optional] 
 **cursor** | **String**|  | [optional] 
 **limit** | **int**|  | [optional] [default to 20]

### Return type

[**ExamChangePage**](ExamChangePage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listExpoQuestions**
> ExpoQuestionList listExpoQuestions(setName)

Expo Challenge question bank, newest first, with active counts per set. Role OPS, ADMIN or PUBLISHER.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final setName = setName_example; // String | 

try {
    final result = api_instance.listExpoQuestions(setName);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->listExpoQuestions: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **setName** | **String**|  | [optional] 

### Return type

[**ExpoQuestionList**](ExpoQuestionList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listFinancePayments**
> FinancePaymentPage listFinancePayments(status, plan, from, to, before, limit)

Razorpay payments, newest first, filtered by status, plan and date, paged by cursor. Role FINANCE or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final status = status_example; // String | 
final plan = plan_example; // String | 
final from = 2013-10-20T19:20:30+01:00; // DateTime | 
final to = 2013-10-20T19:20:30+01:00; // DateTime | 
final before = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final limit = 56; // int | 

try {
    final result = api_instance.listFinancePayments(status, plan, from, to, before, limit);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->listFinancePayments: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **status** | **String**|  | [optional] 
 **plan** | **String**|  | [optional] 
 **from** | **DateTime**|  | [optional] 
 **to** | **DateTime**|  | [optional] 
 **before** | **String**|  | [optional] 
 **limit** | **int**|  | [optional] [default to 25]

### Return type

[**FinancePaymentPage**](FinancePaymentPage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listFlags**
> FlagsView listFlags()

Feature flags and emergency switches. Money flags are shown locked. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();

try {
    final result = api_instance.listFlags();
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->listFlags: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**FlagsView**](FlagsView.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listSeasonChallenges**
> SeasonChallengeList listSeasonChallenges()

Seasonal challenges with live attempt, pass and code counts. Role OPS, PUBLISHER or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();

try {
    final result = api_instance.listSeasonChallenges();
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->listSeasonChallenges: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**SeasonChallengeList**](SeasonChallengeList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listSettings**
> SettingsList listSettings()

Runtime settings (referral rewards, check-in reward, feed limits, price note) with defaults and ranges. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();

try {
    final result = api_instance.listSettings();
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->listSettings: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**SettingsList**](SettingsList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listStaff**
> StaffList listStaff()

Admin Desk: everyone with a Desk role and when each role was given. Role ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();

try {
    final result = api_instance.listStaff();
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->listStaff: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**StaffList**](StaffList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **lookupStaffByEmail**
> StaffLookup lookupStaffByEmail(staffLookupBody)

Admin Desk: find one account by its exact email, to give it a role. Not a search. Role ADMIN. Audited without the email.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final staffLookupBody = StaffLookupBody(); // StaffLookupBody | 

try {
    final result = api_instance.lookupStaffByEmail(staffLookupBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->lookupStaffByEmail: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **staffLookupBody** | [**StaffLookupBody**](StaffLookupBody.md)|  | [optional] 

### Return type

[**StaffLookup**](StaffLookup.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **lookupStickerCode**
> StickerCodeLookup lookupStickerCode(code)

Staff see a code's checklist (challenge, post preview by display name) before redeeming. Role OPS, ADMIN or SUPPORT_AGENT.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final code = code_example; // String | 

try {
    final result = api_instance.lookupStickerCode(code);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->lookupStickerCode: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **code** | **String**|  | 

### Return type

[**StickerCodeLookup**](StickerCodeLookup.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **markDeskNotificationsRead**
> DeskNoticeRead markDeskNotificationsRead(idempotencyKey, deskNoticeReadBody)

Mark chosen notices, or all of them, as read.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskNoticeReadBody = DeskNoticeReadBody(); // DeskNoticeReadBody | 

try {
    final result = api_instance.markDeskNotificationsRead(idempotencyKey, deskNoticeReadBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->markDeskNotificationsRead: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskNoticeReadBody** | [**DeskNoticeReadBody**](DeskNoticeReadBody.md)|  | [optional] 

### Return type

[**DeskNoticeRead**](DeskNoticeRead.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **markDeskTourSeen**
> DeskToursSeen markDeskTourSeen(idempotencyKey, deskTourSeenBody)

Remember that this staff member has seen a guided tour.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskTourSeenBody = DeskTourSeenBody(); // DeskTourSeenBody | 

try {
    final result = api_instance.markDeskTourSeen(idempotencyKey, deskTourSeenBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->markDeskTourSeen: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskTourSeenBody** | [**DeskTourSeenBody**](DeskTourSeenBody.md)|  | [optional] 

### Return type

[**DeskToursSeen**](DeskToursSeen.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **moderationAppeals**
> ModAppealPage moderationAppeals(status, offset, limit)

Appeals, oldest first. Role MODERATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final status = status_example; // String | 
final offset = 56; // int | 
final limit = 56; // int | 

try {
    final result = api_instance.moderationAppeals(status, offset, limit);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->moderationAppeals: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **status** | **String**|  | [optional] 
 **offset** | **int**|  | [optional] [default to 0]
 **limit** | **int**|  | [optional] [default to 20]

### Return type

[**ModAppealPage**](ModAppealPage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **moderationCase**
> ModCaseDetail moderationCase(caseId)

One case with reports and the earlier cases of its author. Role MODERATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final caseId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.moderationCase(caseId);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->moderationCase: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **caseId** | **String**|  | 

### Return type

[**ModCaseDetail**](ModCaseDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **moderationCases**
> ModCasePage moderationCases(tab, scope, offset, limit)

Report queue: waiting, auto-flagged or done. Role MODERATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final tab = tab_example; // String | 
final scope = scope_example; // String | 
final offset = 56; // int | 
final limit = 56; // int | 

try {
    final result = api_instance.moderationCases(tab, scope, offset, limit);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->moderationCases: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **tab** | **String**|  | [optional] [default to 'waiting']
 **scope** | **String**|  | [optional] [default to 'all']
 **offset** | **int**|  | [optional] [default to 0]
 **limit** | **int**|  | [optional] [default to 20]

### Return type

[**ModCasePage**](ModCasePage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **moderationDecide**
> ModDecided moderationDecide(caseId, idempotencyKey, modDecideBody)

Dismiss, hide, warn, mute, remove from squad or suspend. A Community Guidelines reason is required except to dismiss. Audited. Role MODERATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final caseId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final modDecideBody = ModDecideBody(); // ModDecideBody | 

try {
    final result = api_instance.moderationDecide(caseId, idempotencyKey, modDecideBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->moderationDecide: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **caseId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **modDecideBody** | [**ModDecideBody**](ModDecideBody.md)|  | [optional] 

### Return type

[**ModDecided**](ModDecided.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **moderationDecideAppeal**
> ModAppealDecided moderationDecideAppeal(appealId, idempotencyKey, modAppealDecideBody)

Uphold or overturn (overturn lifts the limit). The moderator who decided the case cannot decide its appeal. Audited. Role MODERATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final appealId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final modAppealDecideBody = ModAppealDecideBody(); // ModAppealDecideBody | 

try {
    final result = api_instance.moderationDecideAppeal(appealId, idempotencyKey, modAppealDecideBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->moderationDecideAppeal: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **appealId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **modAppealDecideBody** | [**ModAppealDecideBody**](ModAppealDecideBody.md)|  | [optional] 

### Return type

[**ModAppealDecided**](ModAppealDecided.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **moderationLift**
> ModLifted moderationLift(sanctionId, idempotencyKey, modLiftBody)

Lift a limit early. Audited. Role MODERATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final sanctionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final modLiftBody = ModLiftBody(); // ModLiftBody | 

try {
    final result = api_instance.moderationLift(sanctionId, idempotencyKey, modLiftBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->moderationLift: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **sanctionId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **modLiftBody** | [**ModLiftBody**](ModLiftBody.md)|  | [optional] 

### Return type

[**ModLifted**](ModLifted.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **moderationLookup**
> ModLookup moderationLookup(idempotencyKey, modLookupBody)

Find a user by email for their safety record. Audited. Role MODERATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final modLookupBody = ModLookupBody(); // ModLookupBody | 

try {
    final result = api_instance.moderationLookup(idempotencyKey, modLookupBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->moderationLookup: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **modLookupBody** | [**ModLookupBody**](ModLookupBody.md)|  | [optional] 

### Return type

[**ModLookup**](ModLookup.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **moderationSummary**
> ModSummary moderationSummary()

Moderation counts. Role MODERATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();

try {
    final result = api_instance.moderationSummary();
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->moderationSummary: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**ModSummary**](ModSummary.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **moderationUserRecord**
> ModUserRecord moderationUserRecord(userId)

Safety record of one user: cases, sanctions and appeals (display name only). Role MODERATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final userId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.moderationUserRecord(userId);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->moderationUserRecord: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **userId** | **String**|  | 

### Return type

[**ModUserRecord**](ModUserRecord.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **onboardDeskInstitution**
> OnboardInstitutionResult onboardDeskInstitution(idempotencyKey, onboardInstitutionBody)

Role ADMIN. Create an institution with its administrator contact, optional first seat plan and mentors, and email each invitation with a single-use, expiring set-up link. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final onboardInstitutionBody = OnboardInstitutionBody(); // OnboardInstitutionBody | 

try {
    final result = api_instance.onboardDeskInstitution(idempotencyKey, onboardInstitutionBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->onboardDeskInstitution: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **onboardInstitutionBody** | [**OnboardInstitutionBody**](OnboardInstitutionBody.md)|  | [optional] 

### Return type

[**OnboardInstitutionResult**](OnboardInstitutionResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **opsSummary**
> OpsSummary opsSummary()

Ops home: exam changes waiting, alert drafts waiting, alerts sent this week, flags on, watched official pages. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();

try {
    final result = api_instance.opsSummary();
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->opsSummary: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**OpsSummary**](OpsSummary.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **papersServiceStatus**
> PapersServiceStatus papersServiceStatus()

Whether the papers service is set up and awake, and its last run. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();

try {
    final result = api_instance.papersServiceStatus();
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->papersServiceStatus: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**PapersServiceStatus**](PapersServiceStatus.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **publishSeasonChallenge**
> SeasonChallenge publishSeasonChallenge(challengeId, idempotencyKey)

Publish: needs enough active questions in its set. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final challengeId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.publishSeasonChallenge(challengeId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->publishSeasonChallenge: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **challengeId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**SeasonChallenge**](SeasonChallenge.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **questionForReview**
> QuestionForReview questionForReview(questionId)

One question with its marked answer and source. Role REVIEWER or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final questionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.questionForReview(questionId);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->questionForReview: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **questionId** | **String**|  | 

### Return type

[**QuestionForReview**](QuestionForReview.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **redeemStickerCode**
> StickerCodeRedeemed redeemStickerCode(idempotencyKey, redeemStickerCodeBody)

Staff check a visitor's code and mark it used (one sticker per code). Role OPS, ADMIN or SUPPORT_AGENT. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final redeemStickerCodeBody = RedeemStickerCodeBody(); // RedeemStickerCodeBody | 

try {
    final result = api_instance.redeemStickerCode(idempotencyKey, redeemStickerCodeBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->redeemStickerCode: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **redeemStickerCodeBody** | [**RedeemStickerCodeBody**](RedeemStickerCodeBody.md)|  | [optional] 

### Return type

[**StickerCodeRedeemed**](StickerCodeRedeemed.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **refundFinancePayment**
> RefundResult refundFinancePayment(purchaseId, idempotencyKey, refundBody)

Refund a payment through Razorpay (server side). Follows the documented rule: double charge or not delivered in full; Sparks only when the law requires; other reasons are Admin only. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final purchaseId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final refundBody = RefundBody(); // RefundBody | 

try {
    final result = api_instance.refundFinancePayment(purchaseId, idempotencyKey, refundBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->refundFinancePayment: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **purchaseId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **refundBody** | [**RefundBody**](RefundBody.md)|  | [optional] 

### Return type

[**RefundResult**](RefundResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **rejectExamChange**
> ExamChange rejectExamChange(changeId, idempotencyKey, rejectExamChangeBody)



### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final changeId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final rejectExamChangeBody = RejectExamChangeBody(); // RejectExamChangeBody | 

try {
    final result = api_instance.rejectExamChange(changeId, idempotencyKey, rejectExamChangeBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->rejectExamChange: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **changeId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **rejectExamChangeBody** | [**RejectExamChangeBody**](RejectExamChangeBody.md)|  | [optional] 

### Return type

[**ExamChange**](ExamChange.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **rekeyPapersService**
> PapersRekeyResult rekeyPapersService(idempotencyKey)

Ask the papers service to read stuck answer keys again and pair them with their papers. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.rekeyPapersService(idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->rekeyPapersService: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 

### Return type

[**PapersRekeyResult**](PapersRekeyResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **removeDeskInstitutionAdmin**
> InstitutionOk removeDeskInstitutionAdmin(institutionId, userId, idempotencyKey)

Role ADMIN. Take away a person's admin access to this institution. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final userId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.removeDeskInstitutionAdmin(institutionId, userId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->removeDeskInstitutionAdmin: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **userId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**InstitutionOk**](InstitutionOk.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **removeDeskSeat**
> InstitutionOk removeDeskSeat(institutionId, seatId, idempotencyKey)

Remove a learner's seat. ADMIN, or an INSTITUTION_ADMIN of this institution. Sharing stops and the seat's Pro is revoked. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final seatId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.removeDeskSeat(institutionId, seatId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->removeDeskSeat: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **seatId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**InstitutionOk**](InstitutionOk.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **removeDistractingApp**
> DistractingAppRemoved removeDistractingApp(idempotencyKey, removeDistractingAppBody)

Remove one entry. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final removeDistractingAppBody = RemoveDistractingAppBody(); // RemoveDistractingAppBody | 

try {
    final result = api_instance.removeDistractingApp(idempotencyKey, removeDistractingAppBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->removeDistractingApp: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **removeDistractingAppBody** | [**RemoveDistractingAppBody**](RemoveDistractingAppBody.md)|  | [optional] 

### Return type

[**DistractingAppRemoved**](DistractingAppRemoved.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **resendDeskInstitutionInvite**
> InstitutionInviteSent resendDeskInstitutionInvite(institutionId, inviteId, idempotencyKey)

Send the invitation again with a fresh link. The earlier link stops working. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final inviteId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.resendDeskInstitutionInvite(institutionId, inviteId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->resendDeskInstitutionInvite: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **inviteId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**InstitutionInviteSent**](InstitutionInviteSent.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **resetStaffAuthenticator**
> StaffTotpReset resetStaffAuthenticator(idempotencyKey, resetStaffTotpBody)

Admin Desk: a staff member lost their phone. Removes their authenticator and signs them out; they set up a new one at next sign-in. Role ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final resetStaffTotpBody = ResetStaffTotpBody(); // ResetStaffTotpBody | 

try {
    final result = api_instance.resetStaffAuthenticator(idempotencyKey, resetStaffTotpBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->resetStaffAuthenticator: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **resetStaffTotpBody** | [**ResetStaffTotpBody**](ResetStaffTotpBody.md)|  | [optional] 

### Return type

[**StaffTotpReset**](StaffTotpReset.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **reviewDecide**
> ReviewDecisionResult reviewDecide(idempotencyKey, reviewDecisionBody)

Verify (publishes), send back with a note, or reject with a note. Role REVIEWER or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final reviewDecisionBody = ReviewDecisionBody(); // ReviewDecisionBody | 

try {
    final result = api_instance.reviewDecide(idempotencyKey, reviewDecisionBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->reviewDecide: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **reviewDecisionBody** | [**ReviewDecisionBody**](ReviewDecisionBody.md)|  | [optional] 

### Return type

[**ReviewDecisionResult**](ReviewDecisionResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **reviewQueue**
> ReviewQueuePage reviewQueue(kind, status, q, offset, limit)

Questions and lessons waiting for review, oldest first. Role REVIEWER or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final kind = ; // ReviewKind | 
final status = status_example; // String | 
final q = q_example; // String | 
final offset = 56; // int | 
final limit = 56; // int | 

try {
    final result = api_instance.reviewQueue(kind, status, q, offset, limit);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->reviewQueue: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **kind** | [**ReviewKind**](.md)|  | [optional] 
 **status** | **String**|  | [optional] 
 **q** | **String**|  | [optional] 
 **offset** | **int**|  | [optional] [default to 0]
 **limit** | **int**|  | [optional] [default to 20]

### Return type

[**ReviewQueuePage**](ReviewQueuePage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **reviewReports**
> ReviewReportPage reviewReports(status, offset, limit)

Correction log: aspirants' Report a mistake, newest first. Role REVIEWER or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final status = ; // ReportStatus | 
final offset = 56; // int | 
final limit = 56; // int | 

try {
    final result = api_instance.reviewReports(status, offset, limit);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->reviewReports: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **status** | [**ReportStatus**](.md)|  | [optional] 
 **offset** | **int**|  | [optional] [default to 0]
 **limit** | **int**|  | [optional] [default to 20]

### Return type

[**ReviewReportPage**](ReviewReportPage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **reviewSummary**
> ReviewSummary reviewSummary()

Review Desk counts. Role REVIEWER or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();

try {
    final result = api_instance.reviewSummary();
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->reviewSummary: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**ReviewSummary**](ReviewSummary.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **revokeDeskInstitutionInvite**
> InstitutionInviteRevoked revokeDeskInstitutionInvite(institutionId, inviteId, idempotencyKey)

Cancel an invitation; its link stops working. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final inviteId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.revokeDeskInstitutionInvite(institutionId, inviteId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->revokeDeskInstitutionInvite: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **inviteId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**InstitutionInviteRevoked**](InstitutionInviteRevoked.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **revokeStaffRole**
> StaffRoleChanged revokeStaffRole(idempotencyKey, revokeStaffRoleBody)

Admin Desk: take a Desk role away and end that person's sessions. Never your own role. The last Admin cannot be removed. Removing ADMIN needs a reason and a Desk sign-in from the last 30 minutes. Role ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final revokeStaffRoleBody = RevokeStaffRoleBody(); // RevokeStaffRoleBody | 

try {
    final result = api_instance.revokeStaffRole(idempotencyKey, revokeStaffRoleBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->revokeStaffRole: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **revokeStaffRoleBody** | [**RevokeStaffRoleBody**](RevokeStaffRoleBody.md)|  | [optional] 

### Return type

[**StaffRoleChanged**](StaffRoleChanged.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **rotateDeskBatchInvite**
> InstituteBatch rotateDeskBatchInvite(institutionId, batchId, idempotencyKey, rotateInviteBody)

Make a new invite code for a batch. The old one stops working. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final batchId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final rotateInviteBody = RotateInviteBody(); // RotateInviteBody | 

try {
    final result = api_instance.rotateDeskBatchInvite(institutionId, batchId, idempotencyKey, rotateInviteBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->rotateDeskBatchInvite: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **batchId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **rotateInviteBody** | [**RotateInviteBody**](RotateInviteBody.md)|  | [optional] 

### Return type

[**InstituteBatch**](InstituteBatch.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **runDeskPaperSource**
> DeskPaperSourceRunResult runDeskPaperSource(id, idempotencyKey)

Queue a crawl of one source now. Role OPS or ADMIN. Audited. Refused for a disabled source.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final id = id_example; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.runDeskPaperSource(id, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->runDeskPaperSource: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**DeskPaperSourceRunResult**](DeskPaperSourceRunResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **runPapersService**
> PapersRunResult runPapersService(idempotencyKey)

Ask the papers service to fetch new official papers from tnpsc.gov.in now. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.runPapersService(idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->runPapersService: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 

### Return type

[**PapersRunResult**](PapersRunResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **saveCosmetic**
> DeskCosmeticItem saveCosmetic(idempotencyKey, saveCosmeticBody)

Add or edit one item, including its unlock rule, price and artwork. Disable an item with active=false. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final saveCosmeticBody = SaveCosmeticBody(); // SaveCosmeticBody | 

try {
    final result = api_instance.saveCosmetic(idempotencyKey, saveCosmeticBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->saveCosmetic: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **saveCosmeticBody** | [**SaveCosmeticBody**](SaveCosmeticBody.md)|  | [optional] 

### Return type

[**DeskCosmeticItem**](DeskCosmeticItem.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **saveDistractingApp**
> DeskDistractingApp saveDistractingApp(idempotencyKey, saveDistractingAppBody)

Add or edit one entry. Essential apps (phone, messages, maps, banking, HeyMey) are refused. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final saveDistractingAppBody = SaveDistractingAppBody(); // SaveDistractingAppBody | 

try {
    final result = api_instance.saveDistractingApp(idempotencyKey, saveDistractingAppBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->saveDistractingApp: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **saveDistractingAppBody** | [**SaveDistractingAppBody**](SaveDistractingAppBody.md)|  | [optional] 

### Return type

[**DeskDistractingApp**](DeskDistractingApp.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **saveExpoQuestion**
> ExpoQuestion saveExpoQuestion(idempotencyKey, expoQuestionInput)

Create or edit one Expo Challenge question (audited). Saving publishes it when active; inactive questions are never drawn.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final expoQuestionInput = ExpoQuestionInput(); // ExpoQuestionInput | 

try {
    final result = api_instance.saveExpoQuestion(idempotencyKey, expoQuestionInput);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->saveExpoQuestion: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **expoQuestionInput** | [**ExpoQuestionInput**](ExpoQuestionInput.md)|  | [optional] 

### Return type

[**ExpoQuestion**](ExpoQuestion.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **saveSavedReply**
> SavedReply saveSavedReply(idempotencyKey, saveReplyBody)

Create or edit a saved reply. Audited. Role SUPPORT_AGENT or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final saveReplyBody = SaveReplyBody(); // SaveReplyBody | 

try {
    final result = api_instance.saveSavedReply(idempotencyKey, saveReplyBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->saveSavedReply: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **saveReplyBody** | [**SaveReplyBody**](SaveReplyBody.md)|  | [optional] 

### Return type

[**SavedReply**](SavedReply.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **savedReplies**
> SavedReplies savedReplies()

Saved replies, most used first. Role SUPPORT_AGENT or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();

try {
    final result = api_instance.savedReplies();
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->savedReplies: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**SavedReplies**](SavedReplies.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **searchAudit**
> AuditPage searchAudit(action, actorId, target, entityType, severity, q, from, to, before, limit)

Audit log, newest first. Read-only. Role ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final action = action_example; // String | 
final actorId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final target = target_example; // String | 
final entityType = entityType_example; // String | 
final severity = severity_example; // String | 
final q = q_example; // String | 
final from = 2013-10-20T19:20:30+01:00; // DateTime | 
final to = 2013-10-20T19:20:30+01:00; // DateTime | 
final before = before_example; // String | 
final limit = 56; // int | 

try {
    final result = api_instance.searchAudit(action, actorId, target, entityType, severity, q, from, to, before, limit);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->searchAudit: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **action** | **String**|  | [optional] 
 **actorId** | **String**|  | [optional] 
 **target** | **String**|  | [optional] 
 **entityType** | **String**|  | [optional] 
 **severity** | **String**|  | [optional] 
 **q** | **String**|  | [optional] 
 **from** | **DateTime**|  | [optional] 
 **to** | **DateTime**|  | [optional] 
 **before** | **String**|  | [optional] 
 **limit** | **int**|  | [optional] [default to 50]

### Return type

[**AuditPage**](AuditPage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **sentAlerts**
> SentAlerts sentAlerts(before)

Exam Alerts already sent, newest first. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final before = 2013-10-20T19:20:30+01:00; // DateTime | 

try {
    final result = api_instance.sentAlerts(before);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->sentAlerts: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **before** | **DateTime**|  | [optional] 

### Return type

[**SentAlerts**](SentAlerts.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setDeskPaperSourceEnabled**
> DeskPaperSourceEnableResult setDeskPaperSourceEnabled(id, idempotencyKey, deskPaperSourceEnableBody)

Turn a source on or off. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final id = id_example; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskPaperSourceEnableBody = DeskPaperSourceEnableBody(); // DeskPaperSourceEnableBody | 

try {
    final result = api_instance.setDeskPaperSourceEnabled(id, idempotencyKey, deskPaperSourceEnableBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->setDeskPaperSourceEnabled: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **deskPaperSourceEnableBody** | [**DeskPaperSourceEnableBody**](DeskPaperSourceEnableBody.md)|  | [optional] 

### Return type

[**DeskPaperSourceEnableResult**](DeskPaperSourceEnableResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setDeskProductPromo**
> DeskProduct setDeskProductPromo(productId, idempotencyKey, setPromoBody)

Start or change a real promo: list price, current price, optional label and end time. Role ADMIN. Needs `confirm` = the product code. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final productId = productId_example; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final setPromoBody = SetPromoBody(); // SetPromoBody | 

try {
    final result = api_instance.setDeskProductPromo(productId, idempotencyKey, setPromoBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->setDeskProductPromo: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **productId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **setPromoBody** | [**SetPromoBody**](SetPromoBody.md)|  | [optional] 

### Return type

[**DeskProduct**](DeskProduct.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setFlag**
> FlagSet setFlag(idempotencyKey, setFlagBody)

Turn a flag on or off. Money flags are refused. Role ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final setFlagBody = SetFlagBody(); // SetFlagBody | 

try {
    final result = api_instance.setFlag(idempotencyKey, setFlagBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->setFlag: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **setFlagBody** | [**SetFlagBody**](SetFlagBody.md)|  | [optional] 

### Return type

[**FlagSet**](FlagSet.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setPaperStatus**
> PaperStatusResult setPaperStatus(paperId, idempotencyKey, paperStatusBody)

Publish or hide a paper. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final paperId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final paperStatusBody = PaperStatusBody(); // PaperStatusBody | 

try {
    final result = api_instance.setPaperStatus(paperId, idempotencyKey, paperStatusBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->setPaperStatus: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **paperId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **paperStatusBody** | [**PaperStatusBody**](PaperStatusBody.md)|  | [optional] 

### Return type

[**PaperStatusResult**](PaperStatusResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setReportStatus**
> ReportStatusResult setReportStatus(reportId, idempotencyKey, reportStatusBody)

Mark a report triaged, fixed or not a mistake. Role REVIEWER or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final reportId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final reportStatusBody = ReportStatusBody(); // ReportStatusBody | 

try {
    final result = api_instance.setReportStatus(reportId, idempotencyKey, reportStatusBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->setReportStatus: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **reportId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **reportStatusBody** | [**ReportStatusBody**](ReportStatusBody.md)|  | [optional] 

### Return type

[**ReportStatusResult**](ReportStatusResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setRolePermissions**
> RolePermissionsSet setRolePermissions(idempotencyKey, setRolePermissionsBody)

Replace what one role may do. Admin always keeps staff management and audit access. Role ADMIN. Audited with before and after.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final setRolePermissionsBody = SetRolePermissionsBody(); // SetRolePermissionsBody | 

try {
    final result = api_instance.setRolePermissions(idempotencyKey, setRolePermissionsBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->setRolePermissions: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **setRolePermissionsBody** | [**SetRolePermissionsBody**](SetRolePermissionsBody.md)|  | [optional] 

### Return type

[**RolePermissionsSet**](RolePermissionsSet.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setSetting**
> SettingSet setSetting(idempotencyKey, setSettingBody)

Change one setting inside its range. Unknown keys are refused. Role ADMIN. Audited with before and after.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final setSettingBody = SetSettingBody(); // SetSettingBody | 

try {
    final result = api_instance.setSetting(idempotencyKey, setSettingBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->setSetting: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **setSettingBody** | [**SetSettingBody**](SetSettingBody.md)|  | [optional] 

### Return type

[**SettingSet**](SettingSet.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setStaffEnabled**
> StaffEnabledSet setStaffEnabled(idempotencyKey, setStaffEnabledBody)

Switch a staff member off or on. Switching off ends their Desk sessions. Never yourself, never the last Admin. Role ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final setStaffEnabledBody = SetStaffEnabledBody(); // SetStaffEnabledBody | 

try {
    final result = api_instance.setStaffEnabled(idempotencyKey, setStaffEnabledBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->setStaffEnabled: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **setStaffEnabledBody** | [**SetStaffEnabledBody**](SetStaffEnabledBody.md)|  | [optional] 

### Return type

[**StaffEnabledSet**](StaffEnabledSet.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setSwitch**
> SwitchSet setSwitch(idempotencyKey, setSwitchBody)

Turn an emergency switch on (reason required) or off. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final setSwitchBody = SetSwitchBody(); // SetSwitchBody | 

try {
    final result = api_instance.setSwitch(idempotencyKey, setSwitchBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->setSwitch: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **setSwitchBody** | [**SetSwitchBody**](SetSwitchBody.md)|  | [optional] 

### Return type

[**SwitchSet**](SwitchSet.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **signDeskMediaUpload**
> MediaSignature signDeskMediaUpload(idempotencyKey, mediaSignBody)

A short-lived signed Cloudinary upload for a question or option picture (compressed to WebP, longest side 1280). The API secret never leaves the server. Roles CREATOR, REVIEWER, OPS, ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final mediaSignBody = MediaSignBody(); // MediaSignBody | 

try {
    final result = api_instance.signDeskMediaUpload(idempotencyKey, mediaSignBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->signDeskMediaUpload: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **mediaSignBody** | [**MediaSignBody**](MediaSignBody.md)|  | [optional] 

### Return type

[**MediaSignature**](MediaSignature.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **studioImport**
> StudioImportResult studioImport(idempotencyKey, studioImportBody)

Bulk import up to 200 questions as drafts. Invalid rows are skipped and reported. Never publishes. Role CREATOR or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final studioImportBody = StudioImportBody(); // StudioImportBody | 

try {
    final result = api_instance.studioImport(idempotencyKey, studioImportBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->studioImport: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **studioImportBody** | [**StudioImportBody**](StudioImportBody.md)|  | [optional] 

### Return type

[**StudioImportResult**](StudioImportResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **studioItems**
> StudioPage studioItems(status, offset, limit)

My questions and lessons, newest first. Role CREATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final status = status_example; // String | 
final offset = 56; // int | 
final limit = 56; // int | 

try {
    final result = api_instance.studioItems(status, offset, limit);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->studioItems: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **status** | **String**|  | [optional] 
 **offset** | **int**|  | [optional] [default to 0]
 **limit** | **int**|  | [optional] [default to 20]

### Return type

[**StudioPage**](StudioPage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **studioLesson**
> LessonForReview studioLesson(lessonId)

One of my lessons for editing. Role CREATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final lessonId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.studioLesson(lessonId);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->studioLesson: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **lessonId** | **String**|  | 

### Return type

[**LessonForReview**](LessonForReview.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **studioQuestion**
> QuestionForReview studioQuestion(questionId)

One of my questions for editing. Role CREATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final questionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.studioQuestion(questionId);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->studioQuestion: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **questionId** | **String**|  | 

### Return type

[**QuestionForReview**](QuestionForReview.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **studioSaveLesson**
> StudioSaved studioSaveLesson(idempotencyKey, saveLessonBody)

Create or edit a lesson draft; submit=true sends it for review. Role CREATOR or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final saveLessonBody = SaveLessonBody(); // SaveLessonBody | 

try {
    final result = api_instance.studioSaveLesson(idempotencyKey, saveLessonBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->studioSaveLesson: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **saveLessonBody** | [**SaveLessonBody**](SaveLessonBody.md)|  | [optional] 

### Return type

[**StudioSaved**](StudioSaved.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **studioSaveQuestion**
> StudioSaved studioSaveQuestion(idempotencyKey, saveQuestionBody)

Create (no id) or edit (id, drafts only) a question draft; submit=true sends it for review. Role CREATOR or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final saveQuestionBody = SaveQuestionBody(); // SaveQuestionBody | 

try {
    final result = api_instance.studioSaveQuestion(idempotencyKey, saveQuestionBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->studioSaveQuestion: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **saveQuestionBody** | [**SaveQuestionBody**](SaveQuestionBody.md)|  | [optional] 

### Return type

[**StudioSaved**](StudioSaved.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **studioSubmit**
> StudioSaved studioSubmit(idempotencyKey, studioSubmitBody)

Send a draft for review. Role CREATOR or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final studioSubmitBody = StudioSubmitBody(); // StudioSubmitBody | 

try {
    final result = api_instance.studioSubmit(idempotencyKey, studioSubmitBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->studioSubmit: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **studioSubmitBody** | [**StudioSubmitBody**](StudioSubmitBody.md)|  | [optional] 

### Return type

[**StudioSaved**](StudioSaved.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **studioSummary**
> StudioCounts studioSummary()

Studio counts for my items (all items for Admin). Role CREATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();

try {
    final result = api_instance.studioSummary();
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->studioSummary: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**StudioCounts**](StudioCounts.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **studioTopics**
> StudioTopics studioTopics(examCode)

Topics of an exam, for the editor's topic picker. Role CREATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final examCode = examCode_example; // String | 

try {
    final result = api_instance.studioTopics(examCode);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->studioTopics: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **examCode** | **String**|  | 

### Return type

[**StudioTopics**](StudioTopics.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **supportInbox**
> SupportInbox supportInbox(view, category, offset, limit)

Support inbox. Role SUPPORT_AGENT or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final view = view_example; // String | 
final category = ; // TicketCategory | 
final offset = 56; // int | 
final limit = 56; // int | 

try {
    final result = api_instance.supportInbox(view, category, offset, limit);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->supportInbox: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **view** | **String**|  | [optional] [default to 'open']
 **category** | [**TicketCategory**](.md)|  | [optional] 
 **offset** | **int**|  | [optional] [default to 0]
 **limit** | **int**|  | [optional] [default to 30]

### Return type

[**SupportInbox**](SupportInbox.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **supportReply**
> DeskTicket supportReply(ticketId, idempotencyKey, deskReplyBody)

Reply to the user, or add an internal note. Can solve the ticket. Audited. Role SUPPORT_AGENT or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final ticketId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskReplyBody = DeskReplyBody(); // DeskReplyBody | 

try {
    final result = api_instance.supportReply(ticketId, idempotencyKey, deskReplyBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->supportReply: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ticketId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **deskReplyBody** | [**DeskReplyBody**](DeskReplyBody.md)|  | [optional] 

### Return type

[**DeskTicket**](DeskTicket.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **supportRevealEmail**
> RevealedEmail supportRevealEmail(ticketId, idempotencyKey)

Show the user's email to the agent. Audited. Role SUPPORT_AGENT or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final ticketId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.supportRevealEmail(ticketId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->supportRevealEmail: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ticketId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**RevealedEmail**](RevealedEmail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **supportSummary**
> SupportSummary supportSummary()

Support counts and median first reply this week. Role SUPPORT_AGENT or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();

try {
    final result = api_instance.supportSummary();
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->supportSummary: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**SupportSummary**](SupportSummary.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **supportTicket**
> DeskTicket supportTicket(ticketId)

One ticket with internal notes; the user's email is masked. Role SUPPORT_AGENT or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final ticketId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.supportTicket(ticketId);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->supportTicket: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ticketId** | **String**|  | 

### Return type

[**DeskTicket**](DeskTicket.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **supportUpdate**
> TicketUpdated supportUpdate(idempotencyKey, ticketUpdateBody)

Assign, unassign, set status or priority on one or more tickets. Audited. Role SUPPORT_AGENT or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final ticketUpdateBody = TicketUpdateBody(); // TicketUpdateBody | 

try {
    final result = api_instance.supportUpdate(idempotencyKey, ticketUpdateBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->supportUpdate: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **ticketUpdateBody** | [**TicketUpdateBody**](TicketUpdateBody.md)|  | [optional] 

### Return type

[**TicketUpdated**](TicketUpdated.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **undoAutomation**
> DeskAutomationUndoResult undoAutomation(idempotencyKey, deskAutomationUndoBody)

Undo listed automatic actions (each at most once). Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskAutomationUndoBody = DeskAutomationUndoBody(); // DeskAutomationUndoBody | 

try {
    final result = api_instance.undoAutomation(idempotencyKey, deskAutomationUndoBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->undoAutomation: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskAutomationUndoBody** | [**DeskAutomationUndoBody**](DeskAutomationUndoBody.md)|  | [optional] 

### Return type

[**DeskAutomationUndoResult**](DeskAutomationUndoResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateDeskBatch**
> InstituteBatch updateDeskBatch(institutionId, batchId, idempotencyKey, updateBatchBody)

Rename, change the exam date, or archive a batch. Archiving revokes its invite code. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final batchId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final updateBatchBody = UpdateBatchBody(); // UpdateBatchBody | 

try {
    final result = api_instance.updateDeskBatch(institutionId, batchId, idempotencyKey, updateBatchBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->updateDeskBatch: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **batchId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **updateBatchBody** | [**UpdateBatchBody**](UpdateBatchBody.md)|  | [optional] 

### Return type

[**InstituteBatch**](InstituteBatch.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateDeskInstitution**
> InstitutionDetail updateDeskInstitution(institutionId, idempotencyKey, updateInstitutionBody)

Role ADMIN. Edit contact details or suspend or reactivate. Suspending ends no seat; it stops new joins. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final updateInstitutionBody = UpdateInstitutionBody(); // UpdateInstitutionBody | 

try {
    final result = api_instance.updateDeskInstitution(institutionId, idempotencyKey, updateInstitutionBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->updateDeskInstitution: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **updateInstitutionBody** | [**UpdateInstitutionBody**](UpdateInstitutionBody.md)|  | [optional] 

### Return type

[**InstitutionDetail**](InstitutionDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateDeskPaperQuestion**
> DeskPaperQuestion updateDeskPaperQuestion(id, idempotencyKey, deskPaperQuestionPatch)

Fix the text, options, answer or pictures of a pending question. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskPaperQuestionPatch = DeskPaperQuestionPatch(); // DeskPaperQuestionPatch | 

try {
    final result = api_instance.updateDeskPaperQuestion(id, idempotencyKey, deskPaperQuestionPatch);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->updateDeskPaperQuestion: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **deskPaperQuestionPatch** | [**DeskPaperQuestionPatch**](DeskPaperQuestionPatch.md)|  | [optional] 

### Return type

[**DeskPaperQuestion**](DeskPaperQuestion.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateDeskProduct**
> DeskProduct updateDeskProduct(productId, idempotencyKey, updateProductBody)

Edit a product's title, description, badge, price or on/off. Role ADMIN. A price change needs `confirm` = the product code. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final productId = productId_example; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final updateProductBody = UpdateProductBody(); // UpdateProductBody | 

try {
    final result = api_instance.updateDeskProduct(productId, idempotencyKey, updateProductBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->updateDeskProduct: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **productId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **updateProductBody** | [**UpdateProductBody**](UpdateProductBody.md)|  | [optional] 

### Return type

[**DeskProduct**](DeskProduct.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateDeskSubject**
> DeskSubject updateDeskSubject(code, idempotencyKey, deskSubjectPatch)

Rename or reorder a subject. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final code = code_example; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskSubjectPatch = DeskSubjectPatch(); // DeskSubjectPatch | 

try {
    final result = api_instance.updateDeskSubject(code, idempotencyKey, deskSubjectPatch);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->updateDeskSubject: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **code** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **deskSubjectPatch** | [**DeskSubjectPatch**](DeskSubjectPatch.md)|  | [optional] 

### Return type

[**DeskSubject**](DeskSubject.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateDeskTopic**
> DeskSyllabusTopic updateDeskTopic(topicId, idempotencyKey, deskTopicPatch)

Rename, move to another level, reorder, retire or restore a topic, or change its exams. The id never changes. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final topicId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskTopicPatch = DeskTopicPatch(); // DeskTopicPatch | 

try {
    final result = api_instance.updateDeskTopic(topicId, idempotencyKey, deskTopicPatch);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->updateDeskTopic: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **topicId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **deskTopicPatch** | [**DeskTopicPatch**](DeskTopicPatch.md)|  | [optional] 

### Return type

[**DeskSyllabusTopic**](DeskSyllabusTopic.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateDeskTrack**
> DeskTrack updateDeskTrack(code, idempotencyKey, deskTrackPatch)

Publish or hide an exam, mark it verified, set its pattern and notification link. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final code = code_example; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskTrackPatch = DeskTrackPatch(); // DeskTrackPatch | 

try {
    final result = api_instance.updateDeskTrack(code, idempotencyKey, deskTrackPatch);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->updateDeskTrack: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **code** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **deskTrackPatch** | [**DeskTrackPatch**](DeskTrackPatch.md)|  | [optional] 

### Return type

[**DeskTrack**](DeskTrack.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateSeasonChallenge**
> SeasonChallenge updateSeasonChallenge(challengeId, idempotencyKey, challengePatchBody)

Change a challenge's settings. An archived challenge is locked; a live one keeps its code prefix. Role OPS or ADMIN. Audited with before and after.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = DeskApi();
final challengeId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final challengePatchBody = ChallengePatchBody(); // ChallengePatchBody | 

try {
    final result = api_instance.updateSeasonChallenge(challengeId, idempotencyKey, challengePatchBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->updateSeasonChallenge: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **challengeId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **challengePatchBody** | [**ChallengePatchBody**](ChallengePatchBody.md)|  | [optional] 

### Return type

[**SeasonChallenge**](SeasonChallenge.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **verifyDeskTotp**
> SessionGranted verifyDeskTotp(idempotencyKey, deskTotpVerifyBody)

Complete Desk sign-in with the authenticator code.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = DeskApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskTotpVerifyBody = DeskTotpVerifyBody(); // DeskTotpVerifyBody | 

try {
    final result = api_instance.verifyDeskTotp(idempotencyKey, deskTotpVerifyBody);
    print(result);
} catch (e) {
    print('Exception when calling DeskApi->verifyDeskTotp: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskTotpVerifyBody** | [**DeskTotpVerifyBody**](DeskTotpVerifyBody.md)|  | [optional] 

### Return type

[**SessionGranted**](SessionGranted.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

