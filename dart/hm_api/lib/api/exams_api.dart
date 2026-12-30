//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class ExamsApi {
  ExamsApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Human-approved: publishes an Exam Alert (exams.notification_published) to followers. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] changeId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ApproveExamChangeBody] approveExamChangeBody:
  Future<Response> approveExamChangeWithHttpInfo(String changeId, String idempotencyKey, { ApproveExamChangeBody? approveExamChangeBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/exam-changes/{changeId}/approve'
      .replaceAll('{changeId}', changeId);

    // ignore: prefer_final_locals
    Object? postBody = approveExamChangeBody;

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

  /// Human-approved: publishes an Exam Alert (exams.notification_published) to followers. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] changeId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ApproveExamChangeBody] approveExamChangeBody:
  Future<ExamChange?> approveExamChange(String changeId, String idempotencyKey, { ApproveExamChangeBody? approveExamChangeBody, }) async {
    final response = await approveExamChangeWithHttpInfo(changeId, idempotencyKey,  approveExamChangeBody: approveExamChangeBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ExamChange',) as ExamChange;
    
    }
    return null;
  }

  /// Eligibility Checker. A pure computation: nothing is stored. Under 18 returns UNDER_18.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [EligibilityCheckBody] eligibilityCheckBody:
  Future<Response> checkEligibilityWithHttpInfo({ EligibilityCheckBody? eligibilityCheckBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/eligibility/check';

    // ignore: prefer_final_locals
    Object? postBody = eligibilityCheckBody;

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

  /// Eligibility Checker. A pure computation: nothing is stored. Under 18 returns UNDER_18.
  ///
  /// Parameters:
  ///
  /// * [EligibilityCheckBody] eligibilityCheckBody:
  Future<EligibilityResult?> checkEligibility({ EligibilityCheckBody? eligibilityCheckBody, }) async {
    final response = await checkEligibilityWithHttpInfo( eligibilityCheckBody: eligibilityCheckBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'EligibilityResult',) as EligibilityResult;
    
    }
    return null;
  }

  /// Write a card. It is saved as a draft. The source must be an https page on an official site. Roles CREATOR, REVIEWER, ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SaveCurrentAffairsBody] saveCurrentAffairsBody:
  Future<Response> createCurrentAffairsWithHttpInfo(String idempotencyKey, { SaveCurrentAffairsBody? saveCurrentAffairsBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/current-affairs';

    // ignore: prefer_final_locals
    Object? postBody = saveCurrentAffairsBody;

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

  /// Write a card. It is saved as a draft. The source must be an https page on an official site. Roles CREATOR, REVIEWER, ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SaveCurrentAffairsBody] saveCurrentAffairsBody:
  Future<DeskCurrentAffairsCard?> createCurrentAffairs(String idempotencyKey, { SaveCurrentAffairsBody? saveCurrentAffairsBody, }) async {
    final response = await createCurrentAffairsWithHttpInfo(idempotencyKey,  saveCurrentAffairsBody: saveCurrentAffairsBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskCurrentAffairsCard',) as DeskCurrentAffairsCard;
    
    }
    return null;
  }

  /// Replace the text of a draft or withdrawn card, which makes it a draft again. A published card must be withdrawn first. Content editors edit their own. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] cardId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SaveCurrentAffairsBody] saveCurrentAffairsBody:
  Future<Response> editCurrentAffairsWithHttpInfo(String cardId, String idempotencyKey, { SaveCurrentAffairsBody? saveCurrentAffairsBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/current-affairs/{cardId}'
      .replaceAll('{cardId}', cardId);

    // ignore: prefer_final_locals
    Object? postBody = saveCurrentAffairsBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'PATCH',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Replace the text of a draft or withdrawn card, which makes it a draft again. A published card must be withdrawn first. Content editors edit their own. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] cardId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SaveCurrentAffairsBody] saveCurrentAffairsBody:
  Future<DeskCurrentAffairsCard?> editCurrentAffairs(String cardId, String idempotencyKey, { SaveCurrentAffairsBody? saveCurrentAffairsBody, }) async {
    final response = await editCurrentAffairsWithHttpInfo(cardId, idempotencyKey,  saveCurrentAffairsBody: saveCurrentAffairsBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskCurrentAffairsCard',) as DeskCurrentAffairsCard;
    
    }
    return null;
  }

  /// Performs an HTTP 'GET /v1/exams/{code}' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] code (required):
  Future<Response> getExamWithHttpInfo(String code,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/exams/{code}'
      .replaceAll('{code}', code);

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

  /// Parameters:
  ///
  /// * [String] code (required):
  Future<ExamDetail?> getExam(String code,) async {
    final response = await getExamWithHttpInfo(code,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ExamDetail',) as ExamDetail;
    
    }
    return null;
  }

  /// Stages, papers and marking schemes (exam-agnostic, ADR-0013). Unverified schemes say so.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] code (required):
  Future<Response> getExamStructureWithHttpInfo(String code,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/exams/{code}/structure'
      .replaceAll('{code}', code);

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

  /// Stages, papers and marking schemes (exam-agnostic, ADR-0013). Unverified schemes say so.
  ///
  /// Parameters:
  ///
  /// * [String] code (required):
  Future<ExamStructure?> getExamStructure(String code,) async {
    final response = await getExamStructureWithHttpInfo(code,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ExamStructure',) as ExamStructure;
    
    }
    return null;
  }

  /// Performs an HTTP 'GET /v1/me/exams' operation and returns the [Response].
  Future<Response> getMyExamsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/exams';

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

  Future<UserExams?> getMyExams() async {
    final response = await getMyExamsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'UserExams',) as UserExams;
    
    }
    return null;
  }

  /// Published cards from the last 60 days for the exams I follow and for every exam, newest event first. A change in Desk can take 5 minutes to show.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [CurrentAffairsCategory] category:
  ///
  /// * [String] cursor:
  ///
  /// * [int] limit:
  Future<Response> listCurrentAffairsWithHttpInfo({ CurrentAffairsCategory? category, String? cursor, int? limit, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/current-affairs';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (category != null) {
      queryParams.addAll(_queryParams('', 'category', category));
    }
    if (cursor != null) {
      queryParams.addAll(_queryParams('', 'cursor', cursor));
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

  /// Published cards from the last 60 days for the exams I follow and for every exam, newest event first. A change in Desk can take 5 minutes to show.
  ///
  /// Parameters:
  ///
  /// * [CurrentAffairsCategory] category:
  ///
  /// * [String] cursor:
  ///
  /// * [int] limit:
  Future<CurrentAffairsPage?> listCurrentAffairs({ CurrentAffairsCategory? category, String? cursor, int? limit, }) async {
    final response = await listCurrentAffairsWithHttpInfo( category: category, cursor: cursor, limit: limit, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CurrentAffairsPage',) as CurrentAffairsPage;
    
    }
    return null;
  }

  /// Cards of every status. Content editors see their own. Roles CREATOR, REVIEWER, ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [CurrentAffairsStatus] status:
  ///
  /// * [String] cursor:
  ///
  /// * [int] limit:
  Future<Response> listDeskCurrentAffairsWithHttpInfo({ CurrentAffairsStatus? status, String? cursor, int? limit, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/current-affairs';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (status != null) {
      queryParams.addAll(_queryParams('', 'status', status));
    }
    if (cursor != null) {
      queryParams.addAll(_queryParams('', 'cursor', cursor));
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

  /// Cards of every status. Content editors see their own. Roles CREATOR, REVIEWER, ADMIN.
  ///
  /// Parameters:
  ///
  /// * [CurrentAffairsStatus] status:
  ///
  /// * [String] cursor:
  ///
  /// * [int] limit:
  Future<DeskCurrentAffairsPage?> listDeskCurrentAffairs({ CurrentAffairsStatus? status, String? cursor, int? limit, }) async {
    final response = await listDeskCurrentAffairsWithHttpInfo( status: status, cursor: cursor, limit: limit, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskCurrentAffairsPage',) as DeskCurrentAffairsPage;
    
    }
    return null;
  }

  /// Desk Tracks (plan v2): every exam in the catalogue with its review state. Role OPS or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listDeskTracksWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/tracks';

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

  /// Desk Tracks (plan v2): every exam in the catalogue with its review state. Role OPS or ADMIN.
  Future<DeskTrackList?> listDeskTracks() async {
    final response = await listDeskTracksWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskTrackList',) as DeskTrackList;
    
    }
    return null;
  }

  /// Ops queue of official-site changes waiting for a human check. Role OPS or ADMIN (checked in the handler).
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [ExamChangeStatus] status:
  ///
  /// * [String] cursor:
  ///
  /// * [int] limit:
  Future<Response> listExamChangesWithHttpInfo({ ExamChangeStatus? status, String? cursor, int? limit, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/exam-changes';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (status != null) {
      queryParams.addAll(_queryParams('', 'status', status));
    }
    if (cursor != null) {
      queryParams.addAll(_queryParams('', 'cursor', cursor));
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

  /// Ops queue of official-site changes waiting for a human check. Role OPS or ADMIN (checked in the handler).
  ///
  /// Parameters:
  ///
  /// * [ExamChangeStatus] status:
  ///
  /// * [String] cursor:
  ///
  /// * [int] limit:
  Future<ExamChangePage?> listExamChanges({ ExamChangeStatus? status, String? cursor, int? limit, }) async {
    final response = await listExamChangesWithHttpInfo( status: status, cursor: cursor, limit: limit, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ExamChangePage',) as ExamChangePage;
    
    }
    return null;
  }

  /// Performs an HTTP 'GET /v1/exams' operation and returns the [Response].
  Future<Response> listExamsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/exams';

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

  Future<ExamList?> listExams() async {
    final response = await listExamsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ExamList',) as ExamList;
    
    }
    return null;
  }

  /// Human-checked Exam Alerts for the exams I follow, newest first.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] cursor:
  ///
  /// * [int] limit:
  Future<Response> listMyExamAlertsWithHttpInfo({ String? cursor, int? limit, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/exam-alerts';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (cursor != null) {
      queryParams.addAll(_queryParams('', 'cursor', cursor));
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

  /// Human-checked Exam Alerts for the exams I follow, newest first.
  ///
  /// Parameters:
  ///
  /// * [String] cursor:
  ///
  /// * [int] limit:
  Future<ExamAlertPage?> listMyExamAlerts({ String? cursor, int? limit, }) async {
    final response = await listMyExamAlertsWithHttpInfo( cursor: cursor, limit: limit, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ExamAlertPage',) as ExamAlertPage;
    
    }
    return null;
  }

  /// Show the card to learners. Refused if the card changed after the reviewer read it. Role REVIEWER or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] cardId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [PublishCurrentAffairsBody] publishCurrentAffairsBody:
  Future<Response> publishCurrentAffairsWithHttpInfo(String cardId, String idempotencyKey, { PublishCurrentAffairsBody? publishCurrentAffairsBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/current-affairs/{cardId}/publish'
      .replaceAll('{cardId}', cardId);

    // ignore: prefer_final_locals
    Object? postBody = publishCurrentAffairsBody;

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

  /// Show the card to learners. Refused if the card changed after the reviewer read it. Role REVIEWER or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] cardId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [PublishCurrentAffairsBody] publishCurrentAffairsBody:
  Future<DeskCurrentAffairsCard?> publishCurrentAffairs(String cardId, String idempotencyKey, { PublishCurrentAffairsBody? publishCurrentAffairsBody, }) async {
    final response = await publishCurrentAffairsWithHttpInfo(cardId, idempotencyKey,  publishCurrentAffairsBody: publishCurrentAffairsBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskCurrentAffairsCard',) as DeskCurrentAffairsCard;
    
    }
    return null;
  }

  /// Performs an HTTP 'PUT /v1/me/exams' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [UserExamsBody] userExamsBody:
  Future<Response> putMyExamsWithHttpInfo(String idempotencyKey, { UserExamsBody? userExamsBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/exams';

    // ignore: prefer_final_locals
    Object? postBody = userExamsBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'PUT',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [UserExamsBody] userExamsBody:
  Future<UserExams?> putMyExams(String idempotencyKey, { UserExamsBody? userExamsBody, }) async {
    final response = await putMyExamsWithHttpInfo(idempotencyKey,  userExamsBody: userExamsBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'UserExams',) as UserExams;
    
    }
    return null;
  }

  /// changedetection.io site-change webhook. Stores a pending change; NOTHING is sent to users (§17.5).
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] xHeymeyWebhookSecret (required):
  ///
  /// * [SiteChangeWebhookBody] siteChangeWebhookBody:
  Future<Response> receiveSiteChangeWithHttpInfo(String xHeymeyWebhookSecret, { SiteChangeWebhookBody? siteChangeWebhookBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/webhooks/changedetection';

    // ignore: prefer_final_locals
    Object? postBody = siteChangeWebhookBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'x-heymey-webhook-secret'] = parameterToString(xHeymeyWebhookSecret);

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

  /// changedetection.io site-change webhook. Stores a pending change; NOTHING is sent to users (§17.5).
  ///
  /// Parameters:
  ///
  /// * [String] xHeymeyWebhookSecret (required):
  ///
  /// * [SiteChangeWebhookBody] siteChangeWebhookBody:
  Future<SiteChangeAck?> receiveSiteChange(String xHeymeyWebhookSecret, { SiteChangeWebhookBody? siteChangeWebhookBody, }) async {
    final response = await receiveSiteChangeWithHttpInfo(xHeymeyWebhookSecret,  siteChangeWebhookBody: siteChangeWebhookBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SiteChangeAck',) as SiteChangeAck;
    
    }
    return null;
  }

  /// Performs an HTTP 'POST /v1/desk/exam-changes/{changeId}/reject' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] changeId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [RejectExamChangeBody] rejectExamChangeBody:
  Future<Response> rejectExamChangeWithHttpInfo(String changeId, String idempotencyKey, { RejectExamChangeBody? rejectExamChangeBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/exam-changes/{changeId}/reject'
      .replaceAll('{changeId}', changeId);

    // ignore: prefer_final_locals
    Object? postBody = rejectExamChangeBody;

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

  /// Parameters:
  ///
  /// * [String] changeId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [RejectExamChangeBody] rejectExamChangeBody:
  Future<ExamChange?> rejectExamChange(String changeId, String idempotencyKey, { RejectExamChangeBody? rejectExamChangeBody, }) async {
    final response = await rejectExamChangeWithHttpInfo(changeId, idempotencyKey,  rejectExamChangeBody: rejectExamChangeBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ExamChange',) as ExamChange;
    
    }
    return null;
  }

  /// Publish or hide an exam, mark it verified, set its pattern and notification link. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] code (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskTrackPatch] deskTrackPatch:
  Future<Response> updateDeskTrackWithHttpInfo(String code, String idempotencyKey, { DeskTrackPatch? deskTrackPatch, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/tracks/{code}'
      .replaceAll('{code}', code);

    // ignore: prefer_final_locals
    Object? postBody = deskTrackPatch;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'PATCH',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Publish or hide an exam, mark it verified, set its pattern and notification link. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] code (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskTrackPatch] deskTrackPatch:
  Future<DeskTrack?> updateDeskTrack(String code, String idempotencyKey, { DeskTrackPatch? deskTrackPatch, }) async {
    final response = await updateDeskTrackWithHttpInfo(code, idempotencyKey,  deskTrackPatch: deskTrackPatch, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskTrack',) as DeskTrack;
    
    }
    return null;
  }

  /// Stop showing a published card. Role REVIEWER or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] cardId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> withdrawCurrentAffairsWithHttpInfo(String cardId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/current-affairs/{cardId}/withdraw'
      .replaceAll('{cardId}', cardId);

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

  /// Stop showing a published card. Role REVIEWER or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] cardId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<DeskCurrentAffairsCard?> withdrawCurrentAffairs(String cardId, String idempotencyKey,) async {
    final response = await withdrawCurrentAffairsWithHttpInfo(cardId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskCurrentAffairsCard',) as DeskCurrentAffairsCard;
    
    }
    return null;
  }
}
