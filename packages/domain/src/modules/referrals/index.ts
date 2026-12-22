/**
 * Public API of the `referrals` module (plan v2 Phase 4). Export use cases and types only.
 */
import type { PrismaClient } from "@heymey/db";
import { codeDefaults, type SettingsPort } from "../../shared/index.js";
import * as svc from "./application/referrals-service.js";
import { PrismaReferralStore } from "./infrastructure/prisma-referral-store.js";

export const ReferralsModule = { name: "referrals" } as const;

export type {
  ReferralRow,
  ReferralStore,
  ReferralsDeps,
  ReferralPeoplePort,
  ReferralActivityPort,
  ReferralRewardsPort,
} from "./application/referrals-service.js";
export { REFERRAL_RULES, CODE_ALPHABET, generateInviteCode } from "./application/referrals-service.js";

export interface ReferralsApi {
  mine(userId: string): ReturnType<typeof svc.mine>;
  claim(userId: string, code: string): ReturnType<typeof svc.claim>;
  sweep(opts: { after?: string | null; limit: number }): ReturnType<typeof svc.sweep>;
  /** Friends this person invited who have qualified. Read-only: no code is created and nobody is paid. */
  qualifiedCount(userId: string): Promise<number>;
}

export function createReferralsModule(
  deps: ({ prisma: PrismaClient } | { store: svc.ReferralStore }) &
    Omit<svc.ReferralsDeps, "store" | "randomCode" | "settings"> & { randomCode?: () => string; settings?: SettingsPort },
): ReferralsApi {
  const d: svc.ReferralsDeps = {
    store: "prisma" in deps ? new PrismaReferralStore(deps.prisma) : deps.store,
    clock: deps.clock,
    people: deps.people,
    activity: deps.activity,
    rewards: deps.rewards,
    randomCode: deps.randomCode ?? svc.generateInviteCode,
    settings: deps.settings ?? codeDefaults,
  };
  return {
    mine: (u) => svc.mine(d, u),
    claim: (u, c) => svc.claim(d, u, c),
    sweep: (o) => svc.sweep(d, o),
    qualifiedCount: async (u) => (await d.store.byReferrer(u)).filter((r) => r.qualifiedAt !== null).length,
  };
}
