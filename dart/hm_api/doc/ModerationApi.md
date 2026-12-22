# hm_api.api.ModerationApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**appealSanction**](ModerationApi.md#appealsanction) | **POST** /v1/me/sanctions/{sanctionId}/appeal | Appeal a warning or limit once. Another moderator decides.
[**bulkDeskFeed**](ModerationApi.md#bulkdeskfeed) | **POST** /v1/desk/feed/bulk | Hide or restore up to 100 posts. Hiding needs a community-guideline reason. Role MODERATOR or ADMIN. Audited.
[**deskCloseRoom**](ModerationApi.md#deskcloseroom) | **POST** /v1/desk/rooms/{roomId}/close | Close a study room from Desk (for example after a report). Audited. Role MODERATOR or ADMIN.
[**hideDeskFeedItem**](ModerationApi.md#hidedeskfeeditem) | **POST** /v1/desk/feed/hide | Hide a post or comment a moderator found. Files a moderation case decided as hide, so learners stop seeing it and the author sees the guideline reason. Audited. Role MODERATOR or ADMIN.
[**moderationAppeals**](ModerationApi.md#moderationappeals) | **GET** /v1/desk/moderation/appeals | Appeals, oldest first. Role MODERATOR or ADMIN.
[**moderationCase**](ModerationApi.md#moderationcase) | **GET** /v1/desk/moderation/cases/{caseId} | One case with reports and the earlier cases of its author. Role MODERATOR or ADMIN.
[**moderationCases**](ModerationApi.md#moderationcases) | **GET** /v1/desk/moderation/cases | Report queue: waiting, auto-flagged or done. Role MODERATOR or ADMIN.
[**moderationDecide**](ModerationApi.md#moderationdecide) | **POST** /v1/desk/moderation/cases/{caseId}/decide | Dismiss, hide, warn, mute, remove from squad or suspend. A Community Guidelines reason is required except to dismiss. Audited. Role MODERATOR or ADMIN.
[**moderationDecideAppeal**](ModerationApi.md#moderationdecideappeal) | **POST** /v1/desk/moderation/appeals/{appealId}/decide | Uphold or overturn (overturn lifts the limit). The moderator who decided the case cannot decide its appeal. Audited. Role MODERATOR or ADMIN.
[**moderationLift**](ModerationApi.md#moderationlift) | **POST** /v1/desk/moderation/sanctions/{sanctionId}/lift | Lift a limit early. Audited. Role MODERATOR or ADMIN.
[**moderationLookup**](ModerationApi.md#moderationlookup) | **POST** /v1/desk/moderation/lookup | Find a user by email for their safety record. Audited. Role MODERATOR or ADMIN.
[**moderationSummary**](ModerationApi.md#moderationsummary) | **GET** /v1/desk/moderation/summary | Moderation counts. Role MODERATOR or ADMIN.
[**moderationUserRecord**](ModerationApi.md#moderationuserrecord) | **GET** /v1/desk/moderation/users/{userId} | Safety record of one user: cases, sanctions and appeals (display name only). Role MODERATOR or ADMIN.
[**mySanctions**](ModerationApi.md#mysanctions) | **GET** /v1/me/sanctions | My warnings and limits, with any appeal.
[**reportRoom**](ModerationApi.md#reportroom) | **POST** /v1/rooms/{roomId}/report | Report a room to moderators and leave it. A room a moderator acts on is hidden and closed to new joins.


# **appealSanction**
> ModAppeal appealSanction(sanctionId, idempotencyKey, appealBody)

Appeal a warning or limit once. Another moderator decides.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ModerationApi();
final sanctionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final appealBody = AppealBody(); // AppealBody | 

try {
    final result = api_instance.appealSanction(sanctionId, idempotencyKey, appealBody);
    print(result);
} catch (e) {
    print('Exception when calling ModerationApi->appealSanction: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **sanctionId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **appealBody** | [**AppealBody**](AppealBody.md)|  | [optional] 

### Return type

[**ModAppeal**](ModAppeal.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **bulkDeskFeed**
> DeskFeedBulkResult bulkDeskFeed(idempotencyKey, deskFeedBulkBody)

Hide or restore up to 100 posts. Hiding needs a community-guideline reason. Role MODERATOR or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ModerationApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskFeedBulkBody = DeskFeedBulkBody(); // DeskFeedBulkBody | 

try {
    final result = api_instance.bulkDeskFeed(idempotencyKey, deskFeedBulkBody);
    print(result);
} catch (e) {
    print('Exception when calling ModerationApi->bulkDeskFeed: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskFeedBulkBody** | [**DeskFeedBulkBody**](DeskFeedBulkBody.md)|  | [optional] 

### Return type

[**DeskFeedBulkResult**](DeskFeedBulkResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deskCloseRoom**
> RoomDone deskCloseRoom(roomId, idempotencyKey)

Close a study room from Desk (for example after a report). Audited. Role MODERATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ModerationApi();
final roomId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.deskCloseRoom(roomId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling ModerationApi->deskCloseRoom: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **roomId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**RoomDone**](RoomDone.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **hideDeskFeedItem**
> DeskFeedHidden hideDeskFeedItem(idempotencyKey, deskFeedHideBody)

Hide a post or comment a moderator found. Files a moderation case decided as hide, so learners stop seeing it and the author sees the guideline reason. Audited. Role MODERATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ModerationApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskFeedHideBody = DeskFeedHideBody(); // DeskFeedHideBody | 

try {
    final result = api_instance.hideDeskFeedItem(idempotencyKey, deskFeedHideBody);
    print(result);
} catch (e) {
    print('Exception when calling ModerationApi->hideDeskFeedItem: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskFeedHideBody** | [**DeskFeedHideBody**](DeskFeedHideBody.md)|  | [optional] 

### Return type

[**DeskFeedHidden**](DeskFeedHidden.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **moderationAppeals**
> ModAppealPage moderationAppeals(status, offset, limit)

Appeals, oldest first. Role MODERATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ModerationApi();
final status = status_example; // String | 
final offset = 56; // int | 
final limit = 56; // int | 

try {
    final result = api_instance.moderationAppeals(status, offset, limit);
    print(result);
} catch (e) {
    print('Exception when calling ModerationApi->moderationAppeals: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **status** | **String**|  | [optional] 
 **offset** | **int**|  | [optional] [default to 0]
 **limit** | **int**|  | [optional] [default to 20]

### Return type

[**ModAppealPage**](ModAppealPage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **moderationCase**
> ModCaseDetail moderationCase(caseId)

One case with reports and the earlier cases of its author. Role MODERATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ModerationApi();
final caseId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.moderationCase(caseId);
    print(result);
} catch (e) {
    print('Exception when calling ModerationApi->moderationCase: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **caseId** | **String**|  | 

### Return type

[**ModCaseDetail**](ModCaseDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **moderationCases**
> ModCasePage moderationCases(tab, scope, offset, limit)

Report queue: waiting, auto-flagged or done. Role MODERATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ModerationApi();
final tab = tab_example; // String | 
final scope = scope_example; // String | 
final offset = 56; // int | 
final limit = 56; // int | 

try {
    final result = api_instance.moderationCases(tab, scope, offset, limit);
    print(result);
} catch (e) {
    print('Exception when calling ModerationApi->moderationCases: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **tab** | **String**|  | [optional] [default to 'waiting']
 **scope** | **String**|  | [optional] [default to 'all']
 **offset** | **int**|  | [optional] [default to 0]
 **limit** | **int**|  | [optional] [default to 20]

### Return type

[**ModCasePage**](ModCasePage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **moderationDecide**
> ModDecided moderationDecide(caseId, idempotencyKey, modDecideBody)

Dismiss, hide, warn, mute, remove from squad or suspend. A Community Guidelines reason is required except to dismiss. Audited. Role MODERATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ModerationApi();
final caseId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final modDecideBody = ModDecideBody(); // ModDecideBody | 

try {
    final result = api_instance.moderationDecide(caseId, idempotencyKey, modDecideBody);
    print(result);
} catch (e) {
    print('Exception when calling ModerationApi->moderationDecide: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **caseId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **modDecideBody** | [**ModDecideBody**](ModDecideBody.md)|  | [optional] 

### Return type

[**ModDecided**](ModDecided.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **moderationDecideAppeal**
> ModAppealDecided moderationDecideAppeal(appealId, idempotencyKey, modAppealDecideBody)

Uphold or overturn (overturn lifts the limit). The moderator who decided the case cannot decide its appeal. Audited. Role MODERATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ModerationApi();
final appealId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final modAppealDecideBody = ModAppealDecideBody(); // ModAppealDecideBody | 

try {
    final result = api_instance.moderationDecideAppeal(appealId, idempotencyKey, modAppealDecideBody);
    print(result);
} catch (e) {
    print('Exception when calling ModerationApi->moderationDecideAppeal: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **appealId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **modAppealDecideBody** | [**ModAppealDecideBody**](ModAppealDecideBody.md)|  | [optional] 

### Return type

[**ModAppealDecided**](ModAppealDecided.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **moderationLift**
> ModLifted moderationLift(sanctionId, idempotencyKey, modLiftBody)

Lift a limit early. Audited. Role MODERATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ModerationApi();
final sanctionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final modLiftBody = ModLiftBody(); // ModLiftBody | 

try {
    final result = api_instance.moderationLift(sanctionId, idempotencyKey, modLiftBody);
    print(result);
} catch (e) {
    print('Exception when calling ModerationApi->moderationLift: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **sanctionId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **modLiftBody** | [**ModLiftBody**](ModLiftBody.md)|  | [optional] 

### Return type

[**ModLifted**](ModLifted.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **moderationLookup**
> ModLookup moderationLookup(idempotencyKey, modLookupBody)

Find a user by email for their safety record. Audited. Role MODERATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ModerationApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final modLookupBody = ModLookupBody(); // ModLookupBody | 

try {
    final result = api_instance.moderationLookup(idempotencyKey, modLookupBody);
    print(result);
} catch (e) {
    print('Exception when calling ModerationApi->moderationLookup: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **modLookupBody** | [**ModLookupBody**](ModLookupBody.md)|  | [optional] 

### Return type

[**ModLookup**](ModLookup.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **moderationSummary**
> ModSummary moderationSummary()

Moderation counts. Role MODERATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ModerationApi();

try {
    final result = api_instance.moderationSummary();
    print(result);
} catch (e) {
    print('Exception when calling ModerationApi->moderationSummary: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**ModSummary**](ModSummary.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **moderationUserRecord**
> ModUserRecord moderationUserRecord(userId)

Safety record of one user: cases, sanctions and appeals (display name only). Role MODERATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ModerationApi();
final userId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.moderationUserRecord(userId);
    print(result);
} catch (e) {
    print('Exception when calling ModerationApi->moderationUserRecord: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **userId** | **String**|  | 

### Return type

[**ModUserRecord**](ModUserRecord.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **mySanctions**
> MySanctions mySanctions()

My warnings and limits, with any appeal.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ModerationApi();

try {
    final result = api_instance.mySanctions();
    print(result);
} catch (e) {
    print('Exception when calling ModerationApi->mySanctions: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**MySanctions**](MySanctions.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **reportRoom**
> RoomDone reportRoom(roomId, idempotencyKey, reportRoomBody)

Report a room to moderators and leave it. A room a moderator acts on is hidden and closed to new joins.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ModerationApi();
final roomId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final reportRoomBody = ReportRoomBody(); // ReportRoomBody | 

try {
    final result = api_instance.reportRoom(roomId, idempotencyKey, reportRoomBody);
    print(result);
} catch (e) {
    print('Exception when calling ModerationApi->reportRoom: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **roomId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **reportRoomBody** | [**ReportRoomBody**](ReportRoomBody.md)|  | [optional] 

### Return type

[**RoomDone**](RoomDone.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

