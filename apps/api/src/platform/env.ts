import { z } from "@heymey/contracts";
import { authEnv, baseEnv, cloudinaryEnv, databaseEnv, httpEnv, emailEnv, jobsEnv, loadEnv, papersEnv, razorpayEnv, supabaseStorageEnv, webhookEnv } from "@heymey/config";

export const apiEnvSchema = baseEnv
  .extend(databaseEnv.shape)
  .extend(emailEnv.shape)
  .extend(authEnv.shape)
  .extend(httpEnv.shape)
  .extend(webhookEnv.shape)
  .extend(papersEnv.shape)
  .extend(cloudinaryEnv.shape)
  .extend(razorpayEnv.shape)
  .extend(jobsEnv.shape)
  .extend(supabaseStorageEnv.shape)
  // r23 push: Firebase Cloud Messaging HTTP v1. Both unset = push off, in-app inbox only.
  .extend({ FCM_PROJECT_ID: z.string().min(1).optional(), FCM_SERVICE_ACCOUNT_JSON: z.string().min(1).optional() })
  // r29 direct messages: 32 bytes as 64 hex characters or base64 (AES-256-GCM). Unset = messages are paused, nothing is stored.
  .extend({ CHAT_ENCRYPTION_KEY: z.string().min(32).optional() });

export type ApiEnv = ReturnType<typeof loadApiEnv>;

export function loadApiEnv(source: Record<string, string | undefined> = process.env) {
  return loadEnv(apiEnvSchema, source);
}
