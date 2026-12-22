//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class OpsApi {
  OpsApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Exam Alert drafts. Role OPS or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] status:
  Future<Response> alertDraftsWithHttpInfo({ String? status, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/ops/alert-drafts';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (status != null) {
      queryParams.addAll(_queryParams('', 'status', status));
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

  /// Exam Alert drafts. Role OPS or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] status:
  Future<AlertDrafts?> alertDrafts({ String? status, }) async {
    final response = await alertDraftsWithHttpInfo( status: status, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'AlertDrafts',) as AlertDrafts;
    
    }
    return null;
  }

  /// Publish a draft to everyone following the exam. The author cannot approve. Role OPS or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] draftId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> approveAlertDraftWithHttpInfo(String draftId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/ops/alert-drafts/{draftId}/approve'
      .replaceAll('{draftId}', draftId);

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

  /// Publish a draft to everyone following the exam. The author cannot approve. Role OPS or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] draftId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<AlertDraftDecided?> approveAlertDraft(String draftId, String idempotencyKey,) async {
    final response = await approveAlertDraftWithHttpInfo(draftId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'AlertDraftDecided',) as AlertDraftDecided;
    
    }
    return null;
  }

  /// Write an Exam Alert. It must link an official page. A second person publishes it. Role OPS or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [AlertDraftBody] alertDraftBody:
  Future<Response> createAlertDraftWithHttpInfo(String idempotencyKey, { AlertDraftBody? alertDraftBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/ops/alert-drafts';

    // ignore: prefer_final_locals
    Object? postBody = alertDraftBody;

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

  /// Write an Exam Alert. It must link an official page. A second person publishes it. Role OPS or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [AlertDraftBody] alertDraftBody:
  Future<AlertDraft?> createAlertDraft(String idempotencyKey, { AlertDraftBody? alertDraftBody, }) async {
    final response = await createAlertDraftWithHttpInfo(idempotencyKey,  alertDraftBody: alertDraftBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'AlertDraft',) as AlertDraft;
    
    }
    return null;
  }

  /// Build or top up auto mocks from published questions, for one exam or all. done=false means call again. Role OPS or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [BuildMocksBody] buildMocksBody:
  Future<Response> deskBuildMocksWithHttpInfo(String idempotencyKey, { BuildMocksBody? buildMocksBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/ops/mocks/build';

    // ignore: prefer_final_locals
    Object? postBody = buildMocksBody;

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

  /// Build or top up auto mocks from published questions, for one exam or all. done=false means call again. Role OPS or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [BuildMocksBody] buildMocksBody:
  Future<BuildMocksResult?> deskBuildMocks(String idempotencyKey, { BuildMocksBody? buildMocksBody, }) async {
    final response = await deskBuildMocksWithHttpInfo(idempotencyKey,  buildMocksBody: buildMocksBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'BuildMocksResult',) as BuildMocksResult;
    
    }
    return null;
  }

  /// Per exam: topics, topics with lessons, topics with three or more published questions, official paper drafts (pending, auto-checked, approved) and published previous-year questions, sorted by the largest gap. Role OPS or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> deskContentCoverageWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/ops/content-coverage';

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

  /// Per exam: topics, topics with lessons, topics with three or more published questions, official paper drafts (pending, auto-checked, approved) and published previous-year questions, sorted by the largest gap. Role OPS or ADMIN.
  Future<ContentCoverage?> deskContentCoverage() async {
    final response = await deskContentCoverageWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ContentCoverage',) as ContentCoverage;
    
    }
    return null;
  }

  /// Publish, for one exam and in chunks, official-syllabus topics held for review (OPS or ADMIN), or lessons and practice questions waiting in review (ADMIN only). Questions stay labelled \"Practice set, not official\". The changed ids go to the Automation log, which can undo them. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ContentPublishBody] contentPublishBody:
  Future<Response> deskContentPublishWithHttpInfo(String idempotencyKey, { ContentPublishBody? contentPublishBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/ops/content-publish';

    // ignore: prefer_final_locals
    Object? postBody = contentPublishBody;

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

  /// Publish, for one exam and in chunks, official-syllabus topics held for review (OPS or ADMIN), or lessons and practice questions waiting in review (ADMIN only). Questions stay labelled \"Practice set, not official\". The changed ids go to the Automation log, which can undo them. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ContentPublishBody] contentPublishBody:
  Future<ContentPublishResult?> deskContentPublish(String idempotencyKey, { ContentPublishBody? contentPublishBody, }) async {
    final response = await deskContentPublishWithHttpInfo(idempotencyKey,  contentPublishBody: contentPublishBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ContentPublishResult',) as ContentPublishResult;
    
    }
    return null;
  }

  /// Every entry of the distracting apps list, hidden ones too. Role OPS or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> deskDistractingAppsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/ops/distracting-apps';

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

  /// Every entry of the distracting apps list, hidden ones too. Role OPS or ADMIN.
  Future<DeskDistractingAppList?> deskDistractingApps() async {
    final response = await deskDistractingAppsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskDistractingAppList',) as DeskDistractingAppList;
    
    }
    return null;
  }

  /// Per published exam: the paper pattern against the published question pool, live mocks and what is missing. Role OPS or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> deskMockCoverageWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/ops/mocks';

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

  /// Per published exam: the paper pattern against the published question pool, live mocks and what is missing. Role OPS or ADMIN.
  Future<MockCoverage?> deskMockCoverage() async {
    final response = await deskMockCoverageWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'MockCoverage',) as MockCoverage;
    
    }
    return null;
  }

  /// Discard a draft. Role OPS or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] draftId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> discardAlertDraftWithHttpInfo(String draftId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/ops/alert-drafts/{draftId}/discard'
      .replaceAll('{draftId}', draftId);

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

  /// Discard a draft. Role OPS or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] draftId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<AlertDraftDecided?> discardAlertDraft(String draftId, String idempotencyKey,) async {
    final response = await discardAlertDraftWithHttpInfo(draftId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'AlertDraftDecided',) as AlertDraftDecided;
    
    }
    return null;
  }

  /// Who changed a flag, switch or setting, when, and from what to what (from the audit log). Role OPS or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] kind (required):
  ///
  /// * [String] key (required):
  ///
  /// * [int] limit:
  Future<Response> listDeskChangesWithHttpInfo(String kind, String key, { int? limit, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/ops/changes';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

      queryParams.addAll(_queryParams('', 'kind', kind));
      queryParams.addAll(_queryParams('', 'key', key));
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

  /// Who changed a flag, switch or setting, when, and from what to what (from the audit log). Role OPS or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] kind (required):
  ///
  /// * [String] key (required):
  ///
  /// * [int] limit:
  Future<DeskChanges?> listDeskChanges(String kind, String key, { int? limit, }) async {
    final response = await listDeskChangesWithHttpInfo(kind, key,  limit: limit, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskChanges',) as DeskChanges;
    
    }
    return null;
  }

  /// Feature flags and emergency switches. Money flags are shown locked. Role OPS or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listFlagsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/ops/flags';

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

  /// Feature flags and emergency switches. Money flags are shown locked. Role OPS or ADMIN.
  Future<FlagsView?> listFlags() async {
    final response = await listFlagsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FlagsView',) as FlagsView;
    
    }
    return null;
  }

  /// Runtime settings (referral rewards, check-in reward, feed limits, price note) with defaults and ranges. Role OPS or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listSettingsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/ops/settings';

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

  /// Runtime settings (referral rewards, check-in reward, feed limits, price note) with defaults and ranges. Role OPS or ADMIN.
  Future<SettingsList?> listSettings() async {
    final response = await listSettingsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SettingsList',) as SettingsList;
    
    }
    return null;
  }

  /// Ops home: exam changes waiting, alert drafts waiting, alerts sent this week, flags on, watched official pages. Role OPS or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> opsSummaryWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/ops/summary';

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

  /// Ops home: exam changes waiting, alert drafts waiting, alerts sent this week, flags on, watched official pages. Role OPS or ADMIN.
  Future<OpsSummary?> opsSummary() async {
    final response = await opsSummaryWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'OpsSummary',) as OpsSummary;
    
    }
    return null;
  }

  /// Remove one entry. Role OPS or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [RemoveDistractingAppBody] removeDistractingAppBody:
  Future<Response> removeDistractingAppWithHttpInfo(String idempotencyKey, { RemoveDistractingAppBody? removeDistractingAppBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/ops/distracting-apps/remove';

    // ignore: prefer_final_locals
    Object? postBody = removeDistractingAppBody;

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

  /// Remove one entry. Role OPS or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [RemoveDistractingAppBody] removeDistractingAppBody:
  Future<DistractingAppRemoved?> removeDistractingApp(String idempotencyKey, { RemoveDistractingAppBody? removeDistractingAppBody, }) async {
    final response = await removeDistractingAppWithHttpInfo(idempotencyKey,  removeDistractingAppBody: removeDistractingAppBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DistractingAppRemoved',) as DistractingAppRemoved;
    
    }
    return null;
  }

  /// Runs one bounded chunk of a scheduled job (sunday-reports, cleanup, referral-qualify). done=false means call again. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] name (required):
  ///
  /// * [String] xHeymeyJobsSecret (required):
  Future<Response> runJobWithHttpInfo(String name, String xHeymeyJobsSecret,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/internal/jobs/{name}'
      .replaceAll('{name}', name);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'x-heymey-jobs-secret'] = parameterToString(xHeymeyJobsSecret);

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

  /// Runs one bounded chunk of a scheduled job (sunday-reports, cleanup, referral-qualify). done=false means call again. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] name (required):
  ///
  /// * [String] xHeymeyJobsSecret (required):
  Future<JobResult?> runJob(String name, String xHeymeyJobsSecret,) async {
    final response = await runJobWithHttpInfo(name, xHeymeyJobsSecret,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'JobResult',) as JobResult;
    
    }
    return null;
  }

  /// Add or edit one entry. Essential apps (phone, messages, maps, banking, HeyMey) are refused. Role OPS or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SaveDistractingAppBody] saveDistractingAppBody:
  Future<Response> saveDistractingAppWithHttpInfo(String idempotencyKey, { SaveDistractingAppBody? saveDistractingAppBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/ops/distracting-apps';

    // ignore: prefer_final_locals
    Object? postBody = saveDistractingAppBody;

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

  /// Add or edit one entry. Essential apps (phone, messages, maps, banking, HeyMey) are refused. Role OPS or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SaveDistractingAppBody] saveDistractingAppBody:
  Future<DeskDistractingApp?> saveDistractingApp(String idempotencyKey, { SaveDistractingAppBody? saveDistractingAppBody, }) async {
    final response = await saveDistractingAppWithHttpInfo(idempotencyKey,  saveDistractingAppBody: saveDistractingAppBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskDistractingApp',) as DeskDistractingApp;
    
    }
    return null;
  }

  /// Exam Alerts already sent, newest first. Role OPS or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [DateTime] before:
  Future<Response> sentAlertsWithHttpInfo({ DateTime? before, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/ops/alerts';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (before != null) {
      queryParams.addAll(_queryParams('', 'before', before));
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

  /// Exam Alerts already sent, newest first. Role OPS or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [DateTime] before:
  Future<SentAlerts?> sentAlerts({ DateTime? before, }) async {
    final response = await sentAlertsWithHttpInfo( before: before, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SentAlerts',) as SentAlerts;
    
    }
    return null;
  }

  /// Turn a flag on or off. Money flags are refused. Role ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SetFlagBody] setFlagBody:
  Future<Response> setFlagWithHttpInfo(String idempotencyKey, { SetFlagBody? setFlagBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/ops/flags';

    // ignore: prefer_final_locals
    Object? postBody = setFlagBody;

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

  /// Turn a flag on or off. Money flags are refused. Role ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SetFlagBody] setFlagBody:
  Future<FlagSet?> setFlag(String idempotencyKey, { SetFlagBody? setFlagBody, }) async {
    final response = await setFlagWithHttpInfo(idempotencyKey,  setFlagBody: setFlagBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FlagSet',) as FlagSet;
    
    }
    return null;
  }

  /// Change one setting inside its range. Unknown keys are refused. Role ADMIN. Audited with before and after.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SetSettingBody] setSettingBody:
  Future<Response> setSettingWithHttpInfo(String idempotencyKey, { SetSettingBody? setSettingBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/ops/settings';

    // ignore: prefer_final_locals
    Object? postBody = setSettingBody;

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

  /// Change one setting inside its range. Unknown keys are refused. Role ADMIN. Audited with before and after.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SetSettingBody] setSettingBody:
  Future<SettingSet?> setSetting(String idempotencyKey, { SetSettingBody? setSettingBody, }) async {
    final response = await setSettingWithHttpInfo(idempotencyKey,  setSettingBody: setSettingBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SettingSet',) as SettingSet;
    
    }
    return null;
  }

  /// Turn an emergency switch on (reason required) or off. Role OPS or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SetSwitchBody] setSwitchBody:
  Future<Response> setSwitchWithHttpInfo(String idempotencyKey, { SetSwitchBody? setSwitchBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/ops/switches';

    // ignore: prefer_final_locals
    Object? postBody = setSwitchBody;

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

  /// Turn an emergency switch on (reason required) or off. Role OPS or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SetSwitchBody] setSwitchBody:
  Future<SwitchSet?> setSwitch(String idempotencyKey, { SetSwitchBody? setSwitchBody, }) async {
    final response = await setSwitchWithHttpInfo(idempotencyKey,  setSwitchBody: setSwitchBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SwitchSet',) as SwitchSet;
    
    }
    return null;
  }
}
