//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class AiApi {
  AiApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Ask AI for help with one doubt. Free 3 a month, Pro 30 a day, decided on the server. When AI is busy the answer is a written fallback (state fallback) and the doubt is not counted.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [AskDoubtBody] askDoubtBody:
  Future<Response> askAiDoubtWithHttpInfo(String idempotencyKey, { AskDoubtBody? askDoubtBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/ai/doubt';

    // ignore: prefer_final_locals
    Object? postBody = askDoubtBody;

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

  /// Ask AI for help with one doubt. Free 3 a month, Pro 30 a day, decided on the server. When AI is busy the answer is a written fallback (state fallback) and the doubt is not counted.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [AskDoubtBody] askDoubtBody:
  Future<AskDoubtResult?> askAiDoubt(String idempotencyKey, { AskDoubtBody? askDoubtBody, }) async {
    final response = await askAiDoubtWithHttpInfo(idempotencyKey,  askDoubtBody: askDoubtBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'AskDoubtResult',) as AskDoubtResult;
    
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
}
