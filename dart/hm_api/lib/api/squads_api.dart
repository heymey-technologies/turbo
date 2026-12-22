//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class SquadsApi {
  SquadsApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Admins: add people I follow and who follow me back. Others are skipped with a reason.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [AddSquadMembersBody] addSquadMembersBody:
  Future<Response> addSquadMembersWithHttpInfo(String squadId, String idempotencyKey, { AddSquadMembersBody? addSquadMembersBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/{squadId}/members'
      .replaceAll('{squadId}', squadId);

    // ignore: prefer_final_locals
    Object? postBody = addSquadMembersBody;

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

  /// Admins: add people I follow and who follow me back. Others are skipped with a reason.
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [AddSquadMembersBody] addSquadMembersBody:
  Future<AddSquadMembersResult?> addSquadMembers(String squadId, String idempotencyKey, { AddSquadMembersBody? addSquadMembersBody, }) async {
    final response = await addSquadMembersWithHttpInfo(squadId, idempotencyKey,  addSquadMembersBody: addSquadMembersBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'AddSquadMembersResult',) as AddSquadMembersResult;
    
    }
    return null;
  }

  /// Accept or reject one request. The person is told. Captain and admins only.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] userId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [JoinRequestDecision] joinRequestDecision:
  Future<Response> answerSquadJoinRequestWithHttpInfo(String squadId, String userId, String idempotencyKey, { JoinRequestDecision? joinRequestDecision, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/{squadId}/join-requests/{userId}'
      .replaceAll('{squadId}', squadId)
      .replaceAll('{userId}', userId);

    // ignore: prefer_final_locals
    Object? postBody = joinRequestDecision;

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

  /// Accept or reject one request. The person is told. Captain and admins only.
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] userId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [JoinRequestDecision] joinRequestDecision:
  Future<JoinRequestDecision?> answerSquadJoinRequest(String squadId, String userId, String idempotencyKey, { JoinRequestDecision? joinRequestDecision, }) async {
    final response = await answerSquadJoinRequestWithHttpInfo(squadId, userId, idempotencyKey,  joinRequestDecision: joinRequestDecision, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'JoinRequestDecision',) as JoinRequestDecision;
    
    }
    return null;
  }

  /// A short-lived signed URL to upload one chat photo (jpeg, png or webp, up to 5 MB) to private storage. Send the returned imageId in the message.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ChatImageUploadBody] chatImageUploadBody:
  Future<Response> createChatImageUploadWithHttpInfo(String squadId, String idempotencyKey, { ChatImageUploadBody? chatImageUploadBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/{squadId}/images'
      .replaceAll('{squadId}', squadId);

    // ignore: prefer_final_locals
    Object? postBody = chatImageUploadBody;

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

  /// A short-lived signed URL to upload one chat photo (jpeg, png or webp, up to 5 MB) to private storage. Send the returned imageId in the message.
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ChatImageUploadBody] chatImageUploadBody:
  Future<ChatImageUpload?> createChatImageUpload(String squadId, String idempotencyKey, { ChatImageUploadBody? chatImageUploadBody, }) async {
    final response = await createChatImageUploadWithHttpInfo(squadId, idempotencyKey,  chatImageUploadBody: chatImageUploadBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ChatImageUpload',) as ChatImageUpload;
    
    }
    return null;
  }

  /// Start a squad. I become its captain.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CreateSquadBody] createSquadBody:
  Future<Response> createSquadWithHttpInfo(String idempotencyKey, { CreateSquadBody? createSquadBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads';

    // ignore: prefer_final_locals
    Object? postBody = createSquadBody;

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

  /// Start a squad. I become its captain.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CreateSquadBody] createSquadBody:
  Future<Squad?> createSquad(String idempotencyKey, { CreateSquadBody? createSquadBody, }) async {
    final response = await createSquadWithHttpInfo(idempotencyKey,  createSquadBody: createSquadBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Squad',) as Squad;
    
    }
    return null;
  }

  /// Admins: delete the squad for everyone, with its messages and photos.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> deleteSquadWithHttpInfo(String squadId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/{squadId}/delete'
      .replaceAll('{squadId}', squadId);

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

  /// Admins: delete the squad for everyone, with its messages and photos.
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Ok?> deleteSquad(String squadId, String idempotencyKey,) async {
    final response = await deleteSquadWithHttpInfo(squadId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Ok',) as Ok;
    
    }
    return null;
  }

  /// Delete for me, or for everyone (the sender within 48 hours, an admin any time).
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] messageId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeleteMessageBody] deleteMessageBody:
  Future<Response> deleteSquadMessageWithHttpInfo(String messageId, String idempotencyKey, { DeleteMessageBody? deleteMessageBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/messages/{messageId}/delete'
      .replaceAll('{messageId}', messageId);

    // ignore: prefer_final_locals
    Object? postBody = deleteMessageBody;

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

  /// Delete for me, or for everyone (the sender within 48 hours, an admin any time).
  ///
  /// Parameters:
  ///
  /// * [String] messageId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeleteMessageBody] deleteMessageBody:
  Future<Ok?> deleteSquadMessage(String messageId, String idempotencyKey, { DeleteMessageBody? deleteMessageBody, }) async {
    final response = await deleteSquadMessageWithHttpInfo(messageId, idempotencyKey,  deleteMessageBody: deleteMessageBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Ok',) as Ok;
    
    }
    return null;
  }

  /// Open squads for me: near me (same district), for my exam, or all.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] scope:
  ///
  /// * [String] q:
  Future<Response> discoverSquadsWithHttpInfo({ String? scope, String? q, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/discover';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (scope != null) {
      queryParams.addAll(_queryParams('', 'scope', scope));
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

  /// Open squads for me: near me (same district), for my exam, or all.
  ///
  /// Parameters:
  ///
  /// * [String] scope:
  ///
  /// * [String] q:
  Future<SquadList?> discoverSquads({ String? scope, String? q, }) async {
    final response = await discoverSquadsWithHttpInfo( scope: scope, q: q, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SquadList',) as SquadList;
    
    }
    return null;
  }

  /// Forward up to 5 text or shared-item messages to up to 5 squads or people. Photos are skipped.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ForwardBody] forwardBody:
  Future<Response> forwardChatMessagesWithHttpInfo(String idempotencyKey, { ForwardBody? forwardBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/chats/forward';

    // ignore: prefer_final_locals
    Object? postBody = forwardBody;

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

  /// Forward up to 5 text or shared-item messages to up to 5 squads or people. Photos are skipped.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ForwardBody] forwardBody:
  Future<ForwardResult?> forwardChatMessages(String idempotencyKey, { ForwardBody? forwardBody, }) async {
    final response = await forwardChatMessagesWithHttpInfo(idempotencyKey,  forwardBody: forwardBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ForwardResult',) as ForwardResult;
    
    }
    return null;
  }

  /// Active now and last seen for up to 50 people, as far as each person allows.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] userIds (required):
  Future<Response> getChatPresenceWithHttpInfo(String userIds,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/chats/presence';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

      queryParams.addAll(_queryParams('', 'userIds', userIds));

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

  /// Active now and last seen for up to 50 people, as far as each person allows.
  ///
  /// Parameters:
  ///
  /// * [String] userIds (required):
  Future<ChatPresence?> getChatPresence(String userIds,) async {
    final response = await getChatPresenceWithHttpInfo(userIds,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ChatPresence',) as ChatPresence;
    
    }
    return null;
  }

  /// My last seen and read receipt settings.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getChatPrivacyWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/chats/privacy';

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

  /// My last seen and read receipt settings.
  Future<ChatPrivacy?> getChatPrivacy() async {
    final response = await getChatPrivacyWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ChatPrivacy',) as ChatPrivacy;
    
    }
    return null;
  }

  /// Join an open squad, or any squad with its invite code.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [JoinSquadBody] joinSquadBody:
  Future<Response> joinSquadWithHttpInfo(String idempotencyKey, { JoinSquadBody? joinSquadBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/join';

    // ignore: prefer_final_locals
    Object? postBody = joinSquadBody;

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

  /// Join an open squad, or any squad with its invite code.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [JoinSquadBody] joinSquadBody:
  Future<Squad?> joinSquad(String idempotencyKey, { JoinSquadBody? joinSquadBody, }) async {
    final response = await joinSquadWithHttpInfo(idempotencyKey,  joinSquadBody: joinSquadBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Squad',) as Squad;
    
    }
    return null;
  }

  /// Leave a squad. The longest-standing member becomes admin if the last admin leaves; the squad is deleted when nobody is left.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> leaveSquadWithHttpInfo(String squadId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/{squadId}/leave'
      .replaceAll('{squadId}', squadId);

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

  /// Leave a squad. The longest-standing member becomes admin if the last admin leaves; the squad is deleted when nobody is left.
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<LeaveSquadResult?> leaveSquad(String squadId, String idempotencyKey,) async {
    final response = await leaveSquadWithHttpInfo(squadId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'LeaveSquadResult',) as LeaveSquadResult;
    
    }
    return null;
  }

  /// Mark this squad chat read up to now (when the chat is opened).
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> markSquadReadWithHttpInfo(String squadId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/{squadId}/read'
      .replaceAll('{squadId}', squadId);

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

  /// Mark this squad chat read up to now (when the chat is opened).
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Ok?> markSquadRead(String squadId, String idempotencyKey,) async {
    final response = await markSquadReadWithHttpInfo(squadId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Ok',) as Ok;
    
    }
    return null;
  }

  /// Mute or unmute the chat badge of this squad.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [MuteSquadBody] muteSquadBody:
  Future<Response> muteSquadWithHttpInfo(String squadId, String idempotencyKey, { MuteSquadBody? muteSquadBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/{squadId}/mute'
      .replaceAll('{squadId}', squadId);

    // ignore: prefer_final_locals
    Object? postBody = muteSquadBody;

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

  /// Mute or unmute the chat badge of this squad.
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [MuteSquadBody] muteSquadBody:
  Future<Ok?> muteSquad(String squadId, String idempotencyKey, { MuteSquadBody? muteSquadBody, }) async {
    final response = await muteSquadWithHttpInfo(squadId, idempotencyKey,  muteSquadBody: muteSquadBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Ok',) as Ok;
    
    }
    return null;
  }

  /// Wake-up nudges I have not seen.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> myNudgesWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/nudges';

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

  /// Wake-up nudges I have not seen.
  Future<NudgeList?> myNudges() async {
    final response = await myNudgesWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'NudgeList',) as NudgeList;
    
    }
    return null;
  }

  /// Squads I am in (up to 3), with invite codes.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> mySquadsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/mine';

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

  /// Squads I am in (up to 3), with invite codes.
  Future<SquadList?> mySquads() async {
    final response = await mySquadsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SquadList',) as SquadList;
    
    }
    return null;
  }

  /// Send a friendly wake-up nudge to a squad mate (once every 6 hours each).
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [NudgeBody] nudgeBody:
  Future<Response> nudgeSquadMateWithHttpInfo(String squadId, String idempotencyKey, { NudgeBody? nudgeBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/{squadId}/nudge'
      .replaceAll('{squadId}', squadId);

    // ignore: prefer_final_locals
    Object? postBody = nudgeBody;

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

  /// Send a friendly wake-up nudge to a squad mate (once every 6 hours each).
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [NudgeBody] nudgeBody:
  Future<Ok?> nudgeSquadMate(String squadId, String idempotencyKey, { NudgeBody? nudgeBody, }) async {
    final response = await nudgeSquadMateWithHttpInfo(squadId, idempotencyKey,  nudgeBody: nudgeBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Ok',) as Ok;
    
    }
    return null;
  }

  /// Admins: pin one message to the top of the chat, or send messageId null to unpin.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [PinMessageBody] pinMessageBody:
  Future<Response> pinSquadMessageWithHttpInfo(String squadId, String idempotencyKey, { PinMessageBody? pinMessageBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/{squadId}/pin'
      .replaceAll('{squadId}', squadId);

    // ignore: prefer_final_locals
    Object? postBody = pinMessageBody;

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

  /// Admins: pin one message to the top of the chat, or send messageId null to unpin.
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [PinMessageBody] pinMessageBody:
  Future<Ok?> pinSquadMessage(String squadId, String idempotencyKey, { PinMessageBody? pinMessageBody, }) async {
    final response = await pinSquadMessageWithHttpInfo(squadId, idempotencyKey,  pinMessageBody: pinMessageBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Ok',) as Ok;
    
    }
    return null;
  }

  /// Send a chat message. No phone numbers, links, emails or handles.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [PostChatBody] postChatBody:
  Future<Response> postSquadMessageWithHttpInfo(String squadId, String idempotencyKey, { PostChatBody? postChatBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/{squadId}/messages'
      .replaceAll('{squadId}', squadId);

    // ignore: prefer_final_locals
    Object? postBody = postChatBody;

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

  /// Send a chat message. No phone numbers, links, emails or handles.
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [PostChatBody] postChatBody:
  Future<ChatMessageView?> postSquadMessage(String squadId, String idempotencyKey, { PostChatBody? postChatBody, }) async {
    final response = await postSquadMessageWithHttpInfo(squadId, idempotencyKey,  postChatBody: postChatBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ChatMessageView',) as ChatMessageView;
    
    }
    return null;
  }

  /// Study hours or Points this week or month, for my exam, district, a squad of mine, or everyone. Opted-in people only.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] board:
  ///
  /// * [String] period:
  ///
  /// * [String] scope:
  ///
  /// * [String] squadId:
  Future<Response> rankingsWithHttpInfo({ String? board, String? period, String? scope, String? squadId, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/rankings';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (board != null) {
      queryParams.addAll(_queryParams('', 'board', board));
    }
    if (period != null) {
      queryParams.addAll(_queryParams('', 'period', period));
    }
    if (scope != null) {
      queryParams.addAll(_queryParams('', 'scope', scope));
    }
    if (squadId != null) {
      queryParams.addAll(_queryParams('', 'squadId', squadId));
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

  /// Study hours or Points this week or month, for my exam, district, a squad of mine, or everyone. Opted-in people only.
  ///
  /// Parameters:
  ///
  /// * [String] board:
  ///
  /// * [String] period:
  ///
  /// * [String] scope:
  ///
  /// * [String] squadId:
  Future<Rankings?> rankings({ String? board, String? period, String? scope, String? squadId, }) async {
    final response = await rankingsWithHttpInfo( board: board, period: period, scope: scope, squadId: squadId, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Rankings',) as Rankings;
    
    }
    return null;
  }

  /// React with an emoji. The same emoji again, or null, takes it back.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] messageId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ChatReactBody] chatReactBody:
  Future<Response> reactToSquadMessageWithHttpInfo(String messageId, String idempotencyKey, { ChatReactBody? chatReactBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/messages/{messageId}/react'
      .replaceAll('{messageId}', messageId);

    // ignore: prefer_final_locals
    Object? postBody = chatReactBody;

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

  /// React with an emoji. The same emoji again, or null, takes it back.
  ///
  /// Parameters:
  ///
  /// * [String] messageId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ChatReactBody] chatReactBody:
  Future<Ok?> reactToSquadMessage(String messageId, String idempotencyKey, { ChatReactBody? chatReactBody, }) async {
    final response = await reactToSquadMessageWithHttpInfo(messageId, idempotencyKey,  chatReactBody: chatReactBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Ok',) as Ok;
    
    }
    return null;
  }

  /// Admins: remove a member. Only the captain can remove another admin.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] userId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> removeSquadMemberWithHttpInfo(String squadId, String userId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/{squadId}/members/{userId}/remove'
      .replaceAll('{squadId}', squadId)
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

  /// Admins: remove a member. Only the captain can remove another admin.
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] userId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Ok?> removeSquadMember(String squadId, String userId, String idempotencyKey,) async {
    final response = await removeSquadMemberWithHttpInfo(squadId, userId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Ok',) as Ok;
    
    }
    return null;
  }

  /// Report a message to the moderators.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] messageId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ReportChatBody] reportChatBody:
  Future<Response> reportSquadMessageWithHttpInfo(String messageId, String idempotencyKey, { ReportChatBody? reportChatBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/messages/{messageId}/report'
      .replaceAll('{messageId}', messageId);

    // ignore: prefer_final_locals
    Object? postBody = reportChatBody;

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

  /// Report a message to the moderators.
  ///
  /// Parameters:
  ///
  /// * [String] messageId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ReportChatBody] reportChatBody:
  Future<Ok?> reportSquadMessage(String messageId, String idempotencyKey, { ReportChatBody? reportChatBody, }) async {
    final response = await reportSquadMessageWithHttpInfo(messageId, idempotencyKey,  reportChatBody: reportChatBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Ok',) as Ok;
    
    }
    return null;
  }

  /// Ask to join a private group. The captain and admins are told.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> requestJoinSquadWithHttpInfo(String squadId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/{squadId}/join-requests'
      .replaceAll('{squadId}', squadId);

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

  /// Ask to join a private group. The captain and admins are told.
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<JoinRequestResult?> requestJoinSquad(String squadId, String idempotencyKey,) async {
    final response = await requestJoinSquadWithHttpInfo(squadId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'JoinRequestResult',) as JoinRequestResult;
    
    }
    return null;
  }

  /// Find groups by name or topic. Open and private groups show; nothing about members.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] q (required):
  Future<Response> searchSquadsWithHttpInfo(String q,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/search';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

      queryParams.addAll(_queryParams('', 'q', q));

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

  /// Find groups by name or topic. Open and private groups show; nothing about members.
  ///
  /// Parameters:
  ///
  /// * [String] q (required):
  Future<SquadSearchResult?> searchSquads(String q,) async {
    final response = await searchSquadsWithHttpInfo(q,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SquadSearchResult',) as SquadSearchResult;
    
    }
    return null;
  }

  /// Mark my nudges as seen.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> seenNudgesWithHttpInfo(String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/nudges/seen';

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

  /// Mark my nudges as seen.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  Future<Ok?> seenNudges(String idempotencyKey,) async {
    final response = await seenNudgesWithHttpInfo(idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Ok',) as Ok;
    
    }
    return null;
  }

  /// Choose who sees my last seen (everyone, my contacts, nobody) and turn read receipts on or off.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ChatPrivacyBody] chatPrivacyBody:
  Future<Response> setChatPrivacyWithHttpInfo(String idempotencyKey, { ChatPrivacyBody? chatPrivacyBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/chats/privacy';

    // ignore: prefer_final_locals
    Object? postBody = chatPrivacyBody;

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

  /// Choose who sees my last seen (everyone, my contacts, nobody) and turn read receipts on or off.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ChatPrivacyBody] chatPrivacyBody:
  Future<ChatPrivacy?> setChatPrivacy(String idempotencyKey, { ChatPrivacyBody? chatPrivacyBody, }) async {
    final response = await setChatPrivacyWithHttpInfo(idempotencyKey,  chatPrivacyBody: chatPrivacyBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ChatPrivacy',) as ChatPrivacy;
    
    }
    return null;
  }

  /// Admins: make a member an admin, or take admin back.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] userId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SetSquadAdminBody] setSquadAdminBody:
  Future<Response> setSquadAdminWithHttpInfo(String squadId, String userId, String idempotencyKey, { SetSquadAdminBody? setSquadAdminBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/{squadId}/members/{userId}/admin'
      .replaceAll('{squadId}', squadId)
      .replaceAll('{userId}', userId);

    // ignore: prefer_final_locals
    Object? postBody = setSquadAdminBody;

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

  /// Admins: make a member an admin, or take admin back.
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] userId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SetSquadAdminBody] setSquadAdminBody:
  Future<Ok?> setSquadAdmin(String squadId, String userId, String idempotencyKey, { SetSquadAdminBody? setSquadAdminBody, }) async {
    final response = await setSquadAdminWithHttpInfo(squadId, userId, idempotencyKey,  setSquadAdminBody: setSquadAdminBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Ok',) as Ok;
    
    }
    return null;
  }

  /// Show or hide when I am studying and my weekly hours in this squad.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ShowStudyingBody] showStudyingBody:
  Future<Response> setSquadPrivacyWithHttpInfo(String squadId, String idempotencyKey, { ShowStudyingBody? showStudyingBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/{squadId}/privacy'
      .replaceAll('{squadId}', squadId);

    // ignore: prefer_final_locals
    Object? postBody = showStudyingBody;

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

  /// Show or hide when I am studying and my weekly hours in this squad.
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ShowStudyingBody] showStudyingBody:
  Future<Ok?> setSquadPrivacy(String squadId, String idempotencyKey, { ShowStudyingBody? showStudyingBody, }) async {
    final response = await setSquadPrivacyWithHttpInfo(squadId, idempotencyKey,  showStudyingBody: showStudyingBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Ok',) as Ok;
    
    }
    return null;
  }

  /// Share a post, doubt or any object into a squad or one-to-one chat as a preview card. Not for under-18 accounts.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ShareToChatBody] shareToChatBody:
  Future<Response> shareToChatWithHttpInfo(String idempotencyKey, { ShareToChatBody? shareToChatBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/chats/share';

    // ignore: prefer_final_locals
    Object? postBody = shareToChatBody;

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

  /// Share a post, doubt or any object into a squad or one-to-one chat as a preview card. Not for under-18 accounts.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ShareToChatBody] shareToChatBody:
  Future<ShareToChatResult?> shareToChat(String idempotencyKey, { ShareToChatBody? shareToChatBody, }) async {
    final response = await shareToChatWithHttpInfo(idempotencyKey,  shareToChatBody: shareToChatBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ShareToChatResult',) as ShareToChatResult;
    
    }
    return null;
  }

  /// My squad chats: last message and unread count each, newest first. Polled about once a minute.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> squadChatsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/chats';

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

  /// My squad chats: last message and unread count each, newest first. Polled about once a minute.
  Future<ChatInbox?> squadChats() async {
    final response = await squadChatsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ChatInbox',) as ChatInbox;
    
    }
    return null;
  }

  /// A squad I am in: members, who is studying now, and weekly hours of members who share them.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  Future<Response> squadDetailWithHttpInfo(String squadId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/{squadId}'
      .replaceAll('{squadId}', squadId);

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

  /// A squad I am in: members, who is studying now, and weekly hours of members who share them.
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  Future<SquadDetail?> squadDetail(String squadId,) async {
    final response = await squadDetailWithHttpInfo(squadId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SquadDetail',) as SquadDetail;
    
    }
    return null;
  }

  /// People waiting to join. Captain and admins only.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  Future<Response> squadJoinRequestsWithHttpInfo(String squadId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/{squadId}/join-requests'
      .replaceAll('{squadId}', squadId);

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

  /// People waiting to join. Captain and admins only.
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  Future<JoinRequestList?> squadJoinRequests(String squadId,) async {
    final response = await squadJoinRequestsWithHttpInfo(squadId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'JoinRequestList',) as JoinRequestList;
    
    }
    return null;
  }

  /// Message info for my own message: who has it and who has seen it (seen only with read receipts on).
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] messageId (required):
  Future<Response> squadMessageInfoWithHttpInfo(String messageId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/messages/{messageId}/info'
      .replaceAll('{messageId}', messageId);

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

  /// Message info for my own message: who has it and who has seen it (seen only with read receipts on).
  ///
  /// Parameters:
  ///
  /// * [String] messageId (required):
  Future<MessageInfo?> squadMessageInfo(String messageId,) async {
    final response = await squadMessageInfoWithHttpInfo(messageId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'MessageInfo',) as MessageInfo;
    
    }
    return null;
  }

  /// Chat messages, newest 50, or those after a time (polling). Moderated messages come back hidden.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [DateTime] after:
  ///
  /// * [DateTime] before:
  Future<Response> squadMessagesWithHttpInfo(String squadId, { DateTime? after, DateTime? before, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/{squadId}/messages'
      .replaceAll('{squadId}', squadId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (after != null) {
      queryParams.addAll(_queryParams('', 'after', after));
    }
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

  /// Chat messages, newest 50, or those after a time (polling). Moderated messages come back hidden.
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [DateTime] after:
  ///
  /// * [DateTime] before:
  Future<ChatPage?> squadMessages(String squadId, { DateTime? after, DateTime? before, }) async {
    final response = await squadMessagesWithHttpInfo(squadId,  after: after, before: before, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ChatPage',) as ChatPage;
    
    }
    return null;
  }

  /// This week: squads of my main exam ranked by the study hours members chose to share.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> squadRankingWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/ranking';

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

  /// This week: squads of my main exam ranked by the study hours members chose to share.
  Future<SquadRanking?> squadRanking() async {
    final response = await squadRankingWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SquadRanking',) as SquadRanking;
    
    }
    return null;
  }

  /// Star or unstar a message. Stars are private to me.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] messageId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [StarBody] starBody:
  Future<Response> starSquadMessageWithHttpInfo(String messageId, String idempotencyKey, { StarBody? starBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/messages/{messageId}/star'
      .replaceAll('{messageId}', messageId);

    // ignore: prefer_final_locals
    Object? postBody = starBody;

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

  /// Star or unstar a message. Stars are private to me.
  ///
  /// Parameters:
  ///
  /// * [String] messageId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [StarBody] starBody:
  Future<Ok?> starSquadMessage(String messageId, String idempotencyKey, { StarBody? starBody, }) async {
    final response = await starSquadMessageWithHttpInfo(messageId, idempotencyKey,  starBody: starBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Ok',) as Ok;
    
    }
    return null;
  }

  /// My starred squad messages, newest first.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> starredChatMessagesWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/chats/starred';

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

  /// My starred squad messages, newest first.
  Future<StarredList?> starredChatMessages() async {
    final response = await starredChatMessagesWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StarredList',) as StarredList;
    
    }
    return null;
  }

  /// Admins: change the group description or pick a new group icon from the in-app set. Adds a line to the chat.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [UpdateSquadInfoBody] updateSquadInfoBody:
  Future<Response> updateSquadInfoWithHttpInfo(String squadId, String idempotencyKey, { UpdateSquadInfoBody? updateSquadInfoBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/squads/{squadId}/info'
      .replaceAll('{squadId}', squadId);

    // ignore: prefer_final_locals
    Object? postBody = updateSquadInfoBody;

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

  /// Admins: change the group description or pick a new group icon from the in-app set. Adds a line to the chat.
  ///
  /// Parameters:
  ///
  /// * [String] squadId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [UpdateSquadInfoBody] updateSquadInfoBody:
  Future<Ok?> updateSquadInfo(String squadId, String idempotencyKey, { UpdateSquadInfoBody? updateSquadInfoBody, }) async {
    final response = await updateSquadInfoWithHttpInfo(squadId, idempotencyKey,  updateSquadInfoBody: updateSquadInfoBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Ok',) as Ok;
    
    }
    return null;
  }
}
