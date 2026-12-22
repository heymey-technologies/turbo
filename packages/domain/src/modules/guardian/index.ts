/**
 * Public API of the `guardian` module (plan v2 Phase 7): verifiable parental consent for under-18 accounts (DPDP).
 * Export use cases and types only.
 */
import type { PrismaClient } from "@heymey/db";
import type { Actor } from "../../shared/ports.js";
import * as svc from "./application/guardian-service.js";
import { nodeGuardianCrypto } from "./infrastructure/crypto.js";
import { PrismaGuardianStore } from "./infrastructure/prisma-guardian-store.js";

export const GuardianModule = { name: "guardian" } as const;

export type {
  ChildProgressPort,
  GuardianAuthPort,
  GuardianCrypto,
  GuardianDeps,
  GuardianMailer,
  GuardianStore,
  LinkRow,
  RequestRow,
} from "./application/guardian-service.js";
export { GUARDIAN_NOTICE } from "./domain/notice.js";
export { GUARDIAN_POLICY, composeGuardianEmail, formatApprovalCode, parseApprovalCode } from "./domain/rules.js";
export { nodeGuardianCrypto } from "./infrastructure/crypto.js";

/** What auth needs while signing a minor in: check the pairing, then make the new account restricted. */
export interface GuardianGrants {
  assertRedeemable(g: { requestId: string; secret: string; childEmail: string }): Promise<{ dateOfBirth: string }>;
  redeem(g: { requestId: string; secret: string; childUserId: string }): Promise<void>;
}

export interface GuardianApi extends GuardianGrants {
  notice(): ReturnType<typeof svc.notice>;
  createRequest(i: { dateOfBirth: string; guardianEmail: string }): ReturnType<typeof svc.createRequest>;
  requestStatus(rawPairing: string): ReturnType<typeof svc.requestStatus>;
  approve(guardianId: string, b: { code: string; noticeVersion: string; confirmAdultGuardian: boolean }): ReturnType<typeof svc.approve>;
  decline(guardianId: string, code: string): ReturnType<typeof svc.decline>;
  listChildren(guardianId: string): ReturnType<typeof svc.listChildren>;
  childSummary(guardianId: string, childId: string): ReturnType<typeof svc.childSummary>;
  pause(guardianId: string, childId: string): ReturnType<typeof svc.pause>;
  resume(guardianId: string, childId: string): ReturnType<typeof svc.resume>;
  deleteChild(guardianId: string, childId: string, code: string): ReturnType<typeof svc.deleteChild>;
  myGuardian(childId: string): ReturnType<typeof svc.myGuardian>;
  deskLink(childId: string): ReturnType<typeof svc.deskLink>;
  deskRevoke(actor: Actor, childId: string, reason: string): ReturnType<typeof svc.deskRevoke>;
  /** `guardian.expire` job: erase pending requests older than 7 days. */
  sweepExpired(): Promise<number>;
}

export type GuardianModuleDeps = Omit<svc.GuardianDeps, "store" | "crypto"> & {
  store?: svc.GuardianStore;
  prisma?: PrismaClient;
  crypto?: svc.GuardianCrypto;
  pepper?: string;
};

export function createGuardianModule(deps: GuardianModuleDeps): GuardianApi {
  const store = deps.store ?? (deps.prisma ? new PrismaGuardianStore(deps.prisma) : undefined);
  const crypto = deps.crypto ?? (deps.pepper ? nodeGuardianCrypto(deps.pepper) : undefined);
  if (!store || !crypto) throw new Error("createGuardianModule: pass prisma (or store) and pepper (or crypto)");
  const d: svc.GuardianDeps = { ...deps, store, crypto };
  return {
    notice: () => svc.notice(),
    createRequest: (i) => svc.createRequest(d, i),
    requestStatus: (p) => svc.requestStatus(d, p),
    assertRedeemable: (g) => svc.assertRedeemable(d, g),
    redeem: (g) => svc.redeem(d, g),
    approve: (g, b) => svc.approve(d, g, b),
    decline: (g, c) => svc.decline(d, g, c),
    listChildren: (g) => svc.listChildren(d, g),
    childSummary: (g, c) => svc.childSummary(d, g, c),
    pause: (g, c) => svc.pause(d, g, c),
    resume: (g, c) => svc.resume(d, g, c),
    deleteChild: (g, c, code) => svc.deleteChild(d, g, c, code),
    myGuardian: (c) => svc.myGuardian(d, c),
    deskLink: (c) => svc.deskLink(d, c),
    deskRevoke: (a, c, r) => svc.deskRevoke(d, a, c, r),
    sweepExpired: () => svc.sweepExpired(d),
  };
}

/**
 * Just the two calls auth needs (no mailer, no progress, no step-up), so the auth module can be built without the
 * rest of the guardian module and without a dependency cycle at the composition root.
 */
export function createGuardianGrants(deps: {
  prisma: PrismaClient;
  pepper: string;
  clock: svc.GuardianDeps["clock"];
  users: svc.GuardianDeps["users"];
  audit: svc.GuardianDeps["audit"];
}): GuardianGrants {
  const unused = () => {
    throw new Error("createGuardianGrants: this port is not available here");
  };
  const d: svc.GuardianDeps = {
    store: new PrismaGuardianStore(deps.prisma),
    crypto: nodeGuardianCrypto(deps.pepper),
    clock: deps.clock,
    users: deps.users,
    audit: deps.audit,
    mailer: { send: unused },
    auth: { confirmStepUp: unused, revokeSessions: unused },
    progress: { progress: unused },
    rateLimiter: { hit: unused },
  };
  return { assertRedeemable: (g) => svc.assertRedeemable(d, g), redeem: (g) => svc.redeem(d, g) };
}
