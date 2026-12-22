/**
 * Public API of the `institutions` module (plan v2 Phase 8). Institutions, batches, invite codes, seat plans, seats
 * (learner consent) and consented progress. Export use cases and types only. Never export repositories or Prisma models.
 */
import type { PrismaClient } from "@heymey/db";
import { codeDefaults, type SettingsPort } from "../../shared/index.js";
import * as svc from "./application/institutions-service.js";
import { PrismaInstitutionsStore } from "./infrastructure/prisma-institutions-store.js";
import { weeklyProgress } from "./infrastructure/prisma-progress.js";

export const InstitutionsModule = { name: "institutions" } as const;

export type { SeatCheckout, InstitutionType, InstitutionStatus, Caller, InstitutionsDeps, InstitutionsStore, InstitutionRow, BatchRow, InviteRow, PlanRow, SeatRow, SeatEnd, WeeklyProgress } from "./application/institutions-service.js";
export { generateBatchCode, istWeek } from "./application/institutions-service.js";
export { NOTICE_VERSION, currentNotice } from "./domain/notice.js";

export interface InstitutionsApi {
  // Desk. Every call re-checks the caller against the institution on the server.
  list(c: svc.Caller): ReturnType<typeof svc.listInstitutions>;
  get(c: svc.Caller, id: string): ReturnType<typeof svc.getInstitution>;
  create(c: svc.Caller, input: Parameters<typeof svc.createInstitution>[2]): ReturnType<typeof svc.createInstitution>;
  update(c: svc.Caller, id: string, patch: Parameters<typeof svc.updateInstitution>[3]): ReturnType<typeof svc.updateInstitution>;
  createBatch(c: svc.Caller, institutionId: string, input: Parameters<typeof svc.createBatch>[3]): ReturnType<typeof svc.createBatch>;
  updateBatch(c: svc.Caller, institutionId: string, batchId: string, patch: Parameters<typeof svc.updateBatch>[4]): ReturnType<typeof svc.updateBatch>;
  rotateInvite(c: svc.Caller, institutionId: string, batchId: string, expiresInDays?: number): ReturnType<typeof svc.rotateInvite>;
  createSeatPlan(c: svc.Caller, institutionId: string, input: Parameters<typeof svc.createSeatPlan>[3]): ReturnType<typeof svc.createSeatPlan>;
  cancelSeatPlan(c: svc.Caller, institutionId: string, planId: string): ReturnType<typeof svc.cancelSeatPlan>;
  addAdmin(c: svc.Caller, institutionId: string, email: string): ReturnType<typeof svc.addInstitutionAdmin>;
  removeAdmin(c: svc.Caller, institutionId: string, userId: string): ReturnType<typeof svc.removeInstitutionAdmin>;
  removeSeat(c: svc.Caller, institutionId: string, seatId: string): ReturnType<typeof svc.removeSeat>;
  progress(c: svc.Caller, institutionId: string, batchId: string): ReturnType<typeof svc.batchProgress>;
  exportProgress(c: svc.Caller, institutionId: string, batchId: string): ReturnType<typeof svc.exportBatchProgress>;
  // Learner
  preview(userId: string, code: string): ReturnType<typeof svc.previewCode>;
  join(userId: string, input: Parameters<typeof svc.join>[2]): ReturnType<typeof svc.join>;
  mine(userId: string): ReturnType<typeof svc.myInstitute>;
  leave(userId: string): ReturnType<typeof svc.leave>;
  /** Online purchase of a seat plan through Razorpay (INSTITUTION_ADMIN of this institution, or ADMIN). */
  checkoutSeatPlan(c: svc.Caller, institutionId: string, input: { seats: number; months: number }): ReturnType<typeof svc.checkoutSeatPlan>;
  /** Billing hooks for seat-plan orders (registered with billing.setSeatPlanHooks by the composition root). */
  activatePaidPlan(orderId: string): ReturnType<typeof svc.activatePaidPlan>;
  refundPaidPlan(orderId: string): Promise<void>;
  /** Account deletion hook: ends the seat and its Pro. */
  eraseLearner(userId: string): Promise<void>;
  /** Job: end seats whose plan ended or was cancelled. */
  sweep(opts: { limit: number }): ReturnType<typeof svc.sweep>;
}

