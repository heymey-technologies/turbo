//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class MessagesApi {
  MessagesApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// A short-lived signed URL to upload one chat photo (jpeg, png or webp, up to 5 MB) to private storage. Send the returned imageId in the message.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] chatId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ChatImageUploadBody] chatImageUploadBody:
  Future<Response> createDirectChatImageUploadWithHttpInfo(String chatId, String idempotencyKey, { ChatImageUploadBody? chatImageUploadBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/chats/direct/{chatId}/images'
      .replaceAll('{chatId}', chatId);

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
  /// * [String] chatId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ChatImageUploadBody] chatImageUploadBody:
  Future<ChatImageUpload?> createDirectChatImageUpload(String chatId, String idempotencyKey, { ChatImageUploadBody? chatImageUploadBody, }) async {
    final response = await createDirectChatImageUploadWithHttpInfo(chatId, idempotencyKey,  chatImageUploadBody: chatImageUploadBody, );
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

  /// Delete the chat for me. The other person keeps their copy; a new message from them brings the chat back.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] chatId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> deleteDirectChatWithHttpInfo(String chatId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/chats/direct/{chatId}'
      .replaceAll('{chatId}', chatId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'DELETE',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Delete the chat for me. The other person keeps their copy; a new message from them brings the chat back.
  ///
  /// Parameters:
  ///
  /// * [String] chatId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Deleted?> deleteDirectChat(String chatId, String idempotencyKey,) async {
    final response = await deleteDirectChatWithHttpInfo(chatId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Deleted',) as Deleted;
    
    }
    return null;
  }

  /// Delete for me, or for everyone (the sender, within 48 hours; CHAT_DELETE_EXPIRED after that).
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
  Future<Response> deleteDirectMessageWithHttpInfo(String messageId, String idempotencyKey, { DeleteMessageBody? deleteMessageBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/chats/direct/messages/{messageId}/delete'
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

  /// Delete for me, or for everyone (the sender, within 48 hours; CHAT_DELETE_EXPIRED after that).
  ///
  /// Parameters:
  ///
  /// * [String] messageId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DeleteMessageBody] deleteMessageBody:
  Future<Ok?> deleteDirectMessage(String messageId, String idempotencyKey, { DeleteMessageBody? deleteMessageBody, }) async {
    final response = await deleteDirectMessageWithHttpInfo(messageId, idempotencyKey,  deleteMessageBody: deleteMessageBody, );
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

  /// My one-to-one chats with something to show: last message and unread count each, newest first. Polled about once a minute.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listDirectChatsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/chats/direct';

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

  /// My one-to-one chats with something to show: last message and unread count each, newest first. Polled about once a minute.
  Future<DirectChatInbox?> listDirectChats() async {
    final response = await listDirectChatsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DirectChatInbox',) as DirectChatInbox;
    
    }
    return null;
  }

  /// The newest 50 messages that have not disappeared, oldest first; `after` returns only newer ones.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] chatId (required):
  ///
  /// * [DateTime] after:
  Future<Response> listDirectMessagesWithHttpInfo(String chatId, { DateTime? after, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/chats/direct/{chatId}/messages'
      .replaceAll('{chatId}', chatId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (after != null) {
      queryParams.addAll(_queryParams('', 'after', after));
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

  /// The newest 50 messages that have not disappeared, oldest first; `after` returns only newer ones.
  ///
  /// Parameters:
  ///
  /// * [String] chatId (required):
  ///
  /// * [DateTime] after:
  Future<DirectMessages?> listDirectMessages(String chatId, { DateTime? after, }) async {
    final response = await listDirectMessagesWithHttpInfo(chatId,  after: after, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DirectMessages',) as DirectMessages;
    
    }
    return null;
  }

  /// Mark this chat read up to now (when it is opened).
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] chatId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> markDirectChatReadWithHttpInfo(String chatId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/chats/direct/{chatId}/read'
      .replaceAll('{chatId}', chatId);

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

  /// Mark this chat read up to now (when it is opened).
  ///
  /// Parameters:
  ///
  /// * [String] chatId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Ok?> markDirectChatRead(String chatId, String idempotencyKey,) async {
    final response = await markDirectChatReadWithHttpInfo(chatId, idempotencyKey,);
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

  /// Open (or start) my chat with one person. Allowed between people who follow each other, or when they allow messages from anyone (DM_NOT_ALLOWED otherwise).
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [OpenDirectChatBody] openDirectChatBody:
  Future<Response> openDirectChatWithHttpInfo(String idempotencyKey, { OpenDirectChatBody? openDirectChatBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/chats/direct';

    // ignore: prefer_final_locals
    Object? postBody = openDirectChatBody;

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

  /// Open (or start) my chat with one person. Allowed between people who follow each other, or when they allow messages from anyone (DM_NOT_ALLOWED otherwise).
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [OpenDirectChatBody] openDirectChatBody:
  Future<DirectChatSummary?> openDirectChat(String idempotencyKey, { OpenDirectChatBody? openDirectChatBody, }) async {
    final response = await openDirectChatWithHttpInfo(idempotencyKey,  openDirectChatBody: openDirectChatBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DirectChatSummary',) as DirectChatSummary;
    
    }
    return null;
  }

  /// Pin one message of this chat, or clear the pin with null. Either person may pin.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] chatId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DirectPinBody] directPinBody:
  Future<Response> pinDirectMessageWithHttpInfo(String chatId, String idempotencyKey, { DirectPinBody? directPinBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/chats/direct/{chatId}/pin'
      .replaceAll('{chatId}', chatId);

    // ignore: prefer_final_locals
    Object? postBody = directPinBody;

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

  /// Pin one message of this chat, or clear the pin with null. Either person may pin.
  ///
  /// Parameters:
  ///
  /// * [String] chatId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DirectPinBody] directPinBody:
  Future<Ok?> pinDirectMessage(String chatId, String idempotencyKey, { DirectPinBody? directPinBody, }) async {
    final response = await pinDirectMessageWithHttpInfo(chatId, idempotencyKey,  directPinBody: directPinBody, );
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
  Future<Response> reactToDirectMessageWithHttpInfo(String messageId, String idempotencyKey, { ChatReactBody? chatReactBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/chats/direct/messages/{messageId}/react'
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
  Future<Ok?> reactToDirectMessage(String messageId, String idempotencyKey, { ChatReactBody? chatReactBody, }) async {
    final response = await reactToDirectMessageWithHttpInfo(messageId, idempotencyKey,  chatReactBody: chatReactBody, );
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

  /// Report a message to the moderators. They receive the stored text and a few messages around it.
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
  Future<Response> reportDirectMessageWithHttpInfo(String messageId, String idempotencyKey, { ReportChatBody? reportChatBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/chats/direct/messages/{messageId}/report'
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

  /// Report a message to the moderators. They receive the stored text and a few messages around it.
  ///
  /// Parameters:
  ///
  /// * [String] messageId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ReportChatBody] reportChatBody:
  Future<Ok?> reportDirectMessage(String messageId, String idempotencyKey, { ReportChatBody? reportChatBody, }) async {
    final response = await reportDirectMessageWithHttpInfo(messageId, idempotencyKey,  reportChatBody: reportChatBody, );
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

  /// Send a message, a reply, a forwarded text or a photo with an optional caption. Same text rules as squad chat (no phone numbers, links, emails or handles), also on a caption. Stored encrypted; it disappears after the chat timer.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] chatId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SendDirectMessageBody] sendDirectMessageBody:
  Future<Response> sendDirectMessageWithHttpInfo(String chatId, String idempotencyKey, { SendDirectMessageBody? sendDirectMessageBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/chats/direct/{chatId}/messages'
      .replaceAll('{chatId}', chatId);

    // ignore: prefer_final_locals
    Object? postBody = sendDirectMessageBody;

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

  /// Send a message, a reply, a forwarded text or a photo with an optional caption. Same text rules as squad chat (no phone numbers, links, emails or handles), also on a caption. Stored encrypted; it disappears after the chat timer.
  ///
  /// Parameters:
  ///
  /// * [String] chatId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SendDirectMessageBody] sendDirectMessageBody:
  Future<DirectMessageView?> sendDirectMessage(String chatId, String idempotencyKey, { SendDirectMessageBody? sendDirectMessageBody, }) async {
    final response = await sendDirectMessageWithHttpInfo(chatId, idempotencyKey,  sendDirectMessageBody: sendDirectMessageBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DirectMessageView',) as DirectMessageView;
    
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
  Future<Response> starDirectMessageWithHttpInfo(String messageId, String idempotencyKey, { StarBody? starBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/chats/direct/messages/{messageId}/star'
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
  Future<Ok?> starDirectMessage(String messageId, String idempotencyKey, { StarBody? starBody, }) async {
    final response = await starDirectMessageWithHttpInfo(messageId, idempotencyKey,  starBody: starBody, );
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

  /// Mute the chat, or set when new messages disappear: off, 24 hours or 7 days. The timer applies to messages sent from now on.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] chatId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DirectChatSettingsBody] directChatSettingsBody:
  Future<Response> updateDirectChatWithHttpInfo(String chatId, String idempotencyKey, { DirectChatSettingsBody? directChatSettingsBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/chats/direct/{chatId}/settings'
      .replaceAll('{chatId}', chatId);

    // ignore: prefer_final_locals
    Object? postBody = directChatSettingsBody;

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

  /// Mute the chat, or set when new messages disappear: off, 24 hours or 7 days. The timer applies to messages sent from now on.
  ///
  /// Parameters:
  ///
  /// * [String] chatId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [DirectChatSettingsBody] directChatSettingsBody:
  Future<DirectChatSettings?> updateDirectChat(String chatId, String idempotencyKey, { DirectChatSettingsBody? directChatSettingsBody, }) async {
    final response = await updateDirectChatWithHttpInfo(chatId, idempotencyKey,  directChatSettingsBody: directChatSettingsBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DirectChatSettings',) as DirectChatSettings;
    
    }
    return null;
  }
}
