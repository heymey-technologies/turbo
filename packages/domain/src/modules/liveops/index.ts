/**
 * Public API of the `liveops` module. Events, seasons schedule, feature flags, emergency switch, runtime settings.
 * Export use cases and types only. Never export repositories or Prisma models.
 */
import type { PrismaClient } from "@heymey/db";
import type { AuditApi } from "../audit/index.js";
import { DomainError, systemClock, type Actor, type Clock } from "../../shared/index.js";
import * as flags from "./application/flags.js";
import * as settings from "./application/settings.js";
import * as inbox from "./application/desk-inbox.js";
import { PrismaDeskInboxStore } from "./infrastructure/prisma-desk-inbox-store.js";
import { PrismaFlagStore } from "./infrastructure/prisma-flag-store.js";
import { PrismaSettingStore } from "./infrastructure/prisma-setting-store.js";

export const LiveopsModule = { name: "liveops" } as const;

export type { FlagRow, FlagStore, SwitchRow } from "./application/flags.js";
export { createFlagReader, FLAG_META, isLockedFlag, KNOWN_FLAGS, KNOWN_SWITCHES, SWITCH_META } from "./application/flags.js";
export type { NoticeRow, NoticeSignal, NoticeStore } from "./application/desk-inbox.js";
export { noticeSignals } from "./application/desk-inbox.js";
export type { DayCount, DayUser, GrowthKey, GrowthSeries, GrowthSources } from "./application/growth.js";
export { composeGrowth, growthWindow } from "./application/growth.js";
export type { GrowthCard, GrowthRange } from "./application/growth-insights.js";
export { GROWTH_RANGES, rangeOf } from "./application/growth-insights.js";
export { growthInsights } from "./infrastructure/prisma-growth-insights.js";
export type { AbuseRefusalRow, EmailCounterRow, EmailFailureRow, EmailLogRow, EmailOutcome, EmailProvider, EmailPurpose, EmailUsageInput, EmailUsageReport, OutcomeCounts, ProviderUsage, UsageLevel } from "./application/email-usage.js";
export { composeEmailUsage, EMAIL_OUTCOMES, EMAIL_PROVIDERS, EMAIL_PURPOSES, emailErrorCode, lastSevenDays, mailboxHash } from "./application/email-usage.js";
export type { SettingDef, SettingRow, SettingStore } from "./application/settings.js";
export { createSettingsReader, KNOWN_SETTINGS } from "./application/settings.js";

// ---- r22 seasonal challenges (Desk Challenges).
import * as challenges from "./application/challenges.js";
import { PrismaChallengeStore } from "./infrastructure/prisma-challenge-store.js";
export type { ChallengeInput, ChallengeRow, ChallengeStatus } from "./application/challenges.js";
export { challengeProblem, phaseOf, slugOf, toRunnerConfig } from "./application/challenges.js";

export interface ChallengesApi {
  list(): Promise<challenges.ChallengeRow[]>;
  get(id: string): Promise<challenges.ChallengeRow>;
  create(actor: Actor, input: challenges.ChallengeInput): Promise<challenges.ChallengeRow>;
  update(actor: Actor, id: string, patch: Partial<challenges.ChallengeInput>): Promise<challenges.ChallengeRow>;
  publish(actor: Actor, id: string): Promise<challenges.ChallengeRow>;
  archive(actor: Actor, id: string): Promise<challenges.ChallengeRow>;
  /** For practice: the challenge learners can take now, and any challenge by id, in the runner's shape. */
  runner: {
    active(now: Date): Promise<ReturnType<typeof challenges.toRunnerConfig> | null>;
    byId(id: string): Promise<ReturnType<typeof challenges.toRunnerConfig> | null>;
  };
}

export function createChallengesModule(deps: {
  prisma?: PrismaClient;
  store?: challenges.ChallengeStore;
  /** content: how many active questions a set holds. */
  questions: challenges.ChallengeQuestionCounts;
  audit: AuditApi;
  clock?: Clock;
}): ChallengesApi {
  const store = deps.store ?? new PrismaChallengeStore(deps.prisma as PrismaClient);
  const clock = deps.clock ?? systemClock;
  const d: challenges.ChallengeDeps = { store, questions: deps.questions, audit: deps.audit, now: () => clock.now() };
  return {
    list: () => store.list(),
    get: async (id) => {
      const r = await store.get(id);
      if (!r) throw new DomainError("CHALLENGE_NOT_FOUND");
      return r;
    },
    create: (a, i) => challenges.createChallenge(d, a, i),
    update: (a, id, p) => challenges.updateChallenge(d, a, id, p),
    publish: (a, id) => challenges.publishChallenge(d, a, id),
    archive: (a, id) => challenges.archiveChallenge(d, a, id),
    runner: {
      active: async (now) => {
        const r = await store.liveAt(now);
        return r ? challenges.toRunnerConfig(r) : null;
      },
      byId: async (id) => {
        const r = await store.get(id);
        return r ? challenges.toRunnerConfig(r) : null;
      },
    },
  };
}

