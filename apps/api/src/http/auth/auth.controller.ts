import { Body, Controller, Delete, Get, HttpCode, Inject, Param, Post, Req } from "@nestjs/common";
import {
  DeleteAccountBody,
  DeskTotpEnrollBody,
  DeskTotpVerifyBody,
  GuestSessionBody,
  OtpRequestBody,
  OtpVerifyBody,
  RefreshBody,
  GoogleSignInBody,
  PasskeyLoginBody,
  PasskeyRegisterBody,
  PasswordLoginBody,
  PasswordResetBody,
  SetPasswordBody,
} from "@heymey/contracts";
import type { AuthApi } from "@heymey/domain/modules/auth";
import { actorOf, requireAuth, type HmRequest } from "../../platform/request-context.js";
import { AUTH_API } from "../../platform/tokens.js";
import { parse } from "../../platform/zod.js";

const header = (req: HmRequest, name: string): string | null => {
  const v = req.headers[name];
  return typeof v === "string" && v.length <= 64 ? v : null;
};

/** §38 email OTP, §37 sessions, §15 Desk second factor. Thin: contract parse -> one use case. */
@Controller("/v1/auth")
export class AuthController {
  constructor(@Inject(AUTH_API) private readonly auth: AuthApi) {}

  @Post("otp/request")
  @HttpCode(200)
  requestOtp(@Req() req: HmRequest, @Body() body: unknown) {
    const { email, purpose, client, deviceId, challengeToken } = parse(OtpRequestBody, body);
    return this.auth.requestOtp({
      email,
      purpose,
      client,
      deviceId,
      challengeToken,
      callerUserId: req.auth?.userId ?? null,
      // req.ip is the client address only when TRUST_PROXY_HOPS matches the proxy chain (Vercel: 1).
      ip: req.ip,
      appBuild: header(req, "x-hm-app-build"),
      // Written to abuse events only, never used to refuse anyone. Vercel sets it at the edge.
      country: header(req, "x-vercel-ip-country"),
    });
  }

  @Post("otp/verify")
  @HttpCode(200)
  verifyOtp(@Req() req: HmRequest, @Body() body: unknown) {
    return this.auth.verifyOtp({ ...parse(OtpVerifyBody, body), callerUserId: req.auth?.userId ?? null });
  }

  @Post("guest")
  @HttpCode(200)
  startGuestSession(@Body() body: unknown) {
    return this.auth.startGuestSession(parse(GuestSessionBody, body));
  }

  @Post("refresh")
  @HttpCode(200)
  refresh(@Req() req: HmRequest, @Body() body: unknown) {
    return this.auth.refresh(parse(RefreshBody, body).refreshToken, actorOf(req));
  }

  @Post("logout")
  @HttpCode(200)
  logout(@Req() req: HmRequest) {
    return this.auth.logout(requireAuth(req));
  }

  @Post("logout-all")
  @HttpCode(200)
  logoutAll(@Req() req: HmRequest) {
    return this.auth.logoutAll(requireAuth(req).userId, actorOf(req));
  }

  @Post("desk/totp/enroll")
  @HttpCode(200)
  enrollDeskTotp(@Req() req: HmRequest, @Body() body: unknown) {
    return this.auth.enrollDeskTotp(parse(DeskTotpEnrollBody, body).challengeToken, actorOf(req));
  }

  @Post("desk/totp/verify")
  @HttpCode(200)
  verifyDeskTotp(@Req() req: HmRequest, @Body() body: unknown) {
    const { challengeToken, code } = parse(DeskTotpVerifyBody, body);
    return this.auth.verifyDeskTotp(challengeToken, code, actorOf(req));
  }

  // ---------------------------------------------------------------- r24: password, Google, passkeys

  @Get("methods")
  signInMethods() {
    return this.auth.signInMethods();
  }

  @Post("password/login")
  @HttpCode(200)
  loginWithPassword(@Req() req: HmRequest, @Body() body: unknown) {
    return this.auth.loginWithPassword({ ...parse(PasswordLoginBody, body), callerUserId: req.auth?.userId ?? null });
  }

  @Post("password/set")
  @HttpCode(200)
  setPassword(@Req() req: HmRequest, @Body() body: unknown) {
    return this.auth.setPassword(requireAuth(req).userId, parse(SetPasswordBody, body).password, actorOf(req));
  }

  @Post("password/reset")
  @HttpCode(200)
  resetPassword(@Req() req: HmRequest, @Body() body: unknown) {
    return this.auth.resetPassword(parse(PasswordResetBody, body), actorOf(req));
  }

  @Post("google")
  @HttpCode(200)
  signInWithGoogle(@Req() req: HmRequest, @Body() body: unknown) {
    return this.auth.signInWithGoogle({ ...parse(GoogleSignInBody, body), callerUserId: req.auth?.userId ?? null });
  }

  @Post("passkey/register/options")
  @HttpCode(200)
  passkeyRegisterOptions(@Req() req: HmRequest) {
    return this.auth.passkeyRegisterOptions(requireAuth(req).userId);
  }

  @Post("passkey/register")
  @HttpCode(200)
  passkeyRegister(@Req() req: HmRequest, @Body() body: unknown) {
    const { ceremonyId, credential } = parse(PasskeyRegisterBody, body);
    return this.auth.passkeyRegister(requireAuth(req).userId, ceremonyId, credential, actorOf(req));
  }

  @Post("passkey/login/options")
  @HttpCode(200)
  passkeyLoginOptions() {
    return this.auth.passkeyLoginOptions();
  }

  @Post("passkey/login")
  @HttpCode(200)
  passkeyLogin(@Req() req: HmRequest, @Body() body: unknown) {
    return this.auth.passkeyLogin({ ...parse(PasskeyLoginBody, body), callerUserId: req.auth?.userId ?? null });
  }

  @Get("passkeys")
  listPasskeys(@Req() req: HmRequest) {
    return this.auth.listPasskeys(requireAuth(req).userId);
  }

  @Delete("passkeys/:credentialId")
  @HttpCode(200)
  deletePasskey(@Req() req: HmRequest, @Param("credentialId") credentialId: string) {
    return this.auth.deletePasskey(requireAuth(req).userId, credentialId, actorOf(req));
  }

  @Post("delete-account")
  @HttpCode(200)
  deleteAccount(@Req() req: HmRequest, @Body() body: unknown) {
    return this.auth.deleteAccount(requireAuth(req).userId, parse(DeleteAccountBody, body).code, actorOf(req));
  }
}
