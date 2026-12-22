# hm_api.api.AiApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**askAiDoubt**](AiApi.md#askaidoubt) | **POST** /v1/ai/doubt | Ask AI for help with one doubt. Free 3 a month, Pro 30 a day, decided on the server. When AI is busy the answer is a written fallback (state fallback) and the doubt is not counted.
[**draftDeskLesson**](AiApi.md#draftdesklesson) | **POST** /v1/desk/syllabus/topics/{topicId}/lesson-draft | Ask the AI gateway (free models first) for a lesson DRAFT for this topic. Saved as a Studio draft; never shown to learners until a reviewer approves it. Off unless the setting ai.lesson_drafts_enabled is 1. Role CREATOR or ADMIN.
[**getAiUsage**](AiApi.md#getaiusage) | **GET** /v1/desk/ai/usage | AI tokens and cost per feature per day, top consumers by pseudonym (only with 5 or more users), spend against the monthly cap, and circuit breaker state. Role FINANCE or ADMIN.


# **askAiDoubt**
> AskDoubtResult askAiDoubt(idempotencyKey, askDoubtBody)

Ask AI for help with one doubt. Free 3 a month, Pro 30 a day, decided on the server. When AI is busy the answer is a written fallback (state fallback) and the doubt is not counted.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = AiApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final askDoubtBody = AskDoubtBody(); // AskDoubtBody | 

try {
    final result = api_instance.askAiDoubt(idempotencyKey, askDoubtBody);
    print(result);
} catch (e) {
    print('Exception when calling AiApi->askAiDoubt: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **askDoubtBody** | [**AskDoubtBody**](AskDoubtBody.md)|  | [optional] 

### Return type

[**AskDoubtResult**](AskDoubtResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **draftDeskLesson**
> DeskLessonDraft draftDeskLesson(topicId, idempotencyKey)

Ask the AI gateway (free models first) for a lesson DRAFT for this topic. Saved as a Studio draft; never shown to learners until a reviewer approves it. Off unless the setting ai.lesson_drafts_enabled is 1. Role CREATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = AiApi();
final topicId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.draftDeskLesson(topicId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling AiApi->draftDeskLesson: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **topicId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**DeskLessonDraft**](DeskLessonDraft.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getAiUsage**
> AiUsageOverview getAiUsage(days)

AI tokens and cost per feature per day, top consumers by pseudonym (only with 5 or more users), spend against the monthly cap, and circuit breaker state. Role FINANCE or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = AiApi();
final days = 56; // int | 

try {
    final result = api_instance.getAiUsage(days);
    print(result);
} catch (e) {
    print('Exception when calling AiApi->getAiUsage: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **days** | **int**|  | [optional] [default to 7]

### Return type

[**AiUsageOverview**](AiUsageOverview.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

