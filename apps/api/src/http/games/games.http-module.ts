import { randomInt } from "node:crypto";
import { Module } from "@nestjs/common";
import type { PrismaClient } from "@heymey/db";
import type { PracticeContentApi } from "@heymey/domain/modules/content";
import type { EconomyProgressionApi } from "@heymey/domain/modules/economy";
import { createGames, PrismaDashRepository, type DashQuestion, type DashQuestionsPort, type DuelQuestionsPort } from "@heymey/domain/modules/games";
import type { Clock, SettingsPort } from "@heymey/domain/shared";
import { CLOCK, ECONOMY_API, GAMES_API, PRACTICE_CONTENT_API, PRISMA, SETTINGS } from "../../platform/tokens.js";
import { GamesController } from "./games.controller.js";

/**
 * Duel questions from content: published, single-choice (one option is chosen with a confidence), random (CSPRNG).
 * Asks for twice as many so multi-choice ones can be dropped.
 */
export function duelQuestions(content: PracticeContentApi): DuelQuestionsPort {
  return {
    async pick(examCode, count) {
      const topicIds = await content.scope({ examCode });
      const qs = await content.pick({ topicIds, count: count * 2 });
      return qs.filter((q) => q.kind === "single_choice").slice(0, count);
    },
    keys: (refs) => content.atVersion(refs),
  };
}

/**
 * Flame Dash pool: published single-choice questions of the exam, with their keys. The domain filters (short, no image) and
 * sorts, so the course does not depend on the order here. Only the first request of a day builds the course; it is then cached.
 */
export function dashQuestions(content: PracticeContentApi): DashQuestionsPort {
  return {
    async pool(examCode): Promise<DashQuestion[]> {
      const topicIds = await content.scope({ examCode });
      const picked = await content.pick({ topicIds, count: 300 });
      const keyed = await content.atVersion(picked.filter((q) => q.kind === "single_choice").map((q) => ({ questionId: q.id, version: q.version })));
      return keyed.map(({ question: q, key }) => ({
        id: q.id, version: q.version, kind: q.kind, stem: q.stem, imageUrl: q.imageUrl, options: q.options.map((o) => ({ id: o.id, text: o.text })),
        correctOptionIds: key.correctOptionIds, explanationMarkdown: key.explanationMarkdown,
      }));
    },
  };
}

/**
 * HTTP adapter for games (BOLT-0115). Composition: Points go through the economy firewall API (Points only), questions
 * come from content, randomness is node:crypto. games never sees billing or entitlements (FW-008).
 */
@Module({
  controllers: [GamesController],
  providers: [
    {
      provide: GAMES_API,
      inject: [PRISMA, CLOCK, ECONOMY_API, PRACTICE_CONTENT_API, SETTINGS],
      useFactory: (prisma: PrismaClient, clock: Clock, economy: EconomyProgressionApi, content: PracticeContentApi, settings: SettingsPort) =>
        createGames({
          prisma,
          clock,
          rewards: { awardPoints: (a) => economy.awardGamePoints(a) },
          questions: duelQuestions(content),
          randomInt: (max) => randomInt(max),
          flameDash: { repo: new PrismaDashRepository(prisma), questions: dashQuestions(content), settings },
        }),
    },
  ],
})
export class GamesHttpModule {}
