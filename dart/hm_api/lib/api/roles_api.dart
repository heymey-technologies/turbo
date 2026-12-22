//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class RolesApi {
  RolesApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Role definitions: the catalogue of permissions and what each role holds. Role ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getRoleMatrixWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/admin/role-permissions';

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

  /// Role definitions: the catalogue of permissions and what each role holds. Role ADMIN.
  Future<RoleMatrix?> getRoleMatrix() async {
    final response = await getRoleMatrixWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'RoleMatrix',) as RoleMatrix;
    
    }
    return null;
  }

  /// Admin Desk: give a Desk role by email to an account that already exists (the teammate signs up in the app first). Role ADMIN. Giving ADMIN also needs a reason and a Desk sign-in from the last 30 minutes. Never to yourself. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [GrantStaffRoleBody] grantStaffRoleBody:
  Future<Response> grantStaffRoleWithHttpInfo(String idempotencyKey, { GrantStaffRoleBody? grantStaffRoleBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/admin/staff/grant';

    // ignore: prefer_final_locals
    Object? postBody = grantStaffRoleBody;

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

  /// Admin Desk: give a Desk role by email to an account that already exists (the teammate signs up in the app first). Role ADMIN. Giving ADMIN also needs a reason and a Desk sign-in from the last 30 minutes. Never to yourself. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [GrantStaffRoleBody] grantStaffRoleBody:
  Future<StaffRoleChanged?> grantStaffRole(String idempotencyKey, { GrantStaffRoleBody? grantStaffRoleBody, }) async {
    final response = await grantStaffRoleWithHttpInfo(idempotencyKey,  grantStaffRoleBody: grantStaffRoleBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StaffRoleChanged',) as StaffRoleChanged;
    
    }
    return null;
  }

  /// Admin Desk: everyone with a Desk role and when each role was given. Role ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listStaffWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/admin/staff';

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

  /// Admin Desk: everyone with a Desk role and when each role was given. Role ADMIN.
  Future<StaffList?> listStaff() async {
    final response = await listStaffWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StaffList',) as StaffList;
    
    }
    return null;
  }

  /// Admin Desk: find one account by its exact email, to give it a role. Not a search. Role ADMIN. Audited without the email.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [StaffLookupBody] staffLookupBody:
  Future<Response> lookupStaffByEmailWithHttpInfo({ StaffLookupBody? staffLookupBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/admin/staff/lookup';

    // ignore: prefer_final_locals
    Object? postBody = staffLookupBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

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

  /// Admin Desk: find one account by its exact email, to give it a role. Not a search. Role ADMIN. Audited without the email.
  ///
  /// Parameters:
  ///
  /// * [StaffLookupBody] staffLookupBody:
  Future<StaffLookup?> lookupStaffByEmail({ StaffLookupBody? staffLookupBody, }) async {
    final response = await lookupStaffByEmailWithHttpInfo( staffLookupBody: staffLookupBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StaffLookup',) as StaffLookup;
    
    }
    return null;
  }

  /// Admin Desk: a staff member lost their phone. Removes their authenticator and signs them out; they set up a new one at next sign-in. Role ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ResetStaffTotpBody] resetStaffTotpBody:
  Future<Response> resetStaffAuthenticatorWithHttpInfo(String idempotencyKey, { ResetStaffTotpBody? resetStaffTotpBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/admin/staff/reset-authenticator';

    // ignore: prefer_final_locals
    Object? postBody = resetStaffTotpBody;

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

  /// Admin Desk: a staff member lost their phone. Removes their authenticator and signs them out; they set up a new one at next sign-in. Role ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ResetStaffTotpBody] resetStaffTotpBody:
  Future<StaffTotpReset?> resetStaffAuthenticator(String idempotencyKey, { ResetStaffTotpBody? resetStaffTotpBody, }) async {
    final response = await resetStaffAuthenticatorWithHttpInfo(idempotencyKey,  resetStaffTotpBody: resetStaffTotpBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StaffTotpReset',) as StaffTotpReset;
    
    }
    return null;
  }

  /// Admin Desk: take a Desk role away and end that person's sessions. Never your own role. The last Admin cannot be removed. Removing ADMIN needs a reason and a Desk sign-in from the last 30 minutes. Role ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [RevokeStaffRoleBody] revokeStaffRoleBody:
  Future<Response> revokeStaffRoleWithHttpInfo(String idempotencyKey, { RevokeStaffRoleBody? revokeStaffRoleBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/admin/staff/revoke';

    // ignore: prefer_final_locals
    Object? postBody = revokeStaffRoleBody;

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

  /// Admin Desk: take a Desk role away and end that person's sessions. Never your own role. The last Admin cannot be removed. Removing ADMIN needs a reason and a Desk sign-in from the last 30 minutes. Role ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [RevokeStaffRoleBody] revokeStaffRoleBody:
  Future<StaffRoleChanged?> revokeStaffRole(String idempotencyKey, { RevokeStaffRoleBody? revokeStaffRoleBody, }) async {
    final response = await revokeStaffRoleWithHttpInfo(idempotencyKey,  revokeStaffRoleBody: revokeStaffRoleBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StaffRoleChanged',) as StaffRoleChanged;
    
    }
    return null;
  }

  /// Replace what one role may do. Admin always keeps staff management and audit access. Role ADMIN. Audited with before and after.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SetRolePermissionsBody] setRolePermissionsBody:
  Future<Response> setRolePermissionsWithHttpInfo(String idempotencyKey, { SetRolePermissionsBody? setRolePermissionsBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/admin/role-permissions';

    // ignore: prefer_final_locals
    Object? postBody = setRolePermissionsBody;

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

  /// Replace what one role may do. Admin always keeps staff management and audit access. Role ADMIN. Audited with before and after.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SetRolePermissionsBody] setRolePermissionsBody:
  Future<RolePermissionsSet?> setRolePermissions(String idempotencyKey, { SetRolePermissionsBody? setRolePermissionsBody, }) async {
    final response = await setRolePermissionsWithHttpInfo(idempotencyKey,  setRolePermissionsBody: setRolePermissionsBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'RolePermissionsSet',) as RolePermissionsSet;
    
    }
    return null;
  }

  /// Switch a staff member off or on. Switching off ends their Desk sessions. Never yourself, never the last Admin. Role ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SetStaffEnabledBody] setStaffEnabledBody:
  Future<Response> setStaffEnabledWithHttpInfo(String idempotencyKey, { SetStaffEnabledBody? setStaffEnabledBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/admin/staff/status';

    // ignore: prefer_final_locals
    Object? postBody = setStaffEnabledBody;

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

  /// Switch a staff member off or on. Switching off ends their Desk sessions. Never yourself, never the last Admin. Role ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SetStaffEnabledBody] setStaffEnabledBody:
  Future<StaffEnabledSet?> setStaffEnabled(String idempotencyKey, { SetStaffEnabledBody? setStaffEnabledBody, }) async {
    final response = await setStaffEnabledWithHttpInfo(idempotencyKey,  setStaffEnabledBody: setStaffEnabledBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StaffEnabledSet',) as StaffEnabledSet;
    
    }
    return null;
  }
}
