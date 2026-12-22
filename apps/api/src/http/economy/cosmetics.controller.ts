import { Body, Controller, Get, HttpCode, Inject, Param, Post, Query, Req } from "@nestjs/common";
import { ArtworkTicketBody, CosmeticEquipBody, DeskCosmeticQuery, SaveCosmeticBody, SparksLedgerQuery } from "@heymey/contracts";
import type { CosmeticsApi } from "@heymey/domain/modules/economy";
import type { UsersApi } from "@heymey/domain/modules/users";
import { type Clock, DomainError } from "@heymey/domain/shared";
import { artworkTicket, cloudinaryFrom } from "../../platform/cloudinary.js";
import type { ApiEnv } from "../../platform/env.js";
import { actorOf, type HmRequest, requireAuth } from "../../platform/request-context.js";
import { CLOCK, COSMETICS_API, ENV, USERS_API } from "../../platform/tokens.js";
import { parse } from "../../platform/zod.js";

const desk = (r: Awaited<ReturnType<CosmeticsApi["deskSave"]>>) => ({
  key: r.key,
  kind: r.kind,
  name: r.name,
  description: r.description,
  rarity: r.rarity,
  unlockRule: r.unlockRule,
  pricePoints: r.pricePoints,
  priceSparks: r.priceSparks,
  minLevel: r.minLevel,
  trophyCode: r.trophyCode,
  seasonTag: r.seasonTag,
  collection: r.collection,
  artworkUrl: r.artworkUrl,
  bundledAsset: r.bundledAsset,
  palette: r.palette,
  sortOrder: r.sortOrder,
  proOnly: r.proOnly === true,
  active: r.active,
  updatedBy: r.updatedBy,
  updatedAt: r.updatedAt.toISOString(),
  owners: r.owners,
});

const learner = (v: Awaited<ReturnType<CosmeticsApi["catalogue"]>>["items"][number]) => ({
  key: v.key,
  kind: v.kind,
  name: v.name,
  description: v.description,
  rarity: v.rarity,
  unlockRule: v.unlockRule,
  pricePoints: v.pricePoints,
  priceSparks: v.priceSparks,
  minLevel: v.minLevel,
  trophyCode: v.trophyCode,
  trophyTitle: v.trophyTitle,
  seasonTag: v.seasonTag,
  collection: v.collection,
  artworkUrl: v.artworkUrl,
  bundledAsset: v.bundledAsset,
  palette: v.palette,
  sortOrder: v.sortOrder,
  proOnly: v.proOnly,
  owned: v.owned,
  equipped: v.equipped,
  canBuy: v.canBuy,
  lockedReason: v.lockedReason,
});

/**
 * Cosmetics store for learners, and the Desk screen "Sparks and skins". Thin: parse with the contract, call one use
 * case. Desk roles are checked here; every Desk write and every ledger lookup is audited by the economy module.
 */
@Controller()
export class CosmeticsController {
  constructor(
    @Inject(COSMETICS_API) private readonly cosmetics: CosmeticsApi,
    @Inject(USERS_API) private readonly users: UsersApi,
    @Inject(ENV) private readonly env: ApiEnv,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  private need(req: HmRequest, ...roles: string[]) {
    const auth = requireAuth(req);
    if (!roles.some((r) => (auth.roles as string[]).includes(r))) throw new DomainError("FORBIDDEN");
    return auth;
  }

  @Get("v1/cosmetics")
  async list(@Req() req: HmRequest) {
    const out = await this.cosmetics.catalogue(requireAuth(req).userId);
    return { ...out, items: out.items.map(learner) };
  }

  @Post("v1/cosmetics/equip")
  @HttpCode(200)
  equip(@Req() req: HmRequest, @Body() body: unknown) {
    const b = parse(CosmeticEquipBody, body);
    return this.cosmetics.equip(requireAuth(req).userId, b.kind, b.key);
  }

  @Post("v1/cosmetics/:key/buy")
  @HttpCode(200)
  async buy(@Req() req: HmRequest, @Param("key") key: string) {
    const out = await this.cosmetics.buy(requireAuth(req).userId, key);
    return { ...out, item: learner(out.item) };
  }

  @Get("v1/desk/cosmetics")
  async deskList(@Req() req: HmRequest, @Query() query: unknown) {
    this.need(req, "OPS", "ADMIN");
    const q = parse(DeskCosmeticQuery, query);
    const out = await this.cosmetics.deskList({
      kind: q.kind,
      rule: q.rule,
      active: q.active === undefined ? undefined : q.active === "true",
      q: q.q || undefined,
      page: q.page,
      pageSize: q.pageSize,
    });
    return { ...out, items: out.items.map(desk) };
  }

  @Post("v1/desk/cosmetics")
  @HttpCode(200)
  async deskSave(@Req() req: HmRequest, @Body() body: unknown) {
    this.need(req, "OPS", "ADMIN");
    return desk(await this.cosmetics.deskSave(actorOf(req), parse(SaveCosmeticBody, body)));
  }

  @Post("v1/desk/cosmetics/artwork-ticket")
  @HttpCode(200)
  artwork(@Req() req: HmRequest, @Body() body: unknown) {
    this.need(req, "OPS", "ADMIN");
    const account = cloudinaryFrom(this.env);
    if (!account) throw new DomainError("ARTWORK_UPLOADS_DISABLED");
    return artworkTicket(account, parse(ArtworkTicketBody, body).key, Math.floor(this.clock.now().getTime() / 1000));
  }

  @Get("v1/desk/sparks/overview")
  sparksOverview(@Req() req: HmRequest) {
    this.need(req, "FINANCE", "ADMIN");
    return this.cosmetics.sparksOverview();
  }

  @Get("v1/desk/sparks/ledger")
  async sparksLedger(@Req() req: HmRequest, @Query() query: unknown) {
    this.need(req, "SUPPORT_AGENT", "FINANCE", "ADMIN");
    const q = parse(SparksLedgerQuery, query);
    if (!q.userId && !q.email) throw new DomainError("VALIDATION_FAILED", { field: "userId", reason: "Give a user id or an email" });
    const user = q.userId ? await this.users.getById(q.userId) : await this.users.findByEmail(q.email as string);
    if (!user || user.deletedAt) throw new DomainError("NOT_FOUND");
    return this.cosmetics.sparksLedgerFor(actorOf(req), user.id, user.nickname, q.limit);
  }
}
