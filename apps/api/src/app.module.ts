import { Module } from "@nestjs/common";
import { APP_FILTER, APP_GUARD, APP_INTERCEPTOR } from "@nestjs/core";
import { PresenceInterceptor } from "./http/squads/presence.interceptor.js";
import { HealthController } from "./health/health.controller.js";
import { AppVersionController } from "./health/app-version.controller.js";
import { AndroidReleaseFeed } from "./health/android-release.js";
import { AuditHttpModule } from "./http/audit/audit.http-module.js";
import { AuthHttpModule } from "./http/auth/auth.http-module.js";
import { BillingHttpModule } from "./http/billing/billing.http-module.js";
import { FeedHttpModule } from "./http/feed/feed.http-module.js";
import { ReferralsHttpModule } from "./http/referrals/referrals.http-module.js";
import { AiHttpModule } from "./http/ai/ai.http-module.js";
import { InstitutionsHttpModule } from "./http/institutions/institutions.http-module.js";
import { GuardianHttpModule } from "./http/guardian/guardian.http-module.js";
import { JobsHttpModule } from "./http/jobs/jobs.http-module.js";
import { TracksHttpModule } from "./http/tracks/tracks.http-module.js";
import { ContentHttpModule } from "./http/content/content.http-module.js";
import { EconomyHttpModule } from "./http/economy/economy.http-module.js";
import { CosmeticsHttpModule } from "./http/economy/cosmetics.http-module.js";
import { GamesHttpModule } from "./http/games/games.http-module.js";
import { SupportHttpModule } from "./http/support/support.http-module.js";
import { ModerationHttpModule } from "./http/moderation/moderation.http-module.js";
import { SquadsHttpModule } from "./http/squads/squads.http-module.js";
import { OpsHttpModule } from "./http/ops/ops.http-module.js";
import { ExamHallHttpModule } from "./http/exam-hall/exam-hall.http-module.js";
import { ExamAlertsHttpModule } from "./http/exams/exam-alerts.http-module.js";
import { ExamsHttpModule } from "./http/exams/exams.http-module.js";
import { ExpoHttpModule } from "./http/expo/expo.http-module.js";
import { MasteryHttpModule } from "./http/mastery/mastery.http-module.js";
import { PlanHttpModule } from "./http/plan/plan.http-module.js";
import { PracticeHttpModule } from "./http/practice/practice.http-module.js";
import { ReadinessHttpModule } from "./http/readiness/readiness.http-module.js";
import { NotificationsHttpModule } from "./http/notifications/notifications.http-module.js";
import { EngagementHttpModule } from "./http/engagement/engagement.http-module.js";
import { RolesHttpModule } from "./http/roles/roles.http-module.js";
import { SyllabusHttpModule } from "./http/syllabus/syllabus.http-module.js";
import { UsersHttpModule } from "./http/users/users.http-module.js";
import { DomainErrorFilter } from "./platform/domain-error.filter.js";
import { IdempotencyInterceptor } from "./platform/idempotency.interceptor.js";
import { DeskWriteAuditInterceptor } from "./platform/desk-audit.interceptor.js";
import { InfraModule } from "./platform/infra.module.js";
import { CLOCK } from "./platform/tokens.js";
import type { Clock } from "@heymey/domain/shared";
import { PlatformGuard } from "./platform/platform.guard.js";

/**
 * Composition root. Each business module has an HTTP adapter in src/http/<module>/ that builds the
 * module API from @heymey/domain and exposes the routes declared in @heymey/contracts.
 * Every request: onRequest hook (X-Request-Id, security headers) -> PlatformGuard (contract lookup -> auth -> rate limits) -> Idempotency
 * -> controller (contract Zod parse -> one use case) -> DomainErrorFilter on any error.
 */
@Module({
  imports: [
    InfraModule,
    AuditHttpModule,
    UsersHttpModule,
    RolesHttpModule,
    AuthHttpModule,
    ExamsHttpModule,
    ExamHallHttpModule,
    ExamAlertsHttpModule,
    NotificationsHttpModule,
    SyllabusHttpModule,
    BillingHttpModule,
    FeedHttpModule,
    ReferralsHttpModule, // plan v2 Phase 4
    AiHttpModule, // AI guard layer, doubt help, Desk usage card
    InstitutionsHttpModule, // plan v2 Phase 8
    GuardianHttpModule, // plan v2 Phase 7
    TracksHttpModule,
    ContentHttpModule,
    MasteryHttpModule,
    PracticeHttpModule,
    ReadinessHttpModule,
    PlanHttpModule, // BOLT-0012
    ExpoHttpModule, // BOLT-0112
    EconomyHttpModule, // BOLT-0113
    CosmeticsHttpModule, // avatars and cosmetics
    GamesHttpModule, // BOLT-0115
    SupportHttpModule, // BOLT-0128
    ModerationHttpModule, // BOLT-0129
    SquadsHttpModule, // BOLT-0133, BOLT-0134
    OpsHttpModule, // BOLT-0130
    EngagementHttpModule, // r23 engagement and analytics
    JobsHttpModule, // plan v2 §8: scheduled jobs
  ],
  controllers: [HealthController, AppVersionController],
  providers: [
    {
      // The newest GitHub APK for the update check, cached 5 minutes per instance.
      provide: AndroidReleaseFeed,
      inject: [CLOCK],
      useFactory: (clock: Clock) => new AndroidReleaseFeed((url, init) => fetch(url, init), () => clock.now().getTime()),
    },
    { provide: APP_GUARD, useClass: PlatformGuard },
    { provide: APP_FILTER, useClass: DomainErrorFilter },
    { provide: APP_INTERCEPTOR, useClass: IdempotencyInterceptor },
    { provide: APP_INTERCEPTOR, useClass: PresenceInterceptor }, // r30: last seen, one write a minute
    { provide: APP_INTERCEPTOR, useClass: DeskWriteAuditInterceptor }, // r22: every Desk write leaves an audit row
  ],
})
export class AppModule {}
