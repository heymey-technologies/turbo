//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class AuditApi {
  AuditApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// CSV of audit entries matching the filters (up to 5,000, newest first). Role ADMIN. The export itself is audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] action:
  ///
  /// * [String] actorId:
  ///
  /// * [String] entityType:
  ///
  /// * [String] severity:
  ///
  /// * [String] q:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  Future<Response> exportAuditWithHttpInfo({ String? action, String? actorId, String? entityType, String? severity, String? q, DateTime? from, DateTime? to, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/admin/audit/export';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (action != null) {
      queryParams.addAll(_queryParams('', 'action', action));
    }
    if (actorId != null) {
      queryParams.addAll(_queryParams('', 'actorId', actorId));
    }
    if (entityType != null) {
      queryParams.addAll(_queryParams('', 'entityType', entityType));
    }
    if (severity != null) {
      queryParams.addAll(_queryParams('', 'severity', severity));
    }
    if (q != null) {
      queryParams.addAll(_queryParams('', 'q', q));
    }
    if (from != null) {
      queryParams.addAll(_queryParams('', 'from', from));
    }
    if (to != null) {
      queryParams.addAll(_queryParams('', 'to', to));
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

  /// CSV of audit entries matching the filters (up to 5,000, newest first). Role ADMIN. The export itself is audited.
  ///
  /// Parameters:
  ///
  /// * [String] action:
  ///
  /// * [String] actorId:
  ///
  /// * [String] entityType:
  ///
  /// * [String] severity:
  ///
  /// * [String] q:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  Future<AuditExport?> exportAudit({ String? action, String? actorId, String? entityType, String? severity, String? q, DateTime? from, DateTime? to, }) async {
    final response = await exportAuditWithHttpInfo( action: action, actorId: actorId, entityType: entityType, severity: severity, q: q, from: from, to: to, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'AuditExport',) as AuditExport;
    
    }
    return null;
  }

  /// Audit log, newest first. Read-only. Role ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] action:
  ///
  /// * [String] actorId:
  ///
  /// * [String] target:
  ///
  /// * [String] entityType:
  ///
  /// * [String] severity:
  ///
  /// * [String] q:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  ///
  /// * [String] before:
  ///
  /// * [int] limit:
  Future<Response> searchAuditWithHttpInfo({ String? action, String? actorId, String? target, String? entityType, String? severity, String? q, DateTime? from, DateTime? to, String? before, int? limit, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/admin/audit';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (action != null) {
      queryParams.addAll(_queryParams('', 'action', action));
    }
    if (actorId != null) {
      queryParams.addAll(_queryParams('', 'actorId', actorId));
    }
    if (target != null) {
      queryParams.addAll(_queryParams('', 'target', target));
    }
    if (entityType != null) {
      queryParams.addAll(_queryParams('', 'entityType', entityType));
    }
    if (severity != null) {
      queryParams.addAll(_queryParams('', 'severity', severity));
    }
    if (q != null) {
      queryParams.addAll(_queryParams('', 'q', q));
    }
    if (from != null) {
      queryParams.addAll(_queryParams('', 'from', from));
    }
    if (to != null) {
      queryParams.addAll(_queryParams('', 'to', to));
    }
    if (before != null) {
      queryParams.addAll(_queryParams('', 'before', before));
    }
    if (limit != null) {
      queryParams.addAll(_queryParams('', 'limit', limit));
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

  /// Audit log, newest first. Read-only. Role ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] action:
  ///
  /// * [String] actorId:
  ///
  /// * [String] target:
  ///
  /// * [String] entityType:
  ///
  /// * [String] severity:
  ///
  /// * [String] q:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  ///
  /// * [String] before:
  ///
  /// * [int] limit:
  Future<AuditPage?> searchAudit({ String? action, String? actorId, String? target, String? entityType, String? severity, String? q, DateTime? from, DateTime? to, String? before, int? limit, }) async {
    final response = await searchAuditWithHttpInfo( action: action, actorId: actorId, target: target, entityType: entityType, severity: severity, q: q, from: from, to: to, before: before, limit: limit, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'AuditPage',) as AuditPage;
    
    }
    return null;
  }
}
