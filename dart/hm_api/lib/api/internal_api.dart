//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class InternalApi {
  InternalApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Publish auto-checked questions that carry an official key answer, labelled for learners until staff verify them (D-2026-12-02-02).
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] xHeymeyPapersSecret (required):
  ///
  /// * [PaperAutoPublishBody] paperAutoPublishBody:
  Future<Response> autoPublishPaperQuestionsWithHttpInfo(String xHeymeyPapersSecret, { PaperAutoPublishBody? paperAutoPublishBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/internal/papers/auto-publish';

    // ignore: prefer_final_locals
    Object? postBody = paperAutoPublishBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'x-heymey-papers-secret'] = parameterToString(xHeymeyPapersSecret);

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

  /// Publish auto-checked questions that carry an official key answer, labelled for learners until staff verify them (D-2026-12-02-02).
  ///
  /// Parameters:
  ///
  /// * [String] xHeymeyPapersSecret (required):
  ///
  /// * [PaperAutoPublishBody] paperAutoPublishBody:
  Future<PaperAutoPublishResult?> autoPublishPaperQuestions(String xHeymeyPapersSecret, { PaperAutoPublishBody? paperAutoPublishBody, }) async {
    final response = await autoPublishPaperQuestionsWithHttpInfo(xHeymeyPapersSecret,  paperAutoPublishBody: paperAutoPublishBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PaperAutoPublishResult',) as PaperAutoPublishResult;
    
    }
    return null;
  }

  /// Papers service reports official notices, exam dates and syllabus PDF links it found. Only official exam-body hosts are accepted. Each item waits in Desk for approval.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] xHeymeyPapersSecret (required):
  ///
  /// * [PaperNoticeIngestBody] paperNoticeIngestBody:
  Future<Response> ingestPaperNoticesWithHttpInfo(String xHeymeyPapersSecret, { PaperNoticeIngestBody? paperNoticeIngestBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/internal/papers/notices';

    // ignore: prefer_final_locals
    Object? postBody = paperNoticeIngestBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'x-heymey-papers-secret'] = parameterToString(xHeymeyPapersSecret);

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

  /// Papers service reports official notices, exam dates and syllabus PDF links it found. Only official exam-body hosts are accepted. Each item waits in Desk for approval.
  ///
  /// Parameters:
  ///
  /// * [String] xHeymeyPapersSecret (required):
  ///
  /// * [PaperNoticeIngestBody] paperNoticeIngestBody:
  Future<PaperNoticeIngestResult?> ingestPaperNotices(String xHeymeyPapersSecret, { PaperNoticeIngestBody? paperNoticeIngestBody, }) async {
    final response = await ingestPaperNoticesWithHttpInfo(xHeymeyPapersSecret,  paperNoticeIngestBody: paperNoticeIngestBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PaperNoticeIngestResult',) as PaperNoticeIngestResult;
    
    }
    return null;
  }

  /// Papers service reports draft questions read from an official paper, with cropped figure pictures on Cloudinary. All start pending: nothing reaches learners before Desk approves.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] xHeymeyPapersSecret (required):
  ///
  /// * [PaperQuestionIngestBody] paperQuestionIngestBody:
  Future<Response> ingestPaperQuestionsWithHttpInfo(String xHeymeyPapersSecret, { PaperQuestionIngestBody? paperQuestionIngestBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/internal/papers/questions';

    // ignore: prefer_final_locals
    Object? postBody = paperQuestionIngestBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'x-heymey-papers-secret'] = parameterToString(xHeymeyPapersSecret);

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

  /// Papers service reports draft questions read from an official paper, with cropped figure pictures on Cloudinary. All start pending: nothing reaches learners before Desk approves.
  ///
  /// Parameters:
  ///
  /// * [String] xHeymeyPapersSecret (required):
  ///
  /// * [PaperQuestionIngestBody] paperQuestionIngestBody:
  Future<PaperQuestionIngestResult?> ingestPaperQuestions(String xHeymeyPapersSecret, { PaperQuestionIngestBody? paperQuestionIngestBody, }) async {
    final response = await ingestPaperQuestionsWithHttpInfo(xHeymeyPapersSecret,  paperQuestionIngestBody: paperQuestionIngestBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PaperQuestionIngestResult',) as PaperQuestionIngestResult;
    
    }
    return null;
  }

  /// Papers service reports papers it stored on Cloudinary. Only tnpsc.gov.in sources and Cloudinary files are accepted. New papers start hidden.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] xHeymeyPapersSecret (required):
  ///
  /// * [PaperIngestBody] paperIngestBody:
  Future<Response> ingestPapersWithHttpInfo(String xHeymeyPapersSecret, { PaperIngestBody? paperIngestBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/internal/papers';

    // ignore: prefer_final_locals
    Object? postBody = paperIngestBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'x-heymey-papers-secret'] = parameterToString(xHeymeyPapersSecret);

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

  /// Papers service reports papers it stored on Cloudinary. Only tnpsc.gov.in sources and Cloudinary files are accepted. New papers start hidden.
  ///
  /// Parameters:
  ///
  /// * [String] xHeymeyPapersSecret (required):
  ///
  /// * [PaperIngestBody] paperIngestBody:
  Future<PaperIngestResult?> ingestPapers(String xHeymeyPapersSecret, { PaperIngestBody? paperIngestBody, }) async {
    final response = await ingestPapersWithHttpInfo(xHeymeyPapersSecret,  paperIngestBody: paperIngestBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PaperIngestResult',) as PaperIngestResult;
    
    }
    return null;
  }

  /// Official URLs of papers already stored, so the papers service fetches only new ones.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] xHeymeyPapersSecret (required):
  Future<Response> knownPapersWithHttpInfo(String xHeymeyPapersSecret,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/internal/papers/known';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'x-heymey-papers-secret'] = parameterToString(xHeymeyPapersSecret);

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

  /// Official URLs of papers already stored, so the papers service fetches only new ones.
  ///
  /// Parameters:
  ///
  /// * [String] xHeymeyPapersSecret (required):
  Future<KnownPapers?> knownPapers(String xHeymeyPapersSecret,) async {
    final response = await knownPapersWithHttpInfo(xHeymeyPapersSecret,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'KnownPapers',) as KnownPapers;
    
    }
    return null;
  }

  /// Runs one bounded chunk of a scheduled job (sunday-reports, cleanup, referral-qualify). done=false means call again. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] name (required):
  ///
  /// * [String] xHeymeyJobsSecret (required):
  Future<Response> runJobWithHttpInfo(String name, String xHeymeyJobsSecret,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/internal/jobs/{name}'
      .replaceAll('{name}', name);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'x-heymey-jobs-secret'] = parameterToString(xHeymeyJobsSecret);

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

  /// Runs one bounded chunk of a scheduled job (sunday-reports, cleanup, referral-qualify). done=false means call again. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] name (required):
  ///
  /// * [String] xHeymeyJobsSecret (required):
  Future<JobResult?> runJob(String name, String xHeymeyJobsSecret,) async {
    final response = await runJobWithHttpInfo(name, xHeymeyJobsSecret,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'JobResult',) as JobResult;
    
    }
    return null;
  }
}
