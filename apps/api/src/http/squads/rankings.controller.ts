import { Controller, Get, Inject, Query, Req } from "@nestjs/common";
import { RankingsQuery, type z } from "@heymey/contracts";
import type { EconomyProgressionApi } from "@heymey/domain/modules/economy";
import type { ExamsApi } from "@heymey/domain/modules/exams";
import { istRange, rankBoard, type FocusApi, type RankEntry, type RankPerson } from "@heymey/domain/modules/focus";
import type { SquadsApi } from "@heymey/domain/modules/squads";
import type { UsersApi } from "@heymey/domain/modules/users";
import type { Clock } from "@heymey/domain/shared";
import { type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { CLOCK, ECONOMY_API, EXAMS_API, FOCUS_API, SQUADS_API, USERS_API } from "../../platform/tokens.js";

const BOARD_SIZE = 50;
type Q = z.infer<typeof RankingsQuery>;

const entry = (e: RankEntry) => ({ rank: e.rank, displayName: e.displayName, avatarId: e.avatarId, avatarKey: e.avatarKey ?? null, value: e.value, isMe: e.isMe });

/**
 * Rankings (Phase 4 Social): study hours (focus) or Points earned (economy) for this IST week or month. This controller
 * is the composition root that joins the modules: the audience comes from economy opt-ins (or, for a squad, members
 * who show their study time), names and districts from users, main exams from exams, and the ranking itself from
 * focus. Only real people with a score appear; boards are never padded. District level only, never location.
 *
 * shortcut: profiles and main exams are read one user at a time for people with a score this period. Fine at launch
 * scale; move to a batched users/exams read when boards pass a few thousand people.
 */
@Controller()
export class RankingsController {
  constructor(
    @Inject(FOCUS_API) private readonly focus: FocusApi,
    @Inject(SQUADS_API) private readonly squads: SquadsApi,
    @Inject(USERS_API) private readonly users: UsersApi,
    @Inject(EXAMS_API) private readonly exams: ExamsApi,
    @Inject(ECONOMY_API) private readonly economy: EconomyProgressionApi,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  @Get("v1/rankings")
  async rankings(@Req() req: HmRequest, @Query() query: unknown) {
    const userId = requireAuth(req).userId;
    const q = parse(RankingsQuery, query);
    const { from, to } = istRange(this.clock.now(), q.period);
    const [me, mySquads, optedInIds] = await Promise.all([this.users.getById(userId), this.squads.mine(userId), this.economy.optedInUserIds()]);
    const optedIn = optedInIds.includes(userId);
    const base = {
      board: q.board,
      period: q.period,
      scope: q.scope,
      from: from.toISOString(),
      to: to.toISOString(),
      squads: mySquads.map((s) => ({ id: s.id, name: s.name })),
      optedIn,
    };
    const empty = (scopeKey: string | null, scopeLabel: string | null, unavailable: "no_exam" | "no_district" | "no_squad" | null) => ({
      ...base,
      scopeKey,
      scopeLabel,
      unavailable,
      entries: [],
      me: null,
      total: 0,
    });

    let candidates: string[];
    let scopeKey: string | null = null;
    let scopeLabel: string | null = null;
    let keep: (id: string) => Promise<boolean> = async () => true;
    if (q.scope === "squad") {
      const squad = q.squadId ? mySquads.find((s) => s.id === q.squadId) : mySquads[0];
      if (!squad) return empty(null, null, "no_squad");
      scopeKey = squad.id;
      scopeLabel = squad.name;
      candidates = (await this.squads.visibleMates(userId, squad.id)).filter((m) => m.showStudying).map((m) => m.userId);
    } else {
      candidates = optedInIds;
      if (q.scope === "exam") {
        const main = (await this.exams.getMyExams(userId)).main?.code ?? null;
        if (!main) return empty(null, null, "no_exam");
        scopeKey = main;
        keep = async (id) => (await this.exams.getMyExams(id)).main?.code === main;
      } else if (q.scope === "district") {
        const district = me?.district ?? null;
        if (!district) return empty(null, null, "no_district");
        scopeKey = district;
        scopeLabel = district;
        keep = async (id) => (await this.users.getById(id))?.district === district;
      }
    }

    const scores = await this.scores(q, candidates, from, to);
    const people = new Map<string, RankPerson>();
    const scored = [...scores].filter(([, value]) => value > 0);
    const users = await Promise.all(scored.map(([id]) => this.users.getById(id)));
    for (const [i, [id]] of scored.entries()) {
      const u = users[i];
      if (!u || u.isGuest || u.deletedAt || u.hideFromLeaderboards) continue;
      const name = u.nickname?.trim() || (q.scope === "squad" ? "Aspirant" : "");
      if (!name || !(await keep(id))) continue;
      people.set(id, { displayName: name, avatarId: u.avatarId, avatarKey: u.avatarKey ?? null });
    }
    const board = rankBoard({ scores, people, me: userId, limit: BOARD_SIZE });
    return { ...base, scopeKey, scopeLabel, unavailable: null, entries: board.entries.map(entry), me: board.me ? entry(board.me) : null, total: board.total };
  }

  /** Hours board: whole minutes of finished focus. Points board: Points earned (spending ignored). */
  private async scores(q: Q, ids: string[], from: Date, to: Date): Promise<Map<string, number>> {
    if (!ids.length) return new Map();
    if (q.board === "points") return this.economy.pointsEarned(ids, from, to);
    const { totals } = await this.focus.periodTotals(ids, q.period);
    return new Map([...totals].map(([id, s]) => [id, Math.floor(s / 60)]));
  }
}
