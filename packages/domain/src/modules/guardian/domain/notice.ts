import type { GuardianNotice } from "@heymey/contracts";
import type { z } from "@heymey/contracts";

type Notice = z.infer<typeof GuardianNotice>;

/**
 * The consent notice a guardian reads before approving (DPDP Act s.9: verifiable consent of a parent or lawful
 * guardian). Versioned in code; changing the text means a new version. The lawyer approves the wording.
 */
export const GUARDIAN_NOTICE: Notice = {
  version: "2026-11-g1",
  title: "Approve your child's HeyMey account",
  sections: [
    {
      heading: "What HeyMey is",
      body: "HeyMey is a study app for Indian exams. Your child asked to use it. Before they can, we need you, their parent or legal guardian, to say yes.",
    },
    {
      heading: "What we collect about your child",
      body: "Their email address, date of birth, exam and school choices, study progress (lessons, practice, mock results, lamps) and basic app usage needed to run the account. We do not collect their location.",
    },
    {
      heading: "Why",
      body: "Only to run the account and give lessons, practice and a study plan. We do not use it for advertising, and we do not build behaviour profiles.",
    },
    {
      heading: "What you can do",
      body: "You can see a summary of their study time, lamps and when they were last active. You can pause the account, resume it, or withdraw your consent and delete the account at any time. Deleting needs a code we email to you.",
    },
    {
      heading: "How long we keep it",
      body: "Until you or your child delete the account. When you withdraw consent, the account closes at once and the data is erased after 7 days. We keep a record that consent was given and withdrawn (dates and ids only) so we can show we followed the law.",
    },
    {
      heading: "Your rights",
      body: "You can ask to see, correct or erase your child's data, and you can complain to our grievance officer at the address on the Privacy page.",
    },
  ],
  neverDoes: [
    "Show your child ads or send them offers",
    "Let them post, comment or message strangers",
    "Show their name or profile to other people",
    "Let them buy anything or take part in money games",
    "Track their behaviour for analytics",
    "Show you their messages or answers",
  ],
};
