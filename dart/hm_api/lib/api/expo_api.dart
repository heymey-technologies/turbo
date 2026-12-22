//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class ExpoApi {
  ExpoApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Archive a challenge: learners can no longer start it. Role OPS or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] challengeId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> archiveSeasonChallengeWithHttpInfo(String challengeId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/challenges/{challengeId}/archive'
      .replaceAll('{challengeId}', challengeId);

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

  /// Archive a challenge: learners can no longer start it. Role OPS or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] challengeId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<SeasonChallenge?> archiveSeasonChallenge(String challengeId, String idempotencyKey,) async {
    final response = await archiveSeasonChallengeWithHttpInfo(challengeId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SeasonChallenge',) as SeasonChallenge;
    
    }
    return null;
  }

  /// Create a draft challenge for any season, event or venue. Role OPS or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ChallengeBody] challengeBody:
  Future<Response> createSeasonChallengeWithHttpInfo(String idempotencyKey, { ChallengeBody? challengeBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/challenges';

    // ignore: prefer_final_locals
    Object? postBody = challengeBody;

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

  /// Create a draft challenge for any season, event or venue. Role OPS or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ChallengeBody] challengeBody:
  Future<SeasonChallenge?> createSeasonChallenge(String idempotencyKey, { ChallengeBody? challengeBody, }) async {
    final response = await createSeasonChallengeWithHttpInfo(idempotencyKey,  challengeBody: challengeBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SeasonChallenge',) as SeasonChallenge;
    
    }
    return null;
  }

  /// Stall checklist: challenge passed, post made, and the sticker code once both are done (issued here, on the server).
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getExpoChecklistWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/expo/checklist';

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

  /// Stall checklist: challenge passed, post made, and the sticker code once both are done (issued here, on the server).
  Future<ExpoChecklist?> getExpoChecklist() async {
    final response = await getExpoChecklistWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ExpoChecklist',) as ExpoChecklist;
    
    }
    return null;
  }

  /// My sticker code, earned by finishing the stall checklist (pass the challenge, then post about it). One per person. null until earned.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getMyStickerCodeWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/sticker-code';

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

  /// My sticker code, earned by finishing the stall checklist (pass the challenge, then post about it). One per person. null until earned.
  Future<MyStickerCode?> getMyStickerCode() async {
    final response = await getMyStickerCodeWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'MyStickerCode',) as MyStickerCode;
    
    }
    return null;
  }

  /// Stall dashboard: challenges started, submitted and passed, sticker codes issued and redeemed. Role OPS, ADMIN or SUPPORT_AGENT.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getStallStatsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/stall';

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

  /// Stall dashboard: challenges started, submitted and passed, sticker codes issued and redeemed. Role OPS, ADMIN or SUPPORT_AGENT.
  Future<StallStats?> getStallStats() async {
    final response = await getStallStatsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StallStats',) as StallStats;
    
    }
    return null;
  }

  /// Expo Challenge question bank, newest first, with active counts per set. Role OPS, ADMIN or PUBLISHER.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] setName:
  Future<Response> listExpoQuestionsWithHttpInfo({ String? setName, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/expo/questions';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (setName != null) {
      queryParams.addAll(_queryParams('', 'setName', setName));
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

  /// Expo Challenge question bank, newest first, with active counts per set. Role OPS, ADMIN or PUBLISHER.
  ///
  /// Parameters:
  ///
  /// * [String] setName:
  Future<ExpoQuestionList?> listExpoQuestions({ String? setName, }) async {
    final response = await listExpoQuestionsWithHttpInfo( setName: setName, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ExpoQuestionList',) as ExpoQuestionList;
    
    }
    return null;
  }

  /// Seasonal challenges with live attempt, pass and code counts. Role OPS, PUBLISHER or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listSeasonChallengesWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/challenges';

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

  /// Seasonal challenges with live attempt, pass and code counts. Role OPS, PUBLISHER or ADMIN.
  Future<SeasonChallengeList?> listSeasonChallenges() async {
    final response = await listSeasonChallengesWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SeasonChallengeList',) as SeasonChallengeList;
    
    }
    return null;
  }

  /// Staff see a code's checklist (challenge, post preview by display name) before redeeming. Role OPS, ADMIN or SUPPORT_AGENT.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] code (required):
  Future<Response> lookupStickerCodeWithHttpInfo(String code,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/sticker-codes/{code}'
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

  /// Staff see a code's checklist (challenge, post preview by display name) before redeeming. Role OPS, ADMIN or SUPPORT_AGENT.
  ///
  /// Parameters:
  ///
  /// * [String] code (required):
  Future<StickerCodeLookup?> lookupStickerCode(String code,) async {
    final response = await lookupStickerCodeWithHttpInfo(code,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StickerCodeLookup',) as StickerCodeLookup;
    
    }
    return null;
  }

  /// Publish: needs enough active questions in its set. Role OPS or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] challengeId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> publishSeasonChallengeWithHttpInfo(String challengeId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/challenges/{challengeId}/publish'
      .replaceAll('{challengeId}', challengeId);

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

  /// Publish: needs enough active questions in its set. Role OPS or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] challengeId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<SeasonChallenge?> publishSeasonChallenge(String challengeId, String idempotencyKey,) async {
    final response = await publishSeasonChallengeWithHttpInfo(challengeId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SeasonChallenge',) as SeasonChallenge;
    
    }
    return null;
  }

  /// Staff check a visitor's code and mark it used (one sticker per code). Role OPS, ADMIN or SUPPORT_AGENT. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [RedeemStickerCodeBody] redeemStickerCodeBody:
  Future<Response> redeemStickerCodeWithHttpInfo(String idempotencyKey, { RedeemStickerCodeBody? redeemStickerCodeBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/sticker-codes/redeem';

    // ignore: prefer_final_locals
    Object? postBody = redeemStickerCodeBody;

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

  /// Staff check a visitor's code and mark it used (one sticker per code). Role OPS, ADMIN or SUPPORT_AGENT. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [RedeemStickerCodeBody] redeemStickerCodeBody:
  Future<StickerCodeRedeemed?> redeemStickerCode(String idempotencyKey, { RedeemStickerCodeBody? redeemStickerCodeBody, }) async {
    final response = await redeemStickerCodeWithHttpInfo(idempotencyKey,  redeemStickerCodeBody: redeemStickerCodeBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StickerCodeRedeemed',) as StickerCodeRedeemed;
    
    }
    return null;
  }

  /// Create or edit one Expo Challenge question (audited). Saving publishes it when active; inactive questions are never drawn.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ExpoQuestionInput] expoQuestionInput:
  Future<Response> saveExpoQuestionWithHttpInfo(String idempotencyKey, { ExpoQuestionInput? expoQuestionInput, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/expo/questions';

    // ignore: prefer_final_locals
    Object? postBody = expoQuestionInput;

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

  /// Create or edit one Expo Challenge question (audited). Saving publishes it when active; inactive questions are never drawn.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ExpoQuestionInput] expoQuestionInput:
  Future<ExpoQuestion?> saveExpoQuestion(String idempotencyKey, { ExpoQuestionInput? expoQuestionInput, }) async {
    final response = await saveExpoQuestionWithHttpInfo(idempotencyKey,  expoQuestionInput: expoQuestionInput, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ExpoQuestion',) as ExpoQuestion;
    
    }
    return null;
  }

  /// Post my passed result to my feed. The server writes the text from the real score; an optional own line follows it.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ShareExpoResultBody] shareExpoResultBody:
  Future<Response> shareExpoResultWithHttpInfo(String idempotencyKey, { ShareExpoResultBody? shareExpoResultBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/expo/share-result';

    // ignore: prefer_final_locals
    Object? postBody = shareExpoResultBody;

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

  /// Post my passed result to my feed. The server writes the text from the real score; an optional own line follows it.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ShareExpoResultBody] shareExpoResultBody:
  Future<ExpoChecklist?> shareExpoResult(String idempotencyKey, { ShareExpoResultBody? shareExpoResultBody, }) async {
    final response = await shareExpoResultWithHttpInfo(idempotencyKey,  shareExpoResultBody: shareExpoResultBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ExpoChecklist',) as ExpoChecklist;
    
    }
    return null;
  }

  /// Start a 10-question stall challenge (guests allowed). Answers are never sent; the challenge expires in 15 minutes.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> startExpoChallengeWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/expo/challenge';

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

  /// Start a 10-question stall challenge (guests allowed). Answers are never sent; the challenge expires in 15 minutes.
  Future<ExpoChallenge?> startExpoChallenge() async {
    final response = await startExpoChallengeWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ExpoChallenge',) as ExpoChallenge;
    
    }
    return null;
  }

  /// Grade once on the server. A clean pass completes checklist step 1; the sticker code also needs a feed post (D-2026-11-30-10).
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] challengeId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SubmitExpoChallengeBody] submitExpoChallengeBody:
  Future<Response> submitExpoChallengeWithHttpInfo(String challengeId, String idempotencyKey, { SubmitExpoChallengeBody? submitExpoChallengeBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/expo/challenge/{challengeId}/submit'
      .replaceAll('{challengeId}', challengeId);

    // ignore: prefer_final_locals
    Object? postBody = submitExpoChallengeBody;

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

  /// Grade once on the server. A clean pass completes checklist step 1; the sticker code also needs a feed post (D-2026-11-30-10).
  ///
  /// Parameters:
  ///
  /// * [String] challengeId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SubmitExpoChallengeBody] submitExpoChallengeBody:
  Future<ExpoChallengeResult?> submitExpoChallenge(String challengeId, String idempotencyKey, { SubmitExpoChallengeBody? submitExpoChallengeBody, }) async {
    final response = await submitExpoChallengeWithHttpInfo(challengeId, idempotencyKey,  submitExpoChallengeBody: submitExpoChallengeBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ExpoChallengeResult',) as ExpoChallengeResult;
    
    }
    return null;
  }

  /// Change a challenge's settings. An archived challenge is locked; a live one keeps its code prefix. Role OPS or ADMIN. Audited with before and after.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] challengeId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ChallengePatchBody] challengePatchBody:
  Future<Response> updateSeasonChallengeWithHttpInfo(String challengeId, String idempotencyKey, { ChallengePatchBody? challengePatchBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/challenges/{challengeId}'
      .replaceAll('{challengeId}', challengeId);

    // ignore: prefer_final_locals
    Object? postBody = challengePatchBody;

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

  /// Change a challenge's settings. An archived challenge is locked; a live one keeps its code prefix. Role OPS or ADMIN. Audited with before and after.
  ///
  /// Parameters:
  ///
  /// * [String] challengeId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ChallengePatchBody] challengePatchBody:
  Future<SeasonChallenge?> updateSeasonChallenge(String challengeId, String idempotencyKey, { ChallengePatchBody? challengePatchBody, }) async {
    final response = await updateSeasonChallengeWithHttpInfo(challengeId, idempotencyKey,  challengePatchBody: challengePatchBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SeasonChallenge',) as SeasonChallenge;
    
    }
    return null;
  }
}
