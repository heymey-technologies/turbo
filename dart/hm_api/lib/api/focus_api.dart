//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class FocusApi {
  FocusApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Add a planner task.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [AddTaskBody] addTaskBody:
  Future<Response> addFocusTaskWithHttpInfo(String idempotencyKey, { AddTaskBody? addTaskBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/focus/tasks';

    // ignore: prefer_final_locals
    Object? postBody = addTaskBody;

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

  /// Add a planner task.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [AddTaskBody] addTaskBody:
  Future<StudyTask?> addFocusTask(String idempotencyKey, { AddTaskBody? addTaskBody, }) async {
    final response = await addFocusTaskWithHttpInfo(idempotencyKey,  addTaskBody: addTaskBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StudyTask',) as StudyTask;
    
    }
    return null;
  }

  /// My running focus session, if any.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> currentFocusWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/focus/current';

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

  /// My running focus session, if any.
  Future<CurrentFocus?> currentFocus() async {
    final response = await currentFocusWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CurrentFocus',) as CurrentFocus;
    
    }
    return null;
  }

  /// Delete a planner task.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] taskId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> deleteFocusTaskWithHttpInfo(String taskId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/focus/tasks/{taskId}/delete'
      .replaceAll('{taskId}', taskId);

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

  /// Delete a planner task.
  ///
  /// Parameters:
  ///
  /// * [String] taskId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Ok?> deleteFocusTask(String taskId, String idempotencyKey,) async {
    final response = await deleteFocusTaskWithHttpInfo(taskId, idempotencyKey,);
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

  /// Known distracting Android apps with their category and whether they are blocked by default. Cacheable for an hour.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> distractingAppsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/focus/distracting-apps';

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

  /// Known distracting Android apps with their category and whether they are blocked by default. Cacheable for an hour.
  Future<DistractingAppList?> distractingApps() async {
    final response = await distractingAppsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DistractingAppList',) as DistractingAppList;
    
    }
    return null;
  }

  /// Finish a session. Focus time is capped at the real time that passed.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] sessionId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [FinishFocusBody] finishFocusBody:
  Future<Response> finishFocusWithHttpInfo(String sessionId, String idempotencyKey, { FinishFocusBody? finishFocusBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/focus/sessions/{sessionId}/finish'
      .replaceAll('{sessionId}', sessionId);

    // ignore: prefer_final_locals
    Object? postBody = finishFocusBody;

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

  /// Finish a session. Focus time is capped at the real time that passed.
  ///
  /// Parameters:
  ///
  /// * [String] sessionId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [FinishFocusBody] finishFocusBody:
  Future<FocusSession?> finishFocus(String sessionId, String idempotencyKey, { FinishFocusBody? finishFocusBody, }) async {
    final response = await finishFocusWithHttpInfo(sessionId, idempotencyKey,  finishFocusBody: finishFocusBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FocusSession',) as FocusSession;
    
    }
    return null;
  }

  /// Focus time by subject and day for this day, week or month (India time), breaks, my daily goal and exam countdowns.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] unit:
  Future<Response> focusStatsWithHttpInfo({ String? unit, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/focus/stats';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (unit != null) {
      queryParams.addAll(_queryParams('', 'unit', unit));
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

  /// Focus time by subject and day for this day, week or month (India time), breaks, my daily goal and exam countdowns.
  ///
  /// Parameters:
  ///
  /// * [String] unit:
  Future<FocusStats?> focusStats({ String? unit, }) async {
    final response = await focusStatsWithHttpInfo( unit: unit, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FocusStats',) as FocusStats;
    
    }
    return null;
  }

  /// My planner tasks for a day (today by default).
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [DateTime] day:
  Future<Response> focusTasksWithHttpInfo({ DateTime? day, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/focus/tasks';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (day != null) {
      queryParams.addAll(_queryParams('', 'day', day));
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

  /// My planner tasks for a day (today by default).
  ///
  /// Parameters:
  ///
  /// * [DateTime] day:
  Future<TaskList?> focusTasks({ DateTime? day, }) async {
    final response = await focusTasksWithHttpInfo( day: day, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'TaskList',) as TaskList;
    
    }
    return null;
  }

  /// Set my daily study goal in minutes.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [FocusGoalBody] focusGoalBody:
  Future<Response> setFocusGoalWithHttpInfo(String idempotencyKey, { FocusGoalBody? focusGoalBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/focus/goal';

    // ignore: prefer_final_locals
    Object? postBody = focusGoalBody;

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

  /// Set my daily study goal in minutes.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [FocusGoalBody] focusGoalBody:
  Future<FocusGoal?> setFocusGoal(String idempotencyKey, { FocusGoalBody? focusGoalBody, }) async {
    final response = await setFocusGoalWithHttpInfo(idempotencyKey,  focusGoalBody: focusGoalBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FocusGoal',) as FocusGoal;
    
    }
    return null;
  }

  /// Start a focus session. The server keeps the start time.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [StartFocusBody] startFocusBody:
  Future<Response> startFocusWithHttpInfo(String idempotencyKey, { StartFocusBody? startFocusBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/focus/sessions';

    // ignore: prefer_final_locals
    Object? postBody = startFocusBody;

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

  /// Start a focus session. The server keeps the start time.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [StartFocusBody] startFocusBody:
  Future<FocusSession?> startFocus(String idempotencyKey, { StartFocusBody? startFocusBody, }) async {
    final response = await startFocusWithHttpInfo(idempotencyKey,  startFocusBody: startFocusBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FocusSession',) as FocusSession;
    
    }
    return null;
  }

  /// Tick off or rename a planner task.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] taskId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [UpdateTaskBody] updateTaskBody:
  Future<Response> updateFocusTaskWithHttpInfo(String taskId, String idempotencyKey, { UpdateTaskBody? updateTaskBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/focus/tasks/{taskId}'
      .replaceAll('{taskId}', taskId);

    // ignore: prefer_final_locals
    Object? postBody = updateTaskBody;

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

  /// Tick off or rename a planner task.
  ///
  /// Parameters:
  ///
  /// * [String] taskId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [UpdateTaskBody] updateTaskBody:
  Future<StudyTask?> updateFocusTask(String taskId, String idempotencyKey, { UpdateTaskBody? updateTaskBody, }) async {
    final response = await updateFocusTaskWithHttpInfo(taskId, idempotencyKey,  updateTaskBody: updateTaskBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StudyTask',) as StudyTask;
    
    }
    return null;
  }
}
