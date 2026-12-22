import { Body, Controller, Get, HttpCode, Inject, Post, Put, Query, Req } from "@nestjs/common";
import { AnalyticsEventsBody, GrowthRangeQuery, PutAnalyticsConsentBody } from "@heymey/contracts";
import type { PrismaClient } from "@heymey/db";
import { engagementCards, type AnalyticsApi } from "@heymey/domain/modules/analytics";
import type { EconomyProgressionApi } from "@heymey/domain/modules/economy";
import type { EngagementApi } from "@heymey/domain/modules/engagement";
import { growthWindow, rangeOf } from "@heymey/domain/modules/liveops";
import type { MasteryApi } from "@heymey/domain/modules/mastery";
import { notificationOpenStats, type NotificationsApi } from "@heymey/domain/modules/notifications";
import type { RolesApi } from "@heymey/domain/modules/roles";
import type { UsersApi } from "@heymey/domain/modules/users";
import type { Clock } from "@heymey/domain/shared";
import { requirePermission } from "../../platform/permission.js";
import { type HmRequest, requireAuth } from "../../platform/request-context.js";
import { ANALYTICS_API, CLOCK, ECONOMY_API, ENGAGEMENT_API, MASTERY_API, NOTIFICATIONS_API, PRISMA, ROLES_API, USERS_API } from "../../platform/tokens.js";
import { parse } from "../../platform/zod.js";
import { buildMyDataExport } from "./my-data-export.js";

/** Retention needs the cohort sizes of up to 30 days before the range. */
const COHORT_LOOKBACK_DAYS = 30;

/** r23 engagement: next action, milestones, odds, analytics events, export and the Desk engagement cards. Thin. */
@Controller()
export class EngagementController {
  constructor(
    @Inject(ENGAGEMENT_API) private readonly engagement: EngagementApi,
    @Inject(ANALYTICS_API) private readonly analytics: AnalyticsApi,
    @Inject(NOTIFICATIONS_API) private readonly notifications: NotificationsApi,
    @Inject(USERS_API) private readonly users: UsersApi,
    @Inject(MASTERY_API) private readonly mastery: MasteryApi,
    @Inject(ECONOMY_API) private readonly economy: EconomyProgressionApi,
    @Inject(ROLES_API) private readonly roles: RolesApi,
    @Inject(PRISMA) private readonly prisma: PrismaClient,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  @Get("v1/me/next")
  next(@Req() req: HmRequest) {
    return this.engagement.next(requireAuth(req).userId);
  }

  @Post("v1/me/milestones/check")
  @HttpCode(200)
  check(@Req() req: HmRequest) {
    const auth = requireAuth(req);
    return this.engagement.checkMilestones(auth.userId, auth.isMinor === true);
  }

  @Get("v1/me/milestones")
  async milestones(@Req() req: HmRequest) {
    const items = await this.engagement.milestones(requireAuth(req).userId);
    return { items: items.map((m) => ({ code: m.code, kind: m.kind, points: m.points, at: m.at.toISOString() })) };
  }

  @Get("v1/rewards/surprise-odds")
  async odds() {
    const o = await this.engagement.surpriseOdds();
    return {
      chancePercent: o.chancePercent,
      points: [...o.points],
      rules:
        "Once per day (India time), after you finish a study activity, there is a chance of bonus Points. Each amount listed is equally likely. Points only, never Sparks or money. Nothing is paid to enter. Not offered to learners under 18.",
    };
  }

  @Post("v1/me/events")
  @HttpCode(200)
  events(@Req() req: HmRequest, @Body() body: unknown) {
    const auth = requireAuth(req);
    return this.analytics.ingest(auth.userId, { minor: auth.isMinor === true }, parse(AnalyticsEventsBody, body));
  }

  @Get("v1/me/analytics-consent")
  analyticsConsent(@Req() req: HmRequest) {
    return this.users.analyticsConsent(requireAuth(req).userId);
  }

  @Put("v1/me/analytics-consent")
  @HttpCode(200)
  putAnalyticsConsent(@Req() req: HmRequest, @Body() body: unknown) {
    return this.users.setAnalyticsConsent(requireAuth(req).userId, parse(PutAnalyticsConsentBody, body).granted);
  }

  @Get("v1/me/export")
  export(@Req() req: HmRequest) {
    const d = { prisma: this.prisma, users: this.users, notifications: this.notifications, mastery: this.mastery, economy: this.economy, engagement: this.engagement, analytics: this.analytics };
    return buildMyDataExport(d, requireAuth(req).userId, this.clock.now());
  }

  @Get("v1/desk/growth/engagement")
  async growth(@Req() req: HmRequest, @Query() query: unknown) {
    await requirePermission(this.roles, req, "growth.view");
    const range = rangeOf(parse(GrowthRangeQuery, query).days);
    const now = this.clock.now();
    const { days } = growthWindow(now, range);
    const lookback = growthWindow(now, range + COHORT_LOOKBACK_DAYS).days[0] ?? days[0] ?? "";
    const [rows, opens] = await Promise.all([this.analytics.daily(lookback, days[days.length - 1] ?? ""), notificationOpenStats(this.prisma, days[0] ?? "")]);
    return { range, days, cards: engagementCards(rows, days, opens), generatedAt: now.toISOString() };
  }
}
