import { z } from "zod";
import { extendZodWithOpenApi } from "@asteasolutions/zod-to-openapi";

extendZodWithOpenApi(z);

/** Squads (BOLT-0133) and Study Timer (BOLT-0134). */
export const Squad = z
  .object({
    id: z.uuid(),
    name: z.string(),
    description: z.string(),
    examCode: z.string(),
    district: z.string().nullable(),
    language: z.string(),
    isOpen: z.boolean(),
    memberCount: z.int(),
    capacity: z.int(),
    /** One of the in-app group icons (r30), never an uploaded photo. */
    iconKey: z.string(),
    nearby: z.boolean().optional(),
    sameExam: z.boolean().optional(),
    inviteCode: z.string().optional(),
  })
  .openapi("Squad");

export const SquadList = z.object({ items: z.array(Squad) }).openapi("SquadList");

export const DiscoverQuery = z.object({
  scope: z.enum(["nearby", "exam", "all"]).default("nearby"),
  q: z.string().max(40).optional(),
});

export const CreateSquadBody = z
  .object({
    name: z.string().min(3).max(40),
    description: z.string().max(300).default(""),
    examCode: z.string().min(1).max(64),
    district: z.string().max(40).nullish(),
    language: z.enum(["en", "ta"]).optional(),
    isOpen: z.boolean().default(true),
  })
  .strict()
  .openapi("CreateSquadBody");

export const JoinSquadBody = z
  .object({ squadId: z.uuid().optional(), inviteCode: z.string().min(6).max(12).optional() })
  .strict()
  .refine((b) => !!b.squadId !== !!b.inviteCode, "Send squadId or inviteCode")
  .openapi("JoinSquadBody");

export const SquadMemberView = z
  .object({
    userId: z.uuid(),
    displayName: z.string(),
    role: z.string(),
    isMe: z.boolean(),
    studyingNow: z.boolean(),
    studyingSubject: z.string().nullable(),
    weekFocusMinutes: z.int().nullable(),
    showStudying: z.boolean(),
    /** Active now, per that person's last seen setting (r30). */
    online: z.boolean(),
    lastSeenAt: z.iso.datetime().nullable(),
  })
  .openapi("SquadMemberView");

export const SquadDetail = z
  .object({ squad: Squad, members: z.array(SquadMemberView), myShowStudying: z.boolean(), muted: z.boolean(), isAdmin: z.boolean() })
  .openapi("SquadDetail");

export const ShowStudyingBody = z.object({ show: z.boolean() }).strict().openapi("ShowStudyingBody");

export const ChatQuery = z.object({ after: z.iso.datetime().optional(), before: z.iso.datetime().optional() });

export const ChatKind = z.enum(["text", "image", "share", "system"]);

export const ChatReaction = z.object({ emoji: z.string(), count: z.int(), mine: z.boolean() }).openapi("ChatReaction");

export const ChatShareCard = z
  .object({ objectType: z.string(), objectId: z.string(), title: z.string(), subtitle: z.string().nullable() })
  .openapi("ChatShareCard");

export const ChatQuote = z
  .object({ id: z.uuid(), displayName: z.string(), snippet: z.string(), kind: ChatKind })
  .openapi("ChatQuote");

/**
 * One squad message. `tick` is only set on my own messages: sent (one tick), delivered (two ticks) or seen (two yellow
 * ticks, only with read receipts on). `body` and `imageUrl` are null once a message is deleted or hidden by moderation.
 */
export const ChatMessageView = z
  .object({
    id: z.uuid(),
    userId: z.uuid(),
    displayName: z.string(),
    kind: ChatKind,
    body: z.string().nullable(),
    hidden: z.boolean(),
    deleted: z.boolean(),
    mine: z.boolean(),
    createdAt: z.iso.datetime(),
    tick: z.enum(["sent", "delivered", "seen"]).nullable(),
    replyTo: ChatQuote.nullable(),
    forwarded: z.boolean(),
    reactions: z.array(ChatReaction),
    starred: z.boolean(),
    imageUrl: z.string().nullable(),
    share: ChatShareCard.nullable(),
  })
  .openapi("ChatMessageView");

