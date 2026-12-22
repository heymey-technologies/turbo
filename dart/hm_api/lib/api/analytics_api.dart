//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class AnalyticsApi {
  AnalyticsApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Whether I allow first-party product analytics, with the text to show. Off unless turned on.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getAnalyticsConsentWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/analytics-consent';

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

  /// Whether I allow first-party product analytics, with the text to show. Off unless turned on.
  Future<AnalyticsConsent?> getAnalyticsConsent() async {
    final response = await getAnalyticsConsentWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'AnalyticsConsent',) as AnalyticsConsent;
    
    }
    return null;
  }

  /// First-party product events, up to 50 per batch. Stored only for adults who gave analytics consent; otherwise every event is dropped. Unknown names and personal-data props are dropped.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [AnalyticsEventsBody] analyticsEventsBody:
  Future<Response> ingestAnalyticsEventsWithHttpInfo(String idempotencyKey, { AnalyticsEventsBody? analyticsEventsBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/events';

    // ignore: prefer_final_locals
    Object? postBody = analyticsEventsBody;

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

  /// First-party product events, up to 50 per batch. Stored only for adults who gave analytics consent; otherwise every event is dropped. Unknown names and personal-data props are dropped.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [AnalyticsEventsBody] analyticsEventsBody:
  Future<AnalyticsEventsAck?> ingestAnalyticsEvents(String idempotencyKey, { AnalyticsEventsBody? analyticsEventsBody, }) async {
    final response = await ingestAnalyticsEventsWithHttpInfo(idempotencyKey,  analyticsEventsBody: analyticsEventsBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'AnalyticsEventsAck',) as AnalyticsEventsAck;
    
    }
    return null;
  }

  /// Turn product analytics on or off (recorded as a consent row). Under-18 accounts cannot turn it on (MINOR_RESTRICTED).
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [PutAnalyticsConsentBody] putAnalyticsConsentBody:
  Future<Response> putAnalyticsConsentWithHttpInfo(String idempotencyKey, { PutAnalyticsConsentBody? putAnalyticsConsentBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/analytics-consent';

    // ignore: prefer_final_locals
    Object? postBody = putAnalyticsConsentBody;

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

  /// Turn product analytics on or off (recorded as a consent row). Under-18 accounts cannot turn it on (MINOR_RESTRICTED).
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [PutAnalyticsConsentBody] putAnalyticsConsentBody:
  Future<AnalyticsConsent?> putAnalyticsConsent(String idempotencyKey, { PutAnalyticsConsentBody? putAnalyticsConsentBody, }) async {
    final response = await putAnalyticsConsentWithHttpInfo(idempotencyKey,  putAnalyticsConsentBody: putAnalyticsConsentBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'AnalyticsConsent',) as AnalyticsConsent;
    
    }
    return null;
  }
}
