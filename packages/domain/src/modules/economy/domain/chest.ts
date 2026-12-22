/**
 * The daily chest (plan v2 section 5, Premium feel). Pure rules, no I/O.
 *
 * One chest per IST day, opened after a check-in or a finished study task. The server draws the prize from the
 * published odds table. Prizes are Points only: never Sparks, never XP (XP comes from learning, FW-025), never
 * anything worth money. The odds the API shows are exactly the table the draw uses.
 */

export interface ChestPrizeRow {
  points: number;
  weight: number;
}

/** Largest single chest prize. Keeps a bad setting from minting large Points amounts. */
export const CHEST_MAX_POINTS = 100;

export const DEFAULT_CHEST_ODDS: readonly ChestPrizeRow[] = [
  { points: 5, weight: 50 },
  { points: 10, weight: 30 },
  { points: 20, weight: 15 },
  { points: 50, weight: 5 },
];

/** The Points ledger reason for chest prizes (an allowed "game:" reason under the firewall). */
export const CHEST_POINTS_GAME = "daily_chest";

export const chestKey = (userId: string, day: string) => `game:${CHEST_POINTS_GAME}:${userId}:${day}`;

/**
 * Parse the `chest.odds` setting. Anything unexpected (bad JSON, other fields, a prize over CHEST_MAX_POINTS, a zero
 * weight) falls back to the default table, so a typo in Desk can never create a large or non-Points prize.
 */
export function parseChestOdds(raw: string): readonly ChestPrizeRow[] {
  try {
    const v: unknown = JSON.parse(raw);
    if (!Array.isArray(v) || v.length === 0 || v.length > 10) return DEFAULT_CHEST_ODDS;
    const rows: ChestPrizeRow[] = [];
    for (const r of v) {
      if (typeof r !== "object" || r === null) return DEFAULT_CHEST_ODDS;
      const keys = Object.keys(r).sort().join(",");
      if (keys !== "points,weight") return DEFAULT_CHEST_ODDS;
      const { points, weight } = r as Record<string, unknown>;
      if (!Number.isInteger(points) || !Number.isInteger(weight)) return DEFAULT_CHEST_ODDS;
      if ((points as number) < 1 || (points as number) > CHEST_MAX_POINTS || (weight as number) < 1 || (weight as number) > 10_000) return DEFAULT_CHEST_ODDS;
      rows.push({ points: points as number, weight: weight as number });
    }
    return rows;
  } catch {
    return DEFAULT_CHEST_ODDS;
  }
}

/** The public odds list: each prize with its chance in percent, one decimal. */
export function chestOddsPublic(rows: readonly ChestPrizeRow[]): { points: number; chancePercent: number }[] {
  const total = rows.reduce((s, r) => s + r.weight, 0);
  return rows.map((r) => ({ points: r.points, chancePercent: Math.round((r.weight / total) * 1000) / 10 }));
}

/** Pick a prize. `roll` is a uniform integer in [0, total weight) from a CSPRNG. */
export function drawChest(rows: readonly ChestPrizeRow[], roll: number): ChestPrizeRow {
  let acc = 0;
  for (const r of rows) {
    acc += r.weight;
    if (roll < acc) return r;
  }
  const last = rows.at(-1);
  if (!last) throw new Error("drawChest: no prizes");
  return last;
}

export const chestTotalWeight = (rows: readonly ChestPrizeRow[]) => rows.reduce((s, r) => s + r.weight, 0);
