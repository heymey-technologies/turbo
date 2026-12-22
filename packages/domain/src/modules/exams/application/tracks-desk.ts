import { DomainError } from "../../../shared/errors.js";
import type { Actor } from "../../../shared/index.js";

/**
 * Desk Tracks (plan v2 Phase 3): Ops reviews every exam in the catalogue. A human checks the exam against its
 * official notification, fills the pattern and the notification link, and marks it verified. Publishing hides or
 * shows the exam in the app's picker; "full course" says lessons, papers and mocks are ready.
 */
export interface TrackRow {
  code: string;
  name: string;
  category: string;
  audience: string;
  conductingBody: string;
  officialUrl: string;
  notificationUrl: string | null;
  status: string;
  fullPrep: boolean;
  patternMode: string;
  patternQuestions: number | null;
  patternMinutes: number | null;
  negativeMarking: boolean;
  verifiedAt: Date | null;
  sortOrder: number;
}

export interface TrackPatch {
  status?: "published" | "draft";
  fullPrep?: boolean;
  patternMode?: "omr" | "cbt";
  patternQuestions?: number | null;
  patternMinutes?: number | null;
  negativeMarking?: boolean;
  notificationUrl?: string | null;
  verified?: boolean;
}

export interface TracksDeskStore {
  all(): Promise<TrackRow[]>;
  get(code: string): Promise<TrackRow | null>;
  update(code: string, data: Omit<TrackPatch, "verified"> & { verifiedBy?: string | null; verifiedAt?: Date | null; lastCheckedAt?: Date }): Promise<TrackRow>;
}

export interface TracksDeskDeps {
  store: TracksDeskStore;
  audit: { record(e: { actor: Actor; action: string; target: string; before?: unknown; after?: unknown }): Promise<void> };
  now: () => Date;
}

const view = (r: TrackRow) => ({ ...r, verifiedAt: r.verifiedAt ? r.verifiedAt.toISOString() : null });

export async function listTracks(d: TracksDeskDeps) {
  const rows = await d.store.all();
  return {
    items: rows.map(view),
    counts: {
      total: rows.length,
      published: rows.filter((r) => r.status === "published").length,
      verified: rows.filter((r) => r.verifiedAt).length,
      fullCourse: rows.filter((r) => r.fullPrep).length,
    },
  };
}

export async function updateTrack(d: TracksDeskDeps, actor: Actor, code: string, patch: TrackPatch) {
  const before = await d.store.get(code);
  if (!before) throw new DomainError("EXAM_NOT_FOUND", { code });
  if (patch.notificationUrl && !/^https:\/\//.test(patch.notificationUrl)) {
    throw new DomainError("VALIDATION_FAILED", { field: "notificationUrl" });
  }
  const { verified, ...rest } = patch;
  const now = d.now();
  const data = {
    ...rest,
    ...(verified === true ? { verifiedBy: actor.userId, verifiedAt: now, lastCheckedAt: now } : {}),
    ...(verified === false ? { verifiedBy: null, verifiedAt: null } : {}),
  };
  const after = await d.store.update(code, data);
  await d.audit.record({ actor, action: "exams.track_updated", target: `exam:${code}`, before: view(before), after: view(after) });
  return view(after);
}
