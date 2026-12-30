# Data safety form: answers

Mapped to what the code sends to HeyMey's servers as of 30 December 2026 (contract in
`packages/contracts/openapi/openapi.json`, client in `dart/hm_core/lib/src/net/hm_api.dart`). Data processed only on
the phone is not "collected" in Google's definition and is listed separately. Re-check this file whenever an SDK or a
route that stores user data is added. Google's guide: <https://support.google.com/googleplay/android-developer/answer/10787469>

## Overview questions

| Question | Answer | Why |
| --- | --- | --- |
| Does your app collect or share any of the required user data types? | Yes | Account, study and community data are stored on our servers |
| Is all of the user data collected by your app encrypted in transit? | Yes | HTTPS only (Vercel, Supabase); targetSdk 28+ blocks cleartext by default and the app adds no exception |
| Do you provide a way for users to request that their data is deleted? | Yes | In the app (Settings, Your data, Delete account) and at `https://heymey.app/delete-account` |
| Shared with third parties? | No, for every type below | Processors acting for us (Vercel, Supabase, Brevo or Resend for email, Firebase Cloud Messaging for push, Sentry for crash reports, Razorpay or Google Play for payments) are service providers, which Google does not count as sharing |

## Data types

| Google data type | Collected | Required or optional | Purpose (Google's list) | What exactly, in the code |
| --- | --- | --- | --- | --- |
| Personal info: Email address | Yes | Required | Account management, App functionality, Developer communications | Email OTP sign-in (`/v1/auth/otp/*`); account and invoice emails |
| Personal info: Name | Yes | Optional | App functionality | Nickname / display name on the profile and in the feed (`/v1/me/profile`) |
| Personal info: Other info | Yes | Required | App functionality, Account management | Date of birth, used for the 18+ check and exam eligibility; chosen exams (tracks) |
| Financial info: Purchase history | Yes | Optional | App functionality, Account management | Purchases, invoices, subscriptions (`/v1/me/subscription`, `/v1/me/invoices`). Card or UPI details go to Razorpay or Google Play, never to us |
| Photos and videos: Photos | Yes | Optional | App functionality | Images the learner attaches to a feed post (Supabase Storage) |
| Messages: Other in-app messages | Yes | Optional | App functionality | Squad chat and support tickets and replies |
| App activity: App interactions | Yes | Required | App functionality, Analytics (in-product statistics only) | Lessons opened, practice and mock answers, lamp state, focus sessions (`/v1/focus/sessions`), study plan |
| App activity: Other user-generated content | Yes | Optional | App functionality | Posts, comments, reactions, reports, "Report a mistake" |
| App info and performance: Crash logs | Yes, in builds with `SENTRY_DSN` set (No without it) | Required | App functionality (fixing crashes) | Sentry receives the error, its stack trace, the app version, the phone model and the Android version. No account, no user or install id, no breadcrumbs, no screenshots, no session replay; emails, phone numbers, one-time codes, ids and link paths are removed on the phone first (`sentry_reporter.dart`, `CrashReports.kt`). Not linked to the learner |
| App info and performance: Diagnostics | Yes, in builds with `SENTRY_DSN` set (No without it) | Required | App functionality | "App not responding" reports only, through the same path. No performance tracing |
| Device or other IDs | Yes | Required | Account management, Fraud prevention and security | A random install id made by the app, sent at sign-in to manage sessions per device. In builds with the `FIREBASE_*` values set, also a Firebase push token and installation id, created only after the learner is signed in and has allowed notifications, and deleted on this phone and on our server at sign-out. No advertising id: the permission is removed from the manifest |
| Location | No | | | No location permission; IP addresses are used only transiently for rate limits |
| Audio: Voice or sound recordings | No | | | Study-room audio goes peer to peer between participants and is not recorded or stored by HeyMey. If a TURN relay run by us is added later, revisit |
| Photos and videos: Videos | No | | | Same as audio: cam study rooms are peer to peer, cam focus stays on the phone |
| Contacts, Calendar, SMS, Health, Web browsing, Files | No | | | "Add to calendar" opens the phone's calendar app; the calendar feed is a link we generate, not data read from the phone |

## Data processed only on the phone (not "collected")

- The list of launchable apps and which app is in front, for focus blocking. It never leaves the phone.
- Camera frames for cam focus.

## Consent

- Crash reports are essential error monitoring, not analytics, so they do not wait for the analytics consent. The privacy
  policy names Sentry and crash reports. The app's analytics events are separate and still need consent.
- Pushes need Android's notification permission. The app asks after the learner's first finished activity, or in Settings
  and Alert settings, never at launch.

## Security section

- Encrypted in transit: yes.
- Deletion: yes (see above). Deleted 7 days after the request; GST invoices are kept as tax law requires.
- Independent security review (MASA): no.
- Committed to the Families policy: not applicable while the target audience is 18+.
