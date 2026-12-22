import type { Metadata } from "next";
import { LegalPage } from "../../components/stall/Legal";

export const metadata: Metadata = {
  title: "Contact | HeyMey",
  description: "How to reach HeyMey Technologies, including support and the grievance officer.",
};

export default function Page() {
  return (
    <LegalPage title="Contact" updated="30 November 2026">
      <h2>HeyMey Technologies</h2>
      <p>
        Email: <a className="st-link" href="mailto:support@heymey.app">support@heymey.app</a>
        <br />
        MSME (Udyam) registration: UDYAM-TN-03-0218546
      </p>

      <h2>Help with the app or a payment</h2>
      <p>
        Open Settings, then Support, to send a message with your details attached. Or write to the support email
        above. For money problems, see <a className="st-link" href="/refunds">Refunds</a>.
      </p>

      <h2>Grievance officer</h2>
      <p>
        For privacy requests, complaints about content and anything under the IT Rules, 2021:
        <br />
        Grievance Officer, HeyMey Technologies
        <br />
        Email: <a className="st-link" href="mailto:grievance@heymey.app">grievance@heymey.app</a>
      </p>
    </LegalPage>
  );
}
