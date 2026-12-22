import { Global, Module } from "@nestjs/common";
import type { PrismaClient } from "@heymey/db";
import type { BillingApi } from "@heymey/domain/modules/billing";
import type { AuditApi } from "@heymey/domain/modules/audit";
import { createCosmeticsModule } from "@heymey/domain/modules/economy";
import { cloudinaryFrom } from "../../platform/cloudinary.js";
import type { ApiEnv } from "../../platform/env.js";
import { AUDIT_API, BILLING_API, COSMETICS_API, ENV, PRISMA } from "../../platform/tokens.js";
import { CosmeticsController } from "./cosmetics.controller.js";

/**
 * Cosmetics (avatars, frames, lamp skins, themes, Study Map skins) and the Desk "Sparks and skins" tools. Global because
 * `users` asks it whether an avatar can be used before the account stores the key.
 */
@Global()
@Module({
  controllers: [CosmeticsController],
  providers: [
    {
      provide: COSMETICS_API,
      inject: [PRISMA, AUDIT_API, ENV, BILLING_API],
      useFactory: (prisma: PrismaClient, audit: AuditApi, env: ApiEnv, billing: BillingApi) =>
        createCosmeticsModule({ prisma, audit, cloudName: cloudinaryFrom(env)?.cloudName ?? null, isPro: (u) => billing.isPro(u) }),
    },
  ],
  exports: [COSMETICS_API],
})
export class CosmeticsHttpModule {}
