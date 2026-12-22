//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class GuardianApi {
  GuardianApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// The guardian, signed in with the email the code was sent to, approves. The code, the email and the notice version must all match. 5 wrong tries lock the code.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [GuardianApproveBody] guardianApproveBody:
  Future<Response> approveGuardianRequestWithHttpInfo(String idempotencyKey, { GuardianApproveBody? guardianApproveBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/guardian/approve';

    // ignore: prefer_final_locals
    Object? postBody = guardianApproveBody;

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

  /// The guardian, signed in with the email the code was sent to, approves. The code, the email and the notice version must all match. 5 wrong tries lock the code.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [GuardianApproveBody] guardianApproveBody:
  Future<GuardianApproved?> approveGuardianRequest(String idempotencyKey, { GuardianApproveBody? guardianApproveBody, }) async {
    final response = await approveGuardianRequestWithHttpInfo(idempotencyKey,  guardianApproveBody: guardianApproveBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'GuardianApproved',) as GuardianApproved;
    
    }
    return null;
  }

  /// A young person aged 13 to 17 asks a guardian to approve. Emails the guardian a one-time approval code. Stores no account. Answers the same whether or not the guardian email has an account.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CreateGuardianRequestBody] createGuardianRequestBody:
  Future<Response> createGuardianRequestWithHttpInfo(String idempotencyKey, { CreateGuardianRequestBody? createGuardianRequestBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/guardian/requests';

    // ignore: prefer_final_locals
    Object? postBody = createGuardianRequestBody;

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

  /// A young person aged 13 to 17 asks a guardian to approve. Emails the guardian a one-time approval code. Stores no account. Answers the same whether or not the guardian email has an account.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CreateGuardianRequestBody] createGuardianRequestBody:
  Future<GuardianRequestCreated?> createGuardianRequest(String idempotencyKey, { CreateGuardianRequestBody? createGuardianRequestBody, }) async {
    final response = await createGuardianRequestWithHttpInfo(idempotencyKey,  createGuardianRequestBody: createGuardianRequestBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'GuardianRequestCreated',) as GuardianRequestCreated;
    
    }
    return null;
  }

  /// The guardian says no. The pending request is erased at once.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [GuardianDeclineBody] guardianDeclineBody:
  Future<Response> declineGuardianRequestWithHttpInfo(String idempotencyKey, { GuardianDeclineBody? guardianDeclineBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/guardian/decline';

    // ignore: prefer_final_locals
    Object? postBody = guardianDeclineBody;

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

  /// The guardian says no. The pending request is erased at once.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [GuardianDeclineBody] guardianDeclineBody:
  Future<DeclineGuardianRequest200Response?> declineGuardianRequest(String idempotencyKey, { GuardianDeclineBody? guardianDeclineBody, }) async {
    final response = await declineGuardianRequestWithHttpInfo(idempotencyKey,  guardianDeclineBody: guardianDeclineBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeclineGuardianRequest200Response',) as DeclineGuardianRequest200Response;
    
    }
    return null;
  }

  /// Withdraw consent and delete the child's account (7-day grace like any deletion; the account is closed at once). Needs the emailed code (OTP purpose guardian_action).
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] childId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [GuardianDeleteChildBody] guardianDeleteChildBody:
  Future<Response> deleteGuardianChildWithHttpInfo(String childId, String idempotencyKey, { GuardianDeleteChildBody? guardianDeleteChildBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/guardian/children/{childId}/delete'
      .replaceAll('{childId}', childId);

    // ignore: prefer_final_locals
    Object? postBody = guardianDeleteChildBody;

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

  /// Withdraw consent and delete the child's account (7-day grace like any deletion; the account is closed at once). Needs the emailed code (OTP purpose guardian_action).
  ///
  /// Parameters:
  ///
  /// * [String] childId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [GuardianDeleteChildBody] guardianDeleteChildBody:
  Future<GuardianDeleteChildResult?> deleteGuardianChild(String childId, String idempotencyKey, { GuardianDeleteChildBody? guardianDeleteChildBody, }) async {
    final response = await deleteGuardianChildWithHttpInfo(childId, idempotencyKey,  guardianDeleteChildBody: guardianDeleteChildBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'GuardianDeleteChildResult',) as GuardianDeleteChildResult;
    
    }
    return null;
  }

  /// Guardian link state for a child account (SUPPORT_AGENT or ADMIN). No guardian email or name.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] childId (required):
  Future<Response> deskGuardianLinkWithHttpInfo(String childId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/guardian/{childId}'
      .replaceAll('{childId}', childId);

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

  /// Guardian link state for a child account (SUPPORT_AGENT or ADMIN). No guardian email or name.
  ///
  /// Parameters:
  ///
  /// * [String] childId (required):
  Future<DeskGuardianLink?> deskGuardianLink(String childId,) async {
    final response = await deskGuardianLinkWithHttpInfo(childId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskGuardianLink',) as DeskGuardianLink;
    
    }
    return null;
  }

  /// Revoke a guardian link on the guardian's request: the child's account is closed and scheduled for deletion. Audited with the reason.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] childId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskGuardianRevokeBody] deskGuardianRevokeBody:
  Future<Response> deskGuardianRevokeWithHttpInfo(String childId, String idempotencyKey, { DeskGuardianRevokeBody? deskGuardianRevokeBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/guardian/{childId}/revoke'
      .replaceAll('{childId}', childId);

    // ignore: prefer_final_locals
    Object? postBody = deskGuardianRevokeBody;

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

  /// Revoke a guardian link on the guardian's request: the child's account is closed and scheduled for deletion. Audited with the reason.
  ///
  /// Parameters:
  ///
  /// * [String] childId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskGuardianRevokeBody] deskGuardianRevokeBody:
  Future<DeskGuardianLink?> deskGuardianRevoke(String childId, String idempotencyKey, { DeskGuardianRevokeBody? deskGuardianRevokeBody, }) async {
    final response = await deskGuardianRevokeWithHttpInfo(childId, idempotencyKey,  deskGuardianRevokeBody: deskGuardianRevokeBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskGuardianLink',) as DeskGuardianLink;
    
    }
    return null;
  }

  /// Study hours, lamps and last active. Never messages, posts or answers.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] childId (required):
  Future<Response> getGuardianChildSummaryWithHttpInfo(String childId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/guardian/children/{childId}/summary'
      .replaceAll('{childId}', childId);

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

  /// Study hours, lamps and last active. Never messages, posts or answers.
  ///
  /// Parameters:
  ///
  /// * [String] childId (required):
  Future<GuardianChildSummary?> getGuardianChildSummary(String childId,) async {
    final response = await getGuardianChildSummaryWithHttpInfo(childId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'GuardianChildSummary',) as GuardianChildSummary;
    
    }
    return null;
  }

  /// The consent notice a guardian reads before approving. Versioned; the version is sent back when approving.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getGuardianNoticeWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/guardian/notice';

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

  /// The consent notice a guardian reads before approving. Versioned; the version is sent back when approving.
  Future<GuardianNotice?> getGuardianNotice() async {
    final response = await getGuardianNoticeWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'GuardianNotice',) as GuardianNotice;
    
    }
    return null;
  }

  /// Has the guardian approved yet? The X-Guardian-Pairing header carries '<requestId>.<secret>'.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] xGuardianPairing (required):
  Future<Response> getGuardianRequestStatusWithHttpInfo(String xGuardianPairing,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/guardian/requests/status';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'x-guardian-pairing'] = parameterToString(xGuardianPairing);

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

  /// Has the guardian approved yet? The X-Guardian-Pairing header carries '<requestId>.<secret>'.
  ///
  /// Parameters:
  ///
  /// * [String] xGuardianPairing (required):
  Future<GuardianRequestStatus?> getGuardianRequestStatus(String xGuardianPairing,) async {
    final response = await getGuardianRequestStatusWithHttpInfo(xGuardianPairing,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'GuardianRequestStatus',) as GuardianRequestStatus;
    
    }
    return null;
  }

  /// For an under-18 account: has a guardian approved, and until when the account is restricted.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getMyGuardianWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/guardian';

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

  /// For an under-18 account: has a guardian approved, and until when the account is restricted.
  Future<MyGuardian?> getMyGuardian() async {
    final response = await getMyGuardianWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'MyGuardian',) as MyGuardian;
    
    }
    return null;
  }

  /// The young people this person has approved.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listGuardianChildrenWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/guardian/children';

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

  /// The young people this person has approved.
  Future<GuardianChildList?> listGuardianChildren() async {
    final response = await listGuardianChildrenWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'GuardianChildList',) as GuardianChildList;
    
    }
    return null;
  }

  /// Pause the account: the child is signed out and cannot sign in until it is resumed.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] childId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> pauseGuardianChildWithHttpInfo(String childId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/guardian/children/{childId}/pause'
      .replaceAll('{childId}', childId);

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

  /// Pause the account: the child is signed out and cannot sign in until it is resumed.
  ///
  /// Parameters:
  ///
  /// * [String] childId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<GuardianChild?> pauseGuardianChild(String childId, String idempotencyKey,) async {
    final response = await pauseGuardianChildWithHttpInfo(childId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'GuardianChild',) as GuardianChild;
    
    }
    return null;
  }

  /// Resume a paused account.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] childId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> resumeGuardianChildWithHttpInfo(String childId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/guardian/children/{childId}/resume'
      .replaceAll('{childId}', childId);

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

  /// Resume a paused account.
  ///
  /// Parameters:
  ///
  /// * [String] childId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<GuardianChild?> resumeGuardianChild(String childId, String idempotencyKey,) async {
    final response = await resumeGuardianChildWithHttpInfo(childId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'GuardianChild',) as GuardianChild;
    
    }
    return null;
  }
}
