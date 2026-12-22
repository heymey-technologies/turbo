import { Controller, Get, Inject, Query, Req } from "@nestjs/common";
import { GrowthRangeQuery } from "@heymey/contracts";
import type { PrismaClient } from "@heymey/db";
import { proPurchasesPerDay } from "@heymey/domain/modules/billing";
import { mockActiveDays } from "@heymey/domain/modules/exam-hall";
import { feedActivityPerDay } from "@heymey/domain/modules/feed";
import { focusActiveDays, focusMinutesPerDay } from "@heymey/domain/modules/focus";
import { composeGrowth, growthInsights, growthWindow, rangeOf } from "@heymey/domain/modules/liveops";
import type { RolesApi } from "@heymey/domain/modules/roles";
import { studyLogActiveDays } from "@heymey/domain/modules/plan";
import { practiceActiveDays } from "@heymey/domain/modules/practice";
import { signupsPerDay } from "@heymey/domain/modules/users";
import { DomainError } from "@heymey/domain/shared";
import { type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { requirePermission } from "../../platform/permission.js";
import { PRISMA, ROLES_API } from "../../platform/tokens.js";

/**
 * Desk Growth (plan v2 Phase 4). OPS or ADMIN. Each module counts its own tables; liveops lines the counts up by IST
 * day. Only per-day totals leave the server: no names, no ids.
 */
@Controller()
export class GrowthController {
  constructor(
    @Inject(PRISMA) private readonly prisma: PrismaClient,
    @Inject(ROLES_API) private readonly roles: RolesApi,
  ) {}

  /**
   * Growth cards (r22): 7, 30 or 90 days. Each card is read on its own and degrades to ok=false with a plain reason, so one
   * failing table never takes the screen down. Aggregates only; nobody is named.
   */
  @Get("v1/desk/growth/insights")
  async insights(@Req() req: HmRequest, @Query() query: unknown) {
    await requirePermission(this.roles, req, "growth.view");
    const range = rangeOf(parse(GrowthRangeQuery, query).days);
    const now = new Date();
    const g = await growthInsights(this.prisma, range, now);
    return { range, days: g.days, cards: g.cards, generatedAt: now.toISOString() };
  }

  @Get("v1/desk/growth")
  async growth(@Req() req: HmRequest) {
    const auth = requireAuth(req);
    if (!auth.roles.includes("OPS") && !auth.roles.includes("ADMIN")) throw new DomainError("FORBIDDEN");
    const now = new Date();
    const { since, days } = growthWindow(now, 30);
    const p = this.prisma;
    const [signups, feed, focusMinutes, proPurchases, practice, studyLog, focus, mocks] = await Promise.all([
      signupsPerDay(p, since),
      feedActivityPerDay(p, since),
      focusMinutesPerDay(p, since),
      proPurchasesPerDay(p, since),
      practiceActiveDays(p, since),
      studyLogActiveDays(p, since),
      focusActiveDays(p, since),
      mockActiveDays(p, since),
    ]);
    const g = composeGrowth(days, {
      signups,
      posts: feed.posts,
      comments: feed.comments,
      focusMinutes,
      proPurchases,
      active: [practice, studyLog, focus, mocks],
    });
    return { ...g, generatedAt: now.toISOString() };
  }
}
