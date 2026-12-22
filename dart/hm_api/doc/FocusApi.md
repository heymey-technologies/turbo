# hm_api.api.FocusApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**addFocusTask**](FocusApi.md#addfocustask) | **POST** /v1/focus/tasks | Add a planner task.
[**currentFocus**](FocusApi.md#currentfocus) | **GET** /v1/focus/current | My running focus session, if any.
[**deleteFocusTask**](FocusApi.md#deletefocustask) | **POST** /v1/focus/tasks/{taskId}/delete | Delete a planner task.
[**distractingApps**](FocusApi.md#distractingapps) | **GET** /v1/focus/distracting-apps | Known distracting Android apps with their category and whether they are blocked by default. Cacheable for an hour.
[**finishFocus**](FocusApi.md#finishfocus) | **POST** /v1/focus/sessions/{sessionId}/finish | Finish a session. Focus time is capped at the real time that passed.
[**focusStats**](FocusApi.md#focusstats) | **GET** /v1/focus/stats | Focus time by subject and day for this day, week or month (India time), breaks, my daily goal and exam countdowns.
[**focusTasks**](FocusApi.md#focustasks) | **GET** /v1/focus/tasks | My planner tasks for a day (today by default).
[**setFocusGoal**](FocusApi.md#setfocusgoal) | **POST** /v1/focus/goal | Set my daily study goal in minutes.
[**startFocus**](FocusApi.md#startfocus) | **POST** /v1/focus/sessions | Start a focus session. The server keeps the start time.
[**updateFocusTask**](FocusApi.md#updatefocustask) | **POST** /v1/focus/tasks/{taskId} | Tick off or rename a planner task.


# **addFocusTask**
> StudyTask addFocusTask(idempotencyKey, addTaskBody)

Add a planner task.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FocusApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final addTaskBody = AddTaskBody(); // AddTaskBody | 

try {
    final result = api_instance.addFocusTask(idempotencyKey, addTaskBody);
    print(result);
} catch (e) {
    print('Exception when calling FocusApi->addFocusTask: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **addTaskBody** | [**AddTaskBody**](AddTaskBody.md)|  | [optional] 

### Return type

[**StudyTask**](StudyTask.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **currentFocus**
> CurrentFocus currentFocus()

My running focus session, if any.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FocusApi();

try {
    final result = api_instance.currentFocus();
    print(result);
} catch (e) {
    print('Exception when calling FocusApi->currentFocus: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**CurrentFocus**](CurrentFocus.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deleteFocusTask**
> Ok deleteFocusTask(taskId, idempotencyKey)

Delete a planner task.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FocusApi();
final taskId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.deleteFocusTask(taskId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling FocusApi->deleteFocusTask: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **taskId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**Ok**](Ok.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **distractingApps**
> DistractingAppList distractingApps()

Known distracting Android apps with their category and whether they are blocked by default. Cacheable for an hour.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FocusApi();

try {
    final result = api_instance.distractingApps();
    print(result);
} catch (e) {
    print('Exception when calling FocusApi->distractingApps: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**DistractingAppList**](DistractingAppList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **finishFocus**
> FocusSession finishFocus(sessionId, idempotencyKey, finishFocusBody)

Finish a session. Focus time is capped at the real time that passed.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FocusApi();
final sessionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final finishFocusBody = FinishFocusBody(); // FinishFocusBody | 

try {
    final result = api_instance.finishFocus(sessionId, idempotencyKey, finishFocusBody);
    print(result);
} catch (e) {
    print('Exception when calling FocusApi->finishFocus: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **sessionId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **finishFocusBody** | [**FinishFocusBody**](FinishFocusBody.md)|  | [optional] 

### Return type

[**FocusSession**](FocusSession.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **focusStats**
> FocusStats focusStats(unit)

Focus time by subject and day for this day, week or month (India time), breaks, my daily goal and exam countdowns.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FocusApi();
final unit = unit_example; // String | 

try {
    final result = api_instance.focusStats(unit);
    print(result);
} catch (e) {
    print('Exception when calling FocusApi->focusStats: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **unit** | **String**|  | [optional] [default to 'week']

### Return type

[**FocusStats**](FocusStats.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **focusTasks**
> TaskList focusTasks(day)

My planner tasks for a day (today by default).

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FocusApi();
final day = 2013-10-20; // DateTime | 

try {
    final result = api_instance.focusTasks(day);
    print(result);
} catch (e) {
    print('Exception when calling FocusApi->focusTasks: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **day** | **DateTime**|  | [optional] 

### Return type

[**TaskList**](TaskList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setFocusGoal**
> FocusGoal setFocusGoal(idempotencyKey, focusGoalBody)

Set my daily study goal in minutes.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FocusApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final focusGoalBody = FocusGoalBody(); // FocusGoalBody | 

try {
    final result = api_instance.setFocusGoal(idempotencyKey, focusGoalBody);
    print(result);
} catch (e) {
    print('Exception when calling FocusApi->setFocusGoal: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **focusGoalBody** | [**FocusGoalBody**](FocusGoalBody.md)|  | [optional] 

### Return type

[**FocusGoal**](FocusGoal.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **startFocus**
> FocusSession startFocus(idempotencyKey, startFocusBody)

Start a focus session. The server keeps the start time.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FocusApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final startFocusBody = StartFocusBody(); // StartFocusBody | 

try {
    final result = api_instance.startFocus(idempotencyKey, startFocusBody);
    print(result);
} catch (e) {
    print('Exception when calling FocusApi->startFocus: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **startFocusBody** | [**StartFocusBody**](StartFocusBody.md)|  | [optional] 

### Return type

[**FocusSession**](FocusSession.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateFocusTask**
> StudyTask updateFocusTask(taskId, idempotencyKey, updateTaskBody)

Tick off or rename a planner task.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FocusApi();
final taskId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final updateTaskBody = UpdateTaskBody(); // UpdateTaskBody | 

try {
    final result = api_instance.updateFocusTask(taskId, idempotencyKey, updateTaskBody);
    print(result);
} catch (e) {
    print('Exception when calling FocusApi->updateFocusTask: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **taskId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **updateTaskBody** | [**UpdateTaskBody**](UpdateTaskBody.md)|  | [optional] 

### Return type

[**StudyTask**](StudyTask.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

