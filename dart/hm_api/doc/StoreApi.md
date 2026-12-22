# hm_api.api.StoreApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**buyCosmetic**](StoreApi.md#buycosmetic) | **POST** /v1/cosmetics/{key}/buy | Buy one item with the Points or Sparks its rule asks for. Free, level and trophy items are never bought. Safe to retry.
[**cosmeticArtworkTicket**](StoreApi.md#cosmeticartworkticket) | **POST** /v1/desk/cosmetics/artwork-ticket | A short-lived signed upload for one artwork image on Cloudinary. 503 ARTWORK_UPLOADS_DISABLED when uploads are not set up. Role OPS or ADMIN.
[**deskCosmetics**](StoreApi.md#deskcosmetics) | **GET** /v1/desk/cosmetics | The whole catalogue, hidden items too, filtered and paged. Role OPS or ADMIN.
[**deskSparksLedger**](StoreApi.md#desksparksledger) | **GET** /v1/desk/sparks/ledger | One learner's Sparks ledger by user id or email, for support. Read-only. Every lookup is audited. Role SUPPORT_AGENT, FINANCE or ADMIN.
[**deskSparksOverview**](StoreApi.md#desksparksoverview) | **GET** /v1/desk/sparks/overview | Read-only Sparks totals: sold, spent, reversed, outstanding, and the items bought with Sparks. Role FINANCE or ADMIN.
[**equipCosmetic**](StoreApi.md#equipcosmetic) | **POST** /v1/cosmetics/equip | Put on, or take off, an owned frame, skin, theme or Map skin. Avatars are changed with PATCH /v1/me.
[**listCosmetics**](StoreApi.md#listcosmetics) | **GET** /v1/cosmetics | The cosmetics catalogue with what the learner owns, has on, and can buy, plus their Points and Sparks.
[**saveCosmetic**](StoreApi.md#savecosmetic) | **POST** /v1/desk/cosmetics | Add or edit one item, including its unlock rule, price and artwork. Disable an item with active=false. Role OPS or ADMIN. Audited.


# **buyCosmetic**
> CosmeticBuyResult buyCosmetic(key, idempotencyKey)

Buy one item with the Points or Sparks its rule asks for. Free, level and trophy items are never bought. Safe to retry.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = StoreApi();
final key = key_example; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.buyCosmetic(key, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling StoreApi->buyCosmetic: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **key** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**CosmeticBuyResult**](CosmeticBuyResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **cosmeticArtworkTicket**
> ArtworkTicket cosmeticArtworkTicket(idempotencyKey, artworkTicketBody)

A short-lived signed upload for one artwork image on Cloudinary. 503 ARTWORK_UPLOADS_DISABLED when uploads are not set up. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = StoreApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final artworkTicketBody = ArtworkTicketBody(); // ArtworkTicketBody | 

try {
    final result = api_instance.cosmeticArtworkTicket(idempotencyKey, artworkTicketBody);
    print(result);
} catch (e) {
    print('Exception when calling StoreApi->cosmeticArtworkTicket: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **artworkTicketBody** | [**ArtworkTicketBody**](ArtworkTicketBody.md)|  | [optional] 

### Return type

[**ArtworkTicket**](ArtworkTicket.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deskCosmetics**
> DeskCosmeticPage deskCosmetics(kind, rule, active, q, page, pageSize)

The whole catalogue, hidden items too, filtered and paged. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = StoreApi();
final kind = ; // CosmeticKind | 
final rule = ; // CosmeticUnlockRule | 
final active = active_example; // String | 
final q = q_example; // String | 
final page = 56; // int | 
final pageSize = 56; // int | 

try {
    final result = api_instance.deskCosmetics(kind, rule, active, q, page, pageSize);
    print(result);
} catch (e) {
    print('Exception when calling StoreApi->deskCosmetics: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **kind** | [**CosmeticKind**](.md)|  | [optional] 
 **rule** | [**CosmeticUnlockRule**](.md)|  | [optional] 
 **active** | **String**|  | [optional] 
 **q** | **String**|  | [optional] 
 **page** | **int**|  | [optional] [default to 1]
 **pageSize** | **int**|  | [optional] [default to 25]

### Return type

[**DeskCosmeticPage**](DeskCosmeticPage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deskSparksLedger**
> SparksLedger deskSparksLedger(userId, email, limit)

One learner's Sparks ledger by user id or email, for support. Read-only. Every lookup is audited. Role SUPPORT_AGENT, FINANCE or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = StoreApi();
final userId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final email = email_example; // String | 
final limit = 56; // int | 

try {
    final result = api_instance.deskSparksLedger(userId, email, limit);
    print(result);
} catch (e) {
    print('Exception when calling StoreApi->deskSparksLedger: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **userId** | **String**|  | [optional] 
 **email** | **String**|  | [optional] 
 **limit** | **int**|  | [optional] [default to 50]

### Return type

[**SparksLedger**](SparksLedger.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deskSparksOverview**
> SparksOverview deskSparksOverview()

Read-only Sparks totals: sold, spent, reversed, outstanding, and the items bought with Sparks. Role FINANCE or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = StoreApi();

try {
    final result = api_instance.deskSparksOverview();
    print(result);
} catch (e) {
    print('Exception when calling StoreApi->deskSparksOverview: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**SparksOverview**](SparksOverview.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **equipCosmetic**
> CosmeticEquipResult equipCosmetic(idempotencyKey, cosmeticEquipBody)

Put on, or take off, an owned frame, skin, theme or Map skin. Avatars are changed with PATCH /v1/me.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = StoreApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final cosmeticEquipBody = CosmeticEquipBody(); // CosmeticEquipBody | 

try {
    final result = api_instance.equipCosmetic(idempotencyKey, cosmeticEquipBody);
    print(result);
} catch (e) {
    print('Exception when calling StoreApi->equipCosmetic: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **cosmeticEquipBody** | [**CosmeticEquipBody**](CosmeticEquipBody.md)|  | [optional] 

### Return type

[**CosmeticEquipResult**](CosmeticEquipResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listCosmetics**
> CosmeticCatalogue listCosmetics()

The cosmetics catalogue with what the learner owns, has on, and can buy, plus their Points and Sparks.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = StoreApi();

try {
    final result = api_instance.listCosmetics();
    print(result);
} catch (e) {
    print('Exception when calling StoreApi->listCosmetics: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**CosmeticCatalogue**](CosmeticCatalogue.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **saveCosmetic**
> DeskCosmeticItem saveCosmetic(idempotencyKey, saveCosmeticBody)

Add or edit one item, including its unlock rule, price and artwork. Disable an item with active=false. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = StoreApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final saveCosmeticBody = SaveCosmeticBody(); // SaveCosmeticBody | 

try {
    final result = api_instance.saveCosmetic(idempotencyKey, saveCosmeticBody);
    print(result);
} catch (e) {
    print('Exception when calling StoreApi->saveCosmetic: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **saveCosmeticBody** | [**SaveCosmeticBody**](SaveCosmeticBody.md)|  | [optional] 

### Return type

[**DeskCosmeticItem**](DeskCosmeticItem.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

