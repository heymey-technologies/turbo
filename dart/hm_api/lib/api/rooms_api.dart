//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class RoomsApi {
  RoomsApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// End the room for everyone. The person who started it only.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] roomId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> closeRoomWithHttpInfo(String roomId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/rooms/{roomId}/close'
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

  /// End the room for everyone. The person who started it only.
  ///
  /// Parameters:
  ///
  /// * [String] roomId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<RoomDone?> closeRoom(String roomId, String idempotencyKey,) async {
    final response = await closeRoomWithHttpInfo(roomId, idempotencyKey,);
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

  /// Start a study room (2 to 6 people, 15 minutes to 15 hours). A squad room is for that squad; any other room gets an invite code.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CreateRoomBody] createRoomBody:
  Future<Response> createRoomWithHttpInfo(String idempotencyKey, { CreateRoomBody? createRoomBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/rooms';

    // ignore: prefer_final_locals
    Object? postBody = createRoomBody;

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

  /// Start a study room (2 to 6 people, 15 minutes to 15 hours). A squad room is for that squad; any other room gets an invite code.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CreateRoomBody] createRoomBody:
  Future<Room?> createRoom(String idempotencyKey, { CreateRoomBody? createRoomBody, }) async {
    final response = await createRoomWithHttpInfo(idempotencyKey,  createRoomBody: createRoomBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Room',) as Room;
    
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

  /// The room I am in: people connected now, the shared timer and the ICE servers.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] roomId (required):
  Future<Response> getRoomWithHttpInfo(String roomId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/rooms/{roomId}'
      .replaceAll('{roomId}', roomId);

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

  /// The room I am in: people connected now, the shared timer and the ICE servers.
  ///
  /// Parameters:
  ///
  /// * [String] roomId (required):
  Future<RoomState?> getRoom(String roomId,) async {
    final response = await getRoomWithHttpInfo(roomId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'RoomState',) as RoomState;
    
    }
    return null;
  }

  /// Join a squad room by id (squad members only) or any room by its invite code. Leaves any other room.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [JoinRoomBody] joinRoomBody:
  Future<Response> joinRoomWithHttpInfo(String idempotencyKey, { JoinRoomBody? joinRoomBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/rooms/join';

    // ignore: prefer_final_locals
    Object? postBody = joinRoomBody;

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

  /// Join a squad room by id (squad members only) or any room by its invite code. Leaves any other room.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [JoinRoomBody] joinRoomBody:
  Future<Room?> joinRoom(String idempotencyKey, { JoinRoomBody? joinRoomBody, }) async {
    final response = await joinRoomWithHttpInfo(idempotencyKey,  joinRoomBody: joinRoomBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Room',) as Room;
    
    }
    return null;
  }

  /// Leave the room.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] roomId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> leaveRoomWithHttpInfo(String roomId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/rooms/{roomId}/leave'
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

  /// Leave the room.
  ///
  /// Parameters:
  ///
  /// * [String] roomId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<RoomDone?> leaveRoom(String roomId, String idempotencyKey,) async {
    final response = await leaveRoomWithHttpInfo(roomId, idempotencyKey,);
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

  /// My unread signalling messages (oldest first); reading them marks them read and keeps me shown as present. Poll every 1 to 2 seconds while in the room only.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] roomId (required):
  ///
  /// * [DateTime] after:
  Future<Response> listRoomSignalsWithHttpInfo(String roomId, { DateTime? after, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/rooms/{roomId}/signals'
      .replaceAll('{roomId}', roomId);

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

  /// My unread signalling messages (oldest first); reading them marks them read and keeps me shown as present. Poll every 1 to 2 seconds while in the room only.
  ///
  /// Parameters:
  ///
  /// * [String] roomId (required):
  ///
  /// * [DateTime] after:
  Future<RoomSignalList?> listRoomSignals(String roomId, { DateTime? after, }) async {
    final response = await listRoomSignalsWithHttpInfo(roomId,  after: after, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'RoomSignalList',) as RoomSignalList;
    
    }
    return null;
  }

  /// Open study rooms of my squads and rooms I started or am in.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listRoomsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/rooms';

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

  /// Open study rooms of my squads and rooms I started or am in.
  Future<RoomList?> listRooms() async {
    final response = await listRoomsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'RoomList',) as RoomList;
    
    }
    return null;
  }

  /// Remove a person from the room; they cannot rejoin it. The person who started it only.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] roomId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [RemovePeerBody] removePeerBody:
  Future<Response> removeRoomPeerWithHttpInfo(String roomId, String idempotencyKey, { RemovePeerBody? removePeerBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/rooms/{roomId}/remove'
      .replaceAll('{roomId}', roomId);

    // ignore: prefer_final_locals
    Object? postBody = removePeerBody;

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

  /// Remove a person from the room; they cannot rejoin it. The person who started it only.
  ///
  /// Parameters:
  ///
  /// * [String] roomId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [RemovePeerBody] removePeerBody:
  Future<RoomDone?> removeRoomPeer(String roomId, String idempotencyKey, { RemovePeerBody? removePeerBody, }) async {
    final response = await removeRoomPeerWithHttpInfo(roomId, idempotencyKey,  removePeerBody: removePeerBody, );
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

  /// Send an offer, answer, ICE candidate or bye to one person in the room (at most 8 KB). Relayed as text, never stored after 10 minutes.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] roomId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SendSignalBody] sendSignalBody:
  Future<Response> sendRoomSignalWithHttpInfo(String roomId, String idempotencyKey, { SendSignalBody? sendSignalBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/rooms/{roomId}/signals'
      .replaceAll('{roomId}', roomId);

    // ignore: prefer_final_locals
    Object? postBody = sendSignalBody;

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

  /// Send an offer, answer, ICE candidate or bye to one person in the room (at most 8 KB). Relayed as text, never stored after 10 minutes.
  ///
  /// Parameters:
  ///
  /// * [String] roomId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SendSignalBody] sendSignalBody:
  Future<SignalSent?> sendRoomSignal(String roomId, String idempotencyKey, { SendSignalBody? sendSignalBody, }) async {
    final response = await sendRoomSignalWithHttpInfo(roomId, idempotencyKey,  sendSignalBody: sendSignalBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SignalSent',) as SignalSent;
    
    }
    return null;
  }
}
