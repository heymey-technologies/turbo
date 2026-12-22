import { z } from "zod";
import { extendZodWithOpenApi } from "@asteasolutions/zod-to-openapi";

extendZodWithOpenApi(z);

/** Support (BOLT-0128). */
export const TicketCategory = z.enum(["billing", "account", "content_mistake", "technical", "other"]).openapi("TicketCategory");
export const TicketStatus = z.enum(["waiting_on_us", "waiting_on_user", "solved"]).openapi("TicketStatus");
export const TicketPriority = z.enum(["high", "normal", "low"]).openapi("TicketPriority");

export const Ticket = z
  .object({
    id: z.uuid(),
    number: z.int(),
    subject: z.string(),
    category: z.string(),
    priority: z.string(),
    status: z.string(),
    assigneeId: z.uuid().nullable(),
    firstReplyAt: z.iso.datetime().nullable(),
    solvedAt: z.iso.datetime().nullable(),
    createdAt: z.iso.datetime(),
    updatedAt: z.iso.datetime(),
    userName: z.string().optional(),
  })
  .openapi("Ticket");

export const TicketMessage = z
  .object({
    id: z.uuid(),
    kind: z.enum(["user", "staff", "note"]),
    body: z.string(),
    createdAt: z.iso.datetime(),
  })
  .openapi("TicketMessage");

export const TicketImage = z.object({ id: z.uuid(), url: z.string() }).openapi("TicketImage");

/** Ask for a signed URL to upload one Help photo (up to 3 per request, 5 MB each; the app compresses first). */
export const TicketImageUploadBody = z
  .object({ contentType: z.enum(["image/jpeg", "image/png", "image/webp"]), bytes: z.int().min(1).max(5242880) })
  .strict()
  .openapi("TicketImageUploadBody");

export const TicketImageUpload = z
  .object({ uploadId: z.uuid(), uploadUrl: z.string(), expiresAt: z.iso.datetime() })
  .openapi("TicketImageUpload");

export const OpenTicketBody = z
  .object({
    subject: z.string().min(3).max(120),
    category: TicketCategory,
    body: z.string().min(2).max(4000),
    imageIds: z.array(z.uuid()).max(3).default([]),
  })
  .strict()
  .openapi("OpenTicketBody");

export const TicketReplyBody = z
  .object({ body: z.string().min(2).max(4000), imageIds: z.array(z.uuid()).max(3).default([]) })
  .strict()
  .openapi("TicketReplyBody");

export const MyTickets = z.object({ items: z.array(Ticket) }).openapi("MyTickets");

export const MyTicketThread = z.object({ ticket: Ticket, messages: z.array(TicketMessage), images: z.array(TicketImage) }).openapi("MyTicketThread");

export const SupportSummary = z
  .object({
    open: z.int(),
    waitingOnUs: z.int(),
    waitingOnUser: z.int(),
    solvedThisWeek: z.int(),
    mine: z.int(),
    unassigned: z.int(),
    byCategory: z.record(z.string(), z.int()),
    medianFirstReplyMinutes: z.int().nullable(),
  })
  .openapi("SupportSummary");

export const SupportInboxQuery = z.object({
  view: z.enum(["open", "mine", "unassigned", "solved"]).default("open"),
  category: TicketCategory.optional(),
  offset: z.coerce.number().int().min(0).default(0),
  limit: z.coerce.number().int().min(1).max(100).default(30),
});

export const SupportInbox = z.object({ items: z.array(Ticket), total: z.int() }).openapi("SupportInbox");

export const DeskTicket = z
  .object({
    ticket: Ticket,
    user: z.object({ displayName: z.string(), maskedEmail: z.string().nullable(), joinedAt: z.iso.datetime().nullable() }),
    messages: z.array(TicketMessage),
    images: z.array(TicketImage),
  })
  .openapi("DeskTicket");

export const DeskReplyBody = z
  .object({
    body: z.string().min(2).max(4000),
    note: z.boolean().default(false),
    solve: z.boolean().default(false),
    savedReplyId: z.uuid().nullish(),
  })
  .strict()
  .openapi("DeskReplyBody");

export const TicketUpdateBody = z
  .object({
    ids: z.array(z.uuid()).min(1).max(100),
    status: TicketStatus.optional(),
    assignToMe: z.boolean().optional(),
    unassign: z.boolean().optional(),
    priority: TicketPriority.optional(),
  })
  .strict()
  .openapi("TicketUpdateBody");

export const TicketUpdated = z.object({ updated: z.int() }).openapi("TicketUpdated");

export const RevealedEmail = z.object({ email: z.string().nullable() }).openapi("RevealedEmail");

export const SavedReply = z
  .object({ id: z.uuid(), title: z.string(), category: z.string(), body: z.string(), usageCount: z.int(), updatedAt: z.iso.datetime() })
  .openapi("SavedReply");

export const SavedReplies = z.object({ items: z.array(SavedReply) }).openapi("SavedReplies");

export const SaveReplyBody = z
  .object({ id: z.uuid().nullish(), title: z.string().min(2).max(120), category: z.string().min(2).max(40), body: z.string().min(5).max(4000) })
  .strict()
  .openapi("SaveReplyBody");

export const ReplyDeleted = z.object({ deleted: z.boolean() }).openapi("ReplyDeleted");
