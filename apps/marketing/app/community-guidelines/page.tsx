import type { Metadata } from "next";
import { LegalPage } from "../../components/stall/Legal";

export const metadata: Metadata = {
  title: "Community guidelines | HeyMey",
  description: "How to behave in the HeyMey feed, groups and chat, and how reports and appeals work.",
};

export default function Page() {
  return (
    <LegalPage title="Community guidelines" updated="30 November 2026" draft={false}>
      <p>
        HeyMey is a place for people preparing for exams. The feed, groups and chat only work if they feel safe and
        useful. These guidelines apply to everything you post or send.
      </p>

      <h2>Be decent</h2>
      <ul className="lg-list">
        <li>Treat other aspirants with respect. Disagree with the idea, not the person.</li>
        <li>No bullying, harassment or threats, and no targeting someone for their caste, religion, gender, region, language, disability or background.</li>
        <li>No sexual content, and nothing that shows or encourages self-harm or violence.</li>
        <li>No hate speech, and no sharing of someone&apos;s private information.</li>
      </ul>

      <h2>Be honest about your work</h2>
      <ul className="lg-list">
        <li>Do not share leaked, stolen or live-exam papers, or answers during an exam.</li>
        <li>Do not cheat in mocks, games or rankings, run extra accounts to gain an edge, or sell answers or accounts.</li>
        <li>Do not post other people&apos;s notes or courses as yours.</li>
        <li>Do not post false claims about exam dates, results or vacancies. Link to the official notice.</li>
      </ul>

      <h2>No spam or scams</h2>
      <ul className="lg-list">
        <li>No ads, coaching promotions, referral spam or links that ask for money or personal details.</li>
        <li>No fake giveaways, betting, or anything that asks others to stake money.</li>
      </ul>

      <h2>Under-18s</h2>
      <p>
        Accounts for people under 18 exist only with a guardian&apos;s approval and have extra limits, including no public
        posting. Do not try to contact minors privately outside the app.
      </p>

      <h2>Reporting</h2>
      <p>
        Use Report on any post, comment, message or profile. Choose the closest reason and add a line if it helps. A
        report is private, and the person you report does not see who reported them. If someone is in danger, contact
        local emergency services first.
      </p>

      <h2>How moderation works</h2>
      <p>
        Posts and comments are checked when they are sent, and trained staff review reports. Depending on how serious
        the problem is, we may remove the content, warn you, limit your posting for a time, or close the account. We
        tell you what we did and which guideline it broke.
      </p>

      <h2>Appeals</h2>
      <p>
        If you think we got it wrong, open the notice in the app and choose Appeal, or write to <a className="st-link" href="mailto:support@heymey.app">support@heymey.app</a>. A different member of staff looks at it and we reply to you. If we were wrong, we restore your content or account.
      </p>

      <h2>More</h2>
      <p>
        These guidelines sit alongside our <a className="st-link" href="/terms">Terms</a>, the{" "}
        <a className="st-link" href="/privacy">Privacy policy</a> and the{" "}
        <a className="st-link" href="/rules">Game rules and odds</a>.
      </p>
    </LegalPage>
  );
}