export const ChatPage = z.object({ items: z.array(ChatMessageView), pinned: ChatMessageView.nullable() }).openapi("ChatPage");

export const PostChatBody = z
  .object({
    body: z.string().max(1000).default(""),
    replyToId: z.uuid().nullish(),
    /** From POST /v1/squads/{squadId}/images after the file is uploaded. */
    imageId: z.string().max(60).nullish(),
  })
  .strict()
  .openapi("PostChatBody");

export const ReportChatBody = z
  .object({ reason: z.enum(["harassment", "spam", "hate", "self_harm", "cheating", "other"]), note: z.string().max(500).nullish() })
  .strict()
  .openapi("ReportChatBody");

export const NudgeBody = z.object({ toUserId: z.uuid() }).strict().openapi("NudgeBody");

export const NudgeList = z
  .object({ items: z.array(z.object({ id: z.uuid(), from: z.string(), squadName: z.string(), createdAt: z.iso.datetime() })) })
  .openapi("NudgeList");

export const SquadRanking = z
  .object({
    examCode: z.string(),
    items: z.array(z.object({ squadId: z.uuid(), name: z.string(), district: z.string().nullable(), weekFocusMinutes: z.int(), members: z.int(), mine: z.boolean() })),
  })
  .openapi("SquadRanking");

// ---------------------------------------------------------------- Chats list (Phase 4)

export const ChatInbox = z
  .object({
    items: z.array(
      z.object({
        squadId: z.uuid(),
        name: z.string(),
        examCode: z.string(),
        unread: z.int(),
        iconKey: z.string(),
        muted: z.boolean(),
        last: z
          .object({ displayName: z.string(), body: z.string().nullable(), hidden: z.boolean(), mine: z.boolean(), createdAt: z.iso.datetime() })
          .nullable(),
      }),
    ),
    totalUnread: z.int(),
  })
  .openapi("ChatInbox");

// ---------------------------------------------------------------- Rankings (Phase 4)

export const RankingsQuery = z.object({
  board: z.enum(["hours", "points"]).default("hours"),
  period: z.enum(["week", "month"]).default("week"),
  scope: z.enum(["exam", "district", "squad", "all"]).default("exam"),
  squadId: z.uuid().optional(),
});

export const RankingEntry = z
  .object({ rank: z.int(), displayName: z.string(), avatarId: z.int().nullable(), avatarKey: z.string().nullable().optional(), value: z.int(), isMe: z.boolean() })
  .openapi("RankingEntry");

/**
 * Only real people who opted in (or, for a squad, chose to show their study time), display names only, never padded.
 * `value` is minutes for the hours board and Points earned for the Points board.
 */
export const Rankings = z
  .object({
    board: z.enum(["hours", "points"]),
    period: z.enum(["week", "month"]),
    scope: z.enum(["exam", "district", "squad", "all"]),
    from: z.iso.datetime(),
    to: z.iso.datetime(),
    /** Exam code, district or squad id the board covers; null for "all". */
    scopeKey: z.string().nullable(),
    /** District or squad name; for an exam the app shows its catalogue name. */
    scopeLabel: z.string().nullable(),
    /** Set when the scope cannot be chosen: no main exam, no district or no squad. */
    unavailable: z.enum(["no_exam", "no_district", "no_squad"]).nullable(),
    /** My squads, for the squad picker. */
    squads: z.array(z.object({ id: z.uuid(), name: z.string() })),
    /** I opted in to leaderboards (exam, district and all boards). */
    optedIn: z.boolean(),
    entries: z.array(RankingEntry),
    /** My row, even outside the top list; null when I am not on this board. */
    me: RankingEntry.nullable(),
    total: z.int(),
  })
  .openapi("Rankings");

export const Ok = z.object({ ok: z.boolean() }).openapi("Ok");

// ---------------------------------------------------------------- Study Timer

