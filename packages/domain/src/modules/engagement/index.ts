/**
 * Public API of the `engagement` module. Learner engagement: notification planner and templates, personal profile
 * signals, next best action, milestones and surprise bonus. Export use cases and types only.
 * Facts from other modules come in through LearnerFactsReader; nudges leave through NudgeNotifier; Points go through
 * the economy firewall API (PointsAwarder). This module imports no other module.
 */
import { randomInt } from "node:crypto";
import type { PrismaClient } from "@heymey/db";
import { codeDefaults, type Clock, type SettingsPort } from "../../shared/index.js";
import * as svc from "./application/engagement-service.js";
import type { EngagementRepository, LearnerFactsReader, NudgeNotifier, PointsAwarder } from "./application/ports.js";
import { PrismaEngagementRepository } from "./infrastructure/prisma-engagement.js";

export const EngagementModule = { name: "engagement" } as const;

export { DEFAULT_TEMPLATES, pickNudge, type NudgeCategory, type NudgeTemplate, type NudgeTrigger, type PlannedNudge } from "./domain/nudges.js";
export { nextActions, type NextAction, type NextKind, type ProfileSignals } from "./domain/next.js";
export { buildProfile, MIN_EVENTS_FOR_HOUR, type ProfileFacts } from "./domain/profile.js";
export { DEFAULT_SURPRISE_ODDS, DISCOVERABLE_FEATURES, detectMilestones, rollSurprise, type MilestoneFacts, type SurpriseOdds } from "./domain/rewards.js";
export { emptyLearnerState, type LearnerState } from "./domain/state.js";
export { ENGAGEMENT_SETTINGS, MILESTONE_POINTS } from "./application/engagement-service.js";
export type { EngagementProfileRow, EngagementRepository, LearnerFactsReader, MilestoneRow, NudgeNotifier, PointsAwarder } from "./application/ports.js";

export interface EngagementApi {
  planNudges(opts: { maxUsers: number }): ReturnType<typeof svc.planNudges>;
  refreshProfiles(opts: { maxUsers: number }): ReturnType<typeof svc.refreshProfiles>;
  next(userId: string): ReturnType<typeof svc.next>;
  checkMilestones(userId: string, minor: boolean): ReturnType<typeof svc.checkMilestones>;
  milestones(userId: string): ReturnType<typeof svc.listMilestones>;
  surpriseOdds(): ReturnType<typeof svc.publicOdds>;
  profile(userId: string): ReturnType<EngagementRepository["profile"]>;
  forgetUser(userId: string): Promise<number>;
}

export function createEngagementModule(
  deps: ({ prisma: PrismaClient } | { repository: EngagementRepository }) & {
    facts: LearnerFactsReader;
    notifier: NudgeNotifier;
    points: PointsAwarder;
    clock: Clock;
    settings?: SettingsPort;
    randomInt?: (maxExclusive: number) => number;
    trophyClose?: (userId: string) => Promise<{ title: string; remaining: number } | null>;
  },
): EngagementApi {
  const d: svc.EngagementDeps = {
    repo: "repository" in deps ? deps.repository : new PrismaEngagementRepository(deps.prisma),
    facts: deps.facts,
    notifier: deps.notifier,
    points: deps.points,
    clock: deps.clock,
    settings: deps.settings ?? codeDefaults,
    randomInt: deps.randomInt ?? ((max) => randomInt(max)),
    ...(deps.trophyClose ? { trophyClose: deps.trophyClose } : {}),
  };
  return {
    planNudges: (o) => svc.planNudges(d, o),
    refreshProfiles: (o) => svc.refreshProfiles(d, o),
    next: (u) => svc.next(d, u),
    checkMilestones: (u, m) => svc.checkMilestones(d, u, m),
    milestones: (u) => svc.listMilestones(d, u),
    surpriseOdds: () => svc.publicOdds(d),
    profile: (u) => d.repo.profile(u),
    forgetUser: (u) => d.repo.forgetUser(u),
  };
}
