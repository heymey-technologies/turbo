import type { Metadata } from "next";
import { LegalPage } from "../../components/stall/Legal";

export const metadata: Metadata = {
  title: "Refunds | HeyMey",
  description: "What you can refund yourself in the app, what we refund for you, and how long the money takes to come back.",
};

export default function Page() {
  return (
    <LegalPage title="Refunds" updated="2 December 2026">
      <p>
        Try Pro, and if it is not for you, take your money back yourself in the app. You don&apos;t need to write to
        anyone or give a reason. All payments go through Razorpay, and refunds go back the same way you paid.
      </p>

      <h2>What you can refund</h2>
      <table className="lg-table">
        <thead>
          <tr>
            <th scope="col">Purchase</th>
            <th scope="col">Refund</th>
          </tr>
        </thead>
        <tbody>
          <tr>
            <td>Your first Pro purchase (one-time Pro, auto-renew Pro or Exam Pass)</td>
            <td>
              Full refund within 7 days of paying, if you have started fewer than 3 full mock tests since then. Pro ends
              when the refund starts, and auto-renew stops.
            </td>
          </tr>
          <tr>
            <td>Any later Pro purchase, or the first one after 7 days</td>
            <td>
              No refund. You can stop auto-renew any time, and Pro stays on until the end of the time you paid for.
            </td>
          </tr>
          <tr>
            <td>A Sparks pack</td>
            <td>
              Sparks are delivered the moment you pay, so a pack can&apos;t be refunded. If you were charged and your
              Sparks did not arrive, or you were charged twice, write to support and we will fix it or refund you.
            </td>
          </tr>
          <tr>
            <td>A payment that failed, or a second payment for the same order</td>
            <td>Sent back to you in full, on its own. You don&apos;t need to ask.</td>
          </tr>
          <tr>
            <td>A payment by a guardian for an under-18 account</td>
            <td>Same rules as above, asked for by the guardian.</td>
          </tr>
        </tbody>
      </table>

      <h2>How to get a refund</h2>
      <ol className="lg-list">
        <li>In the app, tap your profile photo at the top left, then Receipts.</li>
        <li>
          If a purchase can be refunded, it shows a <strong>Get a refund</strong> button and the last day you can use
          it. If it can&apos;t, it says why.
        </li>
        <li>Tap the button and confirm. The refund starts straight away, and you get a refund receipt by email.</li>
      </ol>
      <p>
        If something went wrong that this page doesn&apos;t cover, write to{" "}
        <a className="st-link" href="mailto:support@heymey.app">
          support@heymey.app
        </a>{" "}
        with the date and amount of the payment. Sometimes we refund part of a payment as a goodwill gesture. When we
        do, you keep Pro until the end of the time you paid for.
      </p>

      <h2>How long it takes</h2>
      <p>
        Razorpay and your bank or UPI app usually take 5 to 7 working days to return the money, and some banks take
        longer. If it still hasn&apos;t arrived after that, write to us with the payment date and amount.
      </p>

      <h2>Prices and receipts</h2>
      <p>
        The price you see is the price you pay. Nothing gets added at checkout. Every payment gets a receipt, by email
        and in the app under Receipts. When we refund a payment in full, you get a refund receipt linked to
        it.
      </p>

      <h2>Your legal rights</h2>
      <p>
        Nothing on this page limits your rights under the Consumer Protection Act, 2019. If we cannot settle a
        problem, you can complain to the National Consumer Helpline or a consumer commission.
      </p>
    </LegalPage>
  );
}
