/** Logs why Razorpay refused (its own description, never keys) so a payment failure can be diagnosed from Vercel logs. */
export function logGatewayFailure(where: string, e: unknown): void {
  const err = e as { statusCode?: number; error?: { code?: string; description?: string }; message?: string };
  console.error(`razorpay ${where} failed status=${err.statusCode ?? "?"} code=${err.error?.code ?? "?"} description=${err.error?.description ?? err.message ?? "unknown"}`);
}
