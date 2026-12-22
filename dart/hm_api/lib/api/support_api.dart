//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class SupportApi {
  SupportApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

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

  /// One of my help requests with replies (internal notes are never included).
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ticketId (required):
  Future<Response> myTicketWithHttpInfo(String ticketId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/support/tickets/{ticketId}'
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

  /// One of my help requests with replies (internal notes are never included).
  ///
  /// Parameters:
  ///
  /// * [String] ticketId (required):
  Future<MyTicketThread?> myTicket(String ticketId,) async {
    final response = await myTicketWithHttpInfo(ticketId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'MyTicketThread',) as MyTicketThread;
    
    }
    return null;
  }

  /// My help requests, newest first.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> myTicketsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/support/tickets';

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

  /// My help requests, newest first.
  Future<MyTickets?> myTickets() async {
    final response = await myTicketsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'MyTickets',) as MyTickets;
    
    }
    return null;
  }

  /// Ask for help. Billing requests start at high priority. Never include card details.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [OpenTicketBody] openTicketBody:
  Future<Response> openTicketWithHttpInfo(String idempotencyKey, { OpenTicketBody? openTicketBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/support/tickets';

    // ignore: prefer_final_locals
    Object? postBody = openTicketBody;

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

  /// Ask for help. Billing requests start at high priority. Never include card details.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [OpenTicketBody] openTicketBody:
  Future<MyTicketThread?> openTicket(String idempotencyKey, { OpenTicketBody? openTicketBody, }) async {
    final response = await openTicketWithHttpInfo(idempotencyKey,  openTicketBody: openTicketBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'MyTicketThread',) as MyTicketThread;
    
    }
    return null;
  }

  /// Reply to my help request. Reopens a solved request.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ticketId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [TicketReplyBody] ticketReplyBody:
  Future<Response> replyToMyTicketWithHttpInfo(String ticketId, String idempotencyKey, { TicketReplyBody? ticketReplyBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/support/tickets/{ticketId}/replies'
      .replaceAll('{ticketId}', ticketId);

    // ignore: prefer_final_locals
    Object? postBody = ticketReplyBody;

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

  /// Reply to my help request. Reopens a solved request.
  ///
  /// Parameters:
  ///
  /// * [String] ticketId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [TicketReplyBody] ticketReplyBody:
  Future<MyTicketThread?> replyToMyTicket(String ticketId, String idempotencyKey, { TicketReplyBody? ticketReplyBody, }) async {
    final response = await replyToMyTicketWithHttpInfo(ticketId, idempotencyKey,  ticketReplyBody: ticketReplyBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'MyTicketThread',) as MyTicketThread;
    
    }
    return null;
  }

  /// A signed upload URL for one Help photo (jpeg, png or webp, up to 5 MB, up to 3 per request). Claimed when the request or reply is sent.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [TicketImageUploadBody] ticketImageUploadBody:
  Future<Response> requestHelpImageUploadWithHttpInfo({ TicketImageUploadBody? ticketImageUploadBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/support/images';

    // ignore: prefer_final_locals
    Object? postBody = ticketImageUploadBody;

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

  /// A signed upload URL for one Help photo (jpeg, png or webp, up to 5 MB, up to 3 per request). Claimed when the request or reply is sent.
  ///
  /// Parameters:
  ///
  /// * [TicketImageUploadBody] ticketImageUploadBody:
  Future<TicketImageUpload?> requestHelpImageUpload({ TicketImageUploadBody? ticketImageUploadBody, }) async {
    final response = await requestHelpImageUploadWithHttpInfo( ticketImageUploadBody: ticketImageUploadBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'TicketImageUpload',) as TicketImageUpload;
    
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
}
