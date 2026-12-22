# Cosmetics ideas and earn paths

Status: working notes for the avatars and cosmetics release. Prices and rules live in the database (`CosmeticItem`) and are edited in Desk under "Sparks and skins". Nothing here is a price decision; the Points prices below are starting values for the founder to confirm.

## The rule that never changes

Cosmetics change how HeyMey looks. They never change what a learner can study or how fast they learn. Only items with the `sparks` unlock rule are sold for money, and Sparks are only bought. No game, spin, chest or check-in pays out a Sparks item (firewall FW-005). Points are never bought.

## Kinds

| Kind | What it changes | Where it shows |
| --- | --- | --- |
| Avatar | The picture on the account | Profile, Today, feed, rankings, chats |
| Frame | The ring around the avatar | Profile, side sheet, Today, Store wallet |
| Lamp skin | How lamps look on the Study Map | Study Map (hook still to wire) |
| Theme | App colours | Settings, whole app (hook still to wire) |
| Map skin | The Study Map background | Study Map (hook still to wire) |

## Unlock rules and earn paths

| Rule | How a learner gets it | Earn path |
| --- | --- | --- |
| free | Owned from the start | The 28 avatars and the plain starter of each kind |
| points | Spend Points | Daily check-in (10), study XP events do not pay Points, Daily Spin and the daily chest (5 to 50 per open), Lucky Slot, Confidence Duel, Clue Poker, Squad Battles (Points only, daily caps), referrals |
| xp_level | Reach a level | Learning only: lessons, lit checks, recall, relights, Gold, mocks. XP is never bought |
| trophy | Earn a badge | First lamp, first Gold, a whole subject lit, first mock, five study days, Expo Challenge, first invite |
| season_pass | Comes with a Season Pass | Locked until a season opens; the Store says so plainly |
| sparks | Spend bought Sparks | Packs from the Product table, in Finance |

At 10 Points a day, a 150 Points frame is about two weeks of check-ins on its own; the spin, chest and games shorten that. Prices should be reviewed against real earn data after the first month.

## Starter set (seeded, original names)

- Frames: Amber ring (free), Neem leaf (150 Points), Kolam (300 Points), Monsoon blue (level 5), First lamp and Gold lamp (trophies), Midnight oil (40 Sparks), Season one ring (Season Pass).
- Lamp skins: Brass lamp (free), Clay diya (250 Points), Paper lantern (500 Points), Firefly jar (level 10), Glass oil lamp (60 Sparks).
- Themes: Warm paper (free), Filter coffee (300 Points), Marina dusk (600 Points), Midnight ink (50 Sparks), Pongal harvest (Season Pass).
- Map skins: Standard (free), Hill station (400 Points), Old library (five study days), Delta fields (level 8), Night harbour (80 Sparks).

## Ideas for later

- Lamp skins that react to a Gold lamp, with the celebration animation.
- Study-room frames earned by hours studied in rooms (opt-in, display names only).
- Seasonal sets tied to real exam seasons, earned by study days, never by spending.
- Exam-track map skins (a railway platform for railway exams, a courtroom for judiciary).
- A "collection" page showing what a learner owns, with no counts of what others own.

## Honesty notes

No ownership counts are shown to learners, no "most popular" labels, no countdowns. Desk shows how many learners bought an item, for staff only.
