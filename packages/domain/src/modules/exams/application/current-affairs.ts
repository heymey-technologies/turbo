/**
 * Current affairs cards. Staff write each card in their own words from an official page; nothing is scraped or generated.
 * A card reaches learners only after a reviewer publishes it. Learners see the last 60 days for their exams.
 */
import type { CurrentAffairsCard, CurrentAffairsPage, DeskCurrentAffairsCard, DeskCurrentAffairsPage, SaveCurrentAffairsBody, z } from "@heymey/contracts";
import type { Prisma } from "@heymey/db";
import type { AuditApi } from "../../audit/index.js";
import { istDayKey, type Clock } from "../../../shared/clock.js";
import { DomainError, type Actor } from "../../../shared/index.js";
import { ttlCache } from "../../../shared/ttl-cache.js";
import { NOTICE_HOSTS } from "./exam-alerts.js";

export type CardDto = z.infer<typeof CurrentAffairsCard>;
export type DeskCardDto = z.infer<typeof DeskCurrentAffairsCard>;
export type CardInput = z.infer<typeof SaveCurrentAffairsBody>;
export type CardStatus = DeskCardDto["status"];

export interface CardRow extends CardInput {
  id: string;
  status: CardStatus;
  createdBy: string;
  createdAt: Date;
  updatedAt: Date;
  publishedBy: string | null;
  publishedAt: Date | null;
}

export interface CardCursor {
  /** YYYY-MM-DD */
  eventDate: string;
  id: string;
}

/** Writes the audit row inside the store's transaction, so a change and its audit row are saved together or not at all. */
export type CardLog = (tx: Prisma.TransactionClient, id: string) => Promise<void>;

export interface CurrentAffairsStore {
  examCodesOf(userId: string): Promise<string[]>;
  /** The codes among these that are offered exams. */
  knownExams(codes: string[]): Promise<string[]>;
  /** Newest event first. Null when the database does not have the table yet. `forExams` also matches cards for every exam. */
  list(q: {
    status?: CardStatus | undefined;
    category?: string | undefined;
    createdBy?: string | undefined;
    since?: string | undefined;
    forExams?: string[] | undefined;
    after?: CardCursor | undefined;
    limit: number;
  }): Promise<CardRow[] | null>;
  find(id: string): Promise<CardRow | null>;
  create(data: Omit<CardRow, "id" | "publishedBy" | "publishedAt">, log: CardLog): Promise<CardRow>;
  /** Null when the card is no longer in one of these states (or changed since `updatedAt`). */
  change(id: string, from: { status: CardStatus[]; updatedAt?: Date }, data: Partial<Omit<CardRow, "id">>, log: CardLog): Promise<CardRow | null>;
}

export interface CurrentAffairsApi {
  mine(userId: string, q: { category?: CardInput["category"] | undefined; cursor?: string | undefined; limit: number }): Promise<z.infer<typeof CurrentAffairsPage>>;
  desk(actor: Actor, q: { status?: CardStatus | undefined; cursor?: string | undefined; limit: number }): Promise<z.infer<typeof DeskCurrentAffairsPage>>;
  create(actor: Actor, input: CardInput): Promise<DeskCardDto>;
  edit(actor: Actor, id: string, input: CardInput): Promise<DeskCardDto>;
  /** `updatedAt` is the version the reviewer read. */
  publish(actor: Actor, id: string, updatedAt: string): Promise<DeskCardDto>;
  withdraw(actor: Actor, id: string): Promise<DeskCardDto>;
}

export const CURRENT_AFFAIRS_DAYS = 60;

/** The people who already verify questions and lessons publish cards; content editors write them. */
const PUBLISH_ROLES = ["REVIEWER", "ADMIN"];
export const canPublishCurrentAffairs = (roles: readonly string[]) => roles.some((r) => PUBLISH_ROLES.includes(r));
export const canWriteCurrentAffairs = (roles: readonly string[]) => roles.includes("CREATOR") || canPublishCurrentAffairs(roles);

/** An https page on gov.in, nic.in or an exam body's own site. */
export function isOfficialSource(url: string): boolean {
  let u: URL;
  try {
    u = new URL(url);
  } catch {
    return false;
  }
  if (u.protocol !== "https:" || u.username || u.password) return false;
  return /(^|\.)(gov|nic)\.in$/.test(u.hostname) || NOTICE_HOSTS.includes(u.hostname);
}

const toCard = (r: CardRow): CardDto => ({
  id: r.id, title: r.title, summary: r.summary, category: r.category, eventDate: r.eventDate, sourceName: r.sourceName, sourceUrl: r.sourceUrl,
});

const toDeskCard = (r: CardRow): DeskCardDto => ({
  ...toCard(r), examCodes: r.examCodes, status: r.status, publishedAt: r.publishedAt?.toISOString() ?? null, updatedAt: r.updatedAt.toISOString(),
});

