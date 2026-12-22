import type { Metadata } from "next";
import { LegalPage } from "../../components/stall/Legal";

export const metadata: Metadata = {
  title: "Privacy policy | HeyMey",
  description: "What HeyMey collects, why, who helps us run the service, how long we keep it and how to delete it.",
};

export default function Page() {
  return (
    <LegalPage title="Privacy policy" updated="30 November 2026">
      <p>
        HeyMey is run by HeyMey Technologies (&quot;we&quot;). This page explains what personal data we collect when you
        use the HeyMey app, the website and the web app, why we collect it, and what you can do about it. We follow
        India&apos;s Digital Personal Data Protection Act, 2023 (DPDP Act).
      </p>

      <h2>What we collect</h2>
      <ul className="lg-list">
        <li>Account: your email address (we send a one-time code to sign you in), your display name and your avatar.</li>
        <li>Exam setup: the exams you choose, your exam dates, your age or date of birth where an exam&apos;s eligibility rules need it, and your daily study goal.</li>
        <li>Study activity: answers, mock results, mistakes, lamps lit, plans, focus sessions and your readiness score.</li>
        <li>Social content: posts, comments, messages in groups, reports you send and the people you follow or add as mates.</li>
        <li>Purchases: what you bought, the amount, the payment status and your receipt. Card, UPI and bank details go to Razorpay. We never see or store them.</li>
        <li>Support: messages you send us and our replies.</li>
        <li>Device and technical data: device type, app version, a push notification token and crash reports.</li>
        <li>Analytics, only if you agree: which screens you use, so we can fix what confuses people.</li>
      </ul>
      <p>We do not collect your phone number, contacts or location. We only have a photo if you add one yourself.</p>

      <h2>Why we use it</h2>
      <ul className="lg-list">
        <li>To run your account and sign you in.</li>
        <li>To build your Study Map, plan, readiness score and Sunday Report.</li>
        <li>To take payments, give you what you bought and send receipts.</li>
        <li>To send exam alerts, reminders and the emails you asked for.</li>
        <li>To keep the feed, groups and chat safe, and to act on reports.</li>
        <li>To find and fix bugs, and to improve the app (analytics, only with your consent).</li>
        <li>To meet legal duties such as tax records.</li>
      </ul>
      <p>We do not sell your personal data and we do not show targeted ads.</p>

      <h2>Your consent</h2>
      <p>
        We ask before we turn on analytics. Saying no does not limit what you can study. You can change your choice in
        Settings at any time, and withdrawing is as easy as agreeing. Withdrawing does not affect what we did before
        you withdrew.
      </p>

      <h2>Children and under-18s</h2>
      <p>
        A HeyMey account is for people aged 18 or over. Until our guardian consent flow is live, people under 18 can
        only join a waitlist, which needs no account. After it is live, an under-18 account exists only once a
        verified parent or guardian has approved it. For under-18 accounts we do not track behaviour for analytics,
        do not target promotions, do not allow public posting and do not allow nearby discovery. Purchases for an
        under-18 account are made by the guardian.
      </p>

      <h2>Who helps us run HeyMey</h2>
      <p>These companies process data for us. Each one receives only what its job needs.</p>
      <table className="lg-table">
        <thead>
          <tr>
            <th scope="col">Company</th>
            <th scope="col">What it does for us</th>
          </tr>
        </thead>
        <tbody>
          <tr><td>Supabase</td><td>Database, sign-in data and file storage</td></tr>
          <tr><td>Vercel</td><td>Hosts the website, web app and servers, and counts page visits (Vercel Web Analytics, no cookies, no personal data)</td></tr>
          <tr><td>Razorpay</td><td>Takes payments and processes refunds</td></tr>
          <tr><td>Brevo, Resend</td><td>Send sign-in codes, receipts and emails (one is primary, the other is a backup)</td></tr>
          <tr><td>Firebase (Google)</td><td>Push notifications</td></tr>
          <tr><td>Cloudinary</td><td>Stores and serves images</td></tr>
          <tr><td>Cloudflare</td><td>Stores app downloads and backups</td></tr>
          <tr><td>Sentry</td><td>Crash and error reports, with personal data removed</td></tr>
          <tr><td>PostHog</td><td>Product analytics, only after you consent</td></tr>
        </tbody>
      </table>
      <p>
        Some of these companies store data outside India. We only use companies that protect data to the standard the DPDP Act requires.
      </p>
      <p>
        We do not send your personal data to AI models. Where an AI feature is used, it gets only the study question
        text, with nothing that identifies you.
      </p>

      <h2>How long we keep data</h2>
      <ul className="lg-list">
        <li>Account and study data: while your account is open.</li>
        <li>After you delete your account: deleted after the 7-day window described on the delete account page, except what the law requires us to keep.</li>
        <li>Invoices and payment records: for the period Indian tax law requires.</li>
        <li>Backups: removed as old backups roll off; we keep daily backups for 7 days.</li>
        <li>Support messages: while your account is open, and deleted with it.</li>
      </ul>

      <h2>Your rights</h2>
      <p>Under the DPDP Act you can ask us to:</p>
      <ul className="lg-list">
        <li>tell you what personal data we hold and how we use it;</li>
        <li>correct or complete it;</li>
        <li>delete it;</li>
        <li>name the companies that receive it;</li>
        <li>handle a complaint, and nominate someone to use these rights for you if you cannot.</li>
      </ul>
      <p>
        You can delete your account from the app (Settings, Privacy). For any other right, write to the grievance
        officer below. We reply as soon as we can. If we do not resolve your complaint, you can approach
        the Data Protection Board of India.
      </p>

      <h2>Security</h2>
      <p>
        Data is encrypted in transit. Staff access to user data is limited by role and recorded. No system is perfectly
        safe. If a breach affects your data, we will tell you and the Data Protection Board as the law requires.
      </p>

      <h2>Grievance officer</h2>
      <p>
        Grievance Officer, HeyMey Technologies
        <br />
        Email: <a className="st-link" href="mailto:grievance@heymey.app">grievance@heymey.app</a>
        <br />
        Other ways to reach us are on the <a className="st-link" href="/contact">contact page</a>.
      </p>

      <h2>Changes</h2>
      <p>If we change this policy in a way that matters, we tell you in the app before the change starts.</p>
    </LegalPage>
  );
}