export const FocusSession = z
  .object({
    id: z.uuid(),
    subject: z.string(),
    mode: z.string(),
    plannedMinutes: z.int(),
    startedAt: z.iso.datetime(),
    endedAt: z.iso.datetime().nullable(),
    focusSeconds: z.int(),
    breakSeconds: z.int(),
    status: z.string(),
  })
  .openapi("FocusSession");

export const CurrentFocus = z.object({ session: FocusSession.nullable() }).openapi("CurrentFocus");

export const StartFocusBody = z
  .object({ subject: z.string().min(2).max(40), mode: z.enum(["pomodoro", "stopwatch"]), plannedMinutes: z.int().min(5).max(900) })
  .strict()
  .openapi("StartFocusBody");

export const FinishFocusBody = z
  .object({
    focusSeconds: z.int().min(0).max(86400),
    breakSeconds: z.int().min(0).max(86400),
    interruptions: z.int().min(0).max(999),
    completed: z.boolean(),
  })
  .strict()
  .openapi("FinishFocusBody");

export const FocusStatsQuery = z.object({ unit: z.enum(["day", "week", "month"]).default("week") });

export const FocusStats = z
  .object({
    unit: z.string(),
    focusSeconds: z.int(),
    breakSeconds: z.int(),
    sessions: z.int(),
    completed: z.int(),
    subjects: z.array(z.object({ subject: z.string(), focusSeconds: z.int() })),
    days: z.array(z.object({ day: z.string(), focusSeconds: z.int() })),
    /** Focus seconds by the India-time hour each session started, 24 entries (0 = midnight). */
    hours: z.array(z.int()).length(24),
    todaySeconds: z.int(),
    goalMinutes: z.int(),
    exams: z.array(z.object({ examCode: z.string(), examDate: z.string().nullable(), daysLeft: z.int().nullable(), isMain: z.boolean() })),
  })
  .openapi("FocusStats");

export const StudyTask = z
  .object({
    id: z.uuid(),
    day: z.string(),
    title: z.string(),
    subject: z.string().nullable(),
    plannedMinutes: z.int().nullable(),
    done: z.boolean(),
    doneAt: z.iso.datetime().nullable(),
  })
  .openapi("StudyTask");

export const TasksQuery = z.object({ day: z.iso.date().optional() });
export const TaskList = z.object({ day: z.string(), items: z.array(StudyTask) }).openapi("TaskList");

export const AddTaskBody = z
  .object({ day: z.iso.date().nullish(), title: z.string().min(2).max(120), subject: z.string().max(40).nullish(), plannedMinutes: z.int().min(5).max(600).nullish() })
  .strict()
  .openapi("AddTaskBody");

export const UpdateTaskBody = z
  .object({ done: z.boolean().optional(), title: z.string().min(2).max(120).optional() })
  .strict()
  .openapi("UpdateTaskBody");

export const FocusGoalBody = z.object({ dailyGoalMinutes: z.int().min(15).max(900) }).strict().openapi("FocusGoalBody");
export const FocusGoal = z.object({ dailyGoalMinutes: z.int() }).openapi("FocusGoal");

/** Group search (top bar). Open and private groups both show; private ones show only name, icon, size and "request to join". */
export const SquadSearchQuery = z.object({ q: z.string().trim().min(2).max(40) }).openapi("SquadSearchQuery");

export const SquadSearchHit = z
  .object({
    squad: Squad.omit({ inviteCode: true }),
    /** none = can ask or join now; pending = I already asked; declined = wait before asking again. */
    joinState: z.enum(["none", "pending", "declined"]),
  })
  .openapi("SquadSearchHit");

export const SquadSearchResult = z.object({ items: z.array(SquadSearchHit) }).openapi("SquadSearchResult");

export const JoinRequestResult = z.object({ status: z.literal("pending") }).openapi("JoinRequestResult");

/** A person waiting to join: display name only. */
export const JoinRequestView = z
  .object({ userId: z.uuid(), displayName: z.string(), createdAt: z.iso.datetime() })
  .openapi("JoinRequestView");

export const JoinRequestList = z.object({ items: z.array(JoinRequestView) }).openapi("JoinRequestList");

export const JoinRequestDecision = z.object({ accepted: z.boolean() }).openapi("JoinRequestDecision");