export function createInstitutionsModule(
  deps: ({ prisma: PrismaClient } | { store: svc.InstitutionsStore }) &
    Omit<svc.InstitutionsDeps, "store" | "settings" | "randomCode" | "progress"> & { settings?: SettingsPort; randomCode?: () => string; progress?: svc.InstitutionsDeps["progress"] },
): InstitutionsApi {
  const prisma = "prisma" in deps ? deps.prisma : null;
  const d: svc.InstitutionsDeps = {
    store: "prisma" in deps ? new PrismaInstitutionsStore(deps.prisma) : deps.store,
    billing: deps.billing,
    people: deps.people,
    roles: deps.roles,
    tracks: deps.tracks,
    progress: deps.progress ?? { weekly: (ids, from, to) => (prisma ? weeklyProgress(prisma, ids, from, to) : Promise.resolve(new Map())) },
    audit: deps.audit,
    settings: deps.settings ?? codeDefaults,
    clock: deps.clock,
    randomCode: deps.randomCode ?? svc.generateBatchCode,
  };
  return {
    list: (c) => svc.listInstitutions(d, c),
    get: (c, id) => svc.getInstitution(d, c, id),
    create: (c, i) => svc.createInstitution(d, c, i),
    update: (c, id, p) => svc.updateInstitution(d, c, id, p),
    createBatch: (c, i, b) => svc.createBatch(d, c, i, b),
    updateBatch: (c, i, b, p) => svc.updateBatch(d, c, i, b, p),
    rotateInvite: (c, i, b, days) => svc.rotateInvite(d, c, i, b, days),
    createSeatPlan: (c, i, p) => svc.createSeatPlan(d, c, i, p),
    cancelSeatPlan: (c, i, p) => svc.cancelSeatPlan(d, c, i, p),
    addAdmin: (c, i, e) => svc.addInstitutionAdmin(d, c, i, e),
    removeAdmin: (c, i, u) => svc.removeInstitutionAdmin(d, c, i, u),
    removeSeat: (c, i, s) => svc.removeSeat(d, c, i, s),
    progress: (c, i, b) => svc.batchProgress(d, c, i, b),
    exportProgress: (c, i, b) => svc.exportBatchProgress(d, c, i, b),
    preview: (u, code) => svc.previewCode(d, u, code),
    join: (u, i) => svc.join(d, u, i),
    mine: (u) => svc.myInstitute(d, u),
    leave: (u) => svc.leave(d, u),
    checkoutSeatPlan: (c, i, input) => svc.checkoutSeatPlan(d, c, i, input),
    activatePaidPlan: (o) => svc.activatePaidPlan(d, o),
    refundPaidPlan: (o) => svc.refundPaidPlan(d, o),
    eraseLearner: (u) => svc.eraseLearner(d, u),
    sweep: (o) => svc.sweep(d, o),
  };
}

// ---- r22 institution onboarding: invitations by email, set-up link, status.
import { DomainError } from "../../shared/index.js";
import type { Actor } from "../../shared/index.js";
import * as invites from "./application/invites.js";
import { PrismaInviteStore } from "./infrastructure/prisma-invites.js";
export type { InviteRole } from "./domain/invite-email.js";
export { composeInviteEmail } from "./domain/invite-email.js";
export type { InviteRow as InstitutionInviteRow, InviteStatus, OnboardingStatus } from "./application/invites.js";
export { onboardingStatus } from "./application/invites.js";

