import { Global, Module } from "@nestjs/common";
import type { PrismaClient } from "@heymey/db";
import type { AuditApi } from "@heymey/domain/modules/audit";
import { createModerationModule } from "@heymey/domain/modules/moderation";
import type { UsersApi } from "@heymey/domain/modules/users";
import { AUDIT_API, MODERATION_API, PRISMA, USERS_API } from "../../platform/tokens.js";
import { ModerationController } from "./moderation.controller.js";

/** HTTP adapter for the `moderation` module (BOLT-0129). Global so squads chat can file reports and check limits. */
@Global()
@Module({
  controllers: [ModerationController],
  providers: [
    {
      provide: MODERATION_API,
      inject: [PRISMA, AUDIT_API, USERS_API],
      useFactory: (prisma: PrismaClient, audit: AuditApi, users: UsersApi) =>
        createModerationModule({
          prisma,
          audit,
          people: {
            person: async (id) => {
              const u = await users.getById(id);
              return u && !u.deletedAt ? { displayName: u.nickname, joinedAt: u.createdAt } : null;
            },
            idForEmail: async (email) => {
              const u = await users.findByEmail(email);
              return u && !u.deletedAt ? u.id : null;
            },
          },
        }),
    },
  ],
  exports: [MODERATION_API],
})
export class ModerationHttpModule {}
