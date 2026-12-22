//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class EngagementApi {
  EngagementApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Call after an activity: records milestones reached by real activity (once each, Points only) and, once per IST day after completed study, rolls the published surprise bonus (adults only). Safe to repeat.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> checkMilestonesWithHttpInfo(String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/milestones/check';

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

  /// Call after an activity: records milestones reached by real activity (once each, Points only) and, once per IST day after completed study, rolls the published surprise bonus (adults only). Safe to repeat.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  Future<MilestoneCheck?> checkMilestones(String idempotencyKey,) async {
    final response = await checkMilestonesWithHttpInfo(idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'MilestoneCheck',) as MilestoneCheck;
    
    }
    return null;
  }

  /// The single best next study action, two alternatives and a 2-minute option, each with a plain reason. Built from real state only.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getNextActionsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/next';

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

  /// The single best next study action, two alternatives and a 2-minute option, each with a plain reason. Built from real state only.
  Future<NextActions?> getNextActions() async {
    final response = await getNextActionsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'NextActions',) as NextActions;
    
    }
    return null;
  }

  /// Published odds of the daily surprise bonus (Game Rules & Odds page). Points only.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getSurpriseOddsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/rewards/surprise-odds';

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

  /// Published odds of the daily surprise bonus (Game Rules & Odds page). Points only.
  Future<SurpriseOdds?> getSurpriseOdds() async {
    final response = await getSurpriseOddsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SurpriseOdds',) as SurpriseOdds;
    
    }
    return null;
  }

  /// Milestones reached and surprise bonuses won, oldest first.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listMilestonesWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/milestones';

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

  /// Milestones reached and surprise bonuses won, oldest first.
  Future<MilestoneList?> listMilestones() async {
    final response = await listMilestonesWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'MilestoneList',) as MilestoneList;
    
    }
    return null;
  }
}