/** The contract checks the shape of a cursor before it gets here. */
function after(cursor: string | undefined): CardCursor | undefined {
  return cursor ? { eventDate: cursor.slice(0, 10), id: cursor.slice(11) } : undefined;
}

/** `rows` holds one more than `limit` when there is a next page. */
function page<D>(rows: CardRow[], limit: number, map: (r: CardRow) => D): { items: D[]; nextCursor: string | null } {
  const shown = rows.slice(0, limit);
  const last = shown.at(-1);
  return { items: shown.map(map), nextCursor: rows.length > limit && last ? `${last.eventDate}_${last.id}` : null };
}

export function currentAffairs(d: { store: CurrentAffairsStore; audit: Pick<AuditApi, "recordIn">; clock: Clock; cacheMs: number }): CurrentAffairsApi {
  const { store, clock } = d;
  const pages = ttlCache<z.infer<typeof CurrentAffairsPage>>({ clock, ttlMs: d.cacheMs });
  const log = (actor: Actor, action: string, after?: Record<string, unknown>): CardLog => (tx, id) =>
    d.audit.recordIn(tx, { actor, action: `current_affairs.${action}`, target: `current_affairs_card:${id}`, ...(after ? { after } : {}) });

  async function checked(input: CardInput): Promise<CardInput> {
    if (!isOfficialSource(input.sourceUrl)) throw new DomainError("ALERT_SOURCE_NOT_OFFICIAL");
    if (input.eventDate > istDayKey(clock.now())) throw new DomainError("VALIDATION_FAILED", { field: "eventDate", reason: "in the future" });
    const examCodes = [...new Set(input.examCodes)];
    const known = examCodes.length ? await store.knownExams(examCodes) : [];
    const missing = examCodes.filter((c) => !known.includes(c));
    if (missing.length) throw new DomainError("EXAM_NOT_FOUND", { codes: missing });
    return { ...input, examCodes };
  }

  async function found(id: string): Promise<CardRow> {
    const row = await store.find(id);
    if (!row) throw new DomainError("NOT_FOUND");
    return row;
  }

  return {
    async mine(userId, q) {
      const codes = (await store.examCodesOf(userId)).sort();
      const since = istDayKey(new Date(clock.now().getTime() - CURRENT_AFFAIRS_DAYS * 86_400_000));
      // One database read per set of exams and page, shared by every learner on this instance.
      return pages([since, codes.join(","), q.category ?? "", q.cursor ?? "", q.limit].join("|"), async () => {
        const rows = await store.list({ status: "published", forExams: codes, since, category: q.category, after: after(q.cursor), limit: q.limit + 1 });
        return page(rows ?? [], q.limit, toCard);
      });
    },

    async desk(actor, q) {
      const createdBy = canPublishCurrentAffairs([actor.role]) ? undefined : (actor.userId ?? "");
      const rows = await store.list({ status: q.status, createdBy, after: after(q.cursor), limit: q.limit + 1 });
      return { ready: rows !== null, ...page(rows ?? [], q.limit, toDeskCard) };
    },

    async create(actor, input) {
      if (!actor.userId) throw new DomainError("FORBIDDEN");
      const card = await checked(input);
      const at = clock.now();
      return toDeskCard(await store.create({ ...card, status: "draft", createdBy: actor.userId, createdAt: at, updatedAt: at }, log(actor, "create")));
    },

    async edit(actor, id, input) {
      const row = await found(id);
      if (row.createdBy !== actor.userId && !canPublishCurrentAffairs([actor.role])) throw new DomainError("FORBIDDEN");
      const card = await checked(input);
      const saved = await store.change(
        id,
        { status: ["draft", "withdrawn"] },
        { ...card, status: "draft", publishedBy: null, publishedAt: null, updatedAt: clock.now() },
        log(actor, "edit"),
      );
      if (!saved) throw new DomainError("STUDIO_NOT_DRAFT");
      return toDeskCard(saved);
    },

    async publish(actor, id, updatedAt) {
      const row = await found(id);
      const at = clock.now();
      const saved = await store.change(
        id,
        { status: ["draft", "withdrawn"], updatedAt: new Date(updatedAt) },
        { status: "published", publishedBy: actor.userId, publishedAt: at, updatedAt: at },
        log(actor, "publish", { title: row.title, sourceUrl: row.sourceUrl }),
      );
      if (!saved) throw new DomainError("ALREADY_REVIEWED");
      return toDeskCard(saved);
    },

    async withdraw(actor, id) {
      await found(id);
      const saved = await store.change(id, { status: ["published"] }, { status: "withdrawn", updatedAt: clock.now() }, log(actor, "withdraw"));
      if (!saved) throw new DomainError("ALREADY_REVIEWED");
      return toDeskCard(saved);
    },
  };
}
