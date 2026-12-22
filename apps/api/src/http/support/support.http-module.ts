import { Global, Module } from "@nestjs/common";
import type { PrismaClient } from "@heymey/db";
import type { AuditApi } from "@heymey/domain/modules/audit";
import { createSupportModule, createUserDirectoryModule } from "@heymey/domain/modules/support";
import type { UsersApi } from "@heymey/domain/modules/users";
import type { ApiEnv } from "../../platform/env.js";
import { helpImageStorageFrom } from "../../platform/supabase-storage.js";
import { AUDIT_API, ENV, PRISMA, SUPPORT_API, USER_DIRECTORY_API, USERS_API } from "../../platform/tokens.js";
import { SupportController } from "./support.controller.js";
import { UserDirectoryController } from "./user-directory.controller.js";

/** HTTP adapter for the `support` module (BOLT-0128). Names come from users; emails stay masked unless revealed. */
// Global so the jobs module can delete a person's Help photos when their account is erased.
@Global()
@Module({
  controllers: [SupportController, UserDirectoryController],
  providers: [
    {
      provide: SUPPORT_API,
      inject: [PRISMA, AUDIT_API, USERS_API, ENV],
      useFactory: (prisma: PrismaClient, audit: AuditApi, users: UsersApi, env: ApiEnv) =>
        createSupportModule({
          prisma,
          audit,
          images: helpImageStorageFrom(env),
          people: {
            person: async (id) => {
              const u = await users.getById(id);
              return u && !u.deletedAt ? { displayName: u.nickname, email: u.email, joinedAt: u.createdAt } : null;
            },
          },
        }),
    },
    {
      provide: USER_DIRECTORY_API,
      inject: [PRISMA, AUDIT_API],
      useFactory: (prisma: PrismaClient, audit: AuditApi) => createUserDirectoryModule({ prisma, audit }),
    },
  ],
  exports: [SUPPORT_API],
})
export class SupportHttpModule {}
