//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class ModerationApi {
  ModerationApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Appeal a warning or limit once. Another moderator decides.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] sanctionId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [AppealBody] appealBody:
  Future<Response> appealSanctionWithHttpInfo(String sanctionId, String idempotencyKey, { AppealBody? appealBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/sanctions/{sanctionId}/appeal'
      .replaceAll('{sanctionId}', sanctionId);

    // ignore: prefer_final_locals
    Object? postBody = appealBody;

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

  /// Appeal a warning or limit once. Another moderator decides.
  ///
  /// Parameters:
  ///
  /// * [String] sanctionId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [AppealBody] appealBody:
  Future<ModAppeal?> appealSanction(String sanctionId, String idempotencyKey, { AppealBody? appealBody, }) async {
    final response = await appealSanctionWithHttpInfo(sanctionId, idempotencyKey,  appealBody: appealBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ModAppeal',) as ModAppeal;
    
    }
    return null;
  }

  /// Hide or restore up to 100 posts. Hiding needs a community-guideline reason. Role MODERATOR or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskFeedBulkBody] deskFeedBulkBody:
  Future<Response> bulkDeskFeedWithHttpInfo(String idempotencyKey, { DeskFeedBulkBody? deskFeedBulkBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/feed/bulk';

    // ignore: prefer_final_locals
    Object? postBody = deskFeedBulkBody;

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

  /// Hide or restore up to 100 posts. Hiding needs a community-guideline reason. Role MODERATOR or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskFeedBulkBody] deskFeedBulkBody:
  Future<DeskFeedBulkResult?> bulkDeskFeed(String idempotencyKey, { DeskFeedBulkBody? deskFeedBulkBody, }) async {
    final response = await bulkDeskFeedWithHttpInfo(idempotencyKey,  deskFeedBulkBody: deskFeedBulkBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskFeedBulkResult',) as DeskFeedBulkResult;
    
    }
    return null;
  }

  /// Close a study room from Desk (for example after a report). Audited. Role MODERATOR or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] roomId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> deskCloseRoomWithHttpInfo(String roomId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/rooms/{roomId}/close'
      .replaceAll('{roomId}', roomId);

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

  /// Close a study room from Desk (for example after a report). Audited. Role MODERATOR or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] roomId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<RoomDone?> deskCloseRoom(String roomId, String idempotencyKey,) async {
    final response = await deskCloseRoomWithHttpInfo(roomId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'RoomDone',) as RoomDone;
    
    }
    return null;
  }

  /// Hide a post or comment a moderator found. Files a moderation case decided as hide, so learners stop seeing it and the author sees the guideline reason. Audited. Role MODERATOR or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskFeedHideBody] deskFeedHideBody:
  Future<Response> hideDeskFeedItemWithHttpInfo(String idempotencyKey, { DeskFeedHideBody? deskFeedHideBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/feed/hide';

    // ignore: prefer_final_locals
    Object? postBody = deskFeedHideBody;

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

  /// Hide a post or comment a moderator found. Files a moderation case decided as hide, so learners stop seeing it and the author sees the guideline reason. Audited. Role MODERATOR or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskFeedHideBody] deskFeedHideBody:
  Future<DeskFeedHidden?> hideDeskFeedItem(String idempotencyKey, { DeskFeedHideBody? deskFeedHideBody, }) async {
    final response = await hideDeskFeedItemWithHttpInfo(idempotencyKey,  deskFeedHideBody: deskFeedHideBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskFeedHidden',) as DeskFeedHidden;
    
    }
    return null;
  }

  /// Appeals, oldest first. Role MODERATOR or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] status:
  ///
  /// * [int] offset:
  ///
  /// * [int] limit:
  Future<Response> moderationAppealsWithHttpInfo({ String? status, int? offset, int? limit, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/moderation/appeals';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (status != null) {
      queryParams.addAll(_queryParams('', 'status', status));
    }
    if (offset != null) {
      queryParams.addAll(_queryParams('', 'offset', offset));
    }
    if (limit != null) {
      queryParams.addAll(_queryParams('', 'limit', limit));
    }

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

  /// Appeals, oldest first. Role MODERATOR or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] status:
  ///
  /// * [int] offset:
  ///
  /// * [int] limit:
  Future<ModAppealPage?> moderationAppeals({ String? status, int? offset, int? limit, }) async {
    final response = await moderationAppealsWithHttpInfo( status: status, offset: offset, limit: limit, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ModAppealPage',) as ModAppealPage;
    
    }
    return null;
  }

  /// One case with reports and the earlier cases of its author. Role MODERATOR or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] caseId (required):
  Future<Response> moderationCaseWithHttpInfo(String caseId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/moderation/cases/{caseId}'
      .replaceAll('{caseId}', caseId);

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

  /// One case with reports and the earlier cases of its author. Role MODERATOR or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] caseId (required):
  Future<ModCaseDetail?> moderationCase(String caseId,) async {
    final response = await moderationCaseWithHttpInfo(caseId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ModCaseDetail',) as ModCaseDetail;
    
    }
    return null;
  }

  /// Report queue: waiting, auto-flagged or done. Role MODERATOR or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] tab:
  ///
  /// * [String] scope:
  ///
  /// * [int] offset:
  ///
  /// * [int] limit:
  Future<Response> moderationCasesWithHttpInfo({ String? tab, String? scope, int? offset, int? limit, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/moderation/cases';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (tab != null) {
      queryParams.addAll(_queryParams('', 'tab', tab));
    }
    if (scope != null) {
      queryParams.addAll(_queryParams('', 'scope', scope));
    }
    if (offset != null) {
      queryParams.addAll(_queryParams('', 'offset', offset));
    }
    if (limit != null) {
      queryParams.addAll(_queryParams('', 'limit', limit));
    }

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

  /// Report queue: waiting, auto-flagged or done. Role MODERATOR or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] tab:
  ///
  /// * [String] scope:
  ///
  /// * [int] offset:
  ///
  /// * [int] limit:
  Future<ModCasePage?> moderationCases({ String? tab, String? scope, int? offset, int? limit, }) async {
    final response = await moderationCasesWithHttpInfo( tab: tab, scope: scope, offset: offset, limit: limit, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ModCasePage',) as ModCasePage;
    
    }
    return null;
  }

  /// Dismiss, hide, warn, mute, remove from squad or suspend. A Community Guidelines reason is required except to dismiss. Audited. Role MODERATOR or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] caseId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ModDecideBody] modDecideBody:
  Future<Response> moderationDecideWithHttpInfo(String caseId, String idempotencyKey, { ModDecideBody? modDecideBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/moderation/cases/{caseId}/decide'
      .replaceAll('{caseId}', caseId);

    // ignore: prefer_final_locals
    Object? postBody = modDecideBody;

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

  /// Dismiss, hide, warn, mute, remove from squad or suspend. A Community Guidelines reason is required except to dismiss. Audited. Role MODERATOR or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] caseId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ModDecideBody] modDecideBody:
  Future<ModDecided?> moderationDecide(String caseId, String idempotencyKey, { ModDecideBody? modDecideBody, }) async {
    final response = await moderationDecideWithHttpInfo(caseId, idempotencyKey,  modDecideBody: modDecideBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ModDecided',) as ModDecided;
    
    }
    return null;
  }

  /// Uphold or overturn (overturn lifts the limit). The moderator who decided the case cannot decide its appeal. Audited. Role MODERATOR or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] appealId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ModAppealDecideBody] modAppealDecideBody:
  Future<Response> moderationDecideAppealWithHttpInfo(String appealId, String idempotencyKey, { ModAppealDecideBody? modAppealDecideBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/moderation/appeals/{appealId}/decide'
      .replaceAll('{appealId}', appealId);

    // ignore: prefer_final_locals
    Object? postBody = modAppealDecideBody;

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

  /// Uphold or overturn (overturn lifts the limit). The moderator who decided the case cannot decide its appeal. Audited. Role MODERATOR or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] appealId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ModAppealDecideBody] modAppealDecideBody:
  Future<ModAppealDecided?> moderationDecideAppeal(String appealId, String idempotencyKey, { ModAppealDecideBody? modAppealDecideBody, }) async {
    final response = await moderationDecideAppealWithHttpInfo(appealId, idempotencyKey,  modAppealDecideBody: modAppealDecideBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ModAppealDecided',) as ModAppealDecided;
    
    }
    return null;
  }

  /// Lift a limit early. Audited. Role MODERATOR or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] sanctionId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ModLiftBody] modLiftBody:
  Future<Response> moderationLiftWithHttpInfo(String sanctionId, String idempotencyKey, { ModLiftBody? modLiftBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/moderation/sanctions/{sanctionId}/lift'
      .replaceAll('{sanctionId}', sanctionId);

    // ignore: prefer_final_locals
    Object? postBody = modLiftBody;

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

  /// Lift a limit early. Audited. Role MODERATOR or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] sanctionId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ModLiftBody] modLiftBody:
  Future<ModLifted?> moderationLift(String sanctionId, String idempotencyKey, { ModLiftBody? modLiftBody, }) async {
    final response = await moderationLiftWithHttpInfo(sanctionId, idempotencyKey,  modLiftBody: modLiftBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ModLifted',) as ModLifted;
    
    }
    return null;
  }

  /// Find a user by email for their safety record. Audited. Role MODERATOR or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ModLookupBody] modLookupBody:
  Future<Response> moderationLookupWithHttpInfo(String idempotencyKey, { ModLookupBody? modLookupBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/moderation/lookup';

    // ignore: prefer_final_locals
    Object? postBody = modLookupBody;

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

  /// Find a user by email for their safety record. Audited. Role MODERATOR or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ModLookupBody] modLookupBody:
  Future<ModLookup?> moderationLookup(String idempotencyKey, { ModLookupBody? modLookupBody, }) async {
    final response = await moderationLookupWithHttpInfo(idempotencyKey,  modLookupBody: modLookupBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ModLookup',) as ModLookup;
    
    }
    return null;
  }

  /// Moderation counts. Role MODERATOR or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> moderationSummaryWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/moderation/summary';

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

  /// Moderation counts. Role MODERATOR or ADMIN.
  Future<ModSummary?> moderationSummary() async {
    final response = await moderationSummaryWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ModSummary',) as ModSummary;
    
    }
    return null;
  }

  /// Safety record of one user: cases, sanctions and appeals (display name only). Role MODERATOR or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] userId (required):
  Future<Response> moderationUserRecordWithHttpInfo(String userId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/moderation/users/{userId}'
      .replaceAll('{userId}', userId);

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

  /// Safety record of one user: cases, sanctions and appeals (display name only). Role MODERATOR or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] userId (required):
  Future<ModUserRecord?> moderationUserRecord(String userId,) async {
    final response = await moderationUserRecordWithHttpInfo(userId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ModUserRecord',) as ModUserRecord;
    
    }
    return null;
  }

  /// My warnings and limits, with any appeal.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> mySanctionsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/sanctions';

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

  /// My warnings and limits, with any appeal.
  Future<MySanctions?> mySanctions() async {
    final response = await mySanctionsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'MySanctions',) as MySanctions;
    
    }
    return null;
  }

  /// Report a room to moderators and leave it. A room a moderator acts on is hidden and closed to new joins.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] roomId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ReportRoomBody] reportRoomBody:
  Future<Response> reportRoomWithHttpInfo(String roomId, String idempotencyKey, { ReportRoomBody? reportRoomBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/rooms/{roomId}/report'
      .replaceAll('{roomId}', roomId);

    // ignore: prefer_final_locals
    Object? postBody = reportRoomBody;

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

  /// Report a room to moderators and leave it. A room a moderator acts on is hidden and closed to new joins.
  ///
  /// Parameters:
  ///
  /// * [String] roomId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ReportRoomBody] reportRoomBody:
  Future<RoomDone?> reportRoom(String roomId, String idempotencyKey, { ReportRoomBody? reportRoomBody, }) async {
    final response = await reportRoomWithHttpInfo(roomId, idempotencyKey,  reportRoomBody: reportRoomBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'RoomDone',) as RoomDone;
    
    }
    return null;
  }
}
