//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class AuthApi {
  AuthApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Confirm account deletion with a `delete_account` code. 7-day grace period (§38.7).
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeleteAccountBody] deleteAccountBody:
  Future<Response> deleteAccountWithHttpInfo(String idempotencyKey, { DeleteAccountBody? deleteAccountBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/auth/delete-account';

    // ignore: prefer_final_locals
    Object? postBody = deleteAccountBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Confirm account deletion with a `delete_account` code. 7-day grace period (§38.7).
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeleteAccountBody] deleteAccountBody:
  Future<DeleteAccountResponse?> deleteAccount(String idempotencyKey, { DeleteAccountBody? deleteAccountBody, }) async {
    final response = await deleteAccountWithHttpInfo(idempotencyKey,  deleteAccountBody: deleteAccountBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeleteAccountResponse',) as DeleteAccountResponse;
    
    }
    return null;
  }

  /// Remove a passkey (a lost or replaced phone).
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] credentialId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> deletePasskeyWithHttpInfo(String credentialId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/auth/passkeys/{credentialId}'
      .replaceAll('{credentialId}', credentialId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'DELETE',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Remove a passkey (a lost or replaced phone).
  ///
  /// Parameters:
  ///
  /// * [String] credentialId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<OkResponse?> deletePasskey(String credentialId, String idempotencyKey,) async {
    final response = await deletePasskeyWithHttpInfo(credentialId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'OkResponse',) as OkResponse;
    
    }
    return null;
  }

  /// First Desk sign-in: create the authenticator secret for this staff/partner account.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskTotpEnrollBody] deskTotpEnrollBody:
  Future<Response> enrollDeskTotpWithHttpInfo(String idempotencyKey, { DeskTotpEnrollBody? deskTotpEnrollBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/auth/desk/totp/enroll';

    // ignore: prefer_final_locals
    Object? postBody = deskTotpEnrollBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// First Desk sign-in: create the authenticator secret for this staff/partner account.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskTotpEnrollBody] deskTotpEnrollBody:
  Future<DeskTotpEnrollResponse?> enrollDeskTotp(String idempotencyKey, { DeskTotpEnrollBody? deskTotpEnrollBody, }) async {
    final response = await enrollDeskTotpWithHttpInfo(idempotencyKey,  deskTotpEnrollBody: deskTotpEnrollBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskTotpEnrollResponse',) as DeskTotpEnrollResponse;
    
    }
    return null;
  }

  /// Which sign-in options this server has configured.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getSignInMethodsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/auth/methods';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Which sign-in options this server has configured.
  Future<SignInMethods?> getSignInMethods() async {
    final response = await getSignInMethodsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SignInMethods',) as SignInMethods;
    
    }
    return null;
  }

  /// This account's passkeys.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listPasskeysWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/auth/passkeys';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// This account's passkeys.
  Future<PasskeyList?> listPasskeys() async {
    final response = await listPasskeysWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PasskeyList',) as PasskeyList;
    
    }
    return null;
  }

  /// Email + password. Same INVALID_CREDENTIALS answer for an unknown email or a wrong password.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [PasswordLoginBody] passwordLoginBody:
  Future<Response> loginWithPasswordWithHttpInfo(String idempotencyKey, { PasswordLoginBody? passwordLoginBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/auth/password/login';

    // ignore: prefer_final_locals
    Object? postBody = passwordLoginBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Email + password. Same INVALID_CREDENTIALS answer for an unknown email or a wrong password.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [PasswordLoginBody] passwordLoginBody:
  Future<OtpVerifyResponse?> loginWithPassword(String idempotencyKey, { PasswordLoginBody? passwordLoginBody, }) async {
    final response = await loginWithPasswordWithHttpInfo(idempotencyKey,  passwordLoginBody: passwordLoginBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'OtpVerifyResponse',) as OtpVerifyResponse;
    
    }
    return null;
  }

  /// End this session.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> logoutWithHttpInfo(String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/auth/logout';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// End this session.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  Future<OkResponse?> logout(String idempotencyKey,) async {
    final response = await logoutWithHttpInfo(idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'OkResponse',) as OkResponse;
    
    }
    return null;
  }

  /// Log out of all devices.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> logoutAllWithHttpInfo(String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/auth/logout-all';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Log out of all devices.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  Future<OkResponse?> logoutAll(String idempotencyKey,) async {
    final response = await logoutAllWithHttpInfo(idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'OkResponse',) as OkResponse;
    
    }
    return null;
  }

  /// Finish a passkey sign-in.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [PasskeyLoginBody] passkeyLoginBody:
  Future<Response> passkeyLoginWithHttpInfo(String idempotencyKey, { PasskeyLoginBody? passkeyLoginBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/auth/passkey/login';

    // ignore: prefer_final_locals
    Object? postBody = passkeyLoginBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Finish a passkey sign-in.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [PasskeyLoginBody] passkeyLoginBody:
  Future<SessionGranted?> passkeyLogin(String idempotencyKey, { PasskeyLoginBody? passkeyLoginBody, }) async {
    final response = await passkeyLoginWithHttpInfo(idempotencyKey,  passkeyLoginBody: passkeyLoginBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SessionGranted',) as SessionGranted;
    
    }
    return null;
  }

  /// Start a passkey sign-in (discoverable credentials, no email needed).
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> passkeyLoginOptionsWithHttpInfo(String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/auth/passkey/login/options';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Start a passkey sign-in (discoverable credentials, no email needed).
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  Future<PasskeyOptions?> passkeyLoginOptions(String idempotencyKey,) async {
    final response = await passkeyLoginOptionsWithHttpInfo(idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PasskeyOptions',) as PasskeyOptions;
    
    }
    return null;
  }

  /// Finish adding a passkey.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [PasskeyRegisterBody] passkeyRegisterBody:
  Future<Response> passkeyRegisterWithHttpInfo(String idempotencyKey, { PasskeyRegisterBody? passkeyRegisterBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/auth/passkey/register';

    // ignore: prefer_final_locals
    Object? postBody = passkeyRegisterBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Finish adding a passkey.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [PasskeyRegisterBody] passkeyRegisterBody:
  Future<PasskeyRegistered?> passkeyRegister(String idempotencyKey, { PasskeyRegisterBody? passkeyRegisterBody, }) async {
    final response = await passkeyRegisterWithHttpInfo(idempotencyKey,  passkeyRegisterBody: passkeyRegisterBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PasskeyRegistered',) as PasskeyRegistered;
    
    }
    return null;
  }

  /// Start adding a passkey to this account.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> passkeyRegisterOptionsWithHttpInfo(String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/auth/passkey/register/options';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Start adding a passkey to this account.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  Future<PasskeyOptions?> passkeyRegisterOptions(String idempotencyKey,) async {
    final response = await passkeyRegisterOptionsWithHttpInfo(idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PasskeyOptions',) as PasskeyOptions;
    
    }
    return null;
  }

  /// Rotate the refresh token. Re-using an old one revokes the whole session family.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [RefreshBody] refreshBody:
  Future<Response> refreshSessionWithHttpInfo(String idempotencyKey, { RefreshBody? refreshBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/auth/refresh';

    // ignore: prefer_final_locals
    Object? postBody = refreshBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Rotate the refresh token. Re-using an old one revokes the whole session family.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [RefreshBody] refreshBody:
  Future<TokenPair?> refreshSession(String idempotencyKey, { RefreshBody? refreshBody, }) async {
    final response = await refreshSessionWithHttpInfo(idempotencyKey,  refreshBody: refreshBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'TokenPair',) as TokenPair;
    
    }
    return null;
  }

  /// Send a 6-digit code. The answer and its timing are the same whether or not the email has an account. Refusals are RATE_LIMITED (Retry-After), EMAIL_NOT_ALLOWED (throwaway or undeliverable domain), CHALLENGE_REQUIRED (web bot check) and EMAIL_QUOTA_EXHAUSTED (daily send budget used; use Google or a passkey).
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [OtpRequestBody] otpRequestBody:
  Future<Response> requestOtpWithHttpInfo(String idempotencyKey, { OtpRequestBody? otpRequestBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/auth/otp/request';

    // ignore: prefer_final_locals
    Object? postBody = otpRequestBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Send a 6-digit code. The answer and its timing are the same whether or not the email has an account. Refusals are RATE_LIMITED (Retry-After), EMAIL_NOT_ALLOWED (throwaway or undeliverable domain), CHALLENGE_REQUIRED (web bot check) and EMAIL_QUOTA_EXHAUSTED (daily send budget used; use Google or a passkey).
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [OtpRequestBody] otpRequestBody:
  Future<OtpRequestResponse?> requestOtp(String idempotencyKey, { OtpRequestBody? otpRequestBody, }) async {
    final response = await requestOtpWithHttpInfo(idempotencyKey,  otpRequestBody: otpRequestBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'OtpRequestResponse',) as OtpRequestResponse;
    
    }
    return null;
  }

  /// Forgot password: a `password_reset` code + new password. Ends every other session and signs in here.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [PasswordResetBody] passwordResetBody:
  Future<Response> resetPasswordWithHttpInfo(String idempotencyKey, { PasswordResetBody? passwordResetBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/auth/password/reset';

    // ignore: prefer_final_locals
    Object? postBody = passwordResetBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Forgot password: a `password_reset` code + new password. Ends every other session and signs in here.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [PasswordResetBody] passwordResetBody:
  Future<SessionGranted?> resetPassword(String idempotencyKey, { PasswordResetBody? passwordResetBody, }) async {
    final response = await resetPasswordWithHttpInfo(idempotencyKey,  passwordResetBody: passwordResetBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SessionGranted',) as SessionGranted;
    
    }
    return null;
  }

  /// Set the first password, right after the first email code. Change it later with the reset flow.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SetPasswordBody] setPasswordBody:
  Future<Response> setPasswordWithHttpInfo(String idempotencyKey, { SetPasswordBody? setPasswordBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/auth/password/set';

    // ignore: prefer_final_locals
    Object? postBody = setPasswordBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Set the first password, right after the first email code. Change it later with the reset flow.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SetPasswordBody] setPasswordBody:
  Future<OkResponse?> setPassword(String idempotencyKey, { SetPasswordBody? setPasswordBody, }) async {
    final response = await setPasswordWithHttpInfo(idempotencyKey,  setPasswordBody: setPasswordBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'OkResponse',) as OkResponse;
    
    }
    return null;
  }

  /// Continue with Google: a verified Google ID token signs in, or creates the account for a new email.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [GoogleSignInBody] googleSignInBody:
  Future<Response> signInWithGoogleWithHttpInfo(String idempotencyKey, { GoogleSignInBody? googleSignInBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/auth/google';

    // ignore: prefer_final_locals
    Object? postBody = googleSignInBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Continue with Google: a verified Google ID token signs in, or creates the account for a new email.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [GoogleSignInBody] googleSignInBody:
  Future<SessionGranted?> signInWithGoogle(String idempotencyKey, { GoogleSignInBody? googleSignInBody, }) async {
    final response = await signInWithGoogleWithHttpInfo(idempotencyKey,  googleSignInBody: googleSignInBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SessionGranted',) as SessionGranted;
    
    }
    return null;
  }

  /// Try HeyMey without an email (18+ only). Guest sessions last 30 days; sign in with email to keep progress.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [GuestSessionBody] guestSessionBody:
  Future<Response> startGuestSessionWithHttpInfo(String idempotencyKey, { GuestSessionBody? guestSessionBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/auth/guest';

    // ignore: prefer_final_locals
    Object? postBody = guestSessionBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Try HeyMey without an email (18+ only). Guest sessions last 30 days; sign in with email to keep progress.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [GuestSessionBody] guestSessionBody:
  Future<TokenPair?> startGuestSession(String idempotencyKey, { GuestSessionBody? guestSessionBody, }) async {
    final response = await startGuestSessionWithHttpInfo(idempotencyKey,  guestSessionBody: guestSessionBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'TokenPair',) as TokenPair;
    
    }
    return null;
  }

  /// Complete Desk sign-in with the authenticator code.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskTotpVerifyBody] deskTotpVerifyBody:
  Future<Response> verifyDeskTotpWithHttpInfo(String idempotencyKey, { DeskTotpVerifyBody? deskTotpVerifyBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/auth/desk/totp/verify';

    // ignore: prefer_final_locals
    Object? postBody = deskTotpVerifyBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Complete Desk sign-in with the authenticator code.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskTotpVerifyBody] deskTotpVerifyBody:
  Future<SessionGranted?> verifyDeskTotp(String idempotencyKey, { DeskTotpVerifyBody? deskTotpVerifyBody, }) async {
    final response = await verifyDeskTotpWithHttpInfo(idempotencyKey,  deskTotpVerifyBody: deskTotpVerifyBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SessionGranted',) as SessionGranted;
    
    }
    return null;
  }

  /// Exchange email + code for a session bound to this device (or a Desk 2FA challenge). With a guest token it keeps the guest progress (see guestProgress).
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [OtpVerifyBody] otpVerifyBody:
  Future<Response> verifyOtpWithHttpInfo(String idempotencyKey, { OtpVerifyBody? otpVerifyBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/auth/otp/verify';

    // ignore: prefer_final_locals
    Object? postBody = otpVerifyBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Exchange email + code for a session bound to this device (or a Desk 2FA challenge). With a guest token it keeps the guest progress (see guestProgress).
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [OtpVerifyBody] otpVerifyBody:
  Future<OtpVerifyResponse?> verifyOtp(String idempotencyKey, { OtpVerifyBody? otpVerifyBody, }) async {
    final response = await verifyOtpWithHttpInfo(idempotencyKey,  otpVerifyBody: otpVerifyBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'OtpVerifyResponse',) as OtpVerifyResponse;
    
    }
    return null;
  }
}
