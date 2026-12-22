//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class DeskApi {
  DeskApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Role ADMIN. Make a person an admin of this institution only. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [AddInstitutionAdminBody] addInstitutionAdminBody:
  Future<Response> addDeskInstitutionAdminWithHttpInfo(String institutionId, String idempotencyKey, { AddInstitutionAdminBody? addInstitutionAdminBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/institutions/{institutionId}/admins'
      .replaceAll('{institutionId}', institutionId);

    // ignore: prefer_final_locals
    Object? postBody = addInstitutionAdminBody;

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

  /// Role ADMIN. Make a person an admin of this institution only. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [AddInstitutionAdminBody] addInstitutionAdminBody:
  Future<InstitutionOk?> addDeskInstitutionAdmin(String institutionId, String idempotencyKey, { AddInstitutionAdminBody? addInstitutionAdminBody, }) async {
    final response = await addDeskInstitutionAdminWithHttpInfo(institutionId, idempotencyKey,  addInstitutionAdminBody: addInstitutionAdminBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InstitutionOk',) as InstitutionOk;
    
    }
    return null;
  }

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

  /// Archive a challenge: learners can no longer start it. Role OPS or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] challengeId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> archiveSeasonChallengeWithHttpInfo(String challengeId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/challenges/{challengeId}/archive'
      .replaceAll('{challengeId}', challengeId);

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

  /// Archive a challenge: learners can no longer start it. Role OPS or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] challengeId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<SeasonChallenge?> archiveSeasonChallenge(String challengeId, String idempotencyKey,) async {
    final response = await archiveSeasonChallengeWithHttpInfo(challengeId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SeasonChallenge',) as SeasonChallenge;
    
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

  /// Role ADMIN. Cancel a seat plan: its seats are removed and their Pro from the seat is revoked. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] planId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> cancelDeskSeatPlanWithHttpInfo(String institutionId, String planId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/institutions/{institutionId}/seat-plans/{planId}/cancel'
      .replaceAll('{institutionId}', institutionId)
      .replaceAll('{planId}', planId);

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

  /// Role ADMIN. Cancel a seat plan: its seats are removed and their Pro from the seat is revoked. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] planId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<InstitutionOk?> cancelDeskSeatPlan(String institutionId, String planId, String idempotencyKey,) async {
    final response = await cancelDeskSeatPlanWithHttpInfo(institutionId, planId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InstitutionOk',) as InstitutionOk;
    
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

  /// A short-lived signed upload for one artwork image on Cloudinary. 503 ARTWORK_UPLOADS_DISABLED when uploads are not set up. Role OPS or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ArtworkTicketBody] artworkTicketBody:
  Future<Response> cosmeticArtworkTicketWithHttpInfo(String idempotencyKey, { ArtworkTicketBody? artworkTicketBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/cosmetics/artwork-ticket';

    // ignore: prefer_final_locals
    Object? postBody = artworkTicketBody;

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

  /// A short-lived signed upload for one artwork image on Cloudinary. 503 ARTWORK_UPLOADS_DISABLED when uploads are not set up. Role OPS or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ArtworkTicketBody] artworkTicketBody:
  Future<ArtworkTicket?> cosmeticArtworkTicket(String idempotencyKey, { ArtworkTicketBody? artworkTicketBody, }) async {
    final response = await cosmeticArtworkTicketWithHttpInfo(idempotencyKey,  artworkTicketBody: artworkTicketBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ArtworkTicket',) as ArtworkTicket;
    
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

  /// Create a batch with its first invite code. ADMIN, or an INSTITUTION_ADMIN of this institution. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CreateBatchBody] createBatchBody:
  Future<Response> createDeskBatchWithHttpInfo(String institutionId, String idempotencyKey, { CreateBatchBody? createBatchBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/institutions/{institutionId}/batches'
      .replaceAll('{institutionId}', institutionId);

    // ignore: prefer_final_locals
    Object? postBody = createBatchBody;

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

  /// Create a batch with its first invite code. ADMIN, or an INSTITUTION_ADMIN of this institution. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CreateBatchBody] createBatchBody:
  Future<InstituteBatch?> createDeskBatch(String institutionId, String idempotencyKey, { CreateBatchBody? createBatchBody, }) async {
    final response = await createDeskBatchWithHttpInfo(institutionId, idempotencyKey,  createBatchBody: createBatchBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InstituteBatch',) as InstituteBatch;
    
    }
    return null;
  }

  /// Role ADMIN. Create an institution. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CreateInstitutionBody] createInstitutionBody:
  Future<Response> createDeskInstitutionWithHttpInfo(String idempotencyKey, { CreateInstitutionBody? createInstitutionBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/institutions';

    // ignore: prefer_final_locals
    Object? postBody = createInstitutionBody;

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

  /// Role ADMIN. Create an institution. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CreateInstitutionBody] createInstitutionBody:
  Future<InstitutionDetail?> createDeskInstitution(String idempotencyKey, { CreateInstitutionBody? createInstitutionBody, }) async {
    final response = await createDeskInstitutionWithHttpInfo(idempotencyKey,  createInstitutionBody: createInstitutionBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InstitutionDetail',) as InstitutionDetail;
    
    }
    return null;
  }

  /// Role ADMIN. Record a seat plan after an invoice or offline payment. Audited. Price falls back to seats x the Desk default seat price.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CreateSeatPlanBody] createSeatPlanBody:
  Future<Response> createDeskSeatPlanWithHttpInfo(String institutionId, String idempotencyKey, { CreateSeatPlanBody? createSeatPlanBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/institutions/{institutionId}/seat-plans'
      .replaceAll('{institutionId}', institutionId);

    // ignore: prefer_final_locals
    Object? postBody = createSeatPlanBody;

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

  /// Role ADMIN. Record a seat plan after an invoice or offline payment. Audited. Price falls back to seats x the Desk default seat price.
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CreateSeatPlanBody] createSeatPlanBody:
  Future<SeatPlanRow?> createDeskSeatPlan(String institutionId, String idempotencyKey, { CreateSeatPlanBody? createSeatPlanBody, }) async {
    final response = await createDeskSeatPlanWithHttpInfo(institutionId, idempotencyKey,  createSeatPlanBody: createSeatPlanBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SeatPlanRow',) as SeatPlanRow;
    
    }
    return null;
  }

  /// Add a subject. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskSubjectCreate] deskSubjectCreate:
  Future<Response> createDeskSubjectWithHttpInfo(String idempotencyKey, { DeskSubjectCreate? deskSubjectCreate, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/syllabus/subjects';

    // ignore: prefer_final_locals
    Object? postBody = deskSubjectCreate;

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

  /// Add a subject. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskSubjectCreate] deskSubjectCreate:
  Future<DeskSubject?> createDeskSubject(String idempotencyKey, { DeskSubjectCreate? deskSubjectCreate, }) async {
    final response = await createDeskSubjectWithHttpInfo(idempotencyKey,  deskSubjectCreate: deskSubjectCreate, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskSubject',) as DeskSubject;
    
    }
    return null;
  }

  /// Add a topic to a subject at a level, tagged to one or more exams. It goes to the end of its level. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskTopicCreate] deskTopicCreate:
  Future<Response> createDeskTopicWithHttpInfo(String idempotencyKey, { DeskTopicCreate? deskTopicCreate, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/syllabus/topics';

    // ignore: prefer_final_locals
    Object? postBody = deskTopicCreate;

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

  /// Add a topic to a subject at a level, tagged to one or more exams. It goes to the end of its level. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskTopicCreate] deskTopicCreate:
  Future<DeskSyllabusTopic?> createDeskTopic(String idempotencyKey, { DeskTopicCreate? deskTopicCreate, }) async {
    final response = await createDeskTopicWithHttpInfo(idempotencyKey,  deskTopicCreate: deskTopicCreate, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskSyllabusTopic',) as DeskSyllabusTopic;
    
    }
    return null;
  }

  /// Create a draft challenge for any season, event or venue. Role OPS or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ChallengeBody] challengeBody:
  Future<Response> createSeasonChallengeWithHttpInfo(String idempotencyKey, { ChallengeBody? challengeBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/challenges';

    // ignore: prefer_final_locals
    Object? postBody = challengeBody;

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

  /// Create a draft challenge for any season, event or venue. Role OPS or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ChallengeBody] challengeBody:
  Future<SeasonChallenge?> createSeasonChallenge(String idempotencyKey, { ChallengeBody? challengeBody, }) async {
    final response = await createSeasonChallengeWithHttpInfo(idempotencyKey,  challengeBody: challengeBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SeasonChallenge',) as SeasonChallenge;
    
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

  /// Delete a saved reply. Audited. Role SUPPORT_AGENT or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] replyId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> deleteSavedReplyWithHttpInfo(String replyId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/support/saved-replies/{replyId}/delete'
      .replaceAll('{replyId}', replyId);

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

  /// Delete a saved reply. Audited. Role SUPPORT_AGENT or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] replyId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<ReplyDeleted?> deleteSavedReply(String replyId, String idempotencyKey,) async {
    final response = await deleteSavedReplyWithHttpInfo(replyId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ReplyDeleted',) as ReplyDeleted;
    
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

  /// The whole catalogue, hidden items too, filtered and paged. Role OPS or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [CosmeticKind] kind:
  ///
  /// * [CosmeticUnlockRule] rule:
  ///
  /// * [String] active:
  ///
  /// * [String] q:
  ///
  /// * [int] page:
  ///
  /// * [int] pageSize:
  Future<Response> deskCosmeticsWithHttpInfo({ CosmeticKind? kind, CosmeticUnlockRule? rule, String? active, String? q, int? page, int? pageSize, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/cosmetics';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (kind != null) {
      queryParams.addAll(_queryParams('', 'kind', kind));
    }
    if (rule != null) {
      queryParams.addAll(_queryParams('', 'rule', rule));
    }
    if (active != null) {
      queryParams.addAll(_queryParams('', 'active', active));
    }
    if (q != null) {
      queryParams.addAll(_queryParams('', 'q', q));
    }
    if (page != null) {
      queryParams.addAll(_queryParams('', 'page', page));
    }
    if (pageSize != null) {
      queryParams.addAll(_queryParams('', 'pageSize', pageSize));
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

  /// The whole catalogue, hidden items too, filtered and paged. Role OPS or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [CosmeticKind] kind:
  ///
  /// * [CosmeticUnlockRule] rule:
  ///
  /// * [String] active:
  ///
  /// * [String] q:
  ///
  /// * [int] page:
  ///
  /// * [int] pageSize:
  Future<DeskCosmeticPage?> deskCosmetics({ CosmeticKind? kind, CosmeticUnlockRule? rule, String? active, String? q, int? page, int? pageSize, }) async {
    final response = await deskCosmeticsWithHttpInfo( kind: kind, rule: rule, active: active, q: q, page: page, pageSize: pageSize, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskCosmeticPage',) as DeskCosmeticPage;
    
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

  /// One learner's Sparks ledger by user id or email, for support. Read-only. Every lookup is audited. Role SUPPORT_AGENT, FINANCE or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] userId:
  ///
  /// * [String] email:
  ///
  /// * [int] limit:
  Future<Response> deskSparksLedgerWithHttpInfo({ String? userId, String? email, int? limit, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/sparks/ledger';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (userId != null) {
      queryParams.addAll(_queryParams('', 'userId', userId));
    }
    if (email != null) {
      queryParams.addAll(_queryParams('', 'email', email));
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

  /// One learner's Sparks ledger by user id or email, for support. Read-only. Every lookup is audited. Role SUPPORT_AGENT, FINANCE or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] userId:
  ///
  /// * [String] email:
  ///
  /// * [int] limit:
  Future<SparksLedger?> deskSparksLedger({ String? userId, String? email, int? limit, }) async {
    final response = await deskSparksLedgerWithHttpInfo( userId: userId, email: email, limit: limit, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SparksLedger',) as SparksLedger;
    
    }
    return null;
  }

  /// Read-only Sparks totals: sold, spent, reversed, outstanding, and the items bought with Sparks. Role FINANCE or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> deskSparksOverviewWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/sparks/overview';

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

  /// Read-only Sparks totals: sold, spent, reversed, outstanding, and the items bought with Sparks. Role FINANCE or ADMIN.
  Future<SparksOverview?> deskSparksOverview() async {
    final response = await deskSparksOverviewWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SparksOverview',) as SparksOverview;
    
    }
    return null;
  }

  /// One learner: profile, progress, activity and recent events. Email masked. Writes an audit row for every view. Role SUPPORT_AGENT, OPS or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] userId (required):
  Future<Response> deskUserWithHttpInfo(String userId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/users/{userId}'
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

  /// One learner: profile, progress, activity and recent events. Email masked. Writes an audit row for every view. Role SUPPORT_AGENT, OPS or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] userId (required):
  Future<DeskUserDetail?> deskUser(String userId,) async {
    final response = await deskUserWithHttpInfo(userId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskUserDetail',) as DeskUserDetail;
    
    }
    return null;
  }

  /// Show the learner's email to staff. A reason is required and the reveal is audited. Role SUPPORT_AGENT, OPS or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] userId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskUserRevealBody] deskUserRevealBody:
  Future<Response> deskUserRevealEmailWithHttpInfo(String userId, String idempotencyKey, { DeskUserRevealBody? deskUserRevealBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/users/{userId}/reveal-email'
      .replaceAll('{userId}', userId);

    // ignore: prefer_final_locals
    Object? postBody = deskUserRevealBody;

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

  /// Show the learner's email to staff. A reason is required and the reveal is audited. Role SUPPORT_AGENT, OPS or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] userId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskUserRevealBody] deskUserRevealBody:
  Future<DeskUserRevealedEmail?> deskUserRevealEmail(String userId, String idempotencyKey, { DeskUserRevealBody? deskUserRevealBody, }) async {
    final response = await deskUserRevealEmailWithHttpInfo(userId, idempotencyKey,  deskUserRevealBody: deskUserRevealBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskUserRevealedEmail',) as DeskUserRevealedEmail;
    
    }
    return null;
  }

  /// Search and list learners: by display name or email prefix, with track, plan and activity filters. Email is never returned. Role SUPPORT_AGENT, OPS or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] q:
  ///
  /// * [String] track:
  ///
  /// * [String] plan:
  ///
  /// * [String] active:
  ///
  /// * [String] sort:
  ///
  /// * [String] cursor:
  ///
  /// * [int] limit:
  Future<Response> deskUsersWithHttpInfo({ String? q, String? track, String? plan, String? active, String? sort, String? cursor, int? limit, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/users';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (q != null) {
      queryParams.addAll(_queryParams('', 'q', q));
    }
    if (track != null) {
      queryParams.addAll(_queryParams('', 'track', track));
    }
    if (plan != null) {
      queryParams.addAll(_queryParams('', 'plan', plan));
    }
    if (active != null) {
      queryParams.addAll(_queryParams('', 'active', active));
    }
    if (sort != null) {
      queryParams.addAll(_queryParams('', 'sort', sort));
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

  /// Search and list learners: by display name or email prefix, with track, plan and activity filters. Email is never returned. Role SUPPORT_AGENT, OPS or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] q:
  ///
  /// * [String] track:
  ///
  /// * [String] plan:
  ///
  /// * [String] active:
  ///
  /// * [String] sort:
  ///
  /// * [String] cursor:
  ///
  /// * [int] limit:
  Future<DeskUserPage?> deskUsers({ String? q, String? track, String? plan, String? active, String? sort, String? cursor, int? limit, }) async {
    final response = await deskUsersWithHttpInfo( q: q, track: track, plan: plan, active: active, sort: sort, cursor: cursor, limit: limit, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskUserPage',) as DeskUserPage;
    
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

  /// Ask the AI gateway (free models first) for a lesson DRAFT for this topic. Saved as a Studio draft; never shown to learners until a reviewer approves it. Off unless the setting ai.lesson_drafts_enabled is 1. Role CREATOR or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] topicId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> draftDeskLessonWithHttpInfo(String topicId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/syllabus/topics/{topicId}/lesson-draft'
      .replaceAll('{topicId}', topicId);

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

  /// Ask the AI gateway (free models first) for a lesson DRAFT for this topic. Saved as a Studio draft; never shown to learners until a reviewer approves it. Off unless the setting ai.lesson_drafts_enabled is 1. Role CREATOR or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] topicId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<DeskLessonDraft?> draftDeskLesson(String topicId, String idempotencyKey,) async {
    final response = await draftDeskLessonWithHttpInfo(topicId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskLessonDraft',) as DeskLessonDraft;
    
    }
    return null;
  }

  /// End a promo now: the product returns to its list price. Role ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] productId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> endDeskProductPromoWithHttpInfo(String productId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/billing/products/{productId}/promo/end'
      .replaceAll('{productId}', productId);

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

  /// End a promo now: the product returns to its list price. Role ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] productId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<DeskProduct?> endDeskProductPromo(String productId, String idempotencyKey,) async {
    final response = await endDeskProductPromoWithHttpInfo(productId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskProduct',) as DeskProduct;
    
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

  /// CSV of audit entries matching the filters (up to 5,000, newest first). Role ADMIN. The export itself is audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] action:
  ///
  /// * [String] actorId:
  ///
  /// * [String] entityType:
  ///
  /// * [String] severity:
  ///
  /// * [String] q:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  Future<Response> exportAuditWithHttpInfo({ String? action, String? actorId, String? entityType, String? severity, String? q, DateTime? from, DateTime? to, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/admin/audit/export';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (action != null) {
      queryParams.addAll(_queryParams('', 'action', action));
    }
    if (actorId != null) {
      queryParams.addAll(_queryParams('', 'actorId', actorId));
    }
    if (entityType != null) {
      queryParams.addAll(_queryParams('', 'entityType', entityType));
    }
    if (severity != null) {
      queryParams.addAll(_queryParams('', 'severity', severity));
    }
    if (q != null) {
      queryParams.addAll(_queryParams('', 'q', q));
    }
    if (from != null) {
      queryParams.addAll(_queryParams('', 'from', from));
    }
    if (to != null) {
      queryParams.addAll(_queryParams('', 'to', to));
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

  /// CSV of audit entries matching the filters (up to 5,000, newest first). Role ADMIN. The export itself is audited.
  ///
  /// Parameters:
  ///
  /// * [String] action:
  ///
  /// * [String] actorId:
  ///
  /// * [String] entityType:
  ///
  /// * [String] severity:
  ///
  /// * [String] q:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  Future<AuditExport?> exportAudit({ String? action, String? actorId, String? entityType, String? severity, String? q, DateTime? from, DateTime? to, }) async {
    final response = await exportAuditWithHttpInfo( action: action, actorId: actorId, entityType: entityType, severity: severity, q: q, from: from, to: to, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'AuditExport',) as AuditExport;
    
    }
    return null;
  }

  /// The same progress as plain-text CSV: consenting learners only, display names only. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] batchId (required):
  Future<Response> exportDeskBatchProgressWithHttpInfo(String institutionId, String batchId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/institutions/{institutionId}/batches/{batchId}/export'
      .replaceAll('{institutionId}', institutionId)
      .replaceAll('{batchId}', batchId);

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

  /// The same progress as plain-text CSV: consenting learners only, display names only. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] batchId (required):
  Future<BatchProgressExport?> exportDeskBatchProgress(String institutionId, String batchId,) async {
    final response = await exportDeskBatchProgressWithHttpInfo(institutionId, batchId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'BatchProgressExport',) as BatchProgressExport;
    
    }
    return null;
  }

  /// CSV of paid and refunded payments in a date range. Role FINANCE or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  Future<Response> exportFinancePaymentsWithHttpInfo({ DateTime? from, DateTime? to, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/finance/export';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (from != null) {
      queryParams.addAll(_queryParams('', 'from', from));
    }
    if (to != null) {
      queryParams.addAll(_queryParams('', 'to', to));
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

  /// CSV of paid and refunded payments in a date range. Role FINANCE or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  Future<FinanceExport?> exportFinancePayments({ DateTime? from, DateTime? to, }) async {
    final response = await exportFinancePaymentsWithHttpInfo( from: from, to: to, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FinanceExport',) as FinanceExport;
    
    }
    return null;
  }

  /// AI tokens and cost per feature per day, top consumers by pseudonym (only with 5 or more users), spend against the monthly cap, and circuit breaker state. Role FINANCE or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [int] days:
  Future<Response> getAiUsageWithHttpInfo({ int? days, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/ai/usage';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (days != null) {
      queryParams.addAll(_queryParams('', 'days', days));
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

  /// AI tokens and cost per feature per day, top consumers by pseudonym (only with 5 or more users), spend against the monthly cap, and circuit breaker state. Role FINANCE or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [int] days:
  Future<AiUsageOverview?> getAiUsage({ int? days, }) async {
    final response = await getAiUsageWithHttpInfo( days: days, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'AiUsageOverview',) as AiUsageOverview;
    
    }
    return null;
  }

  /// This week's batch totals and one row per learner who agreed to share. Display names only. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] batchId (required):
  Future<Response> getDeskBatchProgressWithHttpInfo(String institutionId, String batchId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/institutions/{institutionId}/batches/{batchId}/progress'
      .replaceAll('{institutionId}', institutionId)
      .replaceAll('{batchId}', batchId);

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

  /// This week's batch totals and one row per learner who agreed to share. Display names only. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] batchId (required):
  Future<BatchProgress?> getDeskBatchProgress(String institutionId, String batchId,) async {
    final response = await getDeskBatchProgressWithHttpInfo(institutionId, batchId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'BatchProgress',) as BatchProgress;
    
    }
    return null;
  }

  /// Desk Growth (plan v2 Phase 4): per-day aggregates for the last 30 IST days. Counts only, no person is named. Role OPS or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getDeskGrowthWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/growth';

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

  /// Desk Growth (plan v2 Phase 4): per-day aggregates for the last 30 IST days. Counts only, no person is named. Role OPS or ADMIN.
  Future<DeskGrowth?> getDeskGrowth() async {
    final response = await getDeskGrowthWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskGrowth',) as DeskGrowth;
    
    }
    return null;
  }

  /// Desk Growth engagement cards for 7, 30 or 90 days: DAU and WAU, D1/D3/D7/D30 retention, sessions per active learner, core action completion, onboarding funnel, feature use, top screens, install to first lesson to Pro screen counts and notification open rate per template. Aggregates only, consenting adults only; any group under 5 learners is hidden (null or left out). Role OPS, FINANCE or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [int] days:
  Future<Response> getDeskGrowthEngagementWithHttpInfo({ int? days, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/growth/engagement';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (days != null) {
      queryParams.addAll(_queryParams('', 'days', days));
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

  /// Desk Growth engagement cards for 7, 30 or 90 days: DAU and WAU, D1/D3/D7/D30 retention, sessions per active learner, core action completion, onboarding funnel, feature use, top screens, install to first lesson to Pro screen counts and notification open rate per template. Aggregates only, consenting adults only; any group under 5 learners is hidden (null or left out). Role OPS, FINANCE or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [int] days:
  Future<DeskGrowthInsights?> getDeskGrowthEngagement({ int? days, }) async {
    final response = await getDeskGrowthEngagementWithHttpInfo( days: days, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskGrowthInsights',) as DeskGrowthInsights;
    
    }
    return null;
  }

  /// Desk Growth cards for 7, 30 or 90 days: sign-ups, activation, active learners by track, mocks, retention cohorts, referrals, Pro conversion, feed. Aggregates only; a card that cannot be read comes back with ok=false and the rest still load. Role OPS, FINANCE or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [int] days:
  Future<Response> getDeskGrowthInsightsWithHttpInfo({ int? days, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/growth/insights';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (days != null) {
      queryParams.addAll(_queryParams('', 'days', days));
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

  /// Desk Growth cards for 7, 30 or 90 days: sign-ups, activation, active learners by track, mocks, retention cohorts, referrals, Pro conversion, feed. Aggregates only; a card that cannot be read comes back with ok=false and the rest still load. Role OPS, FINANCE or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [int] days:
  Future<DeskGrowthInsights?> getDeskGrowthInsights({ int? days, }) async {
    final response = await getDeskGrowthInsightsWithHttpInfo( days: days, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskGrowthInsights',) as DeskGrowthInsights;
    
    }
    return null;
  }

  /// Batches, seat plans, seat usage and admins. ADMIN, or an INSTITUTION_ADMIN of this institution.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  Future<Response> getDeskInstitutionWithHttpInfo(String institutionId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/institutions/{institutionId}'
      .replaceAll('{institutionId}', institutionId);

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

  /// Batches, seat plans, seat usage and admins. ADMIN, or an INSTITUTION_ADMIN of this institution.
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  Future<InstitutionDetail?> getDeskInstitution(String institutionId,) async {
    final response = await getDeskInstitutionWithHttpInfo(institutionId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InstitutionDetail',) as InstitutionDetail;
    
    }
    return null;
  }

  /// Onboarding status (invited, accepted, active) and the invitations of one institution.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  Future<Response> getDeskInstitutionOnboardingWithHttpInfo(String institutionId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/institutions/{institutionId}/onboarding'
      .replaceAll('{institutionId}', institutionId);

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

  /// Onboarding status (invited, accepted, active) and the invitations of one institution.
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  Future<InstitutionOnboarding?> getDeskInstitutionOnboarding(String institutionId,) async {
    final response = await getDeskInstitutionOnboardingWithHttpInfo(institutionId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InstitutionOnboarding',) as InstitutionOnboarding;
    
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

  /// One exam's syllabus by subject and level, retired topics included.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] examCode (required):
  Future<Response> getDeskSyllabusWithHttpInfo(String examCode,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/syllabus/{examCode}'
      .replaceAll('{examCode}', examCode);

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

  /// One exam's syllabus by subject and level, retired topics included.
  ///
  /// Parameters:
  ///
  /// * [String] examCode (required):
  Future<DeskSyllabus?> getDeskSyllabus(String examCode,) async {
    final response = await getDeskSyllabusWithHttpInfo(examCode,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskSyllabus',) as DeskSyllabus;
    
    }
    return null;
  }

  /// How many unread notices the signed-in staff member has (the bell).
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getDeskUnreadWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/notifications/unread';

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

  /// How many unread notices the signed-in staff member has (the bell).
  Future<DeskUnread?> getDeskUnread() async {
    final response = await getDeskUnreadWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskUnread',) as DeskUnread;
    
    }
    return null;
  }

  /// Emails and codes sent today and over 7 days per provider (Brevo, SMTP), quota used and left, split by purpose, the code abuse guard numbers and the last 20 failures (error codes only). Never an address, a code or a key. Role ADMIN. Response is Cache-Control: private, no-store.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getEmailUsageWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/admin/email-usage';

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

  /// Emails and codes sent today and over 7 days per provider (Brevo, SMTP), quota used and left, split by purpose, the code abuse guard numbers and the last 20 failures (error codes only). Never an address, a code or a key. Role ADMIN. Response is Cache-Control: private, no-store.
  Future<EmailUsage?> getEmailUsage() async {
    final response = await getEmailUsageWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'EmailUsage',) as EmailUsage;
    
    }
    return null;
  }

  /// Payments that need a person: stuck pending, recently failed, refunds Razorpay did not accept. Role FINANCE or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getFinanceAttentionWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/finance/attention';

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

  /// Payments that need a person: stuck pending, recently failed, refunds Razorpay did not accept. Role FINANCE or ADMIN.
  Future<FinanceAttention?> getFinanceAttention() async {
    final response = await getFinanceAttentionWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FinanceAttention',) as FinanceAttention;
    
    }
    return null;
  }

  /// One payment with its invoice, access, subscription and refunds. Role FINANCE or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] purchaseId (required):
  Future<Response> getFinancePaymentWithHttpInfo(String purchaseId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/finance/payments/{purchaseId}'
      .replaceAll('{purchaseId}', purchaseId);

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

  /// One payment with its invoice, access, subscription and refunds. Role FINANCE or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] purchaseId (required):
  Future<FinanceDetail?> getFinancePayment(String purchaseId,) async {
    final response = await getFinancePaymentWithHttpInfo(purchaseId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FinanceDetail',) as FinanceDetail;
    
    }
    return null;
  }

  /// Compares recorded Razorpay payments with the access learners hold: paid without access, refunded still active, stuck. Role FINANCE or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  Future<Response> getFinanceReconciliationWithHttpInfo({ DateTime? from, DateTime? to, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/finance/reconciliation';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (from != null) {
      queryParams.addAll(_queryParams('', 'from', from));
    }
    if (to != null) {
      queryParams.addAll(_queryParams('', 'to', to));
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

  /// Compares recorded Razorpay payments with the access learners hold: paid without access, refunded still active, stuck. Role FINANCE or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  Future<FinanceReconciliation?> getFinanceReconciliation({ DateTime? from, DateTime? to, }) async {
    final response = await getFinanceReconciliationWithHttpInfo( from: from, to: to, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FinanceReconciliation',) as FinanceReconciliation;
    
    }
    return null;
  }

  /// Revenue for a date range: gross, refunded, kept, and by product. Default: last 30 days. Role FINANCE or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  Future<Response> getFinanceSummaryWithHttpInfo({ DateTime? from, DateTime? to, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/finance/summary';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (from != null) {
      queryParams.addAll(_queryParams('', 'from', from));
    }
    if (to != null) {
      queryParams.addAll(_queryParams('', 'to', to));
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

  /// Revenue for a date range: gross, refunded, kept, and by product. Default: last 30 days. Role FINANCE or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  Future<FinanceSummary?> getFinanceSummary({ DateTime? from, DateTime? to, }) async {
    final response = await getFinanceSummaryWithHttpInfo( from: from, to: to, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FinanceSummary',) as FinanceSummary;
    
    }
    return null;
  }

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

  /// Stall dashboard: challenges started, submitted and passed, sticker codes issued and redeemed. Role OPS, ADMIN or SUPPORT_AGENT.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getStallStatsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/stall';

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

  /// Stall dashboard: challenges started, submitted and passed, sticker codes issued and redeemed. Role OPS, ADMIN or SUPPORT_AGENT.
  Future<StallStats?> getStallStats() async {
    final response = await getStallStatsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StallStats',) as StallStats;
    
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

  /// Invite an administrator (ADMIN only) or a mentor by email. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [InstitutionInviteBody] institutionInviteBody:
  Future<Response> inviteDeskInstitutionPersonWithHttpInfo(String institutionId, String idempotencyKey, { InstitutionInviteBody? institutionInviteBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/institutions/{institutionId}/invites'
      .replaceAll('{institutionId}', institutionId);

    // ignore: prefer_final_locals
    Object? postBody = institutionInviteBody;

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

  /// Invite an administrator (ADMIN only) or a mentor by email. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [InstitutionInviteBody] institutionInviteBody:
  Future<InstitutionInviteSent?> inviteDeskInstitutionPerson(String institutionId, String idempotencyKey, { InstitutionInviteBody? institutionInviteBody, }) async {
    final response = await inviteDeskInstitutionPersonWithHttpInfo(institutionId, idempotencyKey,  institutionInviteBody: institutionInviteBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InstitutionInviteSent',) as InstitutionInviteSent;
    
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

  /// Desk Feed (plan v2 Phase 4): newest learner posts, read-only, display names only, with whether a moderator hid each. Role MODERATOR or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] cursor:
  ///
  /// * [int] limit:
  ///
  /// * [int] offset:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  ///
  /// * [String] kind:
  ///
  /// * [String] trackCode:
  ///
  /// * [String] status:
  ///
  /// * [String] author:
  ///
  /// * [String] q:
  Future<Response> listDeskFeedWithHttpInfo({ String? cursor, int? limit, int? offset, DateTime? from, DateTime? to, String? kind, String? trackCode, String? status, String? author, String? q, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/feed';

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
    if (offset != null) {
      queryParams.addAll(_queryParams('', 'offset', offset));
    }
    if (from != null) {
      queryParams.addAll(_queryParams('', 'from', from));
    }
    if (to != null) {
      queryParams.addAll(_queryParams('', 'to', to));
    }
    if (kind != null) {
      queryParams.addAll(_queryParams('', 'kind', kind));
    }
    if (trackCode != null) {
      queryParams.addAll(_queryParams('', 'trackCode', trackCode));
    }
    if (status != null) {
      queryParams.addAll(_queryParams('', 'status', status));
    }
    if (author != null) {
      queryParams.addAll(_queryParams('', 'author', author));
    }
    if (q != null) {
      queryParams.addAll(_queryParams('', 'q', q));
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

  /// Desk Feed (plan v2 Phase 4): newest learner posts, read-only, display names only, with whether a moderator hid each. Role MODERATOR or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] cursor:
  ///
  /// * [int] limit:
  ///
  /// * [int] offset:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  ///
  /// * [String] kind:
  ///
  /// * [String] trackCode:
  ///
  /// * [String] status:
  ///
  /// * [String] author:
  ///
  /// * [String] q:
  Future<DeskFeedPage?> listDeskFeed({ String? cursor, int? limit, int? offset, DateTime? from, DateTime? to, String? kind, String? trackCode, String? status, String? author, String? q, }) async {
    final response = await listDeskFeedWithHttpInfo( cursor: cursor, limit: limit, offset: offset, from: from, to: to, kind: kind, trackCode: trackCode, status: status, author: author, q: q, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskFeedPage',) as DeskFeedPage;
    
    }
    return null;
  }

  /// ADMIN: every institution. INSTITUTION_ADMIN: only the institutions they administer.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listDeskInstitutionsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/institutions';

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

  /// ADMIN: every institution. INSTITUTION_ADMIN: only the institutions they administer.
  Future<InstitutionList?> listDeskInstitutions() async {
    final response = await listDeskInstitutionsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InstitutionList',) as InstitutionList;
    
    }
    return null;
  }

  /// The signed-in staff member's notices (queues their roles can work) with read state, filters and paging.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] state:
  ///
  /// * [String] type:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  ///
  /// * [int] offset:
  ///
  /// * [int] limit:
  Future<Response> listDeskNotificationsWithHttpInfo({ String? state, String? type, DateTime? from, DateTime? to, int? offset, int? limit, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/notifications';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (state != null) {
      queryParams.addAll(_queryParams('', 'state', state));
    }
    if (type != null) {
      queryParams.addAll(_queryParams('', 'type', type));
    }
    if (from != null) {
      queryParams.addAll(_queryParams('', 'from', from));
    }
    if (to != null) {
      queryParams.addAll(_queryParams('', 'to', to));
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

  /// The signed-in staff member's notices (queues their roles can work) with read state, filters and paging.
  ///
  /// Parameters:
  ///
  /// * [String] state:
  ///
  /// * [String] type:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  ///
  /// * [int] offset:
  ///
  /// * [int] limit:
  Future<DeskNoticePage?> listDeskNotifications({ String? state, String? type, DateTime? from, DateTime? to, int? offset, int? limit, }) async {
    final response = await listDeskNotificationsWithHttpInfo( state: state, type: type, from: from, to: to, offset: offset, limit: limit, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskNoticePage',) as DeskNoticePage;
    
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

  /// Desk Finance: payments, newest first, with totals. Role FINANCE or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listDeskPaymentsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/payments';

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

  /// Desk Finance: payments, newest first, with totals. Role FINANCE or ADMIN.
  Future<DeskPaymentList?> listDeskPayments() async {
    final response = await listDeskPaymentsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskPaymentList',) as DeskPaymentList;
    
    }
    return null;
  }

  /// Desk Finance plans and prices: every product, switched off ones too, with the price note. Role FINANCE or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listDeskProductsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/billing/products';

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

  /// Desk Finance plans and prices: every product, switched off ones too, with the price note. Role FINANCE or ADMIN.
  Future<DeskProductList?> listDeskProducts() async {
    final response = await listDeskProductsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskProductList',) as DeskProductList;
    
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

  /// Guided tours this staff member has already seen.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listDeskToursSeenWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/tours';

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

  /// Guided tours this staff member has already seen.
  Future<DeskToursSeen?> listDeskToursSeen() async {
    final response = await listDeskToursSeenWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskToursSeen',) as DeskToursSeen;
    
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

  /// Expo Challenge question bank, newest first, with active counts per set. Role OPS, ADMIN or PUBLISHER.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] setName:
  Future<Response> listExpoQuestionsWithHttpInfo({ String? setName, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/expo/questions';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (setName != null) {
      queryParams.addAll(_queryParams('', 'setName', setName));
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

  /// Expo Challenge question bank, newest first, with active counts per set. Role OPS, ADMIN or PUBLISHER.
  ///
  /// Parameters:
  ///
  /// * [String] setName:
  Future<ExpoQuestionList?> listExpoQuestions({ String? setName, }) async {
    final response = await listExpoQuestionsWithHttpInfo( setName: setName, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ExpoQuestionList',) as ExpoQuestionList;
    
    }
    return null;
  }

  /// Razorpay payments, newest first, filtered by status, plan and date, paged by cursor. Role FINANCE or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] status:
  ///
  /// * [String] plan:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  ///
  /// * [String] before:
  ///
  /// * [int] limit:
  Future<Response> listFinancePaymentsWithHttpInfo({ String? status, String? plan, DateTime? from, DateTime? to, String? before, int? limit, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/finance/payments';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (status != null) {
      queryParams.addAll(_queryParams('', 'status', status));
    }
    if (plan != null) {
      queryParams.addAll(_queryParams('', 'plan', plan));
    }
    if (from != null) {
      queryParams.addAll(_queryParams('', 'from', from));
    }
    if (to != null) {
      queryParams.addAll(_queryParams('', 'to', to));
    }
    if (before != null) {
      queryParams.addAll(_queryParams('', 'before', before));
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

  /// Razorpay payments, newest first, filtered by status, plan and date, paged by cursor. Role FINANCE or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] status:
  ///
  /// * [String] plan:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  ///
  /// * [String] before:
  ///
  /// * [int] limit:
  Future<FinancePaymentPage?> listFinancePayments({ String? status, String? plan, DateTime? from, DateTime? to, String? before, int? limit, }) async {
    final response = await listFinancePaymentsWithHttpInfo( status: status, plan: plan, from: from, to: to, before: before, limit: limit, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FinancePaymentPage',) as FinancePaymentPage;
    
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

  /// Seasonal challenges with live attempt, pass and code counts. Role OPS, PUBLISHER or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listSeasonChallengesWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/challenges';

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

  /// Seasonal challenges with live attempt, pass and code counts. Role OPS, PUBLISHER or ADMIN.
  Future<SeasonChallengeList?> listSeasonChallenges() async {
    final response = await listSeasonChallengesWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SeasonChallengeList',) as SeasonChallengeList;
    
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

  /// Staff see a code's checklist (challenge, post preview by display name) before redeeming. Role OPS, ADMIN or SUPPORT_AGENT.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] code (required):
  Future<Response> lookupStickerCodeWithHttpInfo(String code,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/sticker-codes/{code}'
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

  /// Staff see a code's checklist (challenge, post preview by display name) before redeeming. Role OPS, ADMIN or SUPPORT_AGENT.
  ///
  /// Parameters:
  ///
  /// * [String] code (required):
  Future<StickerCodeLookup?> lookupStickerCode(String code,) async {
    final response = await lookupStickerCodeWithHttpInfo(code,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StickerCodeLookup',) as StickerCodeLookup;
    
    }
    return null;
  }

  /// Mark chosen notices, or all of them, as read.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskNoticeReadBody] deskNoticeReadBody:
  Future<Response> markDeskNotificationsReadWithHttpInfo(String idempotencyKey, { DeskNoticeReadBody? deskNoticeReadBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/notifications/read';

    // ignore: prefer_final_locals
    Object? postBody = deskNoticeReadBody;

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

  /// Mark chosen notices, or all of them, as read.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskNoticeReadBody] deskNoticeReadBody:
  Future<DeskNoticeRead?> markDeskNotificationsRead(String idempotencyKey, { DeskNoticeReadBody? deskNoticeReadBody, }) async {
    final response = await markDeskNotificationsReadWithHttpInfo(idempotencyKey,  deskNoticeReadBody: deskNoticeReadBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskNoticeRead',) as DeskNoticeRead;
    
    }
    return null;
  }

  /// Remember that this staff member has seen a guided tour.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskTourSeenBody] deskTourSeenBody:
  Future<Response> markDeskTourSeenWithHttpInfo(String idempotencyKey, { DeskTourSeenBody? deskTourSeenBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/tours/seen';

    // ignore: prefer_final_locals
    Object? postBody = deskTourSeenBody;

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

  /// Remember that this staff member has seen a guided tour.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskTourSeenBody] deskTourSeenBody:
  Future<DeskToursSeen?> markDeskTourSeen(String idempotencyKey, { DeskTourSeenBody? deskTourSeenBody, }) async {
    final response = await markDeskTourSeenWithHttpInfo(idempotencyKey,  deskTourSeenBody: deskTourSeenBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskToursSeen',) as DeskToursSeen;
    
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

  /// Role ADMIN. Create an institution with its administrator contact, optional first seat plan and mentors, and email each invitation with a single-use, expiring set-up link. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [OnboardInstitutionBody] onboardInstitutionBody:
  Future<Response> onboardDeskInstitutionWithHttpInfo(String idempotencyKey, { OnboardInstitutionBody? onboardInstitutionBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/institutions/onboard';

    // ignore: prefer_final_locals
    Object? postBody = onboardInstitutionBody;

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

  /// Role ADMIN. Create an institution with its administrator contact, optional first seat plan and mentors, and email each invitation with a single-use, expiring set-up link. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [OnboardInstitutionBody] onboardInstitutionBody:
  Future<OnboardInstitutionResult?> onboardDeskInstitution(String idempotencyKey, { OnboardInstitutionBody? onboardInstitutionBody, }) async {
    final response = await onboardDeskInstitutionWithHttpInfo(idempotencyKey,  onboardInstitutionBody: onboardInstitutionBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'OnboardInstitutionResult',) as OnboardInstitutionResult;
    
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

  /// Publish: needs enough active questions in its set. Role OPS or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] challengeId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> publishSeasonChallengeWithHttpInfo(String challengeId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/challenges/{challengeId}/publish'
      .replaceAll('{challengeId}', challengeId);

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

  /// Publish: needs enough active questions in its set. Role OPS or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] challengeId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<SeasonChallenge?> publishSeasonChallenge(String challengeId, String idempotencyKey,) async {
    final response = await publishSeasonChallengeWithHttpInfo(challengeId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SeasonChallenge',) as SeasonChallenge;
    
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

  /// Staff check a visitor's code and mark it used (one sticker per code). Role OPS, ADMIN or SUPPORT_AGENT. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [RedeemStickerCodeBody] redeemStickerCodeBody:
  Future<Response> redeemStickerCodeWithHttpInfo(String idempotencyKey, { RedeemStickerCodeBody? redeemStickerCodeBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/sticker-codes/redeem';

    // ignore: prefer_final_locals
    Object? postBody = redeemStickerCodeBody;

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

  /// Staff check a visitor's code and mark it used (one sticker per code). Role OPS, ADMIN or SUPPORT_AGENT. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [RedeemStickerCodeBody] redeemStickerCodeBody:
  Future<StickerCodeRedeemed?> redeemStickerCode(String idempotencyKey, { RedeemStickerCodeBody? redeemStickerCodeBody, }) async {
    final response = await redeemStickerCodeWithHttpInfo(idempotencyKey,  redeemStickerCodeBody: redeemStickerCodeBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StickerCodeRedeemed',) as StickerCodeRedeemed;
    
    }
    return null;
  }

  /// Refund a payment through Razorpay (server side). Follows the documented rule: double charge or not delivered in full; Sparks only when the law requires; other reasons are Admin only. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] purchaseId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [RefundBody] refundBody:
  Future<Response> refundFinancePaymentWithHttpInfo(String purchaseId, String idempotencyKey, { RefundBody? refundBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/finance/payments/{purchaseId}/refund'
      .replaceAll('{purchaseId}', purchaseId);

    // ignore: prefer_final_locals
    Object? postBody = refundBody;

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

  /// Refund a payment through Razorpay (server side). Follows the documented rule: double charge or not delivered in full; Sparks only when the law requires; other reasons are Admin only. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] purchaseId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [RefundBody] refundBody:
  Future<RefundResult?> refundFinancePayment(String purchaseId, String idempotencyKey, { RefundBody? refundBody, }) async {
    final response = await refundFinancePaymentWithHttpInfo(purchaseId, idempotencyKey,  refundBody: refundBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'RefundResult',) as RefundResult;
    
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

  /// Role ADMIN. Take away a person's admin access to this institution. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] userId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> removeDeskInstitutionAdminWithHttpInfo(String institutionId, String userId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/institutions/{institutionId}/admins/{userId}/remove'
      .replaceAll('{institutionId}', institutionId)
      .replaceAll('{userId}', userId);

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

  /// Role ADMIN. Take away a person's admin access to this institution. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] userId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<InstitutionOk?> removeDeskInstitutionAdmin(String institutionId, String userId, String idempotencyKey,) async {
    final response = await removeDeskInstitutionAdminWithHttpInfo(institutionId, userId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InstitutionOk',) as InstitutionOk;
    
    }
    return null;
  }

  /// Remove a learner's seat. ADMIN, or an INSTITUTION_ADMIN of this institution. Sharing stops and the seat's Pro is revoked. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] seatId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> removeDeskSeatWithHttpInfo(String institutionId, String seatId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/institutions/{institutionId}/seats/{seatId}/remove'
      .replaceAll('{institutionId}', institutionId)
      .replaceAll('{seatId}', seatId);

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

  /// Remove a learner's seat. ADMIN, or an INSTITUTION_ADMIN of this institution. Sharing stops and the seat's Pro is revoked. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] seatId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<InstitutionOk?> removeDeskSeat(String institutionId, String seatId, String idempotencyKey,) async {
    final response = await removeDeskSeatWithHttpInfo(institutionId, seatId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InstitutionOk',) as InstitutionOk;
    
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

  /// Send the invitation again with a fresh link. The earlier link stops working. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] inviteId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> resendDeskInstitutionInviteWithHttpInfo(String institutionId, String inviteId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/institutions/{institutionId}/invites/{inviteId}/resend'
      .replaceAll('{institutionId}', institutionId)
      .replaceAll('{inviteId}', inviteId);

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

  /// Send the invitation again with a fresh link. The earlier link stops working. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] inviteId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<InstitutionInviteSent?> resendDeskInstitutionInvite(String institutionId, String inviteId, String idempotencyKey,) async {
    final response = await resendDeskInstitutionInviteWithHttpInfo(institutionId, inviteId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InstitutionInviteSent',) as InstitutionInviteSent;
    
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

  /// Cancel an invitation; its link stops working. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] inviteId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> revokeDeskInstitutionInviteWithHttpInfo(String institutionId, String inviteId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/institutions/{institutionId}/invites/{inviteId}/revoke'
      .replaceAll('{institutionId}', institutionId)
      .replaceAll('{inviteId}', inviteId);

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

  /// Cancel an invitation; its link stops working. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] inviteId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<InstitutionInviteRevoked?> revokeDeskInstitutionInvite(String institutionId, String inviteId, String idempotencyKey,) async {
    final response = await revokeDeskInstitutionInviteWithHttpInfo(institutionId, inviteId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InstitutionInviteRevoked',) as InstitutionInviteRevoked;
    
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

  /// Make a new invite code for a batch. The old one stops working. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] batchId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [RotateInviteBody] rotateInviteBody:
  Future<Response> rotateDeskBatchInviteWithHttpInfo(String institutionId, String batchId, String idempotencyKey, { RotateInviteBody? rotateInviteBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/institutions/{institutionId}/batches/{batchId}/invite'
      .replaceAll('{institutionId}', institutionId)
      .replaceAll('{batchId}', batchId);

    // ignore: prefer_final_locals
    Object? postBody = rotateInviteBody;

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

  /// Make a new invite code for a batch. The old one stops working. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] batchId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [RotateInviteBody] rotateInviteBody:
  Future<InstituteBatch?> rotateDeskBatchInvite(String institutionId, String batchId, String idempotencyKey, { RotateInviteBody? rotateInviteBody, }) async {
    final response = await rotateDeskBatchInviteWithHttpInfo(institutionId, batchId, idempotencyKey,  rotateInviteBody: rotateInviteBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InstituteBatch',) as InstituteBatch;
    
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

  /// Add or edit one item, including its unlock rule, price and artwork. Disable an item with active=false. Role OPS or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SaveCosmeticBody] saveCosmeticBody:
  Future<Response> saveCosmeticWithHttpInfo(String idempotencyKey, { SaveCosmeticBody? saveCosmeticBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/cosmetics';

    // ignore: prefer_final_locals
    Object? postBody = saveCosmeticBody;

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

  /// Add or edit one item, including its unlock rule, price and artwork. Disable an item with active=false. Role OPS or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SaveCosmeticBody] saveCosmeticBody:
  Future<DeskCosmeticItem?> saveCosmetic(String idempotencyKey, { SaveCosmeticBody? saveCosmeticBody, }) async {
    final response = await saveCosmeticWithHttpInfo(idempotencyKey,  saveCosmeticBody: saveCosmeticBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskCosmeticItem',) as DeskCosmeticItem;
    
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

  /// Create or edit one Expo Challenge question (audited). Saving publishes it when active; inactive questions are never drawn.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ExpoQuestionInput] expoQuestionInput:
  Future<Response> saveExpoQuestionWithHttpInfo(String idempotencyKey, { ExpoQuestionInput? expoQuestionInput, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/expo/questions';

    // ignore: prefer_final_locals
    Object? postBody = expoQuestionInput;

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

  /// Create or edit one Expo Challenge question (audited). Saving publishes it when active; inactive questions are never drawn.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ExpoQuestionInput] expoQuestionInput:
  Future<ExpoQuestion?> saveExpoQuestion(String idempotencyKey, { ExpoQuestionInput? expoQuestionInput, }) async {
    final response = await saveExpoQuestionWithHttpInfo(idempotencyKey,  expoQuestionInput: expoQuestionInput, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ExpoQuestion',) as ExpoQuestion;
    
    }
    return null;
  }

  /// Create or edit a saved reply. Audited. Role SUPPORT_AGENT or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SaveReplyBody] saveReplyBody:
  Future<Response> saveSavedReplyWithHttpInfo(String idempotencyKey, { SaveReplyBody? saveReplyBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/support/saved-replies';

    // ignore: prefer_final_locals
    Object? postBody = saveReplyBody;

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

  /// Create or edit a saved reply. Audited. Role SUPPORT_AGENT or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SaveReplyBody] saveReplyBody:
  Future<SavedReply?> saveSavedReply(String idempotencyKey, { SaveReplyBody? saveReplyBody, }) async {
    final response = await saveSavedReplyWithHttpInfo(idempotencyKey,  saveReplyBody: saveReplyBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SavedReply',) as SavedReply;
    
    }
    return null;
  }

  /// Saved replies, most used first. Role SUPPORT_AGENT or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> savedRepliesWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/support/saved-replies';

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

  /// Saved replies, most used first. Role SUPPORT_AGENT or ADMIN.
  Future<SavedReplies?> savedReplies() async {
    final response = await savedRepliesWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SavedReplies',) as SavedReplies;
    
    }
    return null;
  }

  /// Audit log, newest first. Read-only. Role ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] action:
  ///
  /// * [String] actorId:
  ///
  /// * [String] target:
  ///
  /// * [String] entityType:
  ///
  /// * [String] severity:
  ///
  /// * [String] q:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  ///
  /// * [String] before:
  ///
  /// * [int] limit:
  Future<Response> searchAuditWithHttpInfo({ String? action, String? actorId, String? target, String? entityType, String? severity, String? q, DateTime? from, DateTime? to, String? before, int? limit, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/admin/audit';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (action != null) {
      queryParams.addAll(_queryParams('', 'action', action));
    }
    if (actorId != null) {
      queryParams.addAll(_queryParams('', 'actorId', actorId));
    }
    if (target != null) {
      queryParams.addAll(_queryParams('', 'target', target));
    }
    if (entityType != null) {
      queryParams.addAll(_queryParams('', 'entityType', entityType));
    }
    if (severity != null) {
      queryParams.addAll(_queryParams('', 'severity', severity));
    }
    if (q != null) {
      queryParams.addAll(_queryParams('', 'q', q));
    }
    if (from != null) {
      queryParams.addAll(_queryParams('', 'from', from));
    }
    if (to != null) {
      queryParams.addAll(_queryParams('', 'to', to));
    }
    if (before != null) {
      queryParams.addAll(_queryParams('', 'before', before));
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

  /// Audit log, newest first. Read-only. Role ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] action:
  ///
  /// * [String] actorId:
  ///
  /// * [String] target:
  ///
  /// * [String] entityType:
  ///
  /// * [String] severity:
  ///
  /// * [String] q:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  ///
  /// * [String] before:
  ///
  /// * [int] limit:
  Future<AuditPage?> searchAudit({ String? action, String? actorId, String? target, String? entityType, String? severity, String? q, DateTime? from, DateTime? to, String? before, int? limit, }) async {
    final response = await searchAuditWithHttpInfo( action: action, actorId: actorId, target: target, entityType: entityType, severity: severity, q: q, from: from, to: to, before: before, limit: limit, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'AuditPage',) as AuditPage;
    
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

  /// Start or change a real promo: list price, current price, optional label and end time. Role ADMIN. Needs `confirm` = the product code. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] productId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SetPromoBody] setPromoBody:
  Future<Response> setDeskProductPromoWithHttpInfo(String productId, String idempotencyKey, { SetPromoBody? setPromoBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/billing/products/{productId}/promo'
      .replaceAll('{productId}', productId);

    // ignore: prefer_final_locals
    Object? postBody = setPromoBody;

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

  /// Start or change a real promo: list price, current price, optional label and end time. Role ADMIN. Needs `confirm` = the product code. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] productId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SetPromoBody] setPromoBody:
  Future<DeskProduct?> setDeskProductPromo(String productId, String idempotencyKey, { SetPromoBody? setPromoBody, }) async {
    final response = await setDeskProductPromoWithHttpInfo(productId, idempotencyKey,  setPromoBody: setPromoBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskProduct',) as DeskProduct;
    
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

  /// Support inbox. Role SUPPORT_AGENT or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] view:
  ///
  /// * [TicketCategory] category:
  ///
  /// * [int] offset:
  ///
  /// * [int] limit:
  Future<Response> supportInboxWithHttpInfo({ String? view, TicketCategory? category, int? offset, int? limit, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/support/tickets';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (view != null) {
      queryParams.addAll(_queryParams('', 'view', view));
    }
    if (category != null) {
      queryParams.addAll(_queryParams('', 'category', category));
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

  /// Support inbox. Role SUPPORT_AGENT or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] view:
  ///
  /// * [TicketCategory] category:
  ///
  /// * [int] offset:
  ///
  /// * [int] limit:
  Future<SupportInbox?> supportInbox({ String? view, TicketCategory? category, int? offset, int? limit, }) async {
    final response = await supportInboxWithHttpInfo( view: view, category: category, offset: offset, limit: limit, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SupportInbox',) as SupportInbox;
    
    }
    return null;
  }

  /// Reply to the user, or add an internal note. Can solve the ticket. Audited. Role SUPPORT_AGENT or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ticketId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskReplyBody] deskReplyBody:
  Future<Response> supportReplyWithHttpInfo(String ticketId, String idempotencyKey, { DeskReplyBody? deskReplyBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/support/tickets/{ticketId}/replies'
      .replaceAll('{ticketId}', ticketId);

    // ignore: prefer_final_locals
    Object? postBody = deskReplyBody;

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

  /// Reply to the user, or add an internal note. Can solve the ticket. Audited. Role SUPPORT_AGENT or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] ticketId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskReplyBody] deskReplyBody:
  Future<DeskTicket?> supportReply(String ticketId, String idempotencyKey, { DeskReplyBody? deskReplyBody, }) async {
    final response = await supportReplyWithHttpInfo(ticketId, idempotencyKey,  deskReplyBody: deskReplyBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskTicket',) as DeskTicket;
    
    }
    return null;
  }

  /// Show the user's email to the agent. Audited. Role SUPPORT_AGENT or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ticketId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> supportRevealEmailWithHttpInfo(String ticketId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/support/tickets/{ticketId}/reveal-email'
      .replaceAll('{ticketId}', ticketId);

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

  /// Show the user's email to the agent. Audited. Role SUPPORT_AGENT or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] ticketId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<RevealedEmail?> supportRevealEmail(String ticketId, String idempotencyKey,) async {
    final response = await supportRevealEmailWithHttpInfo(ticketId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'RevealedEmail',) as RevealedEmail;
    
    }
    return null;
  }

  /// Support counts and median first reply this week. Role SUPPORT_AGENT or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> supportSummaryWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/support/summary';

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

  /// Support counts and median first reply this week. Role SUPPORT_AGENT or ADMIN.
  Future<SupportSummary?> supportSummary() async {
    final response = await supportSummaryWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SupportSummary',) as SupportSummary;
    
    }
    return null;
  }

  /// One ticket with internal notes; the user's email is masked. Role SUPPORT_AGENT or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ticketId (required):
  Future<Response> supportTicketWithHttpInfo(String ticketId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/support/tickets/{ticketId}'
      .replaceAll('{ticketId}', ticketId);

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

  /// One ticket with internal notes; the user's email is masked. Role SUPPORT_AGENT or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] ticketId (required):
  Future<DeskTicket?> supportTicket(String ticketId,) async {
    final response = await supportTicketWithHttpInfo(ticketId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskTicket',) as DeskTicket;
    
    }
    return null;
  }

  /// Assign, unassign, set status or priority on one or more tickets. Audited. Role SUPPORT_AGENT or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [TicketUpdateBody] ticketUpdateBody:
  Future<Response> supportUpdateWithHttpInfo(String idempotencyKey, { TicketUpdateBody? ticketUpdateBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/support/tickets/update';

    // ignore: prefer_final_locals
    Object? postBody = ticketUpdateBody;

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

  /// Assign, unassign, set status or priority on one or more tickets. Audited. Role SUPPORT_AGENT or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [TicketUpdateBody] ticketUpdateBody:
  Future<TicketUpdated?> supportUpdate(String idempotencyKey, { TicketUpdateBody? ticketUpdateBody, }) async {
    final response = await supportUpdateWithHttpInfo(idempotencyKey,  ticketUpdateBody: ticketUpdateBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'TicketUpdated',) as TicketUpdated;
    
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

  /// Rename, change the exam date, or archive a batch. Archiving revokes its invite code. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] batchId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [UpdateBatchBody] updateBatchBody:
  Future<Response> updateDeskBatchWithHttpInfo(String institutionId, String batchId, String idempotencyKey, { UpdateBatchBody? updateBatchBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/institutions/{institutionId}/batches/{batchId}'
      .replaceAll('{institutionId}', institutionId)
      .replaceAll('{batchId}', batchId);

    // ignore: prefer_final_locals
    Object? postBody = updateBatchBody;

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

  /// Rename, change the exam date, or archive a batch. Archiving revokes its invite code. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] batchId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [UpdateBatchBody] updateBatchBody:
  Future<InstituteBatch?> updateDeskBatch(String institutionId, String batchId, String idempotencyKey, { UpdateBatchBody? updateBatchBody, }) async {
    final response = await updateDeskBatchWithHttpInfo(institutionId, batchId, idempotencyKey,  updateBatchBody: updateBatchBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InstituteBatch',) as InstituteBatch;
    
    }
    return null;
  }

  /// Role ADMIN. Edit contact details or suspend or reactivate. Suspending ends no seat; it stops new joins. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [UpdateInstitutionBody] updateInstitutionBody:
  Future<Response> updateDeskInstitutionWithHttpInfo(String institutionId, String idempotencyKey, { UpdateInstitutionBody? updateInstitutionBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/institutions/{institutionId}'
      .replaceAll('{institutionId}', institutionId);

    // ignore: prefer_final_locals
    Object? postBody = updateInstitutionBody;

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

  /// Role ADMIN. Edit contact details or suspend or reactivate. Suspending ends no seat; it stops new joins. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [UpdateInstitutionBody] updateInstitutionBody:
  Future<InstitutionDetail?> updateDeskInstitution(String institutionId, String idempotencyKey, { UpdateInstitutionBody? updateInstitutionBody, }) async {
    final response = await updateDeskInstitutionWithHttpInfo(institutionId, idempotencyKey,  updateInstitutionBody: updateInstitutionBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InstitutionDetail',) as InstitutionDetail;
    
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

  /// Edit a product's title, description, badge, price or on/off. Role ADMIN. A price change needs `confirm` = the product code. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] productId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [UpdateProductBody] updateProductBody:
  Future<Response> updateDeskProductWithHttpInfo(String productId, String idempotencyKey, { UpdateProductBody? updateProductBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/billing/products/{productId}'
      .replaceAll('{productId}', productId);

    // ignore: prefer_final_locals
    Object? postBody = updateProductBody;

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

  /// Edit a product's title, description, badge, price or on/off. Role ADMIN. A price change needs `confirm` = the product code. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] productId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [UpdateProductBody] updateProductBody:
  Future<DeskProduct?> updateDeskProduct(String productId, String idempotencyKey, { UpdateProductBody? updateProductBody, }) async {
    final response = await updateDeskProductWithHttpInfo(productId, idempotencyKey,  updateProductBody: updateProductBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskProduct',) as DeskProduct;
    
    }
    return null;
  }

  /// Rename or reorder a subject. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] code (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskSubjectPatch] deskSubjectPatch:
  Future<Response> updateDeskSubjectWithHttpInfo(String code, String idempotencyKey, { DeskSubjectPatch? deskSubjectPatch, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/syllabus/subjects/{code}'
      .replaceAll('{code}', code);

    // ignore: prefer_final_locals
    Object? postBody = deskSubjectPatch;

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

  /// Rename or reorder a subject. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] code (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskSubjectPatch] deskSubjectPatch:
  Future<DeskSubject?> updateDeskSubject(String code, String idempotencyKey, { DeskSubjectPatch? deskSubjectPatch, }) async {
    final response = await updateDeskSubjectWithHttpInfo(code, idempotencyKey,  deskSubjectPatch: deskSubjectPatch, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskSubject',) as DeskSubject;
    
    }
    return null;
  }

  /// Rename, move to another level, reorder, retire or restore a topic, or change its exams. The id never changes. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] topicId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskTopicPatch] deskTopicPatch:
  Future<Response> updateDeskTopicWithHttpInfo(String topicId, String idempotencyKey, { DeskTopicPatch? deskTopicPatch, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/syllabus/topics/{topicId}'
      .replaceAll('{topicId}', topicId);

    // ignore: prefer_final_locals
    Object? postBody = deskTopicPatch;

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

  /// Rename, move to another level, reorder, retire or restore a topic, or change its exams. The id never changes. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] topicId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeskTopicPatch] deskTopicPatch:
  Future<DeskSyllabusTopic?> updateDeskTopic(String topicId, String idempotencyKey, { DeskTopicPatch? deskTopicPatch, }) async {
    final response = await updateDeskTopicWithHttpInfo(topicId, idempotencyKey,  deskTopicPatch: deskTopicPatch, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskSyllabusTopic',) as DeskSyllabusTopic;
    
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

  /// Change a challenge's settings. An archived challenge is locked; a live one keeps its code prefix. Role OPS or ADMIN. Audited with before and after.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] challengeId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ChallengePatchBody] challengePatchBody:
  Future<Response> updateSeasonChallengeWithHttpInfo(String challengeId, String idempotencyKey, { ChallengePatchBody? challengePatchBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/challenges/{challengeId}'
      .replaceAll('{challengeId}', challengeId);

    // ignore: prefer_final_locals
    Object? postBody = challengePatchBody;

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

  /// Change a challenge's settings. An archived challenge is locked; a live one keeps its code prefix. Role OPS or ADMIN. Audited with before and after.
  ///
  /// Parameters:
  ///
  /// * [String] challengeId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ChallengePatchBody] challengePatchBody:
  Future<SeasonChallenge?> updateSeasonChallenge(String challengeId, String idempotencyKey, { ChallengePatchBody? challengePatchBody, }) async {
    final response = await updateSeasonChallengeWithHttpInfo(challengeId, idempotencyKey,  challengePatchBody: challengePatchBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SeasonChallenge',) as SeasonChallenge;
    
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
}
