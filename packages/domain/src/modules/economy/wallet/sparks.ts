import { DomainError } from "../../../shared/errors.js";
// Kept apart from economy/application on purpose: the firewall test (FW-024) proves progression code never touches Sparks.

/**
 * The Sparks wallet (blueprint §5.3, plan v2 §7). Sparks are ONLY bought: the one way in is a verified payment
 * (`creditPurchase`). Games, check-ins and referrals can never call this. Sparks buy cosmetics only.
 */
export interface SparksStore {
  /** Append-only. False if this idempotency key was already used (a repeated webhook). */
  append(a: { userId: string; delta: number; source: "purchase" | "spend" | "reversal"; reference: string; key: string }): Promise<boolean>;
  /**
   * Atomic spend: in one step, false if the key was already used, else throw NOT_ENOUGH_SPARKS when the balance is below
   * `amount`, else append the debit. Two parallel spends can never both pass the balance check.
   */
  spend(a: { userId: string; amount: number; reference: string; key: string }): Promise<boolean>;
  balance(userId: string): Promise<number>;
  /** True when a spend row exists for the user at or after `since`. */
  spentSince(userId: string, since: Date): Promise<boolean>;
}

export interface SparksWallet {
  /** Credit Sparks for a verified payment. `paymentRef` is the store transaction id. Idempotent. */
  creditPurchase(userId: string, amount: number, paymentRef: string): Promise<boolean>;
  /** A refunded payment takes its Sparks back; the balance may go negative (§17.4). Idempotent. */
  reversePurchase(userId: string, amount: number, paymentRef: string): Promise<boolean>;
  /** Spend on a cosmetic. Refused when the balance is too low. Idempotent per key. */
  spend(userId: string, amount: number, itemId: string, key: string): Promise<boolean>;
  /** Give back a spend (a boost on a post that moderation removed). Idempotent per key. Never creates Sparks from nothing: the amount is what was spent. */
  refundSpend(userId: string, amount: number, itemId: string, key: string): Promise<boolean>;
  balance(userId: string): Promise<number>;
  /** Any Sparks spent at or after `since` (a pack with spent Sparks is not refundable). */
  spentSince(userId: string, since: Date): Promise<boolean>;
}

const positive = (n: number) => {
  if (!Number.isInteger(n) || n <= 0) throw new DomainError("VALIDATION_FAILED", { field: "amount" });
};

export function createSparksWallet(store: SparksStore): SparksWallet {
  return {
    async creditPurchase(userId, amount, paymentRef) {
      positive(amount);
      return store.append({ userId, delta: amount, source: "purchase", reference: paymentRef, key: `purchase:${paymentRef}` });
    },
    async reversePurchase(userId, amount, paymentRef) {
      positive(amount);
      return store.append({ userId, delta: -amount, source: "reversal", reference: paymentRef, key: `reversal:${paymentRef}` });
    },
    async spend(userId, amount, itemId, key) {
      positive(amount);
      return store.spend({ userId, amount, reference: itemId, key: `spend:${key}` });
    },
    async refundSpend(userId, amount, itemId, key) {
      positive(amount);
      return store.append({ userId, delta: amount, source: "reversal", reference: itemId, key: `refund:${key}` });
    },
    balance: (userId) => store.balance(userId),
    spentSince: (userId, since) => store.spentSince(userId, since),
  };
}
