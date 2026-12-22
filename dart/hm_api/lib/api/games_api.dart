//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class GamesApi {
  GamesApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// The published prize table with exact odds, and whether today's free spin is used.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getDailySpinWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/games/daily-spin';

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

  /// The published prize table with exact odds, and whether today's free spin is used.
  Future<DailySpinState?> getDailySpin() async {
    final response = await getDailySpinWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DailySpinState',) as DailySpinState;
    
    }
    return null;
  }

  /// Flame Dash today: rules, what is awarded, whether today's scored run is used, the friends board and the flame trail.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] examCode (required):
  Future<Response> getFlameDashWithHttpInfo(String examCode,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/games/flame-dash';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

      queryParams.addAll(_queryParams('', 'examCode', examCode));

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

  /// Flame Dash today: rules, what is awarded, whether today's scored run is used, the friends board and the flame trail.
  ///
  /// Parameters:
  ///
  /// * [String] examCode (required):
  Future<FlameDashState?> getFlameDash(String examCode,) async {
    final response = await getFlameDashWithHttpInfo(examCode,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FlameDashState',) as FlameDashState;
    
    }
    return null;
  }

  /// Game Rules & Odds: the Daily Spin prize table with exact odds, Confidence Duel scoring, limits and sleep hours.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getGameRulesWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/games/rules';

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

  /// Game Rules & Odds: the Daily Spin prize table with exact odds, Confidence Duel scoring, limits and sleep hours.
  Future<GameRules?> getGameRules() async {
    final response = await getGameRulesWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'GameRules',) as GameRules;
    
    }
    return null;
  }

  /// Opt in or out of the friends-only board. Your score shows only to mates and squad mates who also opted in. There is no public board.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [FlameDashBoardOptInBody] flameDashBoardOptInBody:
  Future<Response> setFlameDashBoardWithHttpInfo(String idempotencyKey, { FlameDashBoardOptInBody? flameDashBoardOptInBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/games/flame-dash/board';

    // ignore: prefer_final_locals
    Object? postBody = flameDashBoardOptInBody;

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

  /// Opt in or out of the friends-only board. Your score shows only to mates and squad mates who also opted in. There is no public board.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [FlameDashBoardOptInBody] flameDashBoardOptInBody:
  Future<FlameDashBoardOptIn?> setFlameDashBoard(String idempotencyKey, { FlameDashBoardOptInBody? flameDashBoardOptInBody, }) async {
    final response = await setFlameDashBoardWithHttpInfo(idempotencyKey,  flameDashBoardOptInBody: flameDashBoardOptInBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FlameDashBoardOptIn',) as FlameDashBoardOptIn;
    
    }
    return null;
  }

  /// Today's one free spin (IST day). The server draws with a CSPRNG. A second call the same day returns the same prize.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> spinDailySpinWithHttpInfo(String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/games/daily-spin';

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

  /// Today's one free spin (IST day). The server draws with a CSPRNG. A second call the same day returns the same prize.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  Future<DailySpinResult?> spinDailySpin(String idempotencyKey,) async {
    final response = await spinDailySpinWithHttpInfo(idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DailySpinResult',) as DailySpinResult;
    
    }
    return null;
  }

  /// Start a solo duel against the clock: 5 published practice questions (no answers) and the scoring rules.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] examCode (required):
  Future<Response> startConfidenceDuelWithHttpInfo(String examCode,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/games/confidence-duel';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

      queryParams.addAll(_queryParams('', 'examCode', examCode));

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

  /// Start a solo duel against the clock: 5 published practice questions (no answers) and the scoring rules.
  ///
  /// Parameters:
  ///
  /// * [String] examCode (required):
  Future<ConfidenceDuel?> startConfidenceDuel(String examCode,) async {
    final response = await startConfidenceDuelWithHttpInfo(examCode,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ConfidenceDuel',) as ConfidenceDuel;
    
    }
    return null;
  }

  /// Start today's scored run (the server clock starts) or, after it, a practice run. The course has no answers. A repeat call within the run returns the same run.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [FlameDashStartBody] flameDashStartBody:
  Future<Response> startFlameDashWithHttpInfo(String idempotencyKey, { FlameDashStartBody? flameDashStartBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/games/flame-dash/start';

    // ignore: prefer_final_locals
    Object? postBody = flameDashStartBody;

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

  /// Start today's scored run (the server clock starts) or, after it, a practice run. The course has no answers. A repeat call within the run returns the same run.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [FlameDashStartBody] flameDashStartBody:
  Future<FlameDashCourse?> startFlameDash(String idempotencyKey, { FlameDashStartBody? flameDashStartBody, }) async {
    final response = await startFlameDashWithHttpInfo(idempotencyKey,  flameDashStartBody: flameDashStartBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FlameDashCourse',) as FlameDashCourse;
    
    }
    return null;
  }

  /// Submit answers with a confidence (1 to 3) each. The server grades and scores calibration; Points are capped per day.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] duelId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SubmitDuelBody] submitDuelBody:
  Future<Response> submitConfidenceDuelWithHttpInfo(String duelId, String idempotencyKey, { SubmitDuelBody? submitDuelBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/games/confidence-duel/{duelId}/submit'
      .replaceAll('{duelId}', duelId);

    // ignore: prefer_final_locals
    Object? postBody = submitDuelBody;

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

  /// Submit answers with a confidence (1 to 3) each. The server grades and scores calibration; Points are capped per day.
  ///
  /// Parameters:
  ///
  /// * [String] duelId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SubmitDuelBody] submitDuelBody:
  Future<DuelResult?> submitConfidenceDuel(String duelId, String idempotencyKey, { SubmitDuelBody? submitDuelBody, }) async {
    final response = await submitConfidenceDuelWithHttpInfo(duelId, idempotencyKey,  submitDuelBody: submitDuelBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DuelResult',) as DuelResult;
    
    }
    return null;
  }

  /// Submit the lane choices with timestamps. The server scores them against the stored course and server time. One scored run a day.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [FlameDashSubmitBody] flameDashSubmitBody:
  Future<Response> submitFlameDashWithHttpInfo(String idempotencyKey, { FlameDashSubmitBody? flameDashSubmitBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/games/flame-dash/submit';

    // ignore: prefer_final_locals
    Object? postBody = flameDashSubmitBody;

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

  /// Submit the lane choices with timestamps. The server scores them against the stored course and server time. One scored run a day.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [FlameDashSubmitBody] flameDashSubmitBody:
  Future<FlameDashResult?> submitFlameDash(String idempotencyKey, { FlameDashSubmitBody? flameDashSubmitBody, }) async {
    final response = await submitFlameDashWithHttpInfo(idempotencyKey,  flameDashSubmitBody: flameDashSubmitBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FlameDashResult',) as FlameDashResult;
    
    }
    return null;
  }

  /// Grade a practice run on the same course. Nothing is recorded and nothing is awarded. Opens after today's scored run.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [FlameDashSubmitBody] flameDashSubmitBody:
  Future<Response> submitFlameDashPracticeWithHttpInfo(String idempotencyKey, { FlameDashSubmitBody? flameDashSubmitBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/games/flame-dash/practice';

    // ignore: prefer_final_locals
    Object? postBody = flameDashSubmitBody;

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

  /// Grade a practice run on the same course. Nothing is recorded and nothing is awarded. Opens after today's scored run.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [FlameDashSubmitBody] flameDashSubmitBody:
  Future<FlameDashResult?> submitFlameDashPractice(String idempotencyKey, { FlameDashSubmitBody? flameDashSubmitBody, }) async {
    final response = await submitFlameDashPracticeWithHttpInfo(idempotencyKey,  flameDashSubmitBody: flameDashSubmitBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FlameDashResult',) as FlameDashResult;
    
    }
    return null;
  }
}
