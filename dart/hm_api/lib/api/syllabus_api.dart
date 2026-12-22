//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class SyllabusApi {
  SyllabusApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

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

  /// Performs an HTTP 'GET /v1/exams/{code}/study-map' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] code (required):
  Future<Response> getStudyMapWithHttpInfo(String code,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/exams/{code}/study-map'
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

  /// Parameters:
  ///
  /// * [String] code (required):
  Future<StudyMap?> getStudyMap(String code,) async {
    final response = await getStudyMapWithHttpInfo(code,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StudyMap',) as StudyMap;
    
    }
    return null;
  }

  /// Performs an HTTP 'GET /v1/glossary' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] q:
  Future<Response> searchGlossaryWithHttpInfo({ String? q, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/glossary';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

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

  /// Parameters:
  ///
  /// * [String] q:
  Future<GlossaryList?> searchGlossary({ String? q, }) async {
    final response = await searchGlossaryWithHttpInfo( q: q, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'GlossaryList',) as GlossaryList;
    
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
}
