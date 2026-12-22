import { z } from "../zod.js";

/** `notifications` (blueprint §19.8 Q78, §17.1 step 11, §6, §36): tokens, alert settings, budget, quiet hours. */

export const RegisterPushTokenBody = z
  .object({
    deviceId: z.string().min(8).max(128),
    platform: z.enum(["android", "ios"]),
    token: z.string().min(16).max(4096),
  })
  .openapi("RegisterPushTokenBody");

export const PushTokenAck = z.object({ deviceId: z.string(), registeredAt: z.iso.datetime() }).openapi("PushTokenAck");

/** Minutes after midnight, Asia/Kolkata. */
const MinuteOfDay = z.number().int().min(0).max(1439);

export const AlertSettings = z
  .object({
    studyReminders: z.boolean(),
    examAlerts: z.boolean(),
    /** Offers are opt-in only and also need the `offers` consent (§17.1 step 8, §19.8 Q78). */
    offers: z.boolean(),
    /** New-follower pushes. On by default; older apps that do not send it keep it on. */
    socialAlerts: z.boolean().default(true),
    quietHours: z.object({ enabled: z.boolean(), startMinute: MinuteOfDay, endMinute: MinuteOfDay }),
    morningAlertMinute: MinuteOfDay,
    /** Non-exam alerts per IST day (max 3, §19.8 Q78). */
    dailyLimit: z.number().int().min(0).max(3),
    /** Planned nudges (r23): daily, a few a week (at most 3 in 7 days) or off. Older apps that do not send it keep daily. */
    nudgeFrequency: z.enum(["daily", "few_week", "off"]).optional(),
  })
  .openapi("AlertSettings");

export const PutAlertSettingsBody = AlertSettings.openapi("PutAlertSettingsBody");

/** One thing in the in-app inbox (r22), such as a new follower. Display names only. */
export const Notice = z
  .object({
    id: z.uuid(),
    /** Apps before r23 get only new_follower; newer apps pass all=true and also get nudge and milestone rows. */
    kind: z.enum(["new_follower", "nudge", "milestone", "follow_request", "follow_accepted", "post_reaction", "post_comment", "post_repost", "comment_reply", "comment_mention", "squad_join_request", "squad_join_accepted", "squad_join_declined"]),
    /** The person who caused it, when there is one. The app opens their profile. */
    actorId: z.uuid().nullable(),
    /** DiceBear seed of the person who caused it; null when there is no person or they have no avatar. Display data only. */
    actorAvatarKey: z.string().nullable().optional(),
    title: z.string(),
    body: z.string(),
    createdAt: z.iso.datetime(),
    read: z.boolean(),
    /** App route opened on tap (nudges); null for rows that open a profile. */
    route: z.string().nullable(),
    /** How many people this row stands for ("Asha and 4 others"); 1 for a single event. */
    count: z.int().min(1),
  })
  .openapi("Notice");

export const NoticePage = z
  .object({ items: z.array(Notice), nextCursor: z.string().nullable(), unread: z.number().int().min(0) })
  .openapi("NoticePage");

export const NoticesRead = z.object({ marked: z.number().int().min(0) }).openapi("NoticesRead");

/** Inbox query. all=true returns every kind (r23 apps); without it only the kinds older apps understand. */
export const NoticesQuery = z
  .object({
    cursor: z.string().max(200).optional(),
    limit: z.coerce.number().int().min(1).max(50).default(20),
    all: z.enum(["true", "false"]).optional(),
  })
  .openapi("NoticesQuery");

export const NoticeOpened = z
  .object({ opened: z.boolean(), route: z.string().nullable() })
  .openapi("NoticeOpened");