export interface InstitutionOnboardingApi {
  /** ADMIN, or an administrator of this institution inviting a mentor. */
  invite(c: svc.Caller, institutionId: string, input: { email: string; contactName?: string | null | undefined; role: "INSTITUTION_ADMIN" | "MENTOR" }): ReturnType<typeof invites.inviteToInstitution>;
  resend(c: svc.Caller, institutionId: string, inviteId: string): ReturnType<typeof invites.resendInvite>;
  revoke(c: svc.Caller, institutionId: string, inviteId: string): ReturnType<typeof invites.revokeInvite>;
  /** Invites with the institution's onboarding status (invited, accepted, active). */
  status(c: svc.Caller, institutionId: string): Promise<{ status: invites.OnboardingStatus; invites: invites.InviteRow[] }>;
  /** Public: what the set-up page shows before sign-in. */
  preview(token: string): ReturnType<typeof invites.previewInvite>;
  /** The signed-in invitee accepts. */
  accept(user: { userId: string; email: string | null }, token: string): ReturnType<typeof invites.acceptInvite>;
}

export function createInstitutionOnboarding(deps: {
  prisma: PrismaClient;
  store?: svc.InstitutionsStore;
  mailer: invites.InviteDeps["mailer"];
  /** Gives the account the role (and, for an administrator, the institution link). */
  roles: { grantInstitutionAdmin(actor: Actor, userId: string): Promise<void>; grantMentor(actor: Actor, userId: string, institutionId: string): Promise<void> };
  audit: invites.InviteDeps["audit"];
  clock: { now(): Date };
  deskOrigin: string;
}): InstitutionOnboardingApi {
  const store = new PrismaInviteStore(deps.prisma);
  const inst = deps.store ?? new PrismaInstitutionsStore(deps.prisma);
  const d: invites.InviteDeps = {
    store,
    institution: async (id) => {
      const i = await inst.institution(id);
      return i ? { id: i.id, name: i.name, status: i.status } : null;
    },
    mailer: deps.mailer,
    provision: async ({ role, institutionId, userId, actor }) => {
      if (role === "INSTITUTION_ADMIN") {
        await inst.addAdmin(institutionId, userId, userId, deps.clock.now());
        await deps.roles.grantInstitutionAdmin(actor, userId);
      } else {
        await deps.roles.grantMentor(actor, userId, institutionId);
      }
    },
    audit: deps.audit,
    now: () => deps.clock.now(),
    deskOrigin: deps.deskOrigin,
  };
  const actorOf = (c: svc.Caller): Actor => ({ userId: c.userId, role: c.roles.includes("ADMIN") ? "ADMIN" : "INSTITUTION_ADMIN", ...(c.ip ? { ip: c.ip } : {}), ...(c.requestId ? { requestId: c.requestId } : {}), ...(c.userAgent ? { userAgent: c.userAgent } : {}) });
  /** ADMIN may do anything; an institution's own administrator may manage invites for that institution only. */
  const allow = async (c: svc.Caller, institutionId: string, role?: "INSTITUTION_ADMIN" | "MENTOR") => {
    if (c.roles.includes("ADMIN")) return;
    if (!c.roles.includes("INSTITUTION_ADMIN") || !(await inst.isAdminOf(c.userId, institutionId))) throw new DomainError("FORBIDDEN");
    if (role === "INSTITUTION_ADMIN") throw new DomainError("FORBIDDEN");
  };
  return {
    invite: async (c, id, input) => {
      await allow(c, id, input.role);
      return invites.inviteToInstitution(d, actorOf(c), id, input);
    },
    resend: async (c, id, inviteId) => {
      await allow(c, id);
      return invites.resendInvite(d, actorOf(c), id, inviteId);
    },
    revoke: async (c, id, inviteId) => {
      await allow(c, id);
      return invites.revokeInvite(d, actorOf(c), id, inviteId);
    },
    status: async (c, id) => {
      await allow(c, id);
      const [list, plans, batches] = await Promise.all([store.listFor(id), inst.plans(id), inst.batches(id)]);
      const now = deps.clock.now();
      const status = invites.onboardingStatus({
        invites: list,
        hasLiveSeatPlan: plans.some((p) => p.status === "active" && p.startsAt <= now && p.endsAt > now),
        batchCount: batches.filter((b) => !b.archivedAt).length,
      });
      return { status, invites: list };
    },
    preview: (token) => invites.previewInvite(d, token),
    accept: (user, token) => invites.acceptInvite(d, user, token),
  };
}
