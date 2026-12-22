import { createHmac, randomBytes, randomInt, timingSafeEqual } from "node:crypto";
import { GUARDIAN_POLICY } from "../domain/rules.js";
import type { GuardianCrypto } from "../application/guardian-service.js";

/** HMAC-SHA256 with the server pepper. Hashes are never reversible without it. */
export function nodeGuardianCrypto(pepper: string): GuardianCrypto {
  const code = (n: number) => {
    let s = "";
    for (let i = 0; i < n; i++) s += GUARDIAN_POLICY.alphabet[randomInt(GUARDIAN_POLICY.alphabet.length)];
    return s;
  };
  return {
    hash: (label, value) => createHmac("sha256", pepper).update(`${label}:${value}`).digest("hex"),
    equals: (a, b) => {
      const x = Buffer.from(a);
      const y = Buffer.from(b);
      return x.length === y.length && timingSafeEqual(x, y);
    },
    ref: () => code(GUARDIAN_POLICY.refLength),
    secret: () => code(GUARDIAN_POLICY.secretLength),
    pairingSecret: () => randomBytes(24).toString("base64url"),
  };
}
