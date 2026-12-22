# hm_api.api.EngagementApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**checkMilestones**](EngagementApi.md#checkmilestones) | **POST** /v1/me/milestones/check | Call after an activity: records milestones reached by real activity (once each, Points only) and, once per IST day after completed study, rolls the published surprise bonus (adults only). Safe to repeat.
[**getNextActions**](EngagementApi.md#getnextactions) | **GET** /v1/me/next | The single best next study action, two alternatives and a 2-minute option, each with a plain reason. Built from real state only.
[**getSurpriseOdds**](EngagementApi.md#getsurpriseodds) | **GET** /v1/rewards/surprise-odds | Published odds of the daily surprise bonus (Game Rules & Odds page). Points only.
[**listMilestones**](EngagementApi.md#listmilestones) | **GET** /v1/me/milestones | Milestones reached and surprise bonuses won, oldest first.


# **checkMilestones**
> MilestoneCheck checkMilestones(idempotencyKey)

Call after an activity: records milestones reached by real activity (once each, Points only) and, once per IST day after completed study, rolls the published surprise bonus (adults only). Safe to repeat.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = EngagementApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.checkMilestones(idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling EngagementApi->checkMilestones: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 

### Return type

[**MilestoneCheck**](MilestoneCheck.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getNextActions**
> NextActions getNextActions()

The single best next study action, two alternatives and a 2-minute option, each with a plain reason. Built from real state only.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = EngagementApi();

try {
    final result = api_instance.getNextActions();
    print(result);
} catch (e) {
    print('Exception when calling EngagementApi->getNextActions: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**NextActions**](NextActions.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getSurpriseOdds**
> SurpriseOdds getSurpriseOdds()

Published odds of the daily surprise bonus (Game Rules & Odds page). Points only.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = EngagementApi();

try {
    final result = api_instance.getSurpriseOdds();
    print(result);
} catch (e) {
    print('Exception when calling EngagementApi->getSurpriseOdds: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**SurpriseOdds**](SurpriseOdds.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listMilestones**
> MilestoneList listMilestones()

Milestones reached and surprise bonuses won, oldest first.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = EngagementApi();

try {
    final result = api_instance.listMilestones();
    print(result);
} catch (e) {
    print('Exception when calling EngagementApi->listMilestones: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**MilestoneList**](MilestoneList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

