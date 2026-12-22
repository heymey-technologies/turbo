import { Body, Controller, Get, HttpCode, Inject, Logger, Param, Post, Query, Req } from "@nestjs/common";
import { ExpoQuestionInput, ExpoQuestionQuery, RedeemStickerCodeBody, ShareExpoResultBody, SubmitExpoChallengeBody, z } from "@heymey/contracts";
import type { AuditApi } from "@heymey/domain/modules/audit";
import { canEditExpoBank, type ExpoBankApi } from "@heymey/domain/modules/content";
import type { EconomyProgressionApi } from "@heymey/domain/modules/economy";
import { canRedeemStickerCodes, normalizeStickerCode, type ExpoApi } from "@heymey/domain/modules/practice";
import { DomainError, type Clock } from "@heymey/domain/shared";
import { actorOf, type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { AUDIT_API, CLOCK, ECONOMY_API, EXPO_API, EXPO_BANK_API } from "../../platform/tokens.js";

const Uuid = z.uuid();

/**
 * Stall (CLAUDE.md section 8, BOLT-0112): expo challenge, my sticker code, Desk redeem. Thin: auth, rate limits and
 * Idempotency-Key come from the contract entry (PlatformGuard + IdempotencyInterceptor). Redeem: Desk session + role
 * OPS, ADMIN or SUPPORT_AGENT (here) + an audit row written in the redeem transaction.
 */
@Controller()
export class ExpoController {
  private readonly log = new Logger("expo");

  constructor(
    @Inject(EXPO_API) private readonly expo: ExpoApi,
    @Inject(AUDIT_API) private readonly audit: AuditApi,
    @Inject(ECONOMY_API) private readonly economy: EconomyProgressionApi,
    @Inject(EXPO_BANK_API) private readonly bank: ExpoBankApi,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  /** Desk: the Expo Challenge question bank (release 2.1). Ops, Admin or Publisher. */
  @Get("v1/desk/expo/questions")
  questions(@Req() req: HmRequest, @Query() query: unknown) {
    if (!canEditExpoBank(requireAuth(req).roles)) throw new DomainError("FORBIDDEN");
    return this.bank.list(parse(ExpoQuestionQuery, query).setName);
  }

  /** Desk: create or edit one question; audited with its set and active flag. */
  @Post("v1/desk/expo/questions")
  @HttpCode(200)
  async saveQuestion(@Req() req: HmRequest, @Body() body: unknown) {
    const auth = requireAuth(req);
    if (!canEditExpoBank(auth.roles)) throw new DomainError("FORBIDDEN");
    const input = parse(ExpoQuestionInput, body);
    const saved = await this.bank.save(input, auth.userId, this.clock.now());
    await this.audit.record({
      actor: actorOf(req),
      action: input.id ? "expo_question.edit" : "expo_question.create",
      target: `question:${saved.id}`,
      after: { setName: saved.setName, active: saved.active },
    });
    return saved;
  }

  @Get("v1/expo/challenge")
  start(@Req() req: HmRequest) {
    return this.expo.startChallenge(requireAuth(req).userId);
  }

  @Post("v1/expo/challenge/:challengeId/submit")
  @HttpCode(200)
  async submit(@Req() req: HmRequest, @Param("challengeId") challengeId: string, @Body() body: unknown) {
    const userId = requireAuth(req).userId;
    const result = await this.expo.submit(userId, parse(Uuid, challengeId), parse(SubmitExpoChallengeBody, body));
    // Idempotent trophy (economy). A failed award is logged and never fails the submit.
    await this.economy.awardTrophy(userId, "expo_challenge").catch((e: unknown) => {
      this.log.warn(`expo_challenge trophy award failed requestId=${String(req.id)} error=${e instanceof Error ? e.name : "unknown"}`);
    });
    return result;
  }

  @Get("v1/me/sticker-code")
  mine(@Req() req: HmRequest) {
    return this.expo.myStickerCode(requireAuth(req).userId);
  }

  /** Stall checklist (D-2026-11-30-10). Issues the code on the server once both steps are done. */
  @Get("v1/expo/checklist")
  checklist(@Req() req: HmRequest) {
    return this.expo.checklist(requireAuth(req).userId);
  }

  /** Posts the server-written result to the user's feed (checklist step 2). */
  @Post("v1/expo/share-result")
  @HttpCode(200)
  share(@Req() req: HmRequest, @Body() body: unknown) {
    return this.expo.shareResult(requireAuth(req).userId, parse(ShareExpoResultBody, body));
  }

  /** Desk: a code's checklist and post (display name only) before redeeming. Same roles as redeem. */
  @Get("v1/desk/sticker-codes/:code")
  lookup(@Req() req: HmRequest, @Param("code") code: string) {
    const auth = requireAuth(req);
    if (!canRedeemStickerCodes(auth.roles)) throw new DomainError("FORBIDDEN");
    return this.expo.lookup(code);
  }

  /** Stall dashboard for Desk (same roles as redeem). */
  @Get("v1/desk/stall")
  async stall(@Req() req: HmRequest) {
    const auth = requireAuth(req);
    if (!canRedeemStickerCodes(auth.roles)) throw new DomainError("FORBIDDEN");
    const [stats, board] = await Promise.all([this.expo.stallStats(), this.economy.weeklyLeaderboard(auth.userId)]);
    return { ...stats, leaderboard: board.entries.map((e) => ({ rank: e.rank, displayName: e.displayName, xp: e.xp })) };
  }

  @Post("v1/desk/sticker-codes/redeem")
  @HttpCode(200)
  redeem(@Req() req: HmRequest, @Body() body: unknown) {
    const auth = requireAuth(req);
    if (!canRedeemStickerCodes(auth.roles)) throw new DomainError("FORBIDDEN");
    const { code } = parse(RedeemStickerCodeBody, body);
    return this.expo.redeem(auth.userId, code, (tx) =>
      this.audit.recordIn(tx, {
        actor: actorOf(req),
        action: "sticker_code.redeem",
        target: `sticker_code:${normalizeStickerCode(code) ?? "invalid"}`,
      }),
    );
  }
}
