import { Module } from "@nestjs/common";
import type { PrismaClient } from "@heymey/db";
import type { AuditApi } from "@heymey/domain/modules/audit";
import { createTracksDesk } from "@heymey/domain/modules/exams";
import { AUDIT_API, PRISMA, TRACKS_DESK_API } from "../../platform/tokens.js";
import { TracksController } from "./tracks.controller.js";

/** Desk Tracks (plan v2 Phase 3). */
@Module({
  controllers: [TracksController],
  providers: [
    {
      provide: TRACKS_DESK_API,
      inject: [PRISMA, AUDIT_API],
      useFactory: (prisma: PrismaClient, audit: AuditApi) => createTracksDesk({ prisma, audit }),
    },
  ],
})
export class TracksHttpModule {}
