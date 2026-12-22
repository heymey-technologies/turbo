/**
 * Public API of the `support` module. Help tickets and status tracking (BOLT-0128).
 * Export use cases and types only. Never export repositories or Prisma models.
 */
import { randomUUID } from "node:crypto";
import type { PrismaClient } from "@heymey/db";
import type { AuditApi } from "../audit/index.js";
import type { Actor } from "../../shared/index.js";
import * as svc from "./application/support-service.js";
import * as dir from "./application/user-directory.js";
import { PrismaSupportStore } from "./infrastructure/prisma-support-store.js";
import { PrismaUserDirectoryStore } from "./infrastructure/prisma-user-directory-store.js";

export const SupportModule = { name: "support" } as const;

export type { HelpImageStorage, TicketImageRow, TicketImageView, InboxFilter, MessageRow, Person, SavedReplyRow, SupportStore, TicketCategory, TicketRow, TicketStatus, TicketPriority } from "./application/support-service.js";
export { HELP_IMAGE_MAX_BYTES, HELP_IMAGE_MAX_COUNT, HELP_IMAGE_TYPES, maskEmail, median, TICKET_CATEGORIES, TICKET_PRIORITIES, TICKET_STATUSES } from "./application/support-service.js";

export interface SupportApi {
  open(userId: string, input: { subject: string; category: svc.TicketCategory; body: string; imageIds?: readonly string[] }): Promise<svc.TicketRow>;
  requestImageUpload(userId: string, input: { contentType: string; bytes: number }): ReturnType<typeof svc.requestImageUpload>;
  mine(userId: string): Promise<svc.TicketRow[]>;
  myTicket(userId: string, id: string): ReturnType<typeof svc.myTicket>;
  userReply(userId: string, id: string, body: string, imageIds?: readonly string[]): ReturnType<typeof svc.myTicket>;
  /** Account erasure: deletes the person's Help photos from storage. Throws if storage fails, so the account stays due. */
  forgetUserImages(userId: string): Promise<{ imagesRemoved: number }>;
  summary(me: string): ReturnType<typeof svc.summary>;
  inbox(f: svc.InboxFilter): ReturnType<typeof svc.inbox>;
  ticket(id: string): ReturnType<typeof svc.ticketDetail>;
  revealEmail(actor: Actor, id: string): Promise<{ email: string | null }>;
  reply(actor: Actor, id: string, input: { body: string; note: boolean; solve: boolean; savedReplyId?: string | null }): ReturnType<typeof svc.ticketDetail>;
  update(actor: Actor, ids: string[], patch: { status?: svc.TicketStatus; assigneeId?: string | null; priority?: svc.TicketPriority }): Promise<{ updated: number }>;
  savedReplies(): Promise<svc.SavedReplyRow[]>;
  saveReply(actor: Actor, id: string | null, input: { title: string; category: string; body: string }): Promise<svc.SavedReplyRow>;
  deleteReply(actor: Actor, id: string): Promise<{ deleted: boolean }>;
}

export function createSupportModule(
  deps: ({ prisma: PrismaClient } | { store: svc.SupportStore }) & {
    audit: AuditApi;
    people: { person(userId: string): Promise<svc.Person | null> };
    now?: () => Date;
    images?: svc.HelpImageStorage | null;
    newId?: () => string;
  },
): SupportApi {
  const d: svc.SupportDeps = {
    store: "store" in deps ? deps.store : new PrismaSupportStore(deps.prisma),
    audit: deps.audit,
    people: deps.people,
    now: deps.now ?? (() => new Date()),
    images: deps.images ?? null,
    newId: deps.newId ?? (() => randomUUID()),
  };
  return {
    open: (u, i) => svc.openTicket(d, u, i),
    forgetUserImages: (u) => svc.forgetUserImages(d, u),
    mine: (u) => svc.myTickets(d, u),
    myTicket: (u, id) => svc.myTicket(d, u, id),
    requestImageUpload: (u, i) => svc.requestImageUpload(d, u, i),
    userReply: (u, id, b, imgs) => svc.userReply(d, u, id, b, imgs),
    summary: (me) => svc.summary(d, me),
    inbox: (f) => svc.inbox(d, f),
    ticket: (id) => svc.ticketDetail(d, id),
    revealEmail: (a, id) => svc.revealEmail(d, a, id),
    reply: (a, id, i) => svc.staffReply(d, a, id, i),
    update: (a, ids, p) => svc.updateTicket(d, a, ids, p),
    savedReplies: () => svc.savedReplies(d),
    saveReply: (a, id, i) => svc.saveReply(d, a, id, i),
    deleteReply: (a, id) => svc.deleteReply(d, a, id),
  };
}

export type { UserDirectoryStore, UserFacts, UserListFilter, UserListQuery, UserListRecord, RawEvent, ReadinessFacts, UserPlan, UserSort, ActiveFilter } from "./application/user-directory.js";
export { ageBand, currentStreak, decodeCursor, encodeCursor, studyByDay } from "./application/user-directory.js";

/** Desk Users (staff only): a searchable learner list and a read-only detail view. Audited; email masked. */
export interface UserDirectoryApi {
  list(actor: Actor, q: dir.UserListQuery): ReturnType<typeof dir.listUsers>;
  detail(actor: Actor, userId: string): ReturnType<typeof dir.userDetail>;
  revealEmail(actor: Actor, userId: string, reason: string): Promise<{ email: string | null }>;
}

export function createUserDirectoryModule(deps: ({ prisma: PrismaClient } | { store: dir.UserDirectoryStore }) & { audit: AuditApi; now?: () => Date }): UserDirectoryApi {
  const d: dir.UserDirectoryDeps = {
    store: "store" in deps ? deps.store : new PrismaUserDirectoryStore(deps.prisma),
    audit: deps.audit,
    now: deps.now ?? (() => new Date()),
  };
  return {
    list: (a, q) => dir.listUsers(d, a, q),
    detail: (a, id) => dir.userDetail(d, a, id),
    revealEmail: (a, id, reason) => dir.revealUserEmail(d, a, id, reason),
  };
}
