//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class WebhooksApi {
  WebhooksApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Razorpay events (payment.captured, payment.failed, refund.processed, payment.dispute.created/lost/won, subscription.*). The source of truth for payments.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] xRazorpaySignature (required):
  ///
  /// * [Map<String, Object>] requestBody:
  Future<Response> razorpayWebhookWithHttpInfo(String xRazorpaySignature, { Map<String, Object>? requestBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/webhooks/razorpay';

    // ignore: prefer_final_locals
    Object? postBody = requestBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'x-razorpay-signature'] = parameterToString(xRazorpaySignature);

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

  /// Razorpay events (payment.captured, payment.failed, refund.processed, payment.dispute.created/lost/won, subscription.*). The source of truth for payments.
  ///
  /// Parameters:
  ///
  /// * [String] xRazorpaySignature (required):
  ///
  /// * [Map<String, Object>] requestBody:
  Future<RazorpayWebhookAck?> razorpayWebhook(String xRazorpaySignature, { Map<String, Object>? requestBody, }) async {
    final response = await razorpayWebhookWithHttpInfo(xRazorpaySignature,  requestBody: requestBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'RazorpayWebhookAck',) as RazorpayWebhookAck;
    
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
}
