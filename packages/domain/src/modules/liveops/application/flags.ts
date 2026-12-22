/**
 * Feature flags and emergency switches (BOLT-0130). Money flags can never be changed from Desk: they need the founder
 * (CLAUDE.md section 3, billing.live). Turning an emergency switch on needs a reason. Every change is audited.
 */
import type { AuditApi } from "../../audit/index.js";
import { DomainError, type Actor } from "../../../shared/index.js";

/** Flags Desk shows even before anyone has set them, with what they do. */
export const KNOWN_FLAGS: Record<string, string> = {
  "billing.live": "Real payments through Razorpay and Play Billing. Founder only.",
  "store.enabled": "Shows the Store tab.",
  "games.clue_poker": "Clue Poker in the Play hub.",
  "games.squad_battles": "Squad Battles.",
  "ai.doubt_help": "AI doubt help in lessons.",
  "squads.chat": "Squad chat.",
  "expo.challenge": "Expo Challenge and sticker codes at the stall.",
  "growth.pro_nudges": "Calm Pro suggestions after a learner's own progress, and the plan screen's value line.",
};

export interface FlagMeta {
  group: string;
  /** What flipping it does, in plain words. */
  effect: string;
  /** The value used while nobody has set it. Features that already work default on, so nothing breaks at deploy. */
  default: boolean;
  /** True only when server code reads it today. Desk says so when it does not. */
  enforced: boolean;
}

export const FLAG_META: Record<string, FlagMeta> = {
  "billing.live": {
    group: "Money",
    effect: "On: checkout charges real money through Razorpay and Play Billing. Off: checkout stays in test mode. Only the founder turns it on, after the live keys are in place.",
    default: false,
    enforced: false,
  },
  "store.enabled": {
    group: "Play and store",
    effect: "On: learners see the Store tab. Off: it is hidden. The store has no server routes yet, so this changes nothing today.",
    default: false,
    enforced: false,
  },
  "games.clue_poker": {
    group: "Play and store",
    effect: "On: Clue Poker appears in the Play hub. Clue Poker is not built yet, so this changes nothing today.",
    default: false,
    enforced: false,
  },
  "games.squad_battles": {
    group: "Play and store",
    effect: "On: squads can start Squad Battles. Squad Battles are not built yet, so this changes nothing today.",
    default: false,
    enforced: false,
  },
  "ai.doubt_help": {
    group: "Learning",
    effect: "On: learners can ask the AI for help with a doubt inside a lesson. The doubt-help screen is not built yet, so this changes nothing today.",
    default: false,
    enforced: false,
  },
  "squads.chat": {
    group: "Community",
    effect: "On: squad members can read and write chat. Off: chat routes answer 'switched off' and the app shows that. Reports and moderation keep working.",
    default: true,
    enforced: true,
  },
  "expo.challenge": {
    group: "Stall",
    effect: "On: the Expo Challenge and sticker codes work. Off: the challenge closes for learners at once; staff can still redeem codes already earned.",
    default: true,
    enforced: true,
  },
  "growth.pro_nudges": {
    group: "Growth",
    effect:
      "On: free learners may see one calm Pro suggestion on Today after something they did, and the plan screen shows the monthly value line. Off: the app goes back to the quiet Pro tile within a few minutes. The app reads this when it opens.",
    default: true,
    enforced: true,
  },
};

export interface SwitchMeta {
  group: string;
  effect: string;
  enforced: boolean;
}

export const SWITCH_META: Record<string, SwitchMeta> = {
  pause_games: {
    group: "Emergency",
    effect: "On: Daily Spin and Confidence Duel stop answering within seconds (the rules page stays readable). Use it when a game misbehaves. Needs a reason, and the reason is shown to staff.",
    enforced: true,
  },
  pause_store: {
    group: "Emergency",
    effect: "On: the store pauses. The store has no server routes yet, so this changes nothing today.",
    enforced: false,
  },
  games_practice_only: {
    group: "Emergency",
    effect: "On: games should run without prizes. The games module does not read this yet, so it changes nothing today.",
    enforced: false,
  },
};

export const KNOWN_SWITCHES: Record<string, string> = {
  pause_games: "Pause all games at once.",
  pause_store: "Pause the store at once.",
  games_practice_only: "Games run in practice mode only (no prizes).",
};

/** Flags that touch money. Desk shows them but never changes them. */
export function isLockedFlag(key: string): boolean {
  return /^(billing|payments|sparks|price|prices)(\.|$)/.test(key) || key.includes("money");
}

export interface FlagRow {
  key: string;
  enabled: boolean;
  updatedBy: string | null;
  updatedAt: Date | null;
}

