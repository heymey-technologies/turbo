# hm_api.api.ExamsApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**approveExamChange**](ExamsApi.md#approveexamchange) | **POST** /v1/desk/exam-changes/{changeId}/approve | Human-approved: publishes an Exam Alert (exams.notification_published) to followers. Audited.
[**checkEligibility**](ExamsApi.md#checkeligibility) | **POST** /v1/eligibility/check | Eligibility Checker. A pure computation: nothing is stored. Under 18 returns UNDER_18.
[**createCurrentAffairs**](ExamsApi.md#createcurrentaffairs) | **POST** /v1/desk/current-affairs | Write a card. It is saved as a draft. The source must be an https page on an official site. Roles CREATOR, REVIEWER, ADMIN. Audited.
[**editCurrentAffairs**](ExamsApi.md#editcurrentaffairs) | **PATCH** /v1/desk/current-affairs/{cardId} | Replace the text of a draft or withdrawn card, which makes it a draft again. A published card must be withdrawn first. Content editors edit their own. Audited.
[**getExam**](ExamsApi.md#getexam) | **GET** /v1/exams/{code} | 
[**getExamStructure**](ExamsApi.md#getexamstructure) | **GET** /v1/exams/{code}/structure | Stages, papers and marking schemes (exam-agnostic, ADR-0013). Unverified schemes say so.
[**getMyExams**](ExamsApi.md#getmyexams) | **GET** /v1/me/exams | 
[**listCurrentAffairs**](ExamsApi.md#listcurrentaffairs) | **GET** /v1/me/current-affairs | Published cards from the last 60 days for the exams I follow and for every exam, newest event first. A change in Desk can take 5 minutes to show.
[**listDeskCurrentAffairs**](ExamsApi.md#listdeskcurrentaffairs) | **GET** /v1/desk/current-affairs | Cards of every status. Content editors see their own. Roles CREATOR, REVIEWER, ADMIN.
[**listDeskTracks**](ExamsApi.md#listdesktracks) | **GET** /v1/desk/tracks | Desk Tracks (plan v2): every exam in the catalogue with its review state. Role OPS or ADMIN.
[**listExamChanges**](ExamsApi.md#listexamchanges) | **GET** /v1/desk/exam-changes | Ops queue of official-site changes waiting for a human check. Role OPS or ADMIN (checked in the handler).
[**listExams**](ExamsApi.md#listexams) | **GET** /v1/exams | 
[**listMyExamAlerts**](ExamsApi.md#listmyexamalerts) | **GET** /v1/me/exam-alerts | Human-checked Exam Alerts for the exams I follow, newest first.
[**publishCurrentAffairs**](ExamsApi.md#publishcurrentaffairs) | **POST** /v1/desk/current-affairs/{cardId}/publish | Show the card to learners. Refused if the card changed after the reviewer read it. Role REVIEWER or ADMIN. Audited.
[**putMyExams**](ExamsApi.md#putmyexams) | **PUT** /v1/me/exams | 
[**receiveSiteChange**](ExamsApi.md#receivesitechange) | **POST** /v1/webhooks/changedetection | changedetection.io site-change webhook. Stores a pending change; NOTHING is sent to users (§17.5).
[**rejectExamChange**](ExamsApi.md#rejectexamchange) | **POST** /v1/desk/exam-changes/{changeId}/reject | 
[**updateDeskTrack**](ExamsApi.md#updatedesktrack) | **PATCH** /v1/desk/tracks/{code} | Publish or hide an exam, mark it verified, set its pattern and notification link. Audited.
[**withdrawCurrentAffairs**](ExamsApi.md#withdrawcurrentaffairs) | **POST** /v1/desk/current-affairs/{cardId}/withdraw | Stop showing a published card. Role REVIEWER or ADMIN. Audited.


# **approveExamChange**
> ExamChange approveExamChange(changeId, idempotencyKey, approveExamChangeBody)

Human-approved: publishes an Exam Alert (exams.notification_published) to followers. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ExamsApi();
final changeId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final approveExamChangeBody = ApproveExamChangeBody(); // ApproveExamChangeBody | 

try {
    final result = api_instance.approveExamChange(changeId, idempotencyKey, approveExamChangeBody);
    print(result);
} catch (e) {
    print('Exception when calling ExamsApi->approveExamChange: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **changeId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **approveExamChangeBody** | [**ApproveExamChangeBody**](ApproveExamChangeBody.md)|  | [optional] 

### Return type

[**ExamChange**](ExamChange.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **checkEligibility**
> EligibilityResult checkEligibility(eligibilityCheckBody)

Eligibility Checker. A pure computation: nothing is stored. Under 18 returns UNDER_18.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = ExamsApi();
final eligibilityCheckBody = EligibilityCheckBody(); // EligibilityCheckBody | 

try {
    final result = api_instance.checkEligibility(eligibilityCheckBody);
    print(result);
} catch (e) {
    print('Exception when calling ExamsApi->checkEligibility: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **eligibilityCheckBody** | [**EligibilityCheckBody**](EligibilityCheckBody.md)|  | [optional] 

### Return type

[**EligibilityResult**](EligibilityResult.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createCurrentAffairs**
> DeskCurrentAffairsCard createCurrentAffairs(idempotencyKey, saveCurrentAffairsBody)

Write a card. It is saved as a draft. The source must be an https page on an official site. Roles CREATOR, REVIEWER, ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ExamsApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final saveCurrentAffairsBody = SaveCurrentAffairsBody(); // SaveCurrentAffairsBody | 

try {
    final result = api_instance.createCurrentAffairs(idempotencyKey, saveCurrentAffairsBody);
    print(result);
} catch (e) {
    print('Exception when calling ExamsApi->createCurrentAffairs: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **saveCurrentAffairsBody** | [**SaveCurrentAffairsBody**](SaveCurrentAffairsBody.md)|  | [optional] 

### Return type

[**DeskCurrentAffairsCard**](DeskCurrentAffairsCard.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **editCurrentAffairs**
> DeskCurrentAffairsCard editCurrentAffairs(cardId, idempotencyKey, saveCurrentAffairsBody)

Replace the text of a draft or withdrawn card, which makes it a draft again. A published card must be withdrawn first. Content editors edit their own. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ExamsApi();
final cardId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final saveCurrentAffairsBody = SaveCurrentAffairsBody(); // SaveCurrentAffairsBody | 

try {
    final result = api_instance.editCurrentAffairs(cardId, idempotencyKey, saveCurrentAffairsBody);
    print(result);
} catch (e) {
    print('Exception when calling ExamsApi->editCurrentAffairs: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **cardId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **saveCurrentAffairsBody** | [**SaveCurrentAffairsBody**](SaveCurrentAffairsBody.md)|  | [optional] 

### Return type

[**DeskCurrentAffairsCard**](DeskCurrentAffairsCard.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getExam**
> ExamDetail getExam(code)



### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = ExamsApi();
final code = code_example; // String | 

try {
    final result = api_instance.getExam(code);
    print(result);
} catch (e) {
    print('Exception when calling ExamsApi->getExam: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **code** | **String**|  | 

### Return type

[**ExamDetail**](ExamDetail.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getExamStructure**
> ExamStructure getExamStructure(code)

Stages, papers and marking schemes (exam-agnostic, ADR-0013). Unverified schemes say so.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = ExamsApi();
final code = code_example; // String | 

try {
    final result = api_instance.getExamStructure(code);
    print(result);
} catch (e) {
    print('Exception when calling ExamsApi->getExamStructure: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **code** | **String**|  | 

### Return type

[**ExamStructure**](ExamStructure.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getMyExams**
> UserExams getMyExams()



### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ExamsApi();

try {
    final result = api_instance.getMyExams();
    print(result);
} catch (e) {
    print('Exception when calling ExamsApi->getMyExams: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**UserExams**](UserExams.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listCurrentAffairs**
> CurrentAffairsPage listCurrentAffairs(category, cursor, limit)

Published cards from the last 60 days for the exams I follow and for every exam, newest event first. A change in Desk can take 5 minutes to show.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ExamsApi();
final category = ; // CurrentAffairsCategory | 
final cursor = cursor_example; // String | 
final limit = 56; // int | 

try {
    final result = api_instance.listCurrentAffairs(category, cursor, limit);
    print(result);
} catch (e) {
    print('Exception when calling ExamsApi->listCurrentAffairs: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **category** | [**CurrentAffairsCategory**](.md)|  | [optional] 
 **cursor** | **String**|  | [optional] 
 **limit** | **int**|  | [optional] [default to 20]

### Return type

[**CurrentAffairsPage**](CurrentAffairsPage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDeskCurrentAffairs**
> DeskCurrentAffairsPage listDeskCurrentAffairs(status, cursor, limit)

Cards of every status. Content editors see their own. Roles CREATOR, REVIEWER, ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ExamsApi();
final status = ; // CurrentAffairsStatus | 
final cursor = cursor_example; // String | 
final limit = 56; // int | 

try {
    final result = api_instance.listDeskCurrentAffairs(status, cursor, limit);
    print(result);
} catch (e) {
    print('Exception when calling ExamsApi->listDeskCurrentAffairs: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **status** | [**CurrentAffairsStatus**](.md)|  | [optional] 
 **cursor** | **String**|  | [optional] 
 **limit** | **int**|  | [optional] [default to 20]

### Return type

[**DeskCurrentAffairsPage**](DeskCurrentAffairsPage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDeskTracks**
> DeskTrackList listDeskTracks()

Desk Tracks (plan v2): every exam in the catalogue with its review state. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ExamsApi();

try {
    final result = api_instance.listDeskTracks();
    print(result);
} catch (e) {
    print('Exception when calling ExamsApi->listDeskTracks: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**DeskTrackList**](DeskTrackList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listExamChanges**
> ExamChangePage listExamChanges(status, cursor, limit)

Ops queue of official-site changes waiting for a human check. Role OPS or ADMIN (checked in the handler).

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ExamsApi();
final status = ; // ExamChangeStatus | 
final cursor = cursor_example; // String | 
final limit = 56; // int | 

try {
    final result = api_instance.listExamChanges(status, cursor, limit);
    print(result);
} catch (e) {
    print('Exception when calling ExamsApi->listExamChanges: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **status** | [**ExamChangeStatus**](.md)|  | [optional] 
 **cursor** | **String**|  | [optional] 
 **limit** | **int**|  | [optional] [default to 20]

### Return type

[**ExamChangePage**](ExamChangePage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listExams**
> ExamList listExams()



### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = ExamsApi();

try {
    final result = api_instance.listExams();
    print(result);
} catch (e) {
    print('Exception when calling ExamsApi->listExams: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**ExamList**](ExamList.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listMyExamAlerts**
> ExamAlertPage listMyExamAlerts(cursor, limit)

Human-checked Exam Alerts for the exams I follow, newest first.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ExamsApi();
final cursor = cursor_example; // String | 
final limit = 56; // int | 

try {
    final result = api_instance.listMyExamAlerts(cursor, limit);
    print(result);
} catch (e) {
    print('Exception when calling ExamsApi->listMyExamAlerts: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **cursor** | **String**|  | [optional] 
 **limit** | **int**|  | [optional] [default to 20]

### Return type

[**ExamAlertPage**](ExamAlertPage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **publishCurrentAffairs**
> DeskCurrentAffairsCard publishCurrentAffairs(cardId, idempotencyKey, publishCurrentAffairsBody)

Show the card to learners. Refused if the card changed after the reviewer read it. Role REVIEWER or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ExamsApi();
final cardId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final publishCurrentAffairsBody = PublishCurrentAffairsBody(); // PublishCurrentAffairsBody | 

try {
    final result = api_instance.publishCurrentAffairs(cardId, idempotencyKey, publishCurrentAffairsBody);
    print(result);
} catch (e) {
    print('Exception when calling ExamsApi->publishCurrentAffairs: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **cardId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **publishCurrentAffairsBody** | [**PublishCurrentAffairsBody**](PublishCurrentAffairsBody.md)|  | [optional] 

### Return type

[**DeskCurrentAffairsCard**](DeskCurrentAffairsCard.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **putMyExams**
> UserExams putMyExams(idempotencyKey, userExamsBody)



### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ExamsApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final userExamsBody = UserExamsBody(); // UserExamsBody | 

try {
    final result = api_instance.putMyExams(idempotencyKey, userExamsBody);
    print(result);
} catch (e) {
    print('Exception when calling ExamsApi->putMyExams: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **userExamsBody** | [**UserExamsBody**](UserExamsBody.md)|  | [optional] 

### Return type

[**UserExams**](UserExams.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **receiveSiteChange**
> SiteChangeAck receiveSiteChange(xHeymeyWebhookSecret, siteChangeWebhookBody)

changedetection.io site-change webhook. Stores a pending change; NOTHING is sent to users (§17.5).

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = ExamsApi();
final xHeymeyWebhookSecret = xHeymeyWebhookSecret_example; // String | 
final siteChangeWebhookBody = SiteChangeWebhookBody(); // SiteChangeWebhookBody | 

try {
    final result = api_instance.receiveSiteChange(xHeymeyWebhookSecret, siteChangeWebhookBody);
    print(result);
} catch (e) {
    print('Exception when calling ExamsApi->receiveSiteChange: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **xHeymeyWebhookSecret** | **String**|  | 
 **siteChangeWebhookBody** | [**SiteChangeWebhookBody**](SiteChangeWebhookBody.md)|  | [optional] 

### Return type

[**SiteChangeAck**](SiteChangeAck.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **rejectExamChange**
> ExamChange rejectExamChange(changeId, idempotencyKey, rejectExamChangeBody)



### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ExamsApi();
final changeId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final rejectExamChangeBody = RejectExamChangeBody(); // RejectExamChangeBody | 

try {
    final result = api_instance.rejectExamChange(changeId, idempotencyKey, rejectExamChangeBody);
    print(result);
} catch (e) {
    print('Exception when calling ExamsApi->rejectExamChange: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **changeId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **rejectExamChangeBody** | [**RejectExamChangeBody**](RejectExamChangeBody.md)|  | [optional] 

### Return type

[**ExamChange**](ExamChange.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateDeskTrack**
> DeskTrack updateDeskTrack(code, idempotencyKey, deskTrackPatch)

Publish or hide an exam, mark it verified, set its pattern and notification link. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ExamsApi();
final code = code_example; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskTrackPatch = DeskTrackPatch(); // DeskTrackPatch | 

try {
    final result = api_instance.updateDeskTrack(code, idempotencyKey, deskTrackPatch);
    print(result);
} catch (e) {
    print('Exception when calling ExamsApi->updateDeskTrack: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **code** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **deskTrackPatch** | [**DeskTrackPatch**](DeskTrackPatch.md)|  | [optional] 

### Return type

[**DeskTrack**](DeskTrack.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **withdrawCurrentAffairs**
> DeskCurrentAffairsCard withdrawCurrentAffairs(cardId, idempotencyKey)

Stop showing a published card. Role REVIEWER or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ExamsApi();
final cardId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.withdrawCurrentAffairs(cardId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling ExamsApi->withdrawCurrentAffairs: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **cardId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**DeskCurrentAffairsCard**](DeskCurrentAffairsCard.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

