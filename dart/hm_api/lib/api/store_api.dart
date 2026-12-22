//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class StoreApi {
  StoreApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Buy one item with the Points or Sparks its rule asks for. Free, level and trophy items are never bought. Safe to retry.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] key (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> buyCosmeticWithHttpInfo(String key, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/cosmetics/{key}/buy'
      .replaceAll('{key}', key);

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

  /// Buy one item with the Points or Sparks its rule asks for. Free, level and trophy items are never bought. Safe to retry.
  ///
  /// Parameters:
  ///
  /// * [String] key (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<CosmeticBuyResult?> buyCosmetic(String key, String idempotencyKey,) async {
    final response = await buyCosmeticWithHttpInfo(key, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CosmeticBuyResult',) as CosmeticBuyResult;
    
    }
    return null;
  }

  /// A short-lived signed upload for one artwork image on Cloudinary. 503 ARTWORK_UPLOADS_DISABLED when uploads are not set up. Role OPS or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ArtworkTicketBody] artworkTicketBody:
  Future<Response> cosmeticArtworkTicketWithHttpInfo(String idempotencyKey, { ArtworkTicketBody? artworkTicketBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/cosmetics/artwork-ticket';

    // ignore: prefer_final_locals
    Object? postBody = artworkTicketBody;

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

  /// A short-lived signed upload for one artwork image on Cloudinary. 503 ARTWORK_UPLOADS_DISABLED when uploads are not set up. Role OPS or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [ArtworkTicketBody] artworkTicketBody:
  Future<ArtworkTicket?> cosmeticArtworkTicket(String idempotencyKey, { ArtworkTicketBody? artworkTicketBody, }) async {
    final response = await cosmeticArtworkTicketWithHttpInfo(idempotencyKey,  artworkTicketBody: artworkTicketBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ArtworkTicket',) as ArtworkTicket;
    
    }
    return null;
  }

  /// The whole catalogue, hidden items too, filtered and paged. Role OPS or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [CosmeticKind] kind:
  ///
  /// * [CosmeticUnlockRule] rule:
  ///
  /// * [String] active:
  ///
  /// * [String] q:
  ///
  /// * [int] page:
  ///
  /// * [int] pageSize:
  Future<Response> deskCosmeticsWithHttpInfo({ CosmeticKind? kind, CosmeticUnlockRule? rule, String? active, String? q, int? page, int? pageSize, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/cosmetics';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (kind != null) {
      queryParams.addAll(_queryParams('', 'kind', kind));
    }
    if (rule != null) {
      queryParams.addAll(_queryParams('', 'rule', rule));
    }
    if (active != null) {
      queryParams.addAll(_queryParams('', 'active', active));
    }
    if (q != null) {
      queryParams.addAll(_queryParams('', 'q', q));
    }
    if (page != null) {
      queryParams.addAll(_queryParams('', 'page', page));
    }
    if (pageSize != null) {
      queryParams.addAll(_queryParams('', 'pageSize', pageSize));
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

  /// The whole catalogue, hidden items too, filtered and paged. Role OPS or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [CosmeticKind] kind:
  ///
  /// * [CosmeticUnlockRule] rule:
  ///
  /// * [String] active:
  ///
  /// * [String] q:
  ///
  /// * [int] page:
  ///
  /// * [int] pageSize:
  Future<DeskCosmeticPage?> deskCosmetics({ CosmeticKind? kind, CosmeticUnlockRule? rule, String? active, String? q, int? page, int? pageSize, }) async {
    final response = await deskCosmeticsWithHttpInfo( kind: kind, rule: rule, active: active, q: q, page: page, pageSize: pageSize, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskCosmeticPage',) as DeskCosmeticPage;
    
    }
    return null;
  }

  /// One learner's Sparks ledger by user id or email, for support. Read-only. Every lookup is audited. Role SUPPORT_AGENT, FINANCE or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] userId:
  ///
  /// * [String] email:
  ///
  /// * [int] limit:
  Future<Response> deskSparksLedgerWithHttpInfo({ String? userId, String? email, int? limit, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/sparks/ledger';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (userId != null) {
      queryParams.addAll(_queryParams('', 'userId', userId));
    }
    if (email != null) {
      queryParams.addAll(_queryParams('', 'email', email));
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

  /// One learner's Sparks ledger by user id or email, for support. Read-only. Every lookup is audited. Role SUPPORT_AGENT, FINANCE or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] userId:
  ///
  /// * [String] email:
  ///
  /// * [int] limit:
  Future<SparksLedger?> deskSparksLedger({ String? userId, String? email, int? limit, }) async {
    final response = await deskSparksLedgerWithHttpInfo( userId: userId, email: email, limit: limit, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SparksLedger',) as SparksLedger;
    
    }
    return null;
  }

  /// Read-only Sparks totals: sold, spent, reversed, outstanding, and the items bought with Sparks. Role FINANCE or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> deskSparksOverviewWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/sparks/overview';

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

  /// Read-only Sparks totals: sold, spent, reversed, outstanding, and the items bought with Sparks. Role FINANCE or ADMIN.
  Future<SparksOverview?> deskSparksOverview() async {
    final response = await deskSparksOverviewWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SparksOverview',) as SparksOverview;
    
    }
    return null;
  }

  /// Put on, or take off, an owned frame, skin, theme or Map skin. Avatars are changed with PATCH /v1/me.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CosmeticEquipBody] cosmeticEquipBody:
  Future<Response> equipCosmeticWithHttpInfo(String idempotencyKey, { CosmeticEquipBody? cosmeticEquipBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/cosmetics/equip';

    // ignore: prefer_final_locals
    Object? postBody = cosmeticEquipBody;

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

  /// Put on, or take off, an owned frame, skin, theme or Map skin. Avatars are changed with PATCH /v1/me.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CosmeticEquipBody] cosmeticEquipBody:
  Future<CosmeticEquipResult?> equipCosmetic(String idempotencyKey, { CosmeticEquipBody? cosmeticEquipBody, }) async {
    final response = await equipCosmeticWithHttpInfo(idempotencyKey,  cosmeticEquipBody: cosmeticEquipBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CosmeticEquipResult',) as CosmeticEquipResult;
    
    }
    return null;
  }

  /// The cosmetics catalogue with what the learner owns, has on, and can buy, plus their Points and Sparks.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listCosmeticsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/cosmetics';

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

  /// The cosmetics catalogue with what the learner owns, has on, and can buy, plus their Points and Sparks.
  Future<CosmeticCatalogue?> listCosmetics() async {
    final response = await listCosmeticsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CosmeticCatalogue',) as CosmeticCatalogue;
    
    }
    return null;
  }

  /// Add or edit one item, including its unlock rule, price and artwork. Disable an item with active=false. Role OPS or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SaveCosmeticBody] saveCosmeticBody:
  Future<Response> saveCosmeticWithHttpInfo(String idempotencyKey, { SaveCosmeticBody? saveCosmeticBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/cosmetics';

    // ignore: prefer_final_locals
    Object? postBody = saveCosmeticBody;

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

  /// Add or edit one item, including its unlock rule, price and artwork. Disable an item with active=false. Role OPS or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SaveCosmeticBody] saveCosmeticBody:
  Future<DeskCosmeticItem?> saveCosmetic(String idempotencyKey, { SaveCosmeticBody? saveCosmeticBody, }) async {
    final response = await saveCosmeticWithHttpInfo(idempotencyKey,  saveCosmeticBody: saveCosmeticBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskCosmeticItem',) as DeskCosmeticItem;
    
    }
    return null;
  }
}
