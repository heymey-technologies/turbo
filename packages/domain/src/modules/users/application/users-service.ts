import type { ConsentChoicesBody, ConsentNotice, ConsentState, Me, z } from "@heymey/contracts";
import { istDayKey, type Clock } from "../../../shared/clock.js";
import { DomainError } from "../../../shared/errors.js";
import type { Actor } from "../../../shared/ports.js";
import type { AuditApi } from "../../audit/index.js";
import {
  CONSENT_NOTICE,
  assertAdult,
  deletionScheduledFor,
  erasedEmail,
  erasureCutoff,
  eighteenthBirthday,
  isMinorOn,
  MINOR_BLOCKED_CONSENTS,
  staleGuestCutoff,
  validateConsentChoices,
} from "../domain/rules.js";
import type { ConsentRepository, Purpose, ErasureHooks, Profile, RolesReader, SettingsPatch, UserRecord, UserRepository } from "./ports.js";

export type MeView = z.infer<typeof Me>;
export type ConsentStateView = z.infer<typeof ConsentState>;

export interface UsersDeps {
  users: UserRepository;
  consents: ConsentRepository;
  roles: RolesReader;
  audit: AuditApi;
  clock: Clock;
  /** Avatar catalogue check, supplied by the composition root (economy owns the catalogue). Absent in unit tests that do not need it. */
  avatars?: { canUse(userId: string, key: string): Promise<boolean> };
}

const SYSTEM: Actor = { userId: null, role: "SYSTEM" };

async function load(deps: UsersDeps, userId: string): Promise<UserRecord> {
  const user = await deps.users.findById(userId);
  if (!user || user.deletedAt) throw new DomainError("NOT_FOUND");
  return user;
}

export async function getMe(deps: UsersDeps, userId: string): Promise<MeView> {
  const user = await load(deps, userId);
  const [profile, roles] = await Promise.all([deps.users.getProfile(userId), deps.roles.rolesOf(userId)]);
  return {
    id: user.id,
    email: user.email,
    isGuest: user.isGuest,
    nickname: user.nickname,
    avatarId: user.avatarId,
    avatarKey: user.avatarKey ?? null,
    district: user.district,
    calmMode: user.calmMode,
    liteMode: user.liteMode,
    hideFromLeaderboards: user.hideFromLeaderboards || isMinorOn(user.minorUntil, istDayKey(deps.clock.now())),
    isMinor: isMinorOn(user.minorUntil, istDayKey(deps.clock.now())),
    profile,
    roles,
    deletionScheduledFor: user.deletionRequestedAt ? deletionScheduledFor(user.deletionRequestedAt).toISOString() : null,
    createdAt: user.createdAt.toISOString(),
  };
}

export async function updateMe(deps: UsersDeps, userId: string, patch: SettingsPatch): Promise<MeView> {
  const user = await load(deps, userId);
  const clean: SettingsPatch = {};
  for (const k of ["nickname", "avatarId", "avatarKey", "district", "calmMode", "liteMode", "hideFromLeaderboards"] as const) {
    if (patch[k] !== undefined) (clean as Record<string, unknown>)[k] = patch[k];
  }
  if (clean.avatarKey !== undefined && deps.avatars && !(await deps.avatars.canUse(userId, clean.avatarKey))) {
    throw new DomainError("VALIDATION_FAILED", { field: "avatarKey", reason: "unknown or not unlocked" });
  }
  // A minor is never on a public leaderboard: the setting cannot be turned off (plan v2 section 3).
  if (clean.hideFromLeaderboards === false && isMinorOn(user.minorUntil, istDayKey(deps.clock.now()))) {
    throw new DomainError("MINOR_RESTRICTED", { reason: "leaderboards" });
  }
  if (Object.keys(clean).length) await deps.users.update(userId, clean);
  return getMe(deps, userId);
}

