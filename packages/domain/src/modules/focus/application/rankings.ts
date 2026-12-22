/**
 * Rankings read model (Phase 4 Social). Pure: the caller passes scores (study seconds or Points) and the people who may
 * be listed (opted in, named, not hidden). Anyone missing from `people` or with no score is left out; the board is
 * never padded. Equal scores share a rank (1, 2, 2, 4).
 */
export interface RankPerson {
  displayName: string;
  avatarId: number | null;
  avatarKey?: string | null;
}

export interface RankEntry {
  rank: number;
  userId: string;
  displayName: string;
  avatarId: number | null;
  avatarKey?: string | null;
  value: number;
  isMe: boolean;
}

export interface RankBoard {
  entries: RankEntry[];
  /** My row when I am listed and have a score, even outside the top list. */
  me: RankEntry | null;
  /** How many people are on the full board. */
  total: number;
}

export function rankBoard(input: { scores: Map<string, number>; people: Map<string, RankPerson>; me: string; limit: number }): RankBoard {
  const rows = [...input.scores]
    .filter(([id, v]) => v > 0 && input.people.has(id))
    .sort((a, b) => b[1] - a[1] || (a[0] < b[0] ? -1 : 1));
  const all: RankEntry[] = [];
  for (const [userId, value] of rows) {
    const prev = all.at(-1);
    const p = input.people.get(userId) as RankPerson;
    all.push({
      rank: prev && prev.value === value ? prev.rank : all.length + 1,
      userId,
      displayName: p.displayName,
      avatarId: p.avatarId,
      avatarKey: p.avatarKey ?? null,
      value,
      isMe: userId === input.me,
    });
  }
  return { entries: all.slice(0, input.limit), me: all.find((e) => e.isMe) ?? null, total: all.length };
}
