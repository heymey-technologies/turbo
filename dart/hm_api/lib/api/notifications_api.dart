//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class NotificationsApi {
  NotificationsApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Performs an HTTP 'DELETE /v1/me/push-tokens/{deviceId}' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] deviceId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> deletePushTokenWithHttpInfo(String deviceId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/push-tokens/{deviceId}'
      .replaceAll('{deviceId}', deviceId);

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

  /// Parameters:
  ///
  /// * [String] deviceId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<OkResponse?> deletePushToken(String deviceId, String idempotencyKey,) async {
    final response = await deletePushTokenWithHttpInfo(deviceId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'OkResponse',) as OkResponse;
    
    }
    return null;
  }

  /// Performs an HTTP 'GET /v1/me/alert-settings' operation and returns the [Response].
  Future<Response> getAlertSettingsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/alert-settings';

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

  Future<AlertSettings?> getAlertSettings() async {
    final response = await getAlertSettingsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'AlertSettings',) as AlertSettings;
    
    }
    return null;
  }

  /// Unread counts for the app shell: Exam Alerts, squad chats and notifications. Poll about once a minute while open.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getMyBadgesWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/badges';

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

  /// Unread counts for the app shell: Exam Alerts, squad chats and notifications. Poll about once a minute while open.
  Future<MeBadges?> getMyBadges() async {
    final response = await getMyBadgesWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'MeBadges',) as MeBadges;
    
    }
    return null;
  }

  /// The in-app inbox, newest first, with the unread count. Without all=true only new-follower rows (apps before r23); with all=true also nudges and milestones.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] cursor:
  ///
  /// * [int] limit:
  ///
  /// * [String] all:
  Future<Response> listMyNoticesWithHttpInfo({ String? cursor, int? limit, String? all, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/notices';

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
    if (all != null) {
      queryParams.addAll(_queryParams('', 'all', all));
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

  /// The in-app inbox, newest first, with the unread count. Without all=true only new-follower rows (apps before r23); with all=true also nudges and milestones.
  ///
  /// Parameters:
  ///
  /// * [String] cursor:
  ///
  /// * [int] limit:
  ///
  /// * [String] all:
  Future<NoticePage?> listMyNotices({ String? cursor, int? limit, String? all, }) async {
    final response = await listMyNoticesWithHttpInfo( cursor: cursor, limit: limit, all: all, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'NoticePage',) as NoticePage;
    
    }
    return null;
  }

  /// I opened Alerts: clear its unread count.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [BadgesSeenBody] badgesSeenBody:
  Future<Response> markBadgesSeenWithHttpInfo(String idempotencyKey, { BadgesSeenBody? badgesSeenBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/badges/seen';

    // ignore: prefer_final_locals
    Object? postBody = badgesSeenBody;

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

  /// I opened Alerts: clear its unread count.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [BadgesSeenBody] badgesSeenBody:
  Future<MeBadges?> markBadgesSeen(String idempotencyKey, { BadgesSeenBody? badgesSeenBody, }) async {
    final response = await markBadgesSeenWithHttpInfo(idempotencyKey,  badgesSeenBody: badgesSeenBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'MeBadges',) as MeBadges;
    
    }
    return null;
  }

  /// Mark the whole inbox read. Safe to repeat.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> markNoticesReadWithHttpInfo(String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/notices/read';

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

  /// Mark the whole inbox read. Safe to repeat.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  Future<NoticesRead?> markNoticesRead(String idempotencyKey,) async {
    final response = await markNoticesReadWithHttpInfo(idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'NoticesRead',) as NoticesRead;
    
    }
    return null;
  }

  /// The learner tapped a notification or inbox row: marks it read and counts the open once. Returns the route to open.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] noticeId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> openNoticeWithHttpInfo(String noticeId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/notices/{noticeId}/open'
      .replaceAll('{noticeId}', noticeId);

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

  /// The learner tapped a notification or inbox row: marks it read and counts the open once. Returns the route to open.
  ///
  /// Parameters:
  ///
  /// * [String] noticeId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<NoticeOpened?> openNotice(String noticeId, String idempotencyKey,) async {
    final response = await openNoticeWithHttpInfo(noticeId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'NoticeOpened',) as NoticeOpened;
    
    }
    return null;
  }

  /// Offers can be on only with the offers consent; dailyLimit is capped at 3.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [PutAlertSettingsBody] putAlertSettingsBody:
  Future<Response> putAlertSettingsWithHttpInfo(String idempotencyKey, { PutAlertSettingsBody? putAlertSettingsBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/alert-settings';

    // ignore: prefer_final_locals
    Object? postBody = putAlertSettingsBody;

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

  /// Offers can be on only with the offers consent; dailyLimit is capped at 3.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [PutAlertSettingsBody] putAlertSettingsBody:
  Future<AlertSettings?> putAlertSettings(String idempotencyKey, { PutAlertSettingsBody? putAlertSettingsBody, }) async {
    final response = await putAlertSettingsWithHttpInfo(idempotencyKey,  putAlertSettingsBody: putAlertSettingsBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'AlertSettings',) as AlertSettings;
    
    }
    return null;
  }

  /// Performs an HTTP 'POST /v1/me/push-tokens' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [RegisterPushTokenBody] registerPushTokenBody:
  Future<Response> registerPushTokenWithHttpInfo(String idempotencyKey, { RegisterPushTokenBody? registerPushTokenBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/push-tokens';

    // ignore: prefer_final_locals
    Object? postBody = registerPushTokenBody;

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
  /// * [String] idempotencyKey (required):
  ///
  /// * [RegisterPushTokenBody] registerPushTokenBody:
  Future<PushTokenAck?> registerPushToken(String idempotencyKey, { RegisterPushTokenBody? registerPushTokenBody, }) async {
    final response = await registerPushTokenWithHttpInfo(idempotencyKey,  registerPushTokenBody: registerPushTokenBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PushTokenAck',) as PushTokenAck;
    
    }
    return null;
  }
}
