// In-memory DirectStore shared by the direct message specs.
import type { DirectChatRow, DirectMemberRow, DirectMessageRow, DirectStore } from "../../src/modules/squads/index.js";

export const id = (n: number) => `00000000-0000-7000-8000-${String(n).padStart(12, "0")}`;

type Privacy = { lastSeenAt: Date | null; lastSeenVisibility: "everyone" | "contacts" | "nobody"; readReceipts: boolean };

export class MemStore implements DirectStore {
  chats: DirectChatRow[] = [];
  members: DirectMemberRow[] = [];
  rows: DirectMessageRow[] = [];
  reacts: { messageId: string; userId: string; emoji: string }[] = [];
  stars = new Set<string>();
  hiddenFor = new Set<string>();
  privacyRows = new Map<string, Privacy>();
  usedImages = new Set<string>();
  private n = 100;
  async chat(i: string) { return this.chats.find((c) => c.id === i) ?? null; }
  async chatOfPair(a: string, b: string) {
    const [lo, hi] = a < b ? [a, b] : [b, a];
    return this.chats.find((c) => c.userLow === lo && c.userHigh === hi) ?? null;
  }
  async createChat(low: string, high: string, disappearSeconds: number, at: Date) {
    const ex = await this.chatOfPair(low, high);
    if (ex) return ex;
    const c: DirectChatRow = { id: id(this.n++), userLow: low, userHigh: high, disappearSeconds, lastMessageAt: null, createdAt: at, pinnedMessageId: null };
    this.chats.push(c);
    for (const u of [low, high]) this.members.push({ chatId: c.id, userId: u, mutedAt: null, clearedAt: null, lastReadAt: null, lastDeliveredAt: null, lastSeenReceiptAt: null });
    return c;
  }
  async member(chatId: string, userId: string) { return this.members.find((m) => m.chatId === chatId && m.userId === userId) ?? null; }
  async updateMember(chatId: string, userId: string, patch: Partial<DirectMemberRow>) {
    Object.assign(this.members.find((m) => m.chatId === chatId && m.userId === userId)!, patch);
  }
  async setDisappear(chatId: string, s: number) { this.chats.find((c) => c.id === chatId)!.disappearSeconds = s; }
  async setPinned(chatId: string, messageId: string | null) { this.chats.find((c) => c.id === chatId)!.pinnedMessageId = messageId; }
  async addMessage(m: Omit<DirectMessageRow, "id" | "hiddenAt" | "deletedAt" | "deletedBy">) {
    const row: DirectMessageRow = { ...m, id: id(this.n++), hiddenAt: null, deletedAt: null, deletedBy: null };
    this.rows.push(row);
    if (m.imagePath) this.usedImages.add(m.imagePath);
    this.chats.find((c) => c.id === m.chatId)!.lastMessageAt = m.createdAt;
    return row;
  }
  private live(chatId: string, now: Date) {
    return this.rows.filter((r) => r.chatId === chatId && (!r.expiresAt || r.expiresAt > now)).sort((a, b) => a.createdAt.getTime() - b.createdAt.getTime());
  }
  async messages(chatId: string, q: { after: Date | null; since: Date | null; now: Date; limit: number }) {
    return this.live(chatId, q.now)
      .filter((r) => (!q.after || r.createdAt > q.after) && (!q.since || r.createdAt > q.since))
      .slice(-q.limit);
  }
  async message(i: string) { return this.rows.find((r) => r.id === i) ?? null; }
  async messagesByIds(ids: string[]) { return this.rows.filter((r) => ids.includes(r.id)); }
  async hide(ids: string[], at: Date) { for (const r of this.rows) if (ids.includes(r.id)) r.hiddenAt = at; }
  async markDeleted(messageId: string, by: string, at: Date) {
    const r = this.rows.find((x) => x.id === messageId)!;
    r.deletedAt = at;
    r.deletedBy = by;
  }
  async reactions(ids: string[]) { return this.reacts.filter((r) => ids.includes(r.messageId)); }
  async setReaction(messageId: string, userId: string, emoji: string | null) {
    this.reacts = this.reacts.filter((r) => !(r.messageId === messageId && r.userId === userId));
    if (emoji) this.reacts.push({ messageId, userId, emoji });
  }
  async starredIds(userId: string, ids: string[]) { return new Set(ids.filter((i) => this.stars.has(`${userId}:${i}`))); }
  async setStar(messageId: string, userId: string, on: boolean) {
    if (on) this.stars.add(`${userId}:${messageId}`);
    else this.stars.delete(`${userId}:${messageId}`);
  }
  async hiddenForMe(userId: string, ids: string[]) { return new Set(ids.filter((i) => this.hiddenFor.has(`${userId}:${i}`))); }
  async hideForMe(messageId: string, userId: string) { this.hiddenFor.add(`${userId}:${messageId}`); }
  async imageUsed(path: string) { return this.usedImages.has(path); }
  async imagePathsInChatsOf(userId: string) {
    const ids = this.chats.filter((c) => c.userLow === userId || c.userHigh === userId).map((c) => c.id);
    return this.rows.flatMap((r) => (ids.includes(r.chatId) && r.imagePath ? [r.imagePath] : []));
  }
  async privacy(ids: string[]) {
    const out = new Map<string, Privacy>();
    for (const i of ids) { const p = this.privacyRows.get(i); if (p) out.set(i, p); }
    return out;
  }
  async inbox(userId: string, now: Date) {
    const out = [];
    for (const me of this.members.filter((m) => m.userId === userId)) {
      const chat = this.chats.find((c) => c.id === me.chatId)!;
      const vis = this.live(chat.id, now).filter((r) => !r.hiddenAt && (!me.clearedAt || r.createdAt > me.clearedAt));
      const last = vis.at(-1) ?? null;
      if (!last) continue;
      out.push({ chat, me, last, unread: vis.filter((r) => r.senderId !== userId && (!me.lastReadAt || r.createdAt > me.lastReadAt)).length });
    }
    return out;
  }
  async purgeExpired(now: Date, limit: number) {
    const gone = this.rows.filter((r) => r.expiresAt && r.expiresAt <= now).slice(0, limit);
    this.rows = this.rows.filter((r) => !gone.includes(r));
    return gone.length;
  }
  async forgetUser(userId: string) {
    const ids = this.chats.filter((c) => c.userLow === userId || c.userHigh === userId).map((c) => c.id);
    const n = this.rows.filter((r) => ids.includes(r.chatId)).length;
    this.rows = this.rows.filter((r) => !ids.includes(r.chatId));
    this.chats = this.chats.filter((c) => !ids.includes(c.id));
    this.members = this.members.filter((m) => !ids.includes(m.chatId));
    return n;
  }
}
