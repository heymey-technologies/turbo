import type { ChestState, z } from "@heymey/contracts";
import { DomainError } from "../../../shared/errors.js";
import { istDayKey } from "../../../shared/index.js";
import { assertGameReward, assertPointsReason } from "../domain/firewall.js";
import {
  CHEST_POINTS_GAME,
  DEFAULT_CHEST_ODDS,
  chestKey,
  chestOddsPublic,
  chestTotalWeight,
  drawChest,
  parseChestOdds,
} from "../domain/chest.js";
import type { ProgressionDeps } from "./progression.js";

type State = z.infer<typeof ChestState>;

async function odds(d: ProgressionDeps) {
  return parseChestOdds(await d.settings.text("chest.odds", JSON.stringify(DEFAULT_CHEST_ODDS)));
}

async function unlocked(d: ProgressionDeps, userId: string, day: string): Promise<boolean> {
  const [checkedIn, studied] = await Promise.all([d.repo.hasCheckedIn(userId, day), d.repo.studiedOn(userId, day)]);
  return checkedIn || studied;
}

/** Today's chest: ready, opened (with the prize) or locked until a check-in or study task. */
export async function getChest(d: ProgressionDeps, userId: string): Promise<State> {
  const day = istDayKey(d.clock.now());
  const rows = await odds(d);
  const won = await d.repo.pointsByKey(chestKey(userId, day));
  const status = won !== null ? "opened" : (await unlocked(d, userId, day)) ? "ready" : "study_first";
  return { day, status, rewardPoints: won, odds: chestOddsPublic(rows) };
}

/**
 * Open today's chest. Idempotent per IST day: a second call returns the first prize. The prize is drawn on the
 * server with a CSPRNG roll from the same table the odds list shows, and is always Points.
 */
export async function openChest(d: ProgressionDeps, userId: string): Promise<State> {
  const at = d.clock.now();
  const day = istDayKey(at);
  const rows = await odds(d);
  const key = chestKey(userId, day);
  const before = await d.repo.pointsByKey(key);
  if (before !== null) return { day, status: "opened", rewardPoints: before, odds: chestOddsPublic(rows) };
  if (!(await unlocked(d, userId, day))) throw new DomainError("CHEST_LOCKED", { day });
  const prize = drawChest(rows, d.randomInt(chestTotalWeight(rows)));
  assertGameReward({ kind: "currency", currency: "POINTS", amount: prize.points });
  const reason = `game:${CHEST_POINTS_GAME}`;
  assertPointsReason(reason);
  await d.repo.awardPoints({ userId, delta: prize.points, reason, key, at });
  // A racing second request may have won the insert: report what is stored.
  const stored = (await d.repo.pointsByKey(key)) ?? prize.points;
  return { day, status: "opened", rewardPoints: stored, odds: chestOddsPublic(rows) };
}
