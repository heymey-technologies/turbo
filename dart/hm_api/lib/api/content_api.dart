//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class ContentApi {
  ContentApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Add one official paper by its address, or upload the PDF when the site refuses automated downloads. The download is queued; the papers service fetches it with a browser agent only because a person asked. Role OPS or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskPaperAddBody] deskPaperAddBody:
  Future<Response> addDeskPaperWithHttpInfo(String idempotencyKey, { DeskPaperAddBody? deskPaperAddBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/papers/add';

    // ignore: prefer_final_locals
    Object? postBody = deskPaperAddBody;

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

  /// Add one official paper by its address, or upload the PDF when the site refuses automated downloads. The download is queued; the papers service fetches it with a browser agent only because a person asked. Role OPS or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskPaperAddBody] deskPaperAddBody:
  Future<DeskPaperAddResult?> addDeskPaper(String idempotencyKey, { DeskPaperAddBody? deskPaperAddBody, }) async {
    final response = await addDeskPaperWithHttpInfo(idempotencyKey,  deskPaperAddBody: deskPaperAddBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskPaperAddResult',) as DeskPaperAddResult;
    
    }
    return null;
  }

  /// Approve the pending questions that passed every automatic check, up to `limit`. Role REVIEWER, OPS or ADMIN. Each approval is audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskPaperAutoApproveBody] deskPaperAutoApproveBody:
  Future<Response> approveAutoCheckedPaperQuestionsWithHttpInfo(String idempotencyKey, { DeskPaperAutoApproveBody? deskPaperAutoApproveBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/paper-questions/approve-auto-checked';

    // ignore: prefer_final_locals
    Object? postBody = deskPaperAutoApproveBody;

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

  /// Approve the pending questions that passed every automatic check, up to `limit`. Role REVIEWER, OPS or ADMIN. Each approval is audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskPaperAutoApproveBody] deskPaperAutoApproveBody:
  Future<DeskPaperAutoApproveResult?> approveAutoCheckedPaperQuestions(String idempotencyKey, { DeskPaperAutoApproveBody? deskPaperAutoApproveBody, }) async {
    final response = await approveAutoCheckedPaperQuestionsWithHttpInfo(idempotencyKey,  deskPaperAutoApproveBody: deskPaperAutoApproveBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskPaperAutoApproveResult',) as DeskPaperAutoApproveResult;
    
    }
    return null;
  }

  /// Put papers on an exam (or accept each suggestion) and queue their download. Role OPS or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskPaperAssignBody] deskPaperAssignBody:
  Future<Response> assignDeskPapersWithHttpInfo(String idempotencyKey, { DeskPaperAssignBody? deskPaperAssignBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/papers/assign';

    // ignore: prefer_final_locals
    Object? postBody = deskPaperAssignBody;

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

  /// Put papers on an exam (or accept each suggestion) and queue their download. Role OPS or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskPaperAssignBody] deskPaperAssignBody:
  Future<DeskPaperAssignResult?> assignDeskPapers(String idempotencyKey, { DeskPaperAssignBody? deskPaperAssignBody, }) async {
    final response = await assignDeskPapersWithHttpInfo(idempotencyKey,  deskPaperAssignBody: deskPaperAssignBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskPaperAssignResult',) as DeskPaperAssignResult;
    
    }
    return null;
  }

  /// Publish auto-checked questions that carry an official key answer, labelled for learners until staff verify them (D-2026-12-02-02).
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] xHeymeyPapersSecret (required):
  ///
  /// * [PaperAutoPublishBody] paperAutoPublishBody:
  Future<Response> autoPublishPaperQuestionsWithHttpInfo(String xHeymeyPapersSecret, { PaperAutoPublishBody? paperAutoPublishBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/internal/papers/auto-publish';

    // ignore: prefer_final_locals
    Object? postBody = paperAutoPublishBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'x-heymey-papers-secret'] = parameterToString(xHeymeyPapersSecret);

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

  /// Publish auto-checked questions that carry an official key answer, labelled for learners until staff verify them (D-2026-12-02-02).
  ///
  /// Parameters:
  ///
  /// * [String] xHeymeyPapersSecret (required):
  ///
  /// * [PaperAutoPublishBody] paperAutoPublishBody:
  Future<PaperAutoPublishResult?> autoPublishPaperQuestions(String xHeymeyPapersSecret, { PaperAutoPublishBody? paperAutoPublishBody, }) async {
    final response = await autoPublishPaperQuestionsWithHttpInfo(xHeymeyPapersSecret,  paperAutoPublishBody: paperAutoPublishBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PaperAutoPublishResult',) as PaperAutoPublishResult;
    
    }
    return null;
  }

  /// Publish or unpublish many papers: chosen ids, or everything matching a filter in chunks of up to 200. Publishing needs confirmReviewed; papers without a year, an official source or a stored file are skipped. Role OPS or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskPaperBulkBody] deskPaperBulkBody:
  Future<Response> bulkDeskPapersWithHttpInfo(String idempotencyKey, { DeskPaperBulkBody? deskPaperBulkBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/papers/bulk';

    // ignore: prefer_final_locals
    Object? postBody = deskPaperBulkBody;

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

  /// Publish or unpublish many papers: chosen ids, or everything matching a filter in chunks of up to 200. Publishing needs confirmReviewed; papers without a year, an official source or a stored file are skipped. Role OPS or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskPaperBulkBody] deskPaperBulkBody:
  Future<BulkResult?> bulkDeskPapers(String idempotencyKey, { DeskPaperBulkBody? deskPaperBulkBody, }) async {
    final response = await bulkDeskPapersWithHttpInfo(idempotencyKey,  deskPaperBulkBody: deskPaperBulkBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'BulkResult',) as BulkResult;
    
    }
    return null;
  }

  /// Verify and activate, reject or move many questions at once: a chosen page of ids, or every question matching a filter in chunks of up to 200 (send the returned nextAfterId until done). Verify and reject need REVIEWER or ADMIN; move needs REVIEWER, OPS or ADMIN. Items that are not ready are skipped with a reason. A dry run only counts. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskQuestionBulkBody] deskQuestionBulkBody:
  Future<Response> bulkDeskQuestionsWithHttpInfo(String idempotencyKey, { DeskQuestionBulkBody? deskQuestionBulkBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/questions/bulk';

    // ignore: prefer_final_locals
    Object? postBody = deskQuestionBulkBody;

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

  /// Verify and activate, reject or move many questions at once: a chosen page of ids, or every question matching a filter in chunks of up to 200 (send the returned nextAfterId until done). Verify and reject need REVIEWER or ADMIN; move needs REVIEWER, OPS or ADMIN. Items that are not ready are skipped with a reason. A dry run only counts. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskQuestionBulkBody] deskQuestionBulkBody:
  Future<BulkResult?> bulkDeskQuestions(String idempotencyKey, { DeskQuestionBulkBody? deskQuestionBulkBody, }) async {
    final response = await bulkDeskQuestionsWithHttpInfo(idempotencyKey,  deskQuestionBulkBody: deskQuestionBulkBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'BulkResult',) as BulkResult;
    
    }
    return null;
  }

  /// Take auto-published questions off learners and back to the review queue. Role REVIEWER, OPS or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskPaperBulkFilter] deskPaperBulkFilter:
  Future<Response> bulkUnpublishPaperQuestionsWithHttpInfo(String idempotencyKey, { DeskPaperBulkFilter? deskPaperBulkFilter, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/paper-questions/bulk-unpublish';

    // ignore: prefer_final_locals
    Object? postBody = deskPaperBulkFilter;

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

  /// Take auto-published questions off learners and back to the review queue. Role REVIEWER, OPS or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskPaperBulkFilter] deskPaperBulkFilter:
  Future<DeskPaperBulkResult?> bulkUnpublishPaperQuestions(String idempotencyKey, { DeskPaperBulkFilter? deskPaperBulkFilter, }) async {
    final response = await bulkUnpublishPaperQuestionsWithHttpInfo(idempotencyKey,  deskPaperBulkFilter: deskPaperBulkFilter, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskPaperBulkResult',) as DeskPaperBulkResult;
    
    }
    return null;
  }

  /// Mark auto-published questions as checked by staff (removes the learner label). Role REVIEWER, OPS or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskPaperBulkFilter] deskPaperBulkFilter:
  Future<Response> bulkVerifyPaperQuestionsWithHttpInfo(String idempotencyKey, { DeskPaperBulkFilter? deskPaperBulkFilter, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/paper-questions/bulk-verify';

    // ignore: prefer_final_locals
    Object? postBody = deskPaperBulkFilter;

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

  /// Mark auto-published questions as checked by staff (removes the learner label). Role REVIEWER, OPS or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskPaperBulkFilter] deskPaperBulkFilter:
  Future<DeskPaperBulkResult?> bulkVerifyPaperQuestions(String idempotencyKey, { DeskPaperBulkFilter? deskPaperBulkFilter, }) async {
    final response = await bulkVerifyPaperQuestionsWithHttpInfo(idempotencyKey,  deskPaperBulkFilter: deskPaperBulkFilter, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskPaperBulkResult',) as DeskPaperBulkResult;
    
    }
    return null;
  }

  /// Confirm, change or clear the topic of a draft question. Role REVIEWER, OPS or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskPaperTopicBody] deskPaperTopicBody:
  Future<Response> confirmDeskPaperQuestionTopicWithHttpInfo(String id, String idempotencyKey, { DeskPaperTopicBody? deskPaperTopicBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/paper-questions/{id}/topic'
      .replaceAll('{id}', id);

    // ignore: prefer_final_locals
    Object? postBody = deskPaperTopicBody;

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

  /// Confirm, change or clear the topic of a draft question. Role REVIEWER, OPS or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskPaperTopicBody] deskPaperTopicBody:
  Future<DeskPaperTopicResult?> confirmDeskPaperQuestionTopic(String id, String idempotencyKey, { DeskPaperTopicBody? deskPaperTopicBody, }) async {
    final response = await confirmDeskPaperQuestionTopicWithHttpInfo(id, idempotencyKey,  deskPaperTopicBody: deskPaperTopicBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskPaperTopicResult',) as DeskPaperTopicResult;
    
    }
    return null;
  }

  /// Approve or reject a pending question. Only approved questions reach learners. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskPaperQuestionDecision] deskPaperQuestionDecision:
  Future<Response> decideDeskPaperQuestionWithHttpInfo(String id, String idempotencyKey, { DeskPaperQuestionDecision? deskPaperQuestionDecision, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/paper-questions/{id}/decision'
      .replaceAll('{id}', id);

    // ignore: prefer_final_locals
    Object? postBody = deskPaperQuestionDecision;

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

  /// Approve or reject a pending question. Only approved questions reach learners. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskPaperQuestionDecision] deskPaperQuestionDecision:
  Future<DeskPaperQuestion?> decideDeskPaperQuestion(String id, String idempotencyKey, { DeskPaperQuestionDecision? deskPaperQuestionDecision, }) async {
    final response = await decideDeskPaperQuestionWithHttpInfo(id, idempotencyKey,  deskPaperQuestionDecision: deskPaperQuestionDecision, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskPaperQuestion',) as DeskPaperQuestion;
    
    }
    return null;
  }

  /// All fetched papers with their status. Role OPS or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] status:
  ///
  /// * [String] examCode:
  ///
  /// * [int] year:
  ///
  /// * [String] kind:
  ///
  /// * [String] q:
  ///
  /// * [int] offset:
  ///
  /// * [int] limit:
  Future<Response> deskPapersWithHttpInfo({ String? status, String? examCode, int? year, String? kind, String? q, int? offset, int? limit, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/papers';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (status != null) {
      queryParams.addAll(_queryParams('', 'status', status));
    }
    if (examCode != null) {
      queryParams.addAll(_queryParams('', 'examCode', examCode));
    }
    if (year != null) {
      queryParams.addAll(_queryParams('', 'year', year));
    }
    if (kind != null) {
      queryParams.addAll(_queryParams('', 'kind', kind));
    }
    if (q != null) {
      queryParams.addAll(_queryParams('', 'q', q));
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

  /// All fetched papers with their status. Role OPS or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] status:
  ///
  /// * [String] examCode:
  ///
  /// * [int] year:
  ///
  /// * [String] kind:
  ///
  /// * [String] q:
  ///
  /// * [int] offset:
  ///
  /// * [int] limit:
  Future<DeskPaperList?> deskPapers({ String? status, String? examCode, int? year, String? kind, String? q, int? offset, int? limit, }) async {
    final response = await deskPapersWithHttpInfo( status: status, examCode: examCode, year: year, kind: kind, q: q, offset: offset, limit: limit, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskPaperList',) as DeskPaperList;
    
    }
    return null;
  }

  /// Per exam: papers found, downloaded, parsed, drafted, approved and live, with the sources that feed it. Role OPS or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getDeskPaperCoverageWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/papers/coverage';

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

  /// Per exam: papers found, downloaded, parsed, drafted, approved and live, with the sources that feed it. Role OPS or ADMIN.
  Future<DeskPaperCoverage?> getDeskPaperCoverage() async {
    final response = await getDeskPaperCoverageWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskPaperCoverage',) as DeskPaperCoverage;
    
    }
    return null;
  }

  /// Performs an HTTP 'GET /v1/topics/{topicId}/lesson' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] topicId (required):
  Future<Response> getLessonWithHttpInfo(String topicId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/topics/{topicId}/lesson'
      .replaceAll('{topicId}', topicId);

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
  /// * [String] topicId (required):
  Future<Lesson?> getLesson(String topicId,) async {
    final response = await getLessonWithHttpInfo(topicId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Lesson',) as Lesson;
    
    }
    return null;
  }

  /// Official question papers of a descriptive stage (UPSC Mains: Essay, General Studies I-IV, qualifying and optional papers) for one year, read-only. No mock.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] examCode (required):
  ///
  /// * [String] stage:
  ///
  /// * [int] year:
  Future<Response> getPaperSetWithHttpInfo(String examCode, { String? stage, int? year, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/papers/sets';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

      queryParams.addAll(_queryParams('', 'examCode', examCode));
    if (stage != null) {
      queryParams.addAll(_queryParams('', 'stage', stage));
    }
    if (year != null) {
      queryParams.addAll(_queryParams('', 'year', year));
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

  /// Official question papers of a descriptive stage (UPSC Mains: Essay, General Studies I-IV, qualifying and optional papers) for one year, read-only. No mock.
  ///
  /// Parameters:
  ///
  /// * [String] examCode (required):
  ///
  /// * [String] stage:
  ///
  /// * [int] year:
  Future<PaperSet?> getPaperSet(String examCode, { String? stage, int? year, }) async {
    final response = await getPaperSetWithHttpInfo(examCode,  stage: stage, year: year, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PaperSet',) as PaperSet;
    
    }
    return null;
  }

  /// Papers service reports official notices, exam dates and syllabus PDF links it found. Only official exam-body hosts are accepted. Each item waits in Desk for approval.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] xHeymeyPapersSecret (required):
  ///
  /// * [PaperNoticeIngestBody] paperNoticeIngestBody:
  Future<Response> ingestPaperNoticesWithHttpInfo(String xHeymeyPapersSecret, { PaperNoticeIngestBody? paperNoticeIngestBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/internal/papers/notices';

    // ignore: prefer_final_locals
    Object? postBody = paperNoticeIngestBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'x-heymey-papers-secret'] = parameterToString(xHeymeyPapersSecret);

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

  /// Papers service reports official notices, exam dates and syllabus PDF links it found. Only official exam-body hosts are accepted. Each item waits in Desk for approval.
  ///
  /// Parameters:
  ///
  /// * [String] xHeymeyPapersSecret (required):
  ///
  /// * [PaperNoticeIngestBody] paperNoticeIngestBody:
  Future<PaperNoticeIngestResult?> ingestPaperNotices(String xHeymeyPapersSecret, { PaperNoticeIngestBody? paperNoticeIngestBody, }) async {
    final response = await ingestPaperNoticesWithHttpInfo(xHeymeyPapersSecret,  paperNoticeIngestBody: paperNoticeIngestBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PaperNoticeIngestResult',) as PaperNoticeIngestResult;
    
    }
    return null;
  }

  /// Papers service reports draft questions read from an official paper, with cropped figure pictures on Cloudinary. All start pending: nothing reaches learners before Desk approves.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] xHeymeyPapersSecret (required):
  ///
  /// * [PaperQuestionIngestBody] paperQuestionIngestBody:
  Future<Response> ingestPaperQuestionsWithHttpInfo(String xHeymeyPapersSecret, { PaperQuestionIngestBody? paperQuestionIngestBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/internal/papers/questions';

    // ignore: prefer_final_locals
    Object? postBody = paperQuestionIngestBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'x-heymey-papers-secret'] = parameterToString(xHeymeyPapersSecret);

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

  /// Papers service reports draft questions read from an official paper, with cropped figure pictures on Cloudinary. All start pending: nothing reaches learners before Desk approves.
  ///
  /// Parameters:
  ///
  /// * [String] xHeymeyPapersSecret (required):
  ///
  /// * [PaperQuestionIngestBody] paperQuestionIngestBody:
  Future<PaperQuestionIngestResult?> ingestPaperQuestions(String xHeymeyPapersSecret, { PaperQuestionIngestBody? paperQuestionIngestBody, }) async {
    final response = await ingestPaperQuestionsWithHttpInfo(xHeymeyPapersSecret,  paperQuestionIngestBody: paperQuestionIngestBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PaperQuestionIngestResult',) as PaperQuestionIngestResult;
    
    }
    return null;
  }

  /// Papers service reports papers it stored on Cloudinary. Only tnpsc.gov.in sources and Cloudinary files are accepted. New papers start hidden.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] xHeymeyPapersSecret (required):
  ///
  /// * [PaperIngestBody] paperIngestBody:
  Future<Response> ingestPapersWithHttpInfo(String xHeymeyPapersSecret, { PaperIngestBody? paperIngestBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/internal/papers';

    // ignore: prefer_final_locals
    Object? postBody = paperIngestBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'x-heymey-papers-secret'] = parameterToString(xHeymeyPapersSecret);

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

  /// Papers service reports papers it stored on Cloudinary. Only tnpsc.gov.in sources and Cloudinary files are accepted. New papers start hidden.
  ///
  /// Parameters:
  ///
  /// * [String] xHeymeyPapersSecret (required):
  ///
  /// * [PaperIngestBody] paperIngestBody:
  Future<PaperIngestResult?> ingestPapers(String xHeymeyPapersSecret, { PaperIngestBody? paperIngestBody, }) async {
    final response = await ingestPapersWithHttpInfo(xHeymeyPapersSecret,  paperIngestBody: paperIngestBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PaperIngestResult',) as PaperIngestResult;
    
    }
    return null;
  }

  /// Official URLs of papers already stored, so the papers service fetches only new ones.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] xHeymeyPapersSecret (required):
  Future<Response> knownPapersWithHttpInfo(String xHeymeyPapersSecret,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/internal/papers/known';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'x-heymey-papers-secret'] = parameterToString(xHeymeyPapersSecret);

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

  /// Official URLs of papers already stored, so the papers service fetches only new ones.
  ///
  /// Parameters:
  ///
  /// * [String] xHeymeyPapersSecret (required):
  Future<KnownPapers?> knownPapers(String xHeymeyPapersSecret,) async {
    final response = await knownPapersWithHttpInfo(xHeymeyPapersSecret,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'KnownPapers',) as KnownPapers;
    
    }
    return null;
  }

  /// One lesson with its source. Role REVIEWER or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] lessonId (required):
  Future<Response> lessonForReviewWithHttpInfo(String lessonId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/review/lessons/{lessonId}'
      .replaceAll('{lessonId}', lessonId);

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

  /// One lesson with its source. Role REVIEWER or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] lessonId (required):
  Future<LessonForReview?> lessonForReview(String lessonId,) async {
    final response = await lessonForReviewWithHttpInfo(lessonId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'LessonForReview',) as LessonForReview;
    
    }
    return null;
  }

  /// Everything the automation did (questions and alerts published, take-downs, topic tags), newest first. Role OPS or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [AutomationKind] kind:
  ///
  /// * [String] undone:
  ///
  /// * [int] limit:
  ///
  /// * [int] offset:
  Future<Response> listAutomationLogWithHttpInfo({ AutomationKind? kind, String? undone, int? limit, int? offset, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/automation-log';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (kind != null) {
      queryParams.addAll(_queryParams('', 'kind', kind));
    }
    if (undone != null) {
      queryParams.addAll(_queryParams('', 'undone', undone));
    }
    if (limit != null) {
      queryParams.addAll(_queryParams('', 'limit', limit));
    }
    if (offset != null) {
      queryParams.addAll(_queryParams('', 'offset', offset));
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

  /// Everything the automation did (questions and alerts published, take-downs, topic tags), newest first. Role OPS or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [AutomationKind] kind:
  ///
  /// * [String] undone:
  ///
  /// * [int] limit:
  ///
  /// * [int] offset:
  Future<DeskAutomationList?> listAutomationLog({ AutomationKind? kind, String? undone, int? limit, int? offset, }) async {
    final response = await listAutomationLogWithHttpInfo( kind: kind, undone: undone, limit: limit, offset: offset, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskAutomationList',) as DeskAutomationList;
    
    }
    return null;
  }

  /// Offline packs for an exam with SHA-256 checksums (§39). Free users: free packs only.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] examCode (required):
  Future<Response> listContentPacksWithHttpInfo(String examCode,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/content/packs';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

      queryParams.addAll(_queryParams('', 'examCode', examCode));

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

  /// Offline packs for an exam with SHA-256 checksums (§39). Free users: free packs only.
  ///
  /// Parameters:
  ///
  /// * [String] examCode (required):
  Future<ContentPackList?> listContentPacks(String examCode,) async {
    final response = await listContentPacksWithHttpInfo(examCode,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ContentPackList',) as ContentPackList;
    
    }
    return null;
  }

  /// Questions read from official papers, by review status. Role REVIEWER, OPS or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [PaperQuestionStatus] status:
  ///
  /// * [String] examCode:
  ///
  /// * [int] limit:
  ///
  /// * [String] cursor:
  ///
  /// * [String] sort:
  ///
  /// * [num] maxConfidence:
  ///
  /// * [String] duplicatesOnly:
  ///
  /// * [PaperReviewState] reviewState:
  Future<Response> listDeskPaperQuestionsWithHttpInfo({ PaperQuestionStatus? status, String? examCode, int? limit, String? cursor, String? sort, num? maxConfidence, String? duplicatesOnly, PaperReviewState? reviewState, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/paper-questions';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (status != null) {
      queryParams.addAll(_queryParams('', 'status', status));
    }
    if (examCode != null) {
      queryParams.addAll(_queryParams('', 'examCode', examCode));
    }
    if (limit != null) {
      queryParams.addAll(_queryParams('', 'limit', limit));
    }
    if (cursor != null) {
      queryParams.addAll(_queryParams('', 'cursor', cursor));
    }
    if (sort != null) {
      queryParams.addAll(_queryParams('', 'sort', sort));
    }
    if (maxConfidence != null) {
      queryParams.addAll(_queryParams('', 'maxConfidence', maxConfidence));
    }
    if (duplicatesOnly != null) {
      queryParams.addAll(_queryParams('', 'duplicatesOnly', duplicatesOnly));
    }
    if (reviewState != null) {
      queryParams.addAll(_queryParams('', 'reviewState', reviewState));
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

  /// Questions read from official papers, by review status. Role REVIEWER, OPS or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [PaperQuestionStatus] status:
  ///
  /// * [String] examCode:
  ///
  /// * [int] limit:
  ///
  /// * [String] cursor:
  ///
  /// * [String] sort:
  ///
  /// * [num] maxConfidence:
  ///
  /// * [String] duplicatesOnly:
  ///
  /// * [PaperReviewState] reviewState:
  Future<DeskPaperQuestionList?> listDeskPaperQuestions({ PaperQuestionStatus? status, String? examCode, int? limit, String? cursor, String? sort, num? maxConfidence, String? duplicatesOnly, PaperReviewState? reviewState, }) async {
    final response = await listDeskPaperQuestionsWithHttpInfo( status: status, examCode: examCode, limit: limit, cursor: cursor, sort: sort, maxConfidence: maxConfidence, duplicatesOnly: duplicatesOnly, reviewState: reviewState, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskPaperQuestionList',) as DeskPaperQuestionList;
    
    }
    return null;
  }

  /// Official sources the papers service crawls, with robots status, last result and counts. Role OPS or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listDeskPaperSourcesWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/paper-sources';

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

  /// Official sources the papers service crawls, with robots status, last result and counts. Role OPS or ADMIN.
  Future<DeskPaperSourceList?> listDeskPaperSources() async {
    final response = await listDeskPaperSourcesWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskPaperSourceList',) as DeskPaperSourceList;
    
    }
    return null;
  }

  /// Every question in the bank with filters (track, subject, topic, status, difficulty, language, source, year, picture, text) and paging. Content editors see their own. Roles CREATOR, REVIEWER, OPS, ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] examCode:
  ///
  /// * [String] subjectCode:
  ///
  /// * [String] topicId:
  ///
  /// * [DeskQuestionStatus] status:
  ///
  /// * [int] difficulty:
  ///
  /// * [String] language:
  ///
  /// * [String] sourceKind:
  ///
  /// * [int] year:
  ///
  /// * [String] hasImage:
  ///
  /// * [String] q:
  ///
  /// * [int] offset:
  ///
  /// * [int] limit:
  Future<Response> listDeskQuestionsWithHttpInfo({ String? examCode, String? subjectCode, String? topicId, DeskQuestionStatus? status, int? difficulty, String? language, String? sourceKind, int? year, String? hasImage, String? q, int? offset, int? limit, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/questions';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (examCode != null) {
      queryParams.addAll(_queryParams('', 'examCode', examCode));
    }
    if (subjectCode != null) {
      queryParams.addAll(_queryParams('', 'subjectCode', subjectCode));
    }
    if (topicId != null) {
      queryParams.addAll(_queryParams('', 'topicId', topicId));
    }
    if (status != null) {
      queryParams.addAll(_queryParams('', 'status', status));
    }
    if (difficulty != null) {
      queryParams.addAll(_queryParams('', 'difficulty', difficulty));
    }
    if (language != null) {
      queryParams.addAll(_queryParams('', 'language', language));
    }
    if (sourceKind != null) {
      queryParams.addAll(_queryParams('', 'sourceKind', sourceKind));
    }
    if (year != null) {
      queryParams.addAll(_queryParams('', 'year', year));
    }
    if (hasImage != null) {
      queryParams.addAll(_queryParams('', 'hasImage', hasImage));
    }
    if (q != null) {
      queryParams.addAll(_queryParams('', 'q', q));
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

  /// Every question in the bank with filters (track, subject, topic, status, difficulty, language, source, year, picture, text) and paging. Content editors see their own. Roles CREATOR, REVIEWER, OPS, ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] examCode:
  ///
  /// * [String] subjectCode:
  ///
  /// * [String] topicId:
  ///
  /// * [DeskQuestionStatus] status:
  ///
  /// * [int] difficulty:
  ///
  /// * [String] language:
  ///
  /// * [String] sourceKind:
  ///
  /// * [int] year:
  ///
  /// * [String] hasImage:
  ///
  /// * [String] q:
  ///
  /// * [int] offset:
  ///
  /// * [int] limit:
  Future<DeskQuestionPage?> listDeskQuestions({ String? examCode, String? subjectCode, String? topicId, DeskQuestionStatus? status, int? difficulty, String? language, String? sourceKind, int? year, String? hasImage, String? q, int? offset, int? limit, }) async {
    final response = await listDeskQuestionsWithHttpInfo( examCode: examCode, subjectCode: subjectCode, topicId: topicId, status: status, difficulty: difficulty, language: language, sourceKind: sourceKind, year: year, hasImage: hasImage, q: q, offset: offset, limit: limit, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskQuestionPage',) as DeskQuestionPage;
    
    }
    return null;
  }

  /// Papers the crawler could not place on an exam (tnpsc-other, trb-tn-other) with a suggested exam. Role OPS or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] sourceId:
  ///
  /// * [int] offset:
  ///
  /// * [int] limit:
  Future<Response> listDeskUnplacedPapersWithHttpInfo({ String? sourceId, int? offset, int? limit, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/papers/unplaced';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (sourceId != null) {
      queryParams.addAll(_queryParams('', 'sourceId', sourceId));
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

  /// Papers the crawler could not place on an exam (tnpsc-other, trb-tn-other) with a suggested exam. Role OPS or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] sourceId:
  ///
  /// * [int] offset:
  ///
  /// * [int] limit:
  Future<DeskUnplacedList?> listDeskUnplacedPapers({ String? sourceId, int? offset, int? limit, }) async {
    final response = await listDeskUnplacedPapersWithHttpInfo( sourceId: sourceId, offset: offset, limit: limit, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskUnplacedList',) as DeskUnplacedList;
    
    }
    return null;
  }

  /// Approved questions read from official papers for an exam. Pictures appear only when the setting papers.publish_figures is on.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] examCode (required):
  ///
  /// * [int] year:
  ///
  /// * [PaperQuestionKind] kind:
  ///
  /// * [int] limit:
  Future<Response> listPaperQuestionsWithHttpInfo(String examCode, { int? year, PaperQuestionKind? kind, int? limit, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/papers/questions';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

      queryParams.addAll(_queryParams('', 'examCode', examCode));
    if (year != null) {
      queryParams.addAll(_queryParams('', 'year', year));
    }
    if (kind != null) {
      queryParams.addAll(_queryParams('', 'kind', kind));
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

  /// Approved questions read from official papers for an exam. Pictures appear only when the setting papers.publish_figures is on.
  ///
  /// Parameters:
  ///
  /// * [String] examCode (required):
  ///
  /// * [int] year:
  ///
  /// * [PaperQuestionKind] kind:
  ///
  /// * [int] limit:
  Future<PaperQuestionList?> listPaperQuestions(String examCode, { int? year, PaperQuestionKind? kind, int? limit, }) async {
    final response = await listPaperQuestionsWithHttpInfo(examCode,  year: year, kind: kind, limit: limit, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PaperQuestionList',) as PaperQuestionList;
    
    }
    return null;
  }

  /// Previous year question papers and answer keys from tnpsc.gov.in, newest year first. Published papers only.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] examCode:
  ///
  /// * [int] year:
  Future<Response> listPapersWithHttpInfo({ String? examCode, int? year, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/papers';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (examCode != null) {
      queryParams.addAll(_queryParams('', 'examCode', examCode));
    }
    if (year != null) {
      queryParams.addAll(_queryParams('', 'year', year));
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

  /// Previous year question papers and answer keys from tnpsc.gov.in, newest year first. Published papers only.
  ///
  /// Parameters:
  ///
  /// * [String] examCode:
  ///
  /// * [int] year:
  Future<PaperList?> listPapers({ String? examCode, int? year, }) async {
    final response = await listPapersWithHttpInfo( examCode: examCode, year: year, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PaperList',) as PaperList;
    
    }
    return null;
  }

  /// Whether the papers service is set up and awake, and its last run. Role OPS or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> papersServiceStatusWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/papers/service';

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

  /// Whether the papers service is set up and awake, and its last run. Role OPS or ADMIN.
  Future<PapersServiceStatus?> papersServiceStatus() async {
    final response = await papersServiceStatusWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PapersServiceStatus',) as PapersServiceStatus;
    
    }
    return null;
  }

  /// One question with its marked answer and source. Role REVIEWER or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] questionId (required):
  Future<Response> questionForReviewWithHttpInfo(String questionId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/review/questions/{questionId}'
      .replaceAll('{questionId}', questionId);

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

  /// One question with its marked answer and source. Role REVIEWER or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] questionId (required):
  Future<QuestionForReview?> questionForReview(String questionId,) async {
    final response = await questionForReviewWithHttpInfo(questionId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'QuestionForReview',) as QuestionForReview;
    
    }
    return null;
  }

  /// Ask the papers service to read stuck answer keys again and pair them with their papers. Role OPS or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> rekeyPapersServiceWithHttpInfo(String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/papers/rekey';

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

  /// Ask the papers service to read stuck answer keys again and pair them with their papers. Role OPS or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  Future<PapersRekeyResult?> rekeyPapersService(String idempotencyKey,) async {
    final response = await rekeyPapersServiceWithHttpInfo(idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PapersRekeyResult',) as PapersRekeyResult;
    
    }
    return null;
  }

  /// Report a problem with a question (§19.4 Q34). Goes to the content fix loop.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] questionId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [QuestionReportBody] questionReportBody:
  Future<Response> reportQuestionWithHttpInfo(String questionId, String idempotencyKey, { QuestionReportBody? questionReportBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/questions/{questionId}/reports'
      .replaceAll('{questionId}', questionId);

    // ignore: prefer_final_locals
    Object? postBody = questionReportBody;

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

  /// Report a problem with a question (§19.4 Q34). Goes to the content fix loop.
  ///
  /// Parameters:
  ///
  /// * [String] questionId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [QuestionReportBody] questionReportBody:
  Future<QuestionReportAck?> reportQuestion(String questionId, String idempotencyKey, { QuestionReportBody? questionReportBody, }) async {
    final response = await reportQuestionWithHttpInfo(questionId, idempotencyKey,  questionReportBody: questionReportBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'QuestionReportAck',) as QuestionReportAck;
    
    }
    return null;
  }

  /// Verify (publishes), send back with a note, or reject with a note. Role REVIEWER or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ReviewDecisionBody] reviewDecisionBody:
  Future<Response> reviewDecideWithHttpInfo(String idempotencyKey, { ReviewDecisionBody? reviewDecisionBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/review/decisions';

    // ignore: prefer_final_locals
    Object? postBody = reviewDecisionBody;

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

  /// Verify (publishes), send back with a note, or reject with a note. Role REVIEWER or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ReviewDecisionBody] reviewDecisionBody:
  Future<ReviewDecisionResult?> reviewDecide(String idempotencyKey, { ReviewDecisionBody? reviewDecisionBody, }) async {
    final response = await reviewDecideWithHttpInfo(idempotencyKey,  reviewDecisionBody: reviewDecisionBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ReviewDecisionResult',) as ReviewDecisionResult;
    
    }
    return null;
  }

  /// Questions and lessons waiting for review, oldest first. Role REVIEWER or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [ReviewKind] kind:
  ///
  /// * [String] status:
  ///
  /// * [String] q:
  ///
  /// * [int] offset:
  ///
  /// * [int] limit:
  Future<Response> reviewQueueWithHttpInfo({ ReviewKind? kind, String? status, String? q, int? offset, int? limit, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/review/queue';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (kind != null) {
      queryParams.addAll(_queryParams('', 'kind', kind));
    }
    if (status != null) {
      queryParams.addAll(_queryParams('', 'status', status));
    }
    if (q != null) {
      queryParams.addAll(_queryParams('', 'q', q));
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

  /// Questions and lessons waiting for review, oldest first. Role REVIEWER or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [ReviewKind] kind:
  ///
  /// * [String] status:
  ///
  /// * [String] q:
  ///
  /// * [int] offset:
  ///
  /// * [int] limit:
  Future<ReviewQueuePage?> reviewQueue({ ReviewKind? kind, String? status, String? q, int? offset, int? limit, }) async {
    final response = await reviewQueueWithHttpInfo( kind: kind, status: status, q: q, offset: offset, limit: limit, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ReviewQueuePage',) as ReviewQueuePage;
    
    }
    return null;
  }

  /// Correction log: aspirants' Report a mistake, newest first. Role REVIEWER or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [ReportStatus] status:
  ///
  /// * [int] offset:
  ///
  /// * [int] limit:
  Future<Response> reviewReportsWithHttpInfo({ ReportStatus? status, int? offset, int? limit, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/review/reports';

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

  /// Correction log: aspirants' Report a mistake, newest first. Role REVIEWER or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [ReportStatus] status:
  ///
  /// * [int] offset:
  ///
  /// * [int] limit:
  Future<ReviewReportPage?> reviewReports({ ReportStatus? status, int? offset, int? limit, }) async {
    final response = await reviewReportsWithHttpInfo( status: status, offset: offset, limit: limit, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ReviewReportPage',) as ReviewReportPage;
    
    }
    return null;
  }

  /// Review Desk counts. Role REVIEWER or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> reviewSummaryWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/review/summary';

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

  /// Review Desk counts. Role REVIEWER or ADMIN.
  Future<ReviewSummary?> reviewSummary() async {
    final response = await reviewSummaryWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ReviewSummary',) as ReviewSummary;
    
    }
    return null;
  }

  /// Queue a crawl of one source now. Role OPS or ADMIN. Audited. Refused for a disabled source.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> runDeskPaperSourceWithHttpInfo(String id, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/paper-sources/{id}/run'
      .replaceAll('{id}', id);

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

  /// Queue a crawl of one source now. Role OPS or ADMIN. Audited. Refused for a disabled source.
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<DeskPaperSourceRunResult?> runDeskPaperSource(String id, String idempotencyKey,) async {
    final response = await runDeskPaperSourceWithHttpInfo(id, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskPaperSourceRunResult',) as DeskPaperSourceRunResult;
    
    }
    return null;
  }

  /// Ask the papers service to fetch new official papers from tnpsc.gov.in now. Role OPS or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> runPapersServiceWithHttpInfo(String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/papers/run';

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

  /// Ask the papers service to fetch new official papers from tnpsc.gov.in now. Role OPS or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  Future<PapersRunResult?> runPapersService(String idempotencyKey,) async {
    final response = await runPapersServiceWithHttpInfo(idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PapersRunResult',) as PapersRunResult;
    
    }
    return null;
  }

  /// Turn a source on or off. Role OPS or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskPaperSourceEnableBody] deskPaperSourceEnableBody:
  Future<Response> setDeskPaperSourceEnabledWithHttpInfo(String id, String idempotencyKey, { DeskPaperSourceEnableBody? deskPaperSourceEnableBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/paper-sources/{id}/enabled'
      .replaceAll('{id}', id);

    // ignore: prefer_final_locals
    Object? postBody = deskPaperSourceEnableBody;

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

  /// Turn a source on or off. Role OPS or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskPaperSourceEnableBody] deskPaperSourceEnableBody:
  Future<DeskPaperSourceEnableResult?> setDeskPaperSourceEnabled(String id, String idempotencyKey, { DeskPaperSourceEnableBody? deskPaperSourceEnableBody, }) async {
    final response = await setDeskPaperSourceEnabledWithHttpInfo(id, idempotencyKey,  deskPaperSourceEnableBody: deskPaperSourceEnableBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskPaperSourceEnableResult',) as DeskPaperSourceEnableResult;
    
    }
    return null;
  }

  /// Publish or hide a paper. Role OPS or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] paperId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [PaperStatusBody] paperStatusBody:
  Future<Response> setPaperStatusWithHttpInfo(String paperId, String idempotencyKey, { PaperStatusBody? paperStatusBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/papers/{paperId}/status'
      .replaceAll('{paperId}', paperId);

    // ignore: prefer_final_locals
    Object? postBody = paperStatusBody;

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

  /// Publish or hide a paper. Role OPS or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] paperId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [PaperStatusBody] paperStatusBody:
  Future<PaperStatusResult?> setPaperStatus(String paperId, String idempotencyKey, { PaperStatusBody? paperStatusBody, }) async {
    final response = await setPaperStatusWithHttpInfo(paperId, idempotencyKey,  paperStatusBody: paperStatusBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PaperStatusResult',) as PaperStatusResult;
    
    }
    return null;
  }

  /// Mark a report triaged, fixed or not a mistake. Role REVIEWER or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] reportId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ReportStatusBody] reportStatusBody:
  Future<Response> setReportStatusWithHttpInfo(String reportId, String idempotencyKey, { ReportStatusBody? reportStatusBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/review/reports/{reportId}/status'
      .replaceAll('{reportId}', reportId);

    // ignore: prefer_final_locals
    Object? postBody = reportStatusBody;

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

  /// Mark a report triaged, fixed or not a mistake. Role REVIEWER or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] reportId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ReportStatusBody] reportStatusBody:
  Future<ReportStatusResult?> setReportStatus(String reportId, String idempotencyKey, { ReportStatusBody? reportStatusBody, }) async {
    final response = await setReportStatusWithHttpInfo(reportId, idempotencyKey,  reportStatusBody: reportStatusBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ReportStatusResult',) as ReportStatusResult;
    
    }
    return null;
  }

  /// A short-lived signed Cloudinary upload for a question or option picture (compressed to WebP, longest side 1280). The API secret never leaves the server. Roles CREATOR, REVIEWER, OPS, ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [MediaSignBody] mediaSignBody:
  Future<Response> signDeskMediaUploadWithHttpInfo(String idempotencyKey, { MediaSignBody? mediaSignBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/media/sign';

    // ignore: prefer_final_locals
    Object? postBody = mediaSignBody;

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

  /// A short-lived signed Cloudinary upload for a question or option picture (compressed to WebP, longest side 1280). The API secret never leaves the server. Roles CREATOR, REVIEWER, OPS, ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [MediaSignBody] mediaSignBody:
  Future<MediaSignature?> signDeskMediaUpload(String idempotencyKey, { MediaSignBody? mediaSignBody, }) async {
    final response = await signDeskMediaUploadWithHttpInfo(idempotencyKey,  mediaSignBody: mediaSignBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'MediaSignature',) as MediaSignature;
    
    }
    return null;
  }

  /// Bulk import up to 200 questions as drafts. Invalid rows are skipped and reported. Never publishes. Role CREATOR or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [StudioImportBody] studioImportBody:
  Future<Response> studioImportWithHttpInfo(String idempotencyKey, { StudioImportBody? studioImportBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/studio/import';

    // ignore: prefer_final_locals
    Object? postBody = studioImportBody;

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

  /// Bulk import up to 200 questions as drafts. Invalid rows are skipped and reported. Never publishes. Role CREATOR or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [StudioImportBody] studioImportBody:
  Future<StudioImportResult?> studioImport(String idempotencyKey, { StudioImportBody? studioImportBody, }) async {
    final response = await studioImportWithHttpInfo(idempotencyKey,  studioImportBody: studioImportBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StudioImportResult',) as StudioImportResult;
    
    }
    return null;
  }

  /// My questions and lessons, newest first. Role CREATOR or ADMIN.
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
  Future<Response> studioItemsWithHttpInfo({ String? status, int? offset, int? limit, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/studio/items';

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

  /// My questions and lessons, newest first. Role CREATOR or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] status:
  ///
  /// * [int] offset:
  ///
  /// * [int] limit:
  Future<StudioPage?> studioItems({ String? status, int? offset, int? limit, }) async {
    final response = await studioItemsWithHttpInfo( status: status, offset: offset, limit: limit, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StudioPage',) as StudioPage;
    
    }
    return null;
  }

  /// One of my lessons for editing. Role CREATOR or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] lessonId (required):
  Future<Response> studioLessonWithHttpInfo(String lessonId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/studio/lessons/{lessonId}'
      .replaceAll('{lessonId}', lessonId);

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

  /// One of my lessons for editing. Role CREATOR or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] lessonId (required):
  Future<LessonForReview?> studioLesson(String lessonId,) async {
    final response = await studioLessonWithHttpInfo(lessonId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'LessonForReview',) as LessonForReview;
    
    }
    return null;
  }

  /// One of my questions for editing. Role CREATOR or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] questionId (required):
  Future<Response> studioQuestionWithHttpInfo(String questionId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/studio/questions/{questionId}'
      .replaceAll('{questionId}', questionId);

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

  /// One of my questions for editing. Role CREATOR or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] questionId (required):
  Future<QuestionForReview?> studioQuestion(String questionId,) async {
    final response = await studioQuestionWithHttpInfo(questionId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'QuestionForReview',) as QuestionForReview;
    
    }
    return null;
  }

  /// Create or edit a lesson draft; submit=true sends it for review. Role CREATOR or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SaveLessonBody] saveLessonBody:
  Future<Response> studioSaveLessonWithHttpInfo(String idempotencyKey, { SaveLessonBody? saveLessonBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/studio/lessons';

    // ignore: prefer_final_locals
    Object? postBody = saveLessonBody;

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

  /// Create or edit a lesson draft; submit=true sends it for review. Role CREATOR or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SaveLessonBody] saveLessonBody:
  Future<StudioSaved?> studioSaveLesson(String idempotencyKey, { SaveLessonBody? saveLessonBody, }) async {
    final response = await studioSaveLessonWithHttpInfo(idempotencyKey,  saveLessonBody: saveLessonBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StudioSaved',) as StudioSaved;
    
    }
    return null;
  }

  /// Create (no id) or edit (id, drafts only) a question draft; submit=true sends it for review. Role CREATOR or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SaveQuestionBody] saveQuestionBody:
  Future<Response> studioSaveQuestionWithHttpInfo(String idempotencyKey, { SaveQuestionBody? saveQuestionBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/studio/questions';

    // ignore: prefer_final_locals
    Object? postBody = saveQuestionBody;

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

  /// Create (no id) or edit (id, drafts only) a question draft; submit=true sends it for review. Role CREATOR or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SaveQuestionBody] saveQuestionBody:
  Future<StudioSaved?> studioSaveQuestion(String idempotencyKey, { SaveQuestionBody? saveQuestionBody, }) async {
    final response = await studioSaveQuestionWithHttpInfo(idempotencyKey,  saveQuestionBody: saveQuestionBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StudioSaved',) as StudioSaved;
    
    }
    return null;
  }

  /// Send a draft for review. Role CREATOR or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [StudioSubmitBody] studioSubmitBody:
  Future<Response> studioSubmitWithHttpInfo(String idempotencyKey, { StudioSubmitBody? studioSubmitBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/studio/submit';

    // ignore: prefer_final_locals
    Object? postBody = studioSubmitBody;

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

  /// Send a draft for review. Role CREATOR or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [StudioSubmitBody] studioSubmitBody:
  Future<StudioSaved?> studioSubmit(String idempotencyKey, { StudioSubmitBody? studioSubmitBody, }) async {
    final response = await studioSubmitWithHttpInfo(idempotencyKey,  studioSubmitBody: studioSubmitBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StudioSaved',) as StudioSaved;
    
    }
    return null;
  }

  /// Studio counts for my items (all items for Admin). Role CREATOR or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> studioSummaryWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/studio/summary';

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

  /// Studio counts for my items (all items for Admin). Role CREATOR or ADMIN.
  Future<StudioCounts?> studioSummary() async {
    final response = await studioSummaryWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StudioCounts',) as StudioCounts;
    
    }
    return null;
  }

  /// Topics of an exam, for the editor's topic picker. Role CREATOR or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] examCode (required):
  Future<Response> studioTopicsWithHttpInfo(String examCode,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/studio/topics';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

      queryParams.addAll(_queryParams('', 'examCode', examCode));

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

  /// Topics of an exam, for the editor's topic picker. Role CREATOR or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] examCode (required):
  Future<StudioTopics?> studioTopics(String examCode,) async {
    final response = await studioTopicsWithHttpInfo(examCode,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StudioTopics',) as StudioTopics;
    
    }
    return null;
  }

  /// Undo listed automatic actions (each at most once). Role OPS or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskAutomationUndoBody] deskAutomationUndoBody:
  Future<Response> undoAutomationWithHttpInfo(String idempotencyKey, { DeskAutomationUndoBody? deskAutomationUndoBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/automation-log/undo';

    // ignore: prefer_final_locals
    Object? postBody = deskAutomationUndoBody;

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

  /// Undo listed automatic actions (each at most once). Role OPS or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskAutomationUndoBody] deskAutomationUndoBody:
  Future<DeskAutomationUndoResult?> undoAutomation(String idempotencyKey, { DeskAutomationUndoBody? deskAutomationUndoBody, }) async {
    final response = await undoAutomationWithHttpInfo(idempotencyKey,  deskAutomationUndoBody: deskAutomationUndoBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskAutomationUndoResult',) as DeskAutomationUndoResult;
    
    }
    return null;
  }

  /// Fix the text, options, answer or pictures of a pending question. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskPaperQuestionPatch] deskPaperQuestionPatch:
  Future<Response> updateDeskPaperQuestionWithHttpInfo(String id, String idempotencyKey, { DeskPaperQuestionPatch? deskPaperQuestionPatch, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/paper-questions/{id}'
      .replaceAll('{id}', id);

    // ignore: prefer_final_locals
    Object? postBody = deskPaperQuestionPatch;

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

  /// Fix the text, options, answer or pictures of a pending question. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskPaperQuestionPatch] deskPaperQuestionPatch:
  Future<DeskPaperQuestion?> updateDeskPaperQuestion(String id, String idempotencyKey, { DeskPaperQuestionPatch? deskPaperQuestionPatch, }) async {
    final response = await updateDeskPaperQuestionWithHttpInfo(id, idempotencyKey,  deskPaperQuestionPatch: deskPaperQuestionPatch, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskPaperQuestion',) as DeskPaperQuestion;
    
    }
    return null;
  }
}
