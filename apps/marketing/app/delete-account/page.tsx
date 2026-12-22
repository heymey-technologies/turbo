import type { Metadata } from "next";
import { LegalPage } from "../../components/stall/Legal";

export const metadata: Metadata = {
  title: "Delete your account | HeyMey",
  description: "How to delete your HeyMey account and its data, from the app or without it, and what we keep by law.",
};

export default function Page() {
  return (
    <LegalPage title="Delete your HeyMey account" updated="1 December 2026">
      <p>
        You can delete your HeyMey account at any time. This page explains how to do it in the app, how to ask if you
        no longer have the app, and what happens to your data.
      </p>

      <h2>In the app</h2>
      <ol className="lg-list">
        <li>Open HeyMey and tap your profile photo at the top left.</li>
        <li>Open Settings and scroll to Your data, then tap Delete account.</li>
        <li>Enter the code we email to your account address. This proves the request is yours.</li>
      </ol>
      <p>
        You are signed out on every device straight away. Your account is deleted 7 days later. If you change your
        mind, sign in again within those 7 days and the deletion is cancelled.
      </p>

      <h2>Without the app</h2>
      <p>
        Email <a className="st-link" href="mailto:support@heymey.app">support@heymey.app</a> from the address you use to sign in to HeyMey, with the subject &quot;Delete my
        account&quot;. We reply to that address to confirm the request is yours, then delete the account in the same
        way: 7 days later, unless you sign in again before then. We reply to that address to confirm.
      </p>

      <h2>What we delete</h2>
      <ul className="lg-list">
        <li>Your profile: name, photo or avatar, exam choices and settings.</li>
        <li>Your study data: lamps, lessons, practice and mock answers, plans, focus sessions and statistics.</li>
        <li>What you posted: posts, comments, reactions and chat messages.</li>
        <li>Your Sparks, Points, cosmetics and game history.</li>
        <li>Sign-in data and the push notification token for your phone.</li>
      </ul>
      <p>Any auto-renewing plan is stopped before deletion, so you are not charged again.</p>

      <h2>What we keep, and for how long</h2>
      <ul className="lg-list">
        <li>
          Payment receipts and records, for as long as Indian tax and accounting law requires. They hold the
          payment details, not your study data.
        </li>
        <li>
          Records we must keep to handle a legal claim, a fraud case or a report about content, only for as long as
          that case needs.
        </li>
        <li>Backups are overwritten on a rolling schedule; deleted accounts are gone from them within 35 days.</li>
      </ul>
      <p>
        More detail is in our privacy policy at heymey.app/privacy. For any other question about your data, write to
        the grievance officer listed at heymey.app/contact.
      </p>
    </LegalPage>
  );
}
