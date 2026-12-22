import { Body, Controller, Get, HttpCode, Inject, Param, Post, Query, Req } from "@nestjs/common";
import {
  AddTaskBody,
  ChatQuery,
  CreateSquadBody,
  DiscoverQuery,
  FinishFocusBody,
  FocusGoalBody,
  FocusStatsQuery,
  JoinRequestDecision,
  JoinSquadBody,
  SquadSearchQuery,
  NudgeBody,
  PostChatBody,
  ReportChatBody,
  ShowStudyingBody,
  StartFocusBody,
  TasksQuery,
  UpdateTaskBody,
  z,
} from "@heymey/contracts";
import type { ExamsApi } from "@heymey/domain/modules/exams";
import type { FocusApi, SessionRow, TaskRow } from "@heymey/domain/modules/focus";
import type { ChatApi, SquadRow, SquadsApi } from "@heymey/domain/modules/squads";
import type { NotificationsApi } from "@heymey/domain/modules/notifications";
import type { UsersApi } from "@heymey/domain/modules/users";
import { type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { chatView } from "./chat.controller.js";
import { CHAT_API, CLOCK, EXAMS_API, FOCUS_API, NOTIFICATIONS_API, SQUADS_API, USERS_API } from "../../platform/tokens.js";
import { DomainError, type Clock } from "@heymey/domain/shared";

const Uuid = z.uuid();
const iso = (d: Date | null) => (d ? d.toISOString() : null);

/** The row from Prisma carries the icon; the squads store type does not list it. */
const iconOf = (s: SquadRow) => (s as SquadRow & { iconKey?: string }).iconKey ?? "lamp";

function squad(s: SquadRow & { nearby?: boolean; sameExam?: boolean }, withInvite = false) {
  return {
    iconKey: iconOf(s),
    id: s.id,
    name: s.name,
    description: s.description,
    examCode: s.examCode,
    district: s.district,
    language: s.language,
    isOpen: s.isOpen,
    memberCount: s.memberCount,
    capacity: s.capacity,
    ...(s.nearby === undefined ? {} : { nearby: s.nearby, sameExam: s.sameExam ?? false }),
    ...(withInvite ? { inviteCode: s.inviteCode } : {}),
  };
}

const session = (s: SessionRow) => ({
  id: s.id,
  subject: s.subject,
  mode: s.mode,
  plannedMinutes: s.plannedMinutes,
  startedAt: s.startedAt.toISOString(),
  endedAt: iso(s.endedAt),
  focusSeconds: s.focusSeconds,
  breakSeconds: s.breakSeconds,
  status: s.status,
});
const task = (t: TaskRow) => ({ ...t, doneAt: iso(t.doneAt), createdAt: undefined });

/**
 * Squads (BOLT-0133) and Study Timer (BOLT-0134). The two modules stay independent: this controller joins squad
 * members with focus data, and reads the user's district (users) and exams (exams) for "near you" suggestions.
 */
@Controller()
export class SquadsController {
  constructor(
    @Inject(SQUADS_API) private readonly squads: SquadsApi,
    @Inject(CHAT_API) private readonly chat: ChatApi,
    @Inject(FOCUS_API) private readonly focus: FocusApi,
    @Inject(USERS_API) private readonly users: UsersApi,
    @Inject(EXAMS_API) private readonly exams: ExamsApi,
    @Inject(CLOCK) private readonly clock: Clock,
    @Inject(NOTIFICATIONS_API) private readonly notifications: NotificationsApi,
  ) {}

  private async pref(userId: string) {
    const [me, mine] = await Promise.all([this.users.getById(userId), this.exams.getMyExams(userId)]);
    const main = mine.main?.code ?? null;
    return { district: me?.district ?? null, examCode: main };
  }

  @Get("v1/squads/discover")
  async discover(@Req() req: HmRequest, @Query() query: unknown) {
    const userId = requireAuth(req).userId;
    const q = parse(DiscoverQuery, query);
    const rows = await this.squads.discover(userId, await this.pref(userId), q.scope, q.q ?? null);
    return { items: rows.map((s) => squad(s)) };
  }

  @Get("v1/squads/search")
  async search(@Req() req: HmRequest, @Query() query: unknown) {
    const userId = requireAuth(req).userId;
    const q = parse(SquadSearchQuery, query);
    const rows = await this.squads.find(userId, q.q);
    return { items: rows.map((r) => ({ squad: squad(r.squad), joinState: r.joinState })) };
  }

  @Post("v1/squads/:squadId/join-requests")
  @HttpCode(200)
  async requestJoin(@Req() req: HmRequest, @Param("squadId") id: string) {
    const auth = requireAuth(req);
    // An approved under-18 account joins only with an invite code, so it cannot ask either.
    if (auth.isMinor === true) throw new DomainError("MINOR_RESTRICTED", { reason: "group_invite_only" });
    const r = await this.squads.requestJoin(auth.userId, parse(Uuid, id));
    if (r.created && r.admins.length) {
      const name = (await this.users.getById(auth.userId))?.nickname ?? "A learner";
      await this.notifications.notifySquadJoinRequest({
        requesterId: auth.userId,
        adminIds: r.admins,
        squadId: r.squad.id,
        squadName: r.squad.name,
        requesterName: name,
        at: r.requestedAt ?? this.clock.now(),
      });
    }
    return { status: "pending" as const };
  }

  @Get("v1/squads/:squadId/join-requests")
  async joinRequests(@Req() req: HmRequest, @Param("squadId") id: string) {
    const rows = await this.squads.pendingRequests(requireAuth(req).userId, parse(Uuid, id));
    return { items: rows.map((r) => ({ ...r, createdAt: r.createdAt.toISOString() })) };
  }

  @Post("v1/squads/:squadId/join-requests/:userId")
  @HttpCode(200)
  async answerJoinRequest(@Req() req: HmRequest, @Param("squadId") id: string, @Param("userId") who: string, @Body() body: unknown) {
    const auth = requireAuth(req);
    const b = parse(JoinRequestDecision, body);
    const squadId = parse(Uuid, id);
    const r = await this.squads.decideRequest(auth.userId, squadId, parse(Uuid, who), b.accepted);
    await this.notifications.notifySquadJoinDecision({ requesterId: r.requesterId, deciderId: auth.userId, squadId, squadName: r.squadName, accepted: r.accepted });
    return { accepted: r.accepted };
  }

  @Get("v1/squads/mine")
  async mine(@Req() req: HmRequest) {
    return { items: (await this.squads.mine(requireAuth(req).userId)).map((s) => squad(s, true)) };
  }

  @Get("v1/squads/ranking")
  async ranking(@Req() req: HmRequest) {
    const userId = requireAuth(req).userId;
    const { examCode } = await this.pref(userId);
    if (!examCode) return { examCode: "", items: [] };
    const [inputs, mine] = await Promise.all([this.squads.rankingInputs(examCode), this.squads.mine(userId)]);
    const totals = await this.focus.weeklyTotals([...new Set(inputs.flatMap((i) => i.visibleUserIds))]);
    const myIds = new Set(mine.map((s) => s.id));
    const items = inputs
      .map((i) => ({
        squadId: i.squad.id,
        name: i.squad.name,
        district: i.squad.district,
        weekFocusMinutes: Math.round(i.visibleUserIds.reduce((a, u) => a + (totals.get(u) ?? 0), 0) / 60),
        members: i.squad.memberCount,
        mine: myIds.has(i.squad.id),
      }))
      .filter((i) => i.weekFocusMinutes > 0 || i.mine)
      .sort((a, b) => b.weekFocusMinutes - a.weekFocusMinutes)
      .slice(0, 50);
    return { examCode, items };
  }

  @Get("v1/squads/chats")
  async chats(@Req() req: HmRequest) {
    const userId = requireAuth(req).userId;
    const r = await this.squads.chats(userId);
    const muted = new Map(await Promise.all(r.items.map(async (i) => [i.squad.id, await this.chat.muted(userId, i.squad.id)] as const)));
    return {
      totalUnread: r.totalUnread,
      items: r.items.map((i) => ({
        squadId: i.squad.id,
        name: i.squad.name,
        examCode: i.squad.examCode,
        unread: i.unread,
        iconKey: iconOf(i.squad),
        muted: muted.get(i.squad.id) ?? false,
        last: i.last ? { ...i.last, createdAt: i.last.createdAt.toISOString() } : null,
      })),
    };
  }

  @Post("v1/squads/:squadId/read")
  @HttpCode(200)
  async read(@Req() req: HmRequest, @Param("squadId") id: string) {
    return this.chat.markRead(requireAuth(req).userId, parse(Uuid, id));
  }

  @Post("v1/squads")
  @HttpCode(200)
  async create(@Req() req: HmRequest, @Body() body: unknown) {
    const b = parse(CreateSquadBody, body);
    const userId = requireAuth(req).userId;
    const created = await this.squads.create(userId, { ...b, language: b.language ?? "en", district: b.district ?? null });
    // A default icon from the in-app set is assigned at creation; admins can change it later.
    const { iconKey } = await this.chat.initSquad(userId, created.id);
    return { ...squad(created, true), iconKey };
  }

  @Post("v1/squads/join")
  @HttpCode(200)
  async join(@Req() req: HmRequest, @Body() body: unknown) {
    const b = parse(JoinSquadBody, body);
    const auth = requireAuth(req);
    return squad(
      await this.squads.join(
        auth.userId,
        {
          ...(b.squadId ? { squadId: b.squadId } : {}),
          ...(b.inviteCode ? { inviteCode: b.inviteCode } : {}),
        },
        { minor: auth.isMinor === true },
      ),
      true,
    );
  }

  @Post("v1/squads/:squadId/leave")
  @HttpCode(200)
  async leave(@Req() req: HmRequest, @Param("squadId") id: string) {
    const r = await this.chat.leave(requireAuth(req).userId, parse(Uuid, id));
    return { ok: true, squadDeleted: r.squadDeleted };
  }

  @Get("v1/squads/:squadId")
  async detail(@Req() req: HmRequest, @Param("squadId") id: string) {
    const userId = requireAuth(req).userId;
    const d = await this.squads.detail(userId, parse(Uuid, id));
    const visible = d.members.filter((m) => m.showStudying || m.isMe).map((m) => m.userId);
    const [now, week] = await Promise.all([this.focus.studyingNow(visible), this.focus.weeklyTotals(visible)]);
    const open = new Set(visible);
    const [presence, meta, muted] = await Promise.all([
      this.chat.presence(userId, d.members.map((m) => m.userId)),
      this.chat.meta(d.squad.id),
      this.chat.muted(userId, d.squad.id),
    ]);
    const seen = new Map(presence.map((p) => [p.userId, p]));
    return {
      squad: { ...squad(d.squad, true), iconKey: meta.iconKey },
      myShowStudying: d.me.showStudying,
      muted,
      isAdmin: d.me.role === "captain" || d.me.role === "admin",
      members: d.members
        .map((m) => ({
          userId: m.userId,
          displayName: m.displayName,
          role: m.role,
          isMe: m.isMe,
          online: seen.get(m.userId)?.online ?? false,
          lastSeenAt: seen.get(m.userId)?.lastSeenAt?.toISOString() ?? null,
          showStudying: m.showStudying,
          studyingNow: open.has(m.userId) && now.has(m.userId),
          studyingSubject: open.has(m.userId) ? (now.get(m.userId)?.subject ?? null) : null,
          weekFocusMinutes: open.has(m.userId) ? Math.round((week.get(m.userId) ?? 0) / 60) : null,
        }))
        .sort((a, b) => Number(b.studyingNow) - Number(a.studyingNow) || (b.weekFocusMinutes ?? -1) - (a.weekFocusMinutes ?? -1)),
    };
  }

  @Post("v1/squads/:squadId/privacy")
  @HttpCode(200)
  async privacy(@Req() req: HmRequest, @Param("squadId") id: string, @Body() body: unknown) {
    await this.squads.setShowStudying(requireAuth(req).userId, parse(Uuid, id), parse(ShowStudyingBody, body).show);
    return { ok: true };
  }

  @Get("v1/squads/:squadId/messages")
  async messages(@Req() req: HmRequest, @Param("squadId") id: string, @Query() query: unknown) {
    const q = parse(ChatQuery, query);
    const r = await this.chat.messages(
      requireAuth(req).userId,
      parse(Uuid, id),
      q.after ? new Date(q.after) : null,
      q.before ? new Date(q.before) : null,
    );
    return { items: r.items.map(chatView), pinned: r.pinned ? chatView(r.pinned) : null };
  }

  @Post("v1/squads/:squadId/messages")
  @HttpCode(200)
  async post(@Req() req: HmRequest, @Param("squadId") id: string, @Body() body: unknown) {
    const b = parse(PostChatBody, body);
    const m = await this.chat.post(requireAuth(req).userId, parse(Uuid, id), { body: b.body, replyToId: b.replyToId ?? null, imageId: b.imageId ?? null });
    return chatView(m);
  }

  @Post("v1/squads/messages/:messageId/report")
  @HttpCode(200)
  async report(@Req() req: HmRequest, @Param("messageId") id: string, @Body() body: unknown) {
    const b = parse(ReportChatBody, body);
    await this.squads.report(requireAuth(req).userId, parse(Uuid, id), b.reason, b.note ?? null);
    return { ok: true };
  }

  @Post("v1/squads/:squadId/nudge")
  @HttpCode(200)
  async nudge(@Req() req: HmRequest, @Param("squadId") id: string, @Body() body: unknown) {
    await this.squads.nudge(requireAuth(req).userId, parse(Uuid, id), parse(NudgeBody, body).toUserId);
    return { ok: true };
  }

  @Get("v1/me/nudges")
  async nudges(@Req() req: HmRequest) {
    const rows = await this.squads.myNudges(requireAuth(req).userId);
    return { items: rows.map((n) => ({ ...n, createdAt: n.createdAt.toISOString() })) };
  }

  @Post("v1/me/nudges/seen")
  @HttpCode(200)
  async seen(@Req() req: HmRequest) {
    await this.squads.seenNudges(requireAuth(req).userId);
    return { ok: true };
  }

  // ---------------------------------------------------------------- Study Timer

  @Get("v1/focus/current")
  async current(@Req() req: HmRequest) {
    const s = await this.focus.current(requireAuth(req).userId);
    return { session: s ? session(s) : null };
  }

  @Post("v1/focus/sessions")
  @HttpCode(200)
  async start(@Req() req: HmRequest, @Body() body: unknown) {
    return session(await this.focus.start(requireAuth(req).userId, parse(StartFocusBody, body)));
  }

  @Post("v1/focus/sessions/:sessionId/finish")
  @HttpCode(200)
  async finish(@Req() req: HmRequest, @Param("sessionId") id: string, @Body() body: unknown) {
    return session(await this.focus.finish(requireAuth(req).userId, parse(Uuid, id), parse(FinishFocusBody, body)));
  }

  @Get("v1/focus/stats")
  async stats(@Req() req: HmRequest, @Query() query: unknown) {
    const userId = requireAuth(req).userId;
    const [s, targets] = await Promise.all([this.focus.stats(userId, parse(FocusStatsQuery, query).unit), this.exams.planTargets(userId)]);
    const today = new Date(this.clock.now().getTime() + 5.5 * 3600 * 1000).toISOString().slice(0, 10);
    const days = (d: string) => Math.round((Date.parse(d) - Date.parse(today)) / 86400000);
    return {
      unit: s.unit,
      focusSeconds: s.focusSeconds,
      breakSeconds: s.breakSeconds,
      sessions: s.sessions,
      completed: s.completed,
      subjects: s.subjects,
      days: s.days,
      todaySeconds: s.todaySeconds,
      goalMinutes: s.goalMinutes,
      exams: targets.map((t) => ({ examCode: t.examCode, examDate: t.examDate, daysLeft: t.examDate ? days(t.examDate) : null, isMain: t.isMain })),
    };
  }

  @Get("v1/focus/tasks")
  async tasks(@Req() req: HmRequest, @Query() query: unknown) {
    const userId = requireAuth(req).userId;
    const day = parse(TasksQuery, query).day ?? null;
    const items = await this.focus.tasks(userId, day);
    return { day: day ?? new Date(this.clock.now().getTime() + 5.5 * 3600 * 1000).toISOString().slice(0, 10), items: items.map(task) };
  }

  @Post("v1/focus/tasks")
  @HttpCode(200)
  async addTask(@Req() req: HmRequest, @Body() body: unknown) {
    return task(await this.focus.addTask(requireAuth(req).userId, parse(AddTaskBody, body)));
  }

  @Post("v1/focus/tasks/:taskId")
  @HttpCode(200)
  async setTask(@Req() req: HmRequest, @Param("taskId") id: string, @Body() body: unknown) {
    return task(await this.focus.setTask(requireAuth(req).userId, parse(Uuid, id), parse(UpdateTaskBody, body)));
  }

  @Post("v1/focus/tasks/:taskId/delete")
  @HttpCode(200)
  async deleteTask(@Req() req: HmRequest, @Param("taskId") id: string) {
    await this.focus.deleteTask(requireAuth(req).userId, parse(Uuid, id));
    return { ok: true };
  }

  @Post("v1/focus/goal")
  @HttpCode(200)
  setGoal(@Req() req: HmRequest, @Body() body: unknown) {
    return this.focus.setGoal(requireAuth(req).userId, parse(FocusGoalBody, body).dailyGoalMinutes);
  }
}
