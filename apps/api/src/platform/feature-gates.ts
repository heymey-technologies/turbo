/**
 * Routes a Desk flag or emergency switch can close. The platform guard asks the flag reader before the handler runs, so a
 * flip in Desk takes effect on the next request (the reader caches for 15 seconds per instance). Only routes that exist
 * today are listed; flags for features that are not built yet are shown in Desk as "not read yet".
 */
export interface FeatureGate {
  /** Flag key, or switch name (no dot). */
  key: string;
  /** "on" closes the route while the key is on (an emergency switch); "off" closes it while the key is off (a flag). */
  closedWhen: "on" | "off";
  /** What the learner is told it is. */
  feature: string;
  matches(method: string, path: string): boolean;
}

const starts = (prefix: string, except: string[] = []) => (_m: string, p: string) => p.startsWith(prefix) && !except.includes(p);
const exact = (...paths: string[]) => (_m: string, p: string) => paths.includes(p);

export const FEATURE_GATES: readonly FeatureGate[] = [
  { key: "pause_games", closedWhen: "on", feature: "Games", matches: starts("/v1/games/", ["/v1/games/rules"]) },
  { key: "expo.challenge", closedWhen: "off", feature: "The Expo Challenge", matches: exact("/v1/expo/challenge", "/v1/expo/challenge/{challengeId}/submit") },
  {
    key: "squads.chat",
    closedWhen: "off",
    feature: "Squad chat",
    matches: (m, p) => p === "/v1/squads/chats" || (p === "/v1/squads/{squadId}/messages" && ["GET", "POST"].includes(m.toUpperCase())),
  },
];

export function gatesFor(method: string, path: string): FeatureGate[] {
  return FEATURE_GATES.filter((g) => g.matches(method, path));
}
