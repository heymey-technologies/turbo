import { createCipheriv, createDecipheriv, randomBytes } from "node:crypto";

/**
 * Direct messages are stored only as AES-256-GCM ciphertext. The key comes from the environment (CHAT_ENCRYPTION_KEY),
 * never from the repo or the database. Every message gets its own random 96-bit nonce, and the chat and sender ids are
 * bound in as additional authenticated data, so a stored message cannot be moved to another chat or another sender.
 * The 16-byte tag is kept at the end of the ciphertext.
 */
export interface ChatCipher {
  readonly keyVersion: number;
  encrypt(plain: string, aad: string): { ciphertext: Buffer; nonce: Buffer; keyVersion: number };
  /** Returns null when the data was changed, belongs elsewhere, or was written with another key. */
  decrypt(m: { ciphertext: Buffer; nonce: Buffer; keyVersion: number }, aad: string): string | null;
}

const TAG_BYTES = 16;
const NONCE_BYTES = 12;

/** A 32 byte key written as 64 hex characters or as base64. Anything else is refused, so a short key never works quietly. */
export function parseChatKey(raw: string): Buffer {
  const v = raw.trim();
  const key = /^[0-9a-fA-F]{64}$/.test(v) ? Buffer.from(v, "hex") : Buffer.from(v, "base64");
  if (key.length !== 32) throw new Error("CHAT_ENCRYPTION_KEY must be 32 bytes (64 hex characters or base64).");
  return key;
}

export function createChatCipher(rawKey: string, keyVersion = 1): ChatCipher {
  const key = parseChatKey(rawKey);
  return {
    keyVersion,
    encrypt(plain, aad) {
      const nonce = randomBytes(NONCE_BYTES);
      const c = createCipheriv("aes-256-gcm", key, nonce, { authTagLength: TAG_BYTES });
      c.setAAD(Buffer.from(aad, "utf8"));
      const body = Buffer.concat([c.update(plain, "utf8"), c.final()]);
      return { ciphertext: Buffer.concat([body, c.getAuthTag()]), nonce, keyVersion };
    },
    decrypt(m, aad) {
      if (m.keyVersion !== keyVersion || m.ciphertext.length < TAG_BYTES || m.nonce.length !== NONCE_BYTES) return null;
      try {
        const d = createDecipheriv("aes-256-gcm", key, m.nonce, { authTagLength: TAG_BYTES });
        d.setAAD(Buffer.from(aad, "utf8"));
        d.setAuthTag(m.ciphertext.subarray(m.ciphertext.length - TAG_BYTES));
        return Buffer.concat([d.update(m.ciphertext.subarray(0, m.ciphertext.length - TAG_BYTES)), d.final()]).toString("utf8");
      } catch {
        return null;
      }
    },
  };
}
