//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class InstitutionsApi {
  InstitutionsApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// The signed-in invitee accepts. The signed-in email must be the invited one. Works once.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [InvitePreviewBody] invitePreviewBody:
  Future<Response> acceptInstitutionInviteWithHttpInfo(String idempotencyKey, { InvitePreviewBody? invitePreviewBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/institution-invites/accept';

    // ignore: prefer_final_locals
    Object? postBody = invitePreviewBody;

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

  /// The signed-in invitee accepts. The signed-in email must be the invited one. Works once.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [InvitePreviewBody] invitePreviewBody:
  Future<InviteAccepted?> acceptInstitutionInvite(String idempotencyKey, { InvitePreviewBody? invitePreviewBody, }) async {
    final response = await acceptInstitutionInviteWithHttpInfo(idempotencyKey,  invitePreviewBody: invitePreviewBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InviteAccepted',) as InviteAccepted;
    
    }
    return null;
  }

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

  /// INSTITUTION_ADMIN of this institution, or ADMIN. Creates a Razorpay order for seats x months at the Desk seat price (never an amount from the app). The plan stays pending, with no seats, until the payment is confirmed; then it starts and a receipt is issued to the institution. The buyer gets no Pro.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SeatPlanCheckoutBody] seatPlanCheckoutBody:
  Future<Response> checkoutSeatPlanWithHttpInfo(String institutionId, String idempotencyKey, { SeatPlanCheckoutBody? seatPlanCheckoutBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/institutes/{institutionId}/seat-plans/checkout'
      .replaceAll('{institutionId}', institutionId);

    // ignore: prefer_final_locals
    Object? postBody = seatPlanCheckoutBody;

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

  /// INSTITUTION_ADMIN of this institution, or ADMIN. Creates a Razorpay order for seats x months at the Desk seat price (never an amount from the app). The plan stays pending, with no seats, until the payment is confirmed; then it starts and a receipt is issued to the institution. The buyer gets no Pro.
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SeatPlanCheckoutBody] seatPlanCheckoutBody:
  Future<SeatPlanCheckout?> checkoutSeatPlan(String institutionId, String idempotencyKey, { SeatPlanCheckoutBody? seatPlanCheckoutBody, }) async {
    final response = await checkoutSeatPlanWithHttpInfo(institutionId, idempotencyKey,  seatPlanCheckoutBody: seatPlanCheckoutBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SeatPlanCheckout',) as SeatPlanCheckout;
    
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

  /// My institute batch and what it can see, or null when I am not in one.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getMyInstituteWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/institute';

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

  /// My institute batch and what it can see, or null when I am not in one.
  Future<MyInstituteResponse?> getMyInstitute() async {
    final response = await getMyInstituteWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'MyInstituteResponse',) as MyInstituteResponse;
    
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

  /// Join a batch with an institute code. Needs consent = true and the current notice version. Sharing starts only now.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [JoinInstituteBody] joinInstituteBody:
  Future<Response> joinInstituteWithHttpInfo(String idempotencyKey, { JoinInstituteBody? joinInstituteBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/institutes/join';

    // ignore: prefer_final_locals
    Object? postBody = joinInstituteBody;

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

  /// Join a batch with an institute code. Needs consent = true and the current notice version. Sharing starts only now.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [JoinInstituteBody] joinInstituteBody:
  Future<MyInstituteResponse?> joinInstitute(String idempotencyKey, { JoinInstituteBody? joinInstituteBody, }) async {
    final response = await joinInstituteWithHttpInfo(idempotencyKey,  joinInstituteBody: joinInstituteBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'MyInstituteResponse',) as MyInstituteResponse;
    
    }
    return null;
  }

  /// Leave my institute batch. Sharing stops at once and the institute seat's Pro ends.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> leaveInstituteWithHttpInfo(String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/institute/leave';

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

  /// Leave my institute batch. Sharing stops at once and the institute seat's Pro ends.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  Future<LeaveInstituteResult?> leaveInstitute(String idempotencyKey,) async {
    final response = await leaveInstituteWithHttpInfo(idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'LeaveInstituteResult',) as LeaveInstituteResult;
    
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

  /// Look up an institute code: which institute and batch it is for, and exactly what would be shared. Nothing is joined.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [InstituteCodeBody] instituteCodeBody:
  Future<Response> previewInstituteCodeWithHttpInfo({ InstituteCodeBody? instituteCodeBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/institutes/preview';

    // ignore: prefer_final_locals
    Object? postBody = instituteCodeBody;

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

  /// Look up an institute code: which institute and batch it is for, and exactly what would be shared. Nothing is joined.
  ///
  /// Parameters:
  ///
  /// * [InstituteCodeBody] instituteCodeBody:
  Future<InstitutePreview?> previewInstituteCode({ InstituteCodeBody? instituteCodeBody, }) async {
    final response = await previewInstituteCodeWithHttpInfo( instituteCodeBody: instituteCodeBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InstitutePreview',) as InstitutePreview;
    
    }
    return null;
  }

  /// What the set-up page shows before sign-in: the institution, the role and a masked email. The token is in the body, never the URL.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [InvitePreviewBody] invitePreviewBody:
  Future<Response> previewInstitutionInviteWithHttpInfo({ InvitePreviewBody? invitePreviewBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/institution-invites/preview';

    // ignore: prefer_final_locals
    Object? postBody = invitePreviewBody;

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

  /// What the set-up page shows before sign-in: the institution, the role and a masked email. The token is in the body, never the URL.
  ///
  /// Parameters:
  ///
  /// * [InvitePreviewBody] invitePreviewBody:
  Future<InvitePreview?> previewInstitutionInvite({ InvitePreviewBody? invitePreviewBody, }) async {
    final response = await previewInstitutionInviteWithHttpInfo( invitePreviewBody: invitePreviewBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InvitePreview',) as InvitePreview;
    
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
}
