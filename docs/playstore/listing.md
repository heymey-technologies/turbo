# Store listing pack

All copy below is a draft for the founder to approve. It names only features that are in the app today and makes no
claims about users, results or rankings. Prices are not in the listing; Play shows them.

## App details

- App name (30 characters max): `HeyMey: Exam Prep India` (23)
- Category: Education. Tags: Education, Test preparation.
- Contact email: the support address (founder to provide). Website: `https://heymey.app`.
- Privacy policy: `https://heymey.app/privacy`. Account deletion: `https://heymey.app/delete-account`.

## Short description (80 characters max)

`Study for your exam with a map of every topic, real past papers and timed mocks.` (80)

## Full description (4000 characters max)

> HeyMey helps you prepare for Indian government, entrance and professional exams, one topic at a time.
>
> Pick your exam when you sign up. Everything after that follows it: the topics you see, the questions you practise,
> the mocks you take and the alerts you get.
>
> THE STUDY MAP
> Your exam's syllabus is laid out as a map of lamps, from basic to advanced. A lamp lights up when you learn a topic
> and dims as you start to forget it, so you can see what needs a revision before it slips.
>
> LESSONS AND PRACTICE
> Short lessons written and checked by the HeyMey team, with a Listen option. Practice questions after each one, and a
> list of the questions you got wrong so you can come back to them.
>
> PAST PAPERS AND MOCKS
> Previous papers from official exam sources, and timed mocks that follow your exam's pattern: sections, marks and
> negative marking. Questions that are not from an official paper are labelled as practice sets.
>
> READINESS
> A readiness score built from a simple formula you can read in the app, plus a weekly report on what moved.
>
> STUDY PLAN AND ALERTS
> A daily plan that fits the time you have, and Exam Alerts for dates and notifications from official sites.
>
> FOCUS TIMER
> A focus timer with statistics. On Android you can choose apps to keep closed while a session runs. Calls and
> messages always stay open.
>
> COMMUNITY
> A feed of posts from other learners, study squads and study rooms. You choose what others can see.
>
> GAMES WITHOUT MONEY
> Short games for a break. Nothing is staked, odds are always shown, and prizes are points and cosmetics only, never
> money or anything you can cash out.
>
> FREE AND PRO
> The free plan covers daily study. Pro adds more mocks and fuller reports. Start with the free plan and use it
> regularly before deciding whether you need Pro.
>
> HeyMey is for learners aged 18 and over. Learners under 18 can join the waitlist on heymey.app while we finish
> guardian consent.

Run the humanizer skill over this text once more after the founder edits it, and check every sentence still matches
the app on the day of submission (for example, which exams have a full syllabus live).

## Graphics

| Asset | Spec | Content |
| --- | --- | --- |
| App icon | 512 x 512 PNG, 32-bit, no transparency needed | Same mark as the launcher icon (`design/` tokens), not a screenshot |
| Feature graphic | 1024 x 500 PNG or JPEG, no alpha | Mey with a lamp on the warm light theme, the words "Study one lamp at a time". Keep text away from the outer 10% (Play crops on some surfaces). No device frames, no rankings, no "No. 1" claims |
| Phone screenshots | 2 to 8, PNG or JPEG, 9:16, at least 1080 px on the short side | Real app screens on staging data marked as such, never mock-ups with invented numbers |

**Screenshot shot list** (light theme unless noted; captured from a real build on a 1080 x 2400 phone, status bar
cleaned with Android's demo mode):

1. Today: the bento grid with the plan for the day.
2. Study Map: lamps lit and dimmed on one track.
3. A lesson with the Listen control.
4. A practice question with an image and the answer explanation.
5. Exam Hall: a timed mock with sections and the negative-marking note.
6. Readiness: the score with its formula open.
7. Focus timer with the blocked-apps card (dark theme).
8. Feed "For you" with a real post from a staff account (no invented learners).

The learner shown must be a staff test account. No real user's name or photo appears.

## Content rating questionnaire (IARC) notes

Answer for the app as it is, including games and community features:

- Category: "All other app types" (reference, education, social features).
- Violence, fear, sexuality, language, controlled substances: No.
- **Simulated gambling: Yes.** Daily Spin and Lucky Slot use spin and slot visuals. Explain in the notes: no stake, no
  purchase, odds shown, prizes are points and cosmetics with no cash value.
- Users interact or exchange content: Yes (feed, squads, study rooms with camera and microphone). Moderation:
  reporting on posts, messages and rooms; staff moderation in Desk.
- Shares user location: No. Digital purchases: Yes (Pro, Exam Pass, Sparks; only when billing is on).

Expect a rating around 12+ or higher in some regions because of simulated gambling. Do not answer "No" to lower it.

## Target audience and content

- Target age groups: **18 and over** only (decision F4). This keeps the app outside the Families policy.
- "Could the app unintentionally appeal to children?": No; describe it as an exam-preparation app for adults, with
  under-18s sent to a waitlist.
- When the guardian consent flow ships and 13 to 17 is added, re-read the Families policy
  (Play Console Help, "Families policy requirements"), check every SDK against it, and switch
  off games with gambling visuals for minors before changing the target audience.

## App access (instructions for Google's reviewers)

HeyMey signs in by email one-time code only. Google's reviewers need a mailbox they can open. Recommended (decision F6):
create a dedicated mailbox, for example `play-review@heymey.app` with webmail access, used for nothing else, and a
HeyMey account on production made with it (adult date of birth, one track chosen, Pro granted from Desk so every
screen is reachable). Rotate the mailbox password after each review.

Text for the "App access" field:

> 1. Open HeyMey and go through the first screens until it asks for your email.
> 2. Enter play-review@heymey.app and tap "Send code".
> 3. Open the mailbox at <webmail URL> with the password below, and copy the 6-digit code from the newest email
>    from HeyMey. It arrives within a minute.
> 4. Enter the code in the app.
> Password for the mailbox: <set in Play Console only, never in this repo>
> The account already has an exam chosen and Pro switched on, so every screen can be reviewed. Focus app blocking
> asks for Usage Access and "Display over other apps"; both are optional.

## Release notes template (500 characters max per language)

```
What's new in <versionName>
- <One line per change a learner will notice, in plain words.>
- <Fixes: name the screen that was fixed.>
Your lamps, plan and progress stay as they are after the update.
```

Use the same text as the server's `releaseNotes` for the in-app update dialog, so both builds say the same thing.
