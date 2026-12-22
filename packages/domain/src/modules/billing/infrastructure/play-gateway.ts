import type { PlayGateway, PlayProductPurchase } from "../application/play.js";

/**
 * Google Play Developer API adapter. Stub until the founder approves Play Billing (docs/playstore/billing.md):
 * it reports `configured` from GOOGLE_PLAY_SERVICE_ACCOUNT_JSON and GOOGLE_PLAY_PACKAGE_NAME, and every call fails,
 * so verifyPlayPurchase answers PAYMENT_GATEWAY_ERROR and never grants.
 *
 * To finish it: sign a service-account JWT (scope https://www.googleapis.com/auth/androidpublisher), exchange it at
 * https://oauth2.googleapis.com/token, then call
 *   GET  https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{pkg}/purchases/products/{productId}/tokens/{token}
 *   POST .../purchases/products/{productId}/tokens/{token}:consume
 * and map purchaseState (0 purchased, 1 cancelled, 2 pending), consumptionState and obfuscatedExternalAccountId.
 */
export class GooglePlayGateway implements PlayGateway {
  constructor(private readonly cfg: { serviceAccountJson?: string | undefined; packageName?: string | undefined }) {}

  get configured() {
    return Boolean(this.cfg.serviceAccountJson && this.cfg.packageName);
  }

  productPurchase(_productId: string, _purchaseToken: string): Promise<PlayProductPurchase> {
    return Promise.reject(new Error("Google Play verification is not implemented yet"));
  }

  consume(_productId: string, _purchaseToken: string): Promise<void> {
    return Promise.reject(new Error("Google Play consume is not implemented yet"));
  }
}

export function googlePlayFromEnv(env: Record<string, string | undefined>): GooglePlayGateway {
  return new GooglePlayGateway({ serviceAccountJson: env.GOOGLE_PLAY_SERVICE_ACCOUNT_JSON, packageName: env.GOOGLE_PLAY_PACKAGE_NAME });
}
