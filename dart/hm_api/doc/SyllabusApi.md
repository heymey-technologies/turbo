# hm_api.api.SyllabusApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**createDeskSubject**](SyllabusApi.md#createdesksubject) | **POST** /v1/desk/syllabus/subjects | Add a subject. Audited.
[**createDeskTopic**](SyllabusApi.md#createdesktopic) | **POST** /v1/desk/syllabus/topics | Add a topic to a subject at a level, tagged to one or more exams. It goes to the end of its level. Audited.
[**draftDeskLesson**](SyllabusApi.md#draftdesklesson) | **POST** /v1/desk/syllabus/topics/{topicId}/lesson-draft | Ask the AI gateway (free models first) for a lesson DRAFT for this topic. Saved as a Studio draft; never shown to learners until a reviewer approves it. Off unless the setting ai.lesson_drafts_enabled is 1. Role CREATOR or ADMIN.
[**getDeskSyllabus**](SyllabusApi.md#getdesksyllabus) | **GET** /v1/desk/syllabus/{examCode} | One exam's syllabus by subject and level, retired topics included.
[**getStudyMap**](SyllabusApi.md#getstudymap) | **GET** /v1/exams/{code}/study-map | 
[**searchGlossary**](SyllabusApi.md#searchglossary) | **GET** /v1/glossary | 
[**updateDeskSubject**](SyllabusApi.md#updatedesksubject) | **PATCH** /v1/desk/syllabus/subjects/{code} | Rename or reorder a subject. Audited.
[**updateDeskTopic**](SyllabusApi.md#updatedesktopic) | **PATCH** /v1/desk/syllabus/topics/{topicId} | Rename, move to another level, reorder, retire or restore a topic, or change its exams. The id never changes. Audited.


# **createDeskSubject**
> DeskSubject createDeskSubject(idempotencyKey, deskSubjectCreate)

Add a subject. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SyllabusApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskSubjectCreate = DeskSubjectCreate(); // DeskSubjectCreate | 

try {
    final result = api_instance.createDeskSubject(idempotencyKey, deskSubjectCreate);
    print(result);
} catch (e) {
    print('Exception when calling SyllabusApi->createDeskSubject: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskSubjectCreate** | [**DeskSubjectCreate**](DeskSubjectCreate.md)|  | [optional] 

### Return type

[**DeskSubject**](DeskSubject.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createDeskTopic**
> DeskSyllabusTopic createDeskTopic(idempotencyKey, deskTopicCreate)

Add a topic to a subject at a level, tagged to one or more exams. It goes to the end of its level. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SyllabusApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskTopicCreate = DeskTopicCreate(); // DeskTopicCreate | 

try {
    final result = api_instance.createDeskTopic(idempotencyKey, deskTopicCreate);
    print(result);
} catch (e) {
    print('Exception when calling SyllabusApi->createDeskTopic: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskTopicCreate** | [**DeskTopicCreate**](DeskTopicCreate.md)|  | [optional] 

### Return type

[**DeskSyllabusTopic**](DeskSyllabusTopic.md)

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

final api_instance = SyllabusApi();
final topicId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.draftDeskLesson(topicId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling SyllabusApi->draftDeskLesson: $e\n');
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

# **getDeskSyllabus**
> DeskSyllabus getDeskSyllabus(examCode)

One exam's syllabus by subject and level, retired topics included.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SyllabusApi();
final examCode = examCode_example; // String | 

try {
    final result = api_instance.getDeskSyllabus(examCode);
    print(result);
} catch (e) {
    print('Exception when calling SyllabusApi->getDeskSyllabus: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **examCode** | **String**|  | 

### Return type

[**DeskSyllabus**](DeskSyllabus.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getStudyMap**
> StudyMap getStudyMap(code)



### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = SyllabusApi();
final code = code_example; // String | 

try {
    final result = api_instance.getStudyMap(code);
    print(result);
} catch (e) {
    print('Exception when calling SyllabusApi->getStudyMap: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **code** | **String**|  | 

### Return type

[**StudyMap**](StudyMap.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **searchGlossary**
> GlossaryList searchGlossary(q)



### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = SyllabusApi();
final q = q_example; // String | 

try {
    final result = api_instance.searchGlossary(q);
    print(result);
} catch (e) {
    print('Exception when calling SyllabusApi->searchGlossary: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **q** | **String**|  | [optional] 

### Return type

[**GlossaryList**](GlossaryList.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateDeskSubject**
> DeskSubject updateDeskSubject(code, idempotencyKey, deskSubjectPatch)

Rename or reorder a subject. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SyllabusApi();
final code = code_example; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskSubjectPatch = DeskSubjectPatch(); // DeskSubjectPatch | 

try {
    final result = api_instance.updateDeskSubject(code, idempotencyKey, deskSubjectPatch);
    print(result);
} catch (e) {
    print('Exception when calling SyllabusApi->updateDeskSubject: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **code** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **deskSubjectPatch** | [**DeskSubjectPatch**](DeskSubjectPatch.md)|  | [optional] 

### Return type

[**DeskSubject**](DeskSubject.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateDeskTopic**
> DeskSyllabusTopic updateDeskTopic(topicId, idempotencyKey, deskTopicPatch)

Rename, move to another level, reorder, retire or restore a topic, or change its exams. The id never changes. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SyllabusApi();
final topicId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskTopicPatch = DeskTopicPatch(); // DeskTopicPatch | 

try {
    final result = api_instance.updateDeskTopic(topicId, idempotencyKey, deskTopicPatch);
    print(result);
} catch (e) {
    print('Exception when calling SyllabusApi->updateDeskTopic: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **topicId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **deskTopicPatch** | [**DeskTopicPatch**](DeskTopicPatch.md)|  | [optional] 

### Return type

[**DeskSyllabusTopic**](DeskSyllabusTopic.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

