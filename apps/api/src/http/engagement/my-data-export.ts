import type { PrismaClient } from "@heymey/db";
import type { AnalyticsApi } from "@heymey/domain/modules/analytics";
import type { EconomyProgressionApi } from "@heymey/domain/modules/economy";
import type { EngagementApi } from "@heymey/domain/modules/engagement";
import type { MasteryApi } from "@heymey/domain/modules/mastery";
import type { NotificationsApi } from "@heymey/domain/modules/notifications";
import type { UsersApi } from "@heymey/domain/modules/users";

export interface ExportDeps {
  prisma: PrismaClient;
  users: UsersApi;
  notifications: NotificationsApi;
  mastery: MasteryApi;
  economy: EconomyProgressionApi;
  engagement: EngagementApi;
  analytics: AnalyticsApi;
}

const POSTS_MAX = 2_000;

/**
 * GET /v1/me/export (DPDP right of access): the learner's own data as JSON. Each section comes from its owning module's
 * API; posts and comments are read here because the feed API pages them for viewers, not for export. Never anyone
 * else's data: other people appear only as ids already linked to the learner (follows).
 */
export async function buildMyDataExport(d: ExportDeps, userId: string, now: Date) {
  const [me, consents, alertSettings, mastery, progress, trophies, profile, milestones, posts, comments, follows] = await Promise.all([
    d.users.getMe(userId),
    d.users.getConsents(userId),
    d.notifications.getSettings(userId),
    d.mastery.summary(userId),
    d.economy.progress(userId),
    d.economy.trophies(userId),
    d.engagement.profile(userId),
    d.engagement.milestones(userId),
    d.prisma.post.findMany({ where: { authorId: userId }, orderBy: { createdAt: "desc" }, take: POSTS_MAX, select: { id: true, kind: true, body: true, imageUrl: true, createdAt: true, hiddenAt: true } }),
    d.prisma.postComment.findMany({ where: { authorId: userId }, orderBy: { createdAt: "desc" }, take: POSTS_MAX, select: { id: true, postId: true, body: true, createdAt: true } }),
    d.prisma.follow.findMany({ where: { followerId: userId }, take: POSTS_MAX, select: { followeeId: true, createdAt: true } }),
  ]);
  return {
    generatedAt: now.toISOString(),
    account: { ...me, consents },
    settings: { alerts: alertSettings },
    progress: { mastery, progress, trophies },
    content: { posts: posts.map((p) => ({ ...p, createdAt: p.createdAt.toISOString(), hiddenAt: p.hiddenAt?.toISOString() ?? null })) },
    engagement: {
      profile,
      milestones: milestones.map((m) => ({ ...m, at: m.at.toISOString() })),
      comments: comments.map((c) => ({ ...c, createdAt: c.createdAt.toISOString() })),
      following: follows.map((f) => ({ ...f, createdAt: f.createdAt.toISOString() })),
      analytics: "Product events are kept 30 days only when you allowed analytics; they hold no personal details.",
    },
  };
}

export const forgetEngagement = (engagement: EngagementApi, analytics: AnalyticsApi, userId: string) =>
  Promise.all([engagement.forgetUser(userId), analytics.forgetUser(userId)]).then(([a, b]) => a + b);