export interface LiveopsApi {
  list(): ReturnType<typeof flags.listFlags>;
  setFlag(actor: Actor, key: string, enabled: boolean): Promise<{ key: string; enabled: boolean }>;
  setSwitch(actor: Actor, key: string, on: boolean, reason: string | null): Promise<{ key: string; on: boolean }>;
  settings(): ReturnType<typeof settings.listSettings>;
  setSetting(actor: Actor, key: string, value: unknown): ReturnType<typeof settings.setSetting>;
}

export function createLiveopsModule(
  deps: ({ prisma: PrismaClient } | { store: flags.FlagStore; settingsStore?: settings.SettingStore }) & {
    audit: AuditApi;
    clock?: Clock;
    /** Called after a setting changes, so this instance's reader drops its cache at once. */
    onSettingChange?: () => void;
    /** Called after a flag or switch changes, so this instance's flag reader drops its cache at once. */
    onFlagChange?: () => void;
  },
): LiveopsApi {
  const d: flags.FlagDeps = { store: "store" in deps ? deps.store : new PrismaFlagStore(deps.prisma), audit: deps.audit };
  const s: settings.SettingDeps = {
    store: "prisma" in deps ? new PrismaSettingStore(deps.prisma) : (deps.settingsStore ?? { all: async () => [], set: async () => {} }),
    audit: deps.audit,
    clock: deps.clock ?? systemClock,
    onChange: deps.onSettingChange,
  };
  return {
    list: () => flags.listFlags(d),
    setFlag: async (a, k, e) => {
      const r = await flags.setFlag(d, a, k, e);
      deps.onFlagChange?.();
      return r;
    },
    setSwitch: async (a, k, o, r) => {
      const res = await flags.setSwitch(d, a, k, o, r);
      deps.onFlagChange?.();
      return res;
    },
    settings: () => settings.listSettings(s),
    setSetting: (a, k, v) => settings.setSetting(s, a, k, v),
  };
}

/** The settings reader other modules get through the SettingsPort (shared), wired by the composition root. */
export function createSettingsReaderFor(deps: { prisma: PrismaClient; clock: Clock }) {
  return settings.createSettingsReader({ store: new PrismaSettingStore(deps.prisma), clock: deps.clock });
}

/** The flag and switch reader other layers use (the FlagReader port), wired by the composition root. */
export function createFlagReaderFor(deps: { prisma: PrismaClient; clock: Clock }) {
  return flags.createFlagReader({ store: new PrismaFlagStore(deps.prisma), clock: deps.clock });
}

// ---- Release 2.2: Desk notices and guided tours.
export interface DeskInboxApi {
  /** Writes today's notices from the queue counts the caller could read (idempotent; counts update in place). */
  refresh(signals: inbox.NoticeSignal[]): Promise<void>;
  list(userId: string, roles: string[], q: Parameters<typeof inbox.listNotices>[3]): ReturnType<typeof inbox.listNotices>;
  unread(userId: string, roles: string[]): Promise<number>;
  markRead(userId: string, roles: string[], target: { ids?: string[] | undefined; all?: boolean | undefined }): ReturnType<typeof inbox.markNoticesRead>;
  toursSeen(userId: string): Promise<string[]>;
  markTourSeen(userId: string, tour: string): Promise<string[]>;
}

export function createDeskInbox(deps: ({ prisma: PrismaClient } | { store: inbox.NoticeStore }) & { clock?: Clock }): DeskInboxApi {
  const d: inbox.InboxDeps = {
    store: "store" in deps ? deps.store : new PrismaDeskInboxStore(deps.prisma),
    clock: deps.clock ?? systemClock,
  };
  return {
    refresh: (signals) => inbox.refreshNotices(d, signals),
    list: (u, r, q) => inbox.listNotices(d, u, r, q),
    unread: (u, r) => inbox.unreadNotices(d, u, r),
    markRead: (u, r, t) => inbox.markNoticesRead(d, u, r, t),
    toursSeen: (u) => d.store.toursSeen(u),
    markTourSeen: async (u, t) => {
      await d.store.markTour(u, t, d.clock.now());
      return d.store.toursSeen(u);
    },
  };
}
