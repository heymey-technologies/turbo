import type { Metadata } from "next";
import { StallShell, DraftNotice } from "../../components/stall/Shell";
import "./rules.css";

export const metadata: Metadata = {
  title: "Game rules and odds | HeyMey",
  description: "HeyMey games are free. Prizes are Points only. The exact Daily Spin odds, Confidence Duel scoring and Flame Dash rules.",
};

// Game facts mirror the server tables in packages/domain/src/modules/games (DAILY_SPIN_ODDS v1, DUEL_RULES), which the
// API also serves at GET /v1/games/rules. A domain test fails if this page and those tables disagree.
const SPIN = [
  { label: "5 Points", percent: 40 },
  { label: "10 Points", percent: 30 },
  { label: "20 Points", percent: 15 },
  { label: "50 Points", percent: 5 },
  { label: "Better luck tomorrow", percent: 10 },
];

const DUEL = [
  { label: "Not sure", right: 2, wrong: 1 },
  { label: "Fairly sure", right: 3, wrong: 0 },
  { label: "Certain", right: 5, wrong: 0 },
];

export default function Page() {
  return (
    <StallShell>
      <h1>Game rules and odds</h1>
      <p>
        HeyMey games are free. You never pay, bet or stake anything to play, and nothing can be cashed out. Prizes are
        Points only. Points can&apos;t be bought, and they never turn into Sparks or money.
      </p>

      <h2>Daily Spin</h2>
      <p>
        One free spin a day, India time. Our server picks the prize; the app only shows it. These are the exact
        chances (odds table version 1):
      </p>
      <table className="st-table">
        <thead>
          <tr>
            <th scope="col">Prize</th>
            <th scope="col">Chance</th>
          </tr>
        </thead>
        <tbody>
          {SPIN.map((p) => (
            <tr key={p.label}>
              <td>{p.label}</td>
              <td>{p.percent}%</td>
            </tr>
          ))}
        </tbody>
      </table>
      <p>Spin again on the same day and you see the same prize. Nothing is paid twice.</p>

      <h2>Confidence Duel</h2>
      <p>
        Five practice questions and a 150-second clock. With each answer you say how sure you are. Sure and right
        earns the most. Sure and wrong earns nothing. An honest &quot;Not sure&quot; still earns a point when you miss.
        You can never lose Points.
      </p>
      <table className="st-table">
        <thead>
          <tr>
            <th scope="col">How sure</th>
            <th scope="col">Right</th>
            <th scope="col">Wrong</th>
          </tr>
        </thead>
        <tbody>
          {DUEL.map((r) => (
            <tr key={r.label}>
              <td>{r.label}</td>
              <td>{r.right} Points</td>
              <td>{r.wrong} Points</td>
            </tr>
          ))}
        </tbody>
      </table>
      <ul className="st-list">
        <li>Duels earn up to 50 Points a day. After that you can keep playing for practice.</li>
        <li>Answers sent within 10 seconds of the start earn no Points.</li>
        <li>If your connection drops, you get 60 extra seconds. After that the duel is still marked, with no Points.</li>
      </ul>

      <h2>Flame Dash</h2>
      <p>
        A 60-second run with Mey the lamp. Gates come along with two or three answers each; tap the right one to keep
        the flame bright and build a combo. A wrong lane only dims the flame. There is no chance element: your score
        comes from what you know and how quickly you tap.
      </p>
      <ul className="st-list">
        <li>No stake and no chance. Flame Dash is free, and the only prize is Points. It never pays Sparks, XP, cash or anything with money value.</li>
        <li>How questions are chosen: only published, quick-recall questions (facts, definitions, &quot;which of these&quot;, true or false) with short answers and no pictures. Anything that needs a sum or working out is left out. A question never appears twice in one run.</li>
        <li>Everyone studying the same exam gets the same course on the same day, made from published questions on your own exam&apos;s topics. If an exam has too few suitable questions, the game says so and stays closed for that exam until more are published.</li>
        <li>Each right answer scores 100, plus 10 for every step of your combo (up to 5 steps), plus up to 40 for a quick tap. A wrong lane or a missed gate scores 0 and resets the combo. Nothing is taken away.</li>
        <li>Fairness: the server keeps the clock, the course and the right answers. Your phone only sends which lane you tapped and when. A run that is too fast for a person, outside a gate&apos;s time window, ahead of the server clock or sent long after it ended is shown to you but is not counted.</li>
        <li>One scored run a day. After it, you can practice the same course as often as you like. Practice is never recorded and earns nothing.</li>
        <li>Finishing a counted run earns 10 Points. This amount is set by HeyMey; the game screen always shows the current amount. Nothing else is paid, and it is never Sparks or money.</li>
        <li>Scores show only to your mates and squad mates who have also switched the friends board on. It is off until you turn it on. There is no public leaderboard.</li>
        <li>Top of your friends board for the day earns a flame trail for Mey the next day. It is a look only and changes no score or prize.</li>
        <li>A run sent faster than a person could play, or long after the clock ended, still shows your answers but is not counted.</li>
      </ul>

      <h2>When games are open</h2>
      <p>Games sleep from 12 AM to 5 AM India time. Study stays open all day.</p>

      <h2>More</h2>
      <p>
        See also our <a className="st-link" href="/terms">Terms</a>,{" "}
        <a className="st-link" href="/privacy">Privacy policy</a>,{" "}
        <a className="st-link" href="/community-guidelines">Community guidelines</a>,{" "}
        <a className="st-link" href="/refunds">Refunds</a> and <a className="st-link" href="/contact">Contact</a>.
      </p>

      <DraftNotice />
    </StallShell>
  );
}
