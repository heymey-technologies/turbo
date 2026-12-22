# hm_api.api.GamesApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getDailySpin**](GamesApi.md#getdailyspin) | **GET** /v1/games/daily-spin | The published prize table with exact odds, and whether today's free spin is used.
[**getFlameDash**](GamesApi.md#getflamedash) | **GET** /v1/games/flame-dash | Flame Dash today: rules, what is awarded, whether today's scored run is used, the friends board and the flame trail.
[**getGameRules**](GamesApi.md#getgamerules) | **GET** /v1/games/rules | Game Rules & Odds: the Daily Spin prize table with exact odds, Confidence Duel scoring, limits and sleep hours.
[**setFlameDashBoard**](GamesApi.md#setflamedashboard) | **PUT** /v1/games/flame-dash/board | Opt in or out of the friends-only board. Your score shows only to mates and squad mates who also opted in. There is no public board.
[**spinDailySpin**](GamesApi.md#spindailyspin) | **POST** /v1/games/daily-spin | Today's one free spin (IST day). The server draws with a CSPRNG. A second call the same day returns the same prize.
[**startConfidenceDuel**](GamesApi.md#startconfidenceduel) | **GET** /v1/games/confidence-duel | Start a solo duel against the clock: 5 published practice questions (no answers) and the scoring rules.
[**startFlameDash**](GamesApi.md#startflamedash) | **POST** /v1/games/flame-dash/start | Start today's scored run (the server clock starts) or, after it, a practice run. The course has no answers. A repeat call within the run returns the same run.
[**submitConfidenceDuel**](GamesApi.md#submitconfidenceduel) | **POST** /v1/games/confidence-duel/{duelId}/submit | Submit answers with a confidence (1 to 3) each. The server grades and scores calibration; Points are capped per day.
[**submitFlameDash**](GamesApi.md#submitflamedash) | **POST** /v1/games/flame-dash/submit | Submit the lane choices with timestamps. The server scores them against the stored course and server time. One scored run a day.
[**submitFlameDashPractice**](GamesApi.md#submitflamedashpractice) | **POST** /v1/games/flame-dash/practice | Grade a practice run on the same course. Nothing is recorded and nothing is awarded. Opens after today's scored run.


# **getDailySpin**
> DailySpinState getDailySpin()

The published prize table with exact odds, and whether today's free spin is used.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = GamesApi();

try {
    final result = api_instance.getDailySpin();
    print(result);
} catch (e) {
    print('Exception when calling GamesApi->getDailySpin: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**DailySpinState**](DailySpinState.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getFlameDash**
> FlameDashState getFlameDash(examCode)

Flame Dash today: rules, what is awarded, whether today's scored run is used, the friends board and the flame trail.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = GamesApi();
final examCode = examCode_example; // String | 

try {
    final result = api_instance.getFlameDash(examCode);
    print(result);
} catch (e) {
    print('Exception when calling GamesApi->getFlameDash: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **examCode** | **String**|  | 

### Return type

[**FlameDashState**](FlameDashState.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getGameRules**
> GameRules getGameRules()

Game Rules & Odds: the Daily Spin prize table with exact odds, Confidence Duel scoring, limits and sleep hours.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = GamesApi();

try {
    final result = api_instance.getGameRules();
    print(result);
} catch (e) {
    print('Exception when calling GamesApi->getGameRules: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**GameRules**](GameRules.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setFlameDashBoard**
> FlameDashBoardOptIn setFlameDashBoard(idempotencyKey, flameDashBoardOptInBody)

Opt in or out of the friends-only board. Your score shows only to mates and squad mates who also opted in. There is no public board.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = GamesApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final flameDashBoardOptInBody = FlameDashBoardOptInBody(); // FlameDashBoardOptInBody | 

try {
    final result = api_instance.setFlameDashBoard(idempotencyKey, flameDashBoardOptInBody);
    print(result);
} catch (e) {
    print('Exception when calling GamesApi->setFlameDashBoard: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **flameDashBoardOptInBody** | [**FlameDashBoardOptInBody**](FlameDashBoardOptInBody.md)|  | [optional] 

### Return type

[**FlameDashBoardOptIn**](FlameDashBoardOptIn.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **spinDailySpin**
> DailySpinResult spinDailySpin(idempotencyKey)

Today's one free spin (IST day). The server draws with a CSPRNG. A second call the same day returns the same prize.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = GamesApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.spinDailySpin(idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling GamesApi->spinDailySpin: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 

### Return type

[**DailySpinResult**](DailySpinResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **startConfidenceDuel**
> ConfidenceDuel startConfidenceDuel(examCode)

Start a solo duel against the clock: 5 published practice questions (no answers) and the scoring rules.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = GamesApi();
final examCode = examCode_example; // String | 

try {
    final result = api_instance.startConfidenceDuel(examCode);
    print(result);
} catch (e) {
    print('Exception when calling GamesApi->startConfidenceDuel: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **examCode** | **String**|  | 

### Return type

[**ConfidenceDuel**](ConfidenceDuel.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **startFlameDash**
> FlameDashCourse startFlameDash(idempotencyKey, flameDashStartBody)

Start today's scored run (the server clock starts) or, after it, a practice run. The course has no answers. A repeat call within the run returns the same run.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = GamesApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final flameDashStartBody = FlameDashStartBody(); // FlameDashStartBody | 

try {
    final result = api_instance.startFlameDash(idempotencyKey, flameDashStartBody);
    print(result);
} catch (e) {
    print('Exception when calling GamesApi->startFlameDash: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **flameDashStartBody** | [**FlameDashStartBody**](FlameDashStartBody.md)|  | [optional] 

### Return type

[**FlameDashCourse**](FlameDashCourse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **submitConfidenceDuel**
> DuelResult submitConfidenceDuel(duelId, idempotencyKey, submitDuelBody)

Submit answers with a confidence (1 to 3) each. The server grades and scores calibration; Points are capped per day.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = GamesApi();
final duelId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final submitDuelBody = SubmitDuelBody(); // SubmitDuelBody | 

try {
    final result = api_instance.submitConfidenceDuel(duelId, idempotencyKey, submitDuelBody);
    print(result);
} catch (e) {
    print('Exception when calling GamesApi->submitConfidenceDuel: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **duelId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **submitDuelBody** | [**SubmitDuelBody**](SubmitDuelBody.md)|  | [optional] 

### Return type

[**DuelResult**](DuelResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **submitFlameDash**
> FlameDashResult submitFlameDash(idempotencyKey, flameDashSubmitBody)

Submit the lane choices with timestamps. The server scores them against the stored course and server time. One scored run a day.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = GamesApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final flameDashSubmitBody = FlameDashSubmitBody(); // FlameDashSubmitBody | 

try {
    final result = api_instance.submitFlameDash(idempotencyKey, flameDashSubmitBody);
    print(result);
} catch (e) {
    print('Exception when calling GamesApi->submitFlameDash: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **flameDashSubmitBody** | [**FlameDashSubmitBody**](FlameDashSubmitBody.md)|  | [optional] 

### Return type

[**FlameDashResult**](FlameDashResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **submitFlameDashPractice**
> FlameDashResult submitFlameDashPractice(idempotencyKey, flameDashSubmitBody)

Grade a practice run on the same course. Nothing is recorded and nothing is awarded. Opens after today's scored run.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = GamesApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final flameDashSubmitBody = FlameDashSubmitBody(); // FlameDashSubmitBody | 

try {
    final result = api_instance.submitFlameDashPractice(idempotencyKey, flameDashSubmitBody);
    print(result);
} catch (e) {
    print('Exception when calling GamesApi->submitFlameDashPractice: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **flameDashSubmitBody** | [**FlameDashSubmitBody**](FlameDashSubmitBody.md)|  | [optional] 

### Return type

[**FlameDashResult**](FlameDashResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

