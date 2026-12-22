import type { Metadata } from "next";
import { StallShell } from "../../components/stall/Shell";

export const metadata: Metadata = { title: "HeyMeyPapersBot | HeyMey" };

/** Who our crawler is and how it behaves (BOLT-0136). Linked from its User-Agent. */
export default function Page() {
  return (
    <StallShell>
      <h1>HeyMeyPapersBot</h1>
      <p>
        HeyMeyPapersBot collects previous question papers and answer keys that exam bodies publish on their own
        websites, so learners can find them in one place in the HeyMey app.
      </p>
      <ul>
        <li>
          It visits official exam websites only: tnpsc.gov.in, ssc.gov.in, ibps.in, ctet.nic.in, ugcnet.nta.ac.in,
          cuet.nta.nic.in and icai.org. It never fetches copies from coaching sites, apps or file-sharing links.
        </li>
        <li>If a site refuses automated access, it stays away.</li>
        <li>It reads robots.txt first and follows it.</li>
        <li>It makes at most one request every 1.2 seconds.</li>
        <li>It runs only when our team starts it, not on a schedule.</li>
        <li>Each paper links back to its official source.</li>
      </ul>
      <p>
        To ask us to change how it behaves, email <a href="mailto:contact@heymey.app">contact@heymey.app</a>.
      </p>
    </StallShell>
  );
}