/** §17.1 step 1-2: answers saved after sign-in; 18+ on today's IST date or UNDER_18 and nothing is stored. */
export async function putProfile(deps: UsersDeps, userId: string, profile: Profile): Promise<MeView> {
  const user = await load(deps, userId);
  const today = istDayKey(deps.clock.now());
  if (isMinorOn(user.minorUntil, today)) {
    // An approved minor must give the date of birth the guardian approved (the 18th birthday is already fixed).
    if (eighteenthBirthday(profile.dateOfBirth) !== user.minorUntil) {
      throw new DomainError("VALIDATION_FAILED", { field: "dateOfBirth", reason: "does not match the approved age" });
    }
  } else {
    assertAdult(profile.dateOfBirth, today);
  }
  await deps.users.saveProfile(userId, { ...profile, specialCategories: profile.specialCategories ?? [] });
  return getMe(deps, userId);
}

export function consentNotice(): z.infer<typeof ConsentNotice> {
  return CONSENT_NOTICE;
}

/**
 * r23: consent to first-party product analytics. Kept apart from the onboarding consent list (getConsents leaves it out)
 * so apps that do not know this purpose are unaffected. PROVISIONAL wording, the founder approves the text.
 */
export const ANALYTICS_CONSENT = {
  purpose: "product_analytics",
  noticeVersion: "2026-12-01.analytics-1",
  title: "Share how you use the app",
  description:
    "Counts of what you open and finish in HeyMey (for example, a lesson finished) help us see what works. No name, email or what you type is included. Kept 30 days. Off unless you turn it on, and you can turn it off any time.",
} as const;

export async function getConsents(deps: UsersDeps, userId: string): Promise<ConsentStateView> {
  const rows = (await deps.consents.latest(userId)).filter((r) => (r.purpose as string) !== ANALYTICS_CONSENT.purpose);
  const newest = rows.reduce<(typeof rows)[number] | null>((a, r) => (!a || r.at > a.at ? r : a), null);
  return {
    noticeVersion: newest?.noticeVersion ?? null,
    choices: rows.map((r) => ({ purpose: r.purpose, granted: r.granted, at: r.at.toISOString() })),
  };
}

export async function recordConsents(
  deps: UsersDeps,
  userId: string,
  body: z.infer<typeof ConsentChoicesBody>,
): Promise<ConsentStateView> {
  const user = await load(deps, userId);
  const choices = validateConsentChoices(body);
  if (isMinorOn(user.minorUntil, istDayKey(deps.clock.now()))) {
    const blocked = choices.find((c) => c.granted && MINOR_BLOCKED_CONSENTS.includes(c.purpose));
    if (blocked) throw new DomainError("MINOR_RESTRICTED", { reason: "consent", purpose: blocked.purpose });
  }
  const at = deps.clock.now();
  await deps.consents.append(
    userId,
    choices.map((c) => ({ purpose: c.purpose, granted: c.granted, noticeVersion: body.noticeVersion, at })),
  );
  return getConsents(deps, userId);
}

export async function analyticsConsent(deps: UsersDeps, userId: string) {
  const row = (await deps.consents.latest(userId)).find((r) => (r.purpose as string) === ANALYTICS_CONSENT.purpose);
  const { title, description, noticeVersion } = ANALYTICS_CONSENT;
  return { granted: row?.granted ?? false, at: row?.at.toISOString() ?? null, noticeVersion, title, description };
}

/** Under-18 accounts can never turn analytics on (DPDP: no behavioural analytics for children). */
export async function setAnalyticsConsent(deps: UsersDeps, userId: string, granted: boolean) {
  const user = await load(deps, userId);
  if (granted && isMinorOn(user.minorUntil, istDayKey(deps.clock.now()))) throw new DomainError("MINOR_RESTRICTED", { reason: "consent", purpose: ANALYTICS_CONSENT.purpose });
  await deps.consents.append(userId, [{ purpose: ANALYTICS_CONSENT.purpose as Purpose, granted, noticeVersion: ANALYTICS_CONSENT.noticeVersion, at: deps.clock.now() }]);
  return analyticsConsent(deps, userId);
}

// ---------------------------------------------------------------- used by auth and guardian

/** Guardian module: mark an account as an approved minor (18th birthday) and/or paused. */
export function setMinorState(deps: UsersDeps, userId: string, state: { minorUntil?: string | null; pausedByGuardianAt?: Date | null }): Promise<void> {
  return deps.users.setMinorState(userId, state);
}

