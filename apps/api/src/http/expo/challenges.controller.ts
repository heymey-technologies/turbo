import { Body, Controller, Get, HttpCode, Inject, Param, Post, Req } from "@nestjs/common";
import { ChallengeBody, ChallengePatchBody, z } from "@heymey/contracts";
import type { ExpoBankApi } from "@heymey/domain/modules/content";
import { phaseOf, type ChallengeRow, type ChallengesApi } from "@heymey/domain/modules/liveops";
import type { ExpoApi } from "@heymey/domain/modules/practice";
import { toRunnerConfig } from "@heymey/domain/modules/liveops";
import type { RolesApi } from "@heymey/domain/modules/roles";
import type { Clock } from "@heymey/domain/shared";
import { requirePermission } from "../../platform/permission.js";
import { actorOf, type HmRequest } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { CHALLENGES_API, CLOCK, EXPO_API, EXPO_BANK_API, ROLES_API } from "../../platform/tokens.js";

const Uuid = z.uuid();

/**
 * Desk Challenges (r22): management creates a challenge for any season, event or venue, fills its questions in the
 * existing Expo bank (by set name), publishes and archives it, and watches live counts. Redeem codes are checked on the
 * existing sticker-code routes; every challenge's codes carry its own prefix.
 */
@Controller()
export class ChallengesController {
  constructor(
    @Inject(CHALLENGES_API) private readonly challenges: ChallengesApi,
    @Inject(EXPO_API) private readonly expo: ExpoApi,
    @Inject(EXPO_BANK_API) private readonly bank: ExpoBankApi,
    @Inject(ROLES_API) private readonly roles: RolesApi,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  private async view(r: ChallengeRow, active: number) {
    const counts = await this.expo.challengeCounts(r.id, toRunnerConfig(r));
    return {
      id: r.id,
      slug: r.slug,
      name: r.name,
      venueTag: r.venueTag,
      setName: r.setName,
      startsAt: r.startsAt.toISOString(),
      endsAt: r.endsAt.toISOString(),
      passPercent: r.passPercent,
      questionCount: r.questionCount,
      timeLimitSeconds: r.timeLimitSeconds,
      blockScreenshots: r.blockScreenshots,
      maxLeaves: r.maxLeaves,
      codePrefix: r.codePrefix,
      status: r.status,
      phase: phaseOf(r, this.clock.now()),
      activeQuestions: active,
      started: counts.started,
      submitted: counts.submitted,
      passed: counts.passed,
      codesIssued: counts.codesIssued,
      codesRedeemed: counts.codesRedeemed,
    };
  }

  private async one(r: ChallengeRow) {
    const sets = await this.bank.sets();
    return this.view(r, sets.find((s) => s.setName === r.setName)?.active ?? 0);
  }

  @Get("v1/desk/challenges")
  async list(@Req() req: HmRequest) {
    await requirePermission(this.roles, req, "challenges.questions");
    const [rows, sets] = await Promise.all([this.challenges.list(), this.bank.sets()]);
    const active = new Map(sets.map((s) => [s.setName, s.active]));
    return { items: await Promise.all(rows.map((r) => this.view(r, active.get(r.setName) ?? 0))) };
  }

  @Post("v1/desk/challenges")
  @HttpCode(200)
  async create(@Req() req: HmRequest, @Body() body: unknown) {
    await requirePermission(this.roles, req, "challenges.manage");
    const b = parse(ChallengeBody, body);
    return this.one(await this.challenges.create(actorOf(req), { ...b, startsAt: new Date(b.startsAt), endsAt: new Date(b.endsAt) }));
  }

  @Post("v1/desk/challenges/:challengeId")
  @HttpCode(200)
  async update(@Req() req: HmRequest, @Param("challengeId") id: string, @Body() body: unknown) {
    await requirePermission(this.roles, req, "challenges.manage");
    const { startsAt, endsAt, ...rest } = parse(ChallengePatchBody, body);
    return this.one(
      await this.challenges.update(actorOf(req), parse(Uuid, id), { ...rest, ...(startsAt ? { startsAt: new Date(startsAt) } : {}), ...(endsAt ? { endsAt: new Date(endsAt) } : {}) }),
    );
  }

  @Post("v1/desk/challenges/:challengeId/publish")
  @HttpCode(200)
  async publish(@Req() req: HmRequest, @Param("challengeId") id: string) {
    await requirePermission(this.roles, req, "challenges.manage");
    return this.one(await this.challenges.publish(actorOf(req), parse(Uuid, id)));
  }

  @Post("v1/desk/challenges/:challengeId/archive")
  @HttpCode(200)
  async archive(@Req() req: HmRequest, @Param("challengeId") id: string) {
    await requirePermission(this.roles, req, "challenges.manage");
    return this.one(await this.challenges.archive(actorOf(req), parse(Uuid, id)));
  }
}