export interface SwitchRow {
  key: string;
  on: boolean;
  reason: string | null;
  updatedBy: string | null;
  updatedAt: Date | null;
}

export interface FlagStore {
  flags(): Promise<FlagRow[]>;
  setFlag(key: string, enabled: boolean, by: string): Promise<void>;
  switches(): Promise<SwitchRow[]>;
  setSwitch(key: string, on: boolean, reason: string | null, by: string): Promise<void>;
}

export interface FlagDeps {
  store: FlagStore;
  audit: AuditApi;
}

export async function listFlags(d: FlagDeps) {
  const [flags, switches] = await Promise.all([d.store.flags(), d.store.switches()]);
  const byKey = new Map(flags.map((f) => [f.key, f]));
  const keys = [...new Set([...Object.keys(KNOWN_FLAGS), ...flags.map((f) => f.key)])].sort();
  const sw = new Map(switches.map((s) => [s.key, s]));
  return {
    flags: keys.map((key) => ({
      key,
      description: KNOWN_FLAGS[key] ?? "",
      effect: FLAG_META[key]?.effect ?? "Set from Desk. No server code reads this flag yet.",
      group: FLAG_META[key]?.group ?? "Other",
      enabled: byKey.get(key)?.enabled ?? FLAG_META[key]?.default ?? false,
      default: FLAG_META[key]?.default ?? false,
      enforced: FLAG_META[key]?.enforced ?? false,
      locked: isLockedFlag(key),
      updatedBy: byKey.get(key)?.updatedBy ?? null,
      updatedAt: byKey.get(key)?.updatedAt ?? null,
    })),
    switches: Object.keys(KNOWN_SWITCHES).map((key) => ({
      key,
      description: KNOWN_SWITCHES[key] ?? "",
      effect: SWITCH_META[key]?.effect ?? "",
      group: SWITCH_META[key]?.group ?? "Emergency",
      enforced: SWITCH_META[key]?.enforced ?? false,
      on: sw.get(key)?.on ?? false,
      reason: sw.get(key)?.reason ?? null,
      updatedBy: sw.get(key)?.updatedBy ?? null,
      updatedAt: sw.get(key)?.updatedAt ?? null,
    })),
  };
}

export async function setFlag(d: FlagDeps, actor: Actor, key: string, enabled: boolean) {
  if (isLockedFlag(key)) throw new DomainError("FLAG_LOCKED");
  if (!/^[a-z0-9_.]{3,64}$/.test(key)) throw new DomainError("VALIDATION_FAILED", { field: "key" });
  if (!actor.userId) throw new DomainError("FORBIDDEN");
  await d.store.setFlag(key, enabled, actor.userId);
  await d.audit.record({ actor, action: "flag.set", target: `flag:${key}`, after: { enabled } });
  return { key, enabled };
}

export async function setSwitch(d: FlagDeps, actor: Actor, key: string, on: boolean, reason: string | null) {
  if (!(key in KNOWN_SWITCHES)) throw new DomainError("NOT_FOUND");
  const why = reason?.trim() || null;
  if (on && (!why || why.length < 5)) throw new DomainError("VALIDATION_FAILED", { field: "reason" });
  if (!actor.userId) throw new DomainError("FORBIDDEN");
  await d.store.setSwitch(key, on, why, actor.userId);
  await d.audit.record({ actor, action: "switch.set", target: `switch:${key}`, after: { on, reason: why } });
  return { key, on };
}

const READER_CACHE_MS = 15_000;

/**
 * Reads flags and switches for server code (the FlagReader port). One query per instance every 15 seconds. A flag nobody
 * has set uses its default; a failed read uses defaults too, so a database blip never switches a feature off.
 * Names without a dot are emergency switches ("pause_games"), everything else is a flag.
 */
export function createFlagReader(d: { store: FlagStore; clock: { now(): Date } }) {
  let cache: { at: number; flags: Map<string, boolean>; switches: Map<string, boolean> } | null = null;
  const load = async () => {
    const now = d.clock.now().getTime();
    if (!cache || now - cache.at >= READER_CACHE_MS) {
      try {
        const [flags, switches] = await Promise.all([d.store.flags(), d.store.switches()]);
        cache = { at: now, flags: new Map(flags.map((x) => [x.key, x.enabled])), switches: new Map(switches.map((x) => [x.key, x.on])) };
      } catch {
        return { flags: new Map<string, boolean>(), switches: new Map<string, boolean>() };
      }
    }
    return cache;
  };
  return {
    isOn: async (key: string): Promise<boolean> => {
      const c = await load();
      return key in SWITCH_META ? (c.switches.get(key) ?? false) : (c.flags.get(key) ?? FLAG_META[key]?.default ?? false);
    },
    invalidate: () => void (cache = null),
  };
}
