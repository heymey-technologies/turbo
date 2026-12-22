# hm_api.api.EconomyApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**checkIn**](EconomyApi.md#checkin) | **POST** /v1/me/check-in | Daily check-in, once per IST day: small XP + Points. Missing a day resets nothing.
[**getChest**](EconomyApi.md#getchest) | **GET** /v1/me/chest | Today's daily chest: status and the public odds. Points only, never Sparks or money.
[**getMyProgress**](EconomyApi.md#getmyprogress) | **GET** /v1/me/progress | XP and level (from learning only), Points (never bought) and trophies.
[**getWeeklyLeaderboard**](EconomyApi.md#getweeklyleaderboard) | **GET** /v1/leaderboard/weekly | This IST week's XP. Only real users who opted in, by nickname. Guests never appear.
[**listMyTrophies**](EconomyApi.md#listmytrophies) | **GET** /v1/me/trophies | The trophy catalogue with my real progress: locked (hint and progress) and unlocked. Rewards are Points only.
[**markTrophiesSeen**](EconomyApi.md#marktrophiesseen) | **POST** /v1/me/trophies/seen | The app has shown the unlock celebration for everything unlocked so far. Safe to repeat.
[**openChest**](EconomyApi.md#openchest) | **POST** /v1/me/chest/open | Open today's chest once per IST day after a check-in or a study task. The server draws the Points from the published odds. CHEST_LOCKED before that.
[**putLeaderboardOptIn**](EconomyApi.md#putleaderboardoptin) | **PUT** /v1/me/leaderboard-opt-in | Join or leave the weekly leaderboard (off by default). Guests get GUEST_NOT_ALLOWED when joining.


# **checkIn**
> CheckInResult checkIn(idempotencyKey)

Daily check-in, once per IST day: small XP + Points. Missing a day resets nothing.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = EconomyApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.checkIn(idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling EconomyApi->checkIn: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 

### Return type

[**CheckInResult**](CheckInResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getChest**
> ChestState getChest()

Today's daily chest: status and the public odds. Points only, never Sparks or money.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = EconomyApi();

try {
    final result = api_instance.getChest();
    print(result);
} catch (e) {
    print('Exception when calling EconomyApi->getChest: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**ChestState**](ChestState.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getMyProgress**
> MyProgress getMyProgress()

XP and level (from learning only), Points (never bought) and trophies.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = EconomyApi();

try {
    final result = api_instance.getMyProgress();
    print(result);
} catch (e) {
    print('Exception when calling EconomyApi->getMyProgress: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**MyProgress**](MyProgress.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getWeeklyLeaderboard**
> WeeklyLeaderboard getWeeklyLeaderboard()

This IST week's XP. Only real users who opted in, by nickname. Guests never appear.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = EconomyApi();

try {
    final result = api_instance.getWeeklyLeaderboard();
    print(result);
} catch (e) {
    print('Exception when calling EconomyApi->getWeeklyLeaderboard: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**WeeklyLeaderboard**](WeeklyLeaderboard.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listMyTrophies**
> TrophyList listMyTrophies()

The trophy catalogue with my real progress: locked (hint and progress) and unlocked. Rewards are Points only.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = EconomyApi();

try {
    final result = api_instance.listMyTrophies();
    print(result);
} catch (e) {
    print('Exception when calling EconomyApi->listMyTrophies: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**TrophyList**](TrophyList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **markTrophiesSeen**
> TrophiesSeen markTrophiesSeen(idempotencyKey)

The app has shown the unlock celebration for everything unlocked so far. Safe to repeat.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = EconomyApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.markTrophiesSeen(idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling EconomyApi->markTrophiesSeen: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 

### Return type

[**TrophiesSeen**](TrophiesSeen.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **openChest**
> ChestState openChest(idempotencyKey)

Open today's chest once per IST day after a check-in or a study task. The server draws the Points from the published odds. CHEST_LOCKED before that.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = EconomyApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.openChest(idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling EconomyApi->openChest: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 

### Return type

[**ChestState**](ChestState.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **putLeaderboardOptIn**
> LeaderboardOptIn putLeaderboardOptIn(idempotencyKey, leaderboardOptInBody)

Join or leave the weekly leaderboard (off by default). Guests get GUEST_NOT_ALLOWED when joining.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = EconomyApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final leaderboardOptInBody = LeaderboardOptInBody(); // LeaderboardOptInBody | 

try {
    final result = api_instance.putLeaderboardOptIn(idempotencyKey, leaderboardOptInBody);
    print(result);
} catch (e) {
    print('Exception when calling EconomyApi->putLeaderboardOptIn: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **leaderboardOptInBody** | [**LeaderboardOptInBody**](LeaderboardOptInBody.md)|  | [optional] 

### Return type

[**LeaderboardOptIn**](LeaderboardOptIn.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

