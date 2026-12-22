import { z } from "../zod.js";
import { ErrorEnvelope } from "../errors.js";
import type { HmRoute } from "./common.js";
import {
  ArtworkTicket,
  ArtworkTicketBody,
  CosmeticBuyResult,
  CosmeticCatalogue,
  CosmeticEquipBody,
  CosmeticEquipResult,
  DeskCosmeticItem,
  DeskCosmeticPage,
  DeskCosmeticQuery,
  SaveCosmeticBody,
  SparksLedger,
  SparksLedgerQuery,
  SparksOverview,
} from "./cosmetics.js";

const json = <T extends z.ZodType>(schema: T) => ({ content: { "application/json": { schema } } });
const err = (description: string) => ({ description, ...json(ErrorEnvelope) });
const authErrors = { 400: err("Validation failed"), 401: err("Not signed in"), 403: err("Not allowed"), 429: err("Rate limited (see Retry-After)") };
const idempotency = z.object({ "idempotency-key": z.uuid() });
const bearer = [{ bearerAuth: [] }];
const perUser = (limit: number, windowSeconds: number) => [{ scope: "user" as const, limit, windowSeconds }];

/** Cosmetics store for learners and the Desk screen "Sparks and skins". */
export const cosmeticRoutes: HmRoute[] = [
  {
    method: "get", path: "/v1/cosmetics", tags: ["store"], operationId: "listCosmetics",
    auth: "user", idempotent: false, security: bearer, rateLimit: perUser(120, 600),
    summary: "The cosmetics catalogue with what the learner owns, has on, and can buy, plus their Points and Sparks.",
    responses: { 200: { description: "Catalogue", ...json(CosmeticCatalogue) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/cosmetics/{key}/buy", tags: ["store"], operationId: "buyCosmetic",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(30, 600),
    summary: "Buy one item with the Points or Sparks its rule asks for. Free, level and trophy items are never bought. Safe to retry.",
    request: { headers: idempotency, params: z.object({ key: z.string() }) },
    responses: {
      200: { description: "Bought, or already owned", ...json(CosmeticBuyResult) },
      404: err("Item not found"),
      409: err("NOT_ENOUGH_POINTS, NOT_ENOUGH_SPARKS or NOT_FOR_SALE"),
      ...authErrors,
    },
  },
  {
    method: "post", path: "/v1/cosmetics/equip", tags: ["store"], operationId: "equipCosmetic",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(60, 600),
    summary: "Put on, or take off, an owned frame, skin, theme or Map skin. Avatars are changed with PATCH /v1/me.",
    request: { headers: idempotency, body: json(CosmeticEquipBody) },
    responses: { 200: { description: "Equipped", ...json(CosmeticEquipResult) }, 404: err("Item not found"), 409: err("NOT_OWNED"), ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/cosmetics", tags: ["store", "desk"], operationId: "deskCosmetics",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(300, 600),
    summary: "The whole catalogue, hidden items too, filtered and paged. Role OPS or ADMIN.",
    request: { query: DeskCosmeticQuery },
    responses: { 200: { description: "Page", ...json(DeskCosmeticPage) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/desk/cosmetics", tags: ["store", "desk"], operationId: "saveCosmetic",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(120, 600),
    summary: "Add or edit one item, including its unlock rule, price and artwork. Disable an item with active=false. Role OPS or ADMIN. Audited.",
    request: { headers: idempotency, body: json(SaveCosmeticBody) },
    responses: { 200: { description: "Saved", ...json(DeskCosmeticItem) }, 409: err("KIND_CHANGE_REFUSED"), ...authErrors },
  },
  {
    method: "post", path: "/v1/desk/cosmetics/artwork-ticket", tags: ["store", "desk"], operationId: "cosmeticArtworkTicket",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(60, 600),
    summary: "A short-lived signed upload for one artwork image on Cloudinary. 503 ARTWORK_UPLOADS_DISABLED when uploads are not set up. Role OPS or ADMIN.",
    request: { headers: idempotency, body: json(ArtworkTicketBody) },
    responses: { 200: { description: "Ticket", ...json(ArtworkTicket) }, 503: err("ARTWORK_UPLOADS_DISABLED"), ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/sparks/overview", tags: ["store", "desk"], operationId: "deskSparksOverview",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(120, 600),
    summary: "Read-only Sparks totals: sold, spent, reversed, outstanding, and the items bought with Sparks. Role FINANCE or ADMIN.",
    responses: { 200: { description: "Totals", ...json(SparksOverview) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/sparks/ledger", tags: ["store", "desk"], operationId: "deskSparksLedger",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(60, 600),
    summary: "One learner's Sparks ledger by user id or email, for support. Read-only. Every lookup is audited. Role SUPPORT_AGENT, FINANCE or ADMIN.",
    request: { query: SparksLedgerQuery },
    responses: { 200: { description: "Ledger", ...json(SparksLedger) }, 404: err("No such learner"), ...authErrors },
  },
];
