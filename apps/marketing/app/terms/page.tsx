import type { Metadata } from "next";
import { LegalPage } from "../../components/stall/Legal";

export const metadata: Metadata = {
  title: "Terms of use | HeyMey",
  description: "The rules for using HeyMey: accounts, content, payments, community rules and liability.",
};

export default function Page() {
  return (
    <LegalPage title="Terms of use" updated="30 November 2026">
      <p>
        These terms are an agreement between you and HeyMey Technologies (&quot;we&quot;). By creating an account or using
        HeyMey you accept them. If you do not accept them, please do not use HeyMey.
      </p>

      <h2>The service</h2>
      <p>
        HeyMey is a study app for Indian exams. It has a Study Map, lessons, practice, past papers, mock exams, a
        readiness score, a study plan, exam alerts, a focus timer, a feed, groups, games and a store. Features and
        content change over time. Content labelled &quot;practice set, not official&quot; has not been verified against an
        official source.
      </p>
      <p>
        HeyMey helps you prepare. It does not promise a result in any exam. Exam dates, eligibility and patterns come
        from official notices, and you should check the official notice before you apply.
      </p>

      <h2>Your account</h2>
      <ul className="lg-list">
        <li>You must be 18 or over. A person under 18 may have an account only after a verified parent or guardian approves it.</li>
        <li>Give correct information and keep your email account secure. You are responsible for activity on your account.</li>
        <li>One person, one account. Do not share, sell or transfer it.</li>
        <li>You can delete your account in the app at any time.</li>
      </ul>

      <h2>Content and licence</h2>
      <p>
        HeyMey&apos;s lessons, questions, explanations, design and software belong to us or our licensors. We give you a
        personal, non-transferable licence to use them for your own study. You may not copy, scrape, resell or
        republish them, or use them to train a model.
      </p>
      <p>
        You own what you post. By posting, you give us a licence to host, show and share it inside HeyMey so the
        service can work. Do not post anything you do not have the right to share.
      </p>

      <h2>Community rules</h2>
      <p>
        Everyone using the feed, groups and chat follows our{" "}
        <a className="st-link" href="/community-guidelines">community guidelines</a>. We may remove content and limit
        or close accounts that break them.
      </p>

      <h2>No money games</h2>
      <p>
        HeyMey games are free. You never stake money or anything worth money, and nothing can be cashed out. Prizes
        are Points, XP or cosmetics. See <a className="st-link" href="/rules">Game rules and odds</a>. Points cannot be
        bought.
      </p>

      <h2>Paid plans and Sparks</h2>
      <ul className="lg-list">
        <li>Prices are shown in rupees, and the price you see is the price you pay. You get a receipt for every payment.</li>
        <li>One-time Pro is prepaid for the period you choose and does not renew by itself. We remind you before it ends, and you decide whether to buy again.</li>
        <li>Auto-renew Pro (and the extra-tracks add-on) is charged every month, 3 months or year through UPI Autopay or your card, under a mandate you approve in Razorpay Checkout. The amount and frequency are shown before you agree. Your bank or UPI app sends a pre-debit notice at least 24 hours before each charge. Stop auto-renew any time in the app (Plan and receipts) in one tap: no further charges are taken and the time already paid for stays. A mandate ends after 5 years at most.</li>
        <li>An Exam Pass gives Pro until the exam date you chose, up to the limit shown when you buy.</li>
        <li>Sparks are bought in packs and used only for cosmetics such as themes and avatar frames. They are not money, cannot be withdrawn or transferred, and a Sparks pack can&apos;t be refunded once it is delivered. If you were charged and did not receive your Sparks, write to support and we will fix it or refund you.</li>
        <li>Razorpay handles payments. See <a className="st-link" href="/refunds">Refunds</a>.</li>
        <li>For an under-18 account, only the guardian pays.</li>
      </ul>

      <h2>What you must not do</h2>
      <ul className="lg-list">
        <li>Break the law or the rights of others.</li>
        <li>Cheat in games, mocks or rankings, or use leaked or stolen exam papers.</li>
        <li>Attack, probe or overload our systems, or try to get into someone else&apos;s account.</li>
        <li>Harass people, or advertise without our written consent.</li>
      </ul>

      <h2>Availability</h2>
      <p>
        We work to keep HeyMey running but cannot promise it will always be available or free of errors. We may
        change or stop a feature, and we will give notice where a change affects something you paid for.
      </p>

      <h2>Limit of liability</h2>
      <p>
        To the extent the law allows, we are not liable for indirect or consequential loss, or for exam results or
        missed opportunities. Our total liability to you for any claim is limited to the amount you paid us in the 12
        months before the claim. Nothing here limits your rights under the Consumer Protection Act, 2019 or any
        liability that the law does not allow us to limit.
      </p>

      <h2>Ending your use</h2>
      <p>
        You can stop using HeyMey at any time. We may suspend or close an account that breaks these terms, and we will
        tell you why unless the law stops us.
      </p>

      <h2>Governing law and disputes</h2>
      <p>
        These terms are governed by the laws of India. Indian courts have
        jurisdiction, subject to any right you have to bring a consumer complaint where you live. Please write to us
        first, using the <a className="st-link" href="/contact">contact page</a>, and we will try to settle it.
      </p>

      <h2>Changes</h2>
      <p>
        We will tell you in the app before a change to these terms starts. Using HeyMey after that means you accept
        the change.
      </p>

      <h2>Who we are</h2>
      <p>
        HeyMey Technologies. MSME (Udyam) registration: UDYAM-TN-03-0218546.
      </p>
    </LegalPage>
  );
}