export async function findOrCreateByEmail(deps: UsersDeps, email: string): Promise<{ user: UserRecord; created: boolean }> {
  const existing = await deps.users.findByEmail(email);
  if (existing) return { user: existing, created: false };
  return deps.users.create(email);
}

/** Guest mode (D-2026-11-27): an account with no email. auth grants the role and the session. */
export function createGuest(deps: UsersDeps): Promise<UserRecord> {
  return deps.users.createGuest();
}

/** A guest signs in with an email nobody uses yet: the same account keeps all its progress. */
export async function attachEmailToGuest(deps: UsersDeps, userId: string, email: string): Promise<UserRecord> {
  const user = await deps.users.attachEmail(userId, email);
  if (!user) throw new DomainError("VALIDATION_FAILED", { field: "email", reason: "not a guest, or the email is taken" });
  await deps.audit.record({ actor: { userId, role: "ASPIRANT" }, action: "users.guest_upgraded", target: `user:${userId}` });
  return user;
}

/**
 * Cleanup (guest mode): guests inactive for 30+ days enter the normal deletion path already due, so the same
 * `eraseDueAccounts` run erases them. Returns a count only.
 */
export async function scheduleInactiveGuestErasure(deps: UsersDeps): Promise<number> {
  const now = deps.clock.now();
  return deps.users.requestDeletionForGuestsCreatedBefore(staleGuestCutoff(now), erasureCutoff(now));
}

/** §38.7: confirmed by OTP (auth). Keeps the first request date if asked again. */
export async function requestDeletion(deps: UsersDeps, userId: string, actor: Actor): Promise<Date> {
  const user = await load(deps, userId);
  if (user.deletionRequestedAt) return deletionScheduledFor(user.deletionRequestedAt);
  const now = deps.clock.now();
  await deps.users.setDeletionRequestedAt(userId, now);
  const scheduledFor = deletionScheduledFor(now);
  await deps.audit.record({
    actor,
    action: "users.deletion_requested",
    target: `user:${userId}`,
    after: { scheduledFor: scheduledFor.toISOString() },
  });
  return scheduledFor;
}

/** Signing in during the grace period cancels the deletion. Returns true if one was pending. */
export async function cancelDeletion(deps: UsersDeps, userId: string): Promise<boolean> {
  const user = await deps.users.findById(userId);
  if (!user?.deletionRequestedAt || user.deletedAt) return false;
  await deps.users.setDeletionRequestedAt(userId, null);
  await deps.audit.record({ actor: { userId, role: "ASPIRANT" }, action: "users.deletion_cancelled", target: `user:${userId}` });
  return true;
}

/** Daily job (`users.deletion`): erase accounts past the 7-day grace. Idempotent. Returns erased ids. */
export async function eraseDueAccounts(deps: UsersDeps, hooks: ErasureHooks = {}, batch = 500): Promise<string[]> {
  const now = deps.clock.now();
  const cutoff = erasureCutoff(now);
  const ids = await deps.users.dueForErasure(cutoff, batch);
  const erased: string[] = [];
  for (const id of ids) {
    const user = await deps.users.findById(id);
    if (!user || user.deletedAt) continue;
    // Signed in again since the list was read: the deletion is cancelled, so no clean-up step may touch this account.
    if (!user.deletionRequestedAt || user.deletionRequestedAt.getTime() > cutoff.getTime()) continue;
    // Every other module's copy of the person's data goes BEFORE the account is marked erased (SEC-M3a). An account
    // marked erased is never listed again, so a clean-up that failed afterwards would never be retried. If a step
    // fails here the account stays due and the next run tries again; the others in this batch carry on.
    try {
      await hooks.beforeErase?.({ id, email: user.email });
    } catch {
      await deps.audit.record({ actor: SYSTEM, action: "users.erase_failed", target: `user:${id}` });
      continue;
    }
    // Re-checked atomically: a user who signed in (cancelled) since dueForErasure is skipped (SEC-M3b).
    if (!(await deps.users.erase(id, erasedEmail(id), now, cutoff))) continue;
    await deps.audit.record({ actor: SYSTEM, action: "users.erased", target: `user:${id}` });
    erased.push(id);
  }
  return erased;
}
