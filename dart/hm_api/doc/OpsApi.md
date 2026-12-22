# hm_api.api.OpsApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**alertDrafts**](OpsApi.md#alertdrafts) | **GET** /v1/desk/ops/alert-drafts | Exam Alert drafts. Role OPS or ADMIN.
[**approveAlertDraft**](OpsApi.md#approvealertdraft) | **POST** /v1/desk/ops/alert-drafts/{draftId}/approve | Publish a draft to everyone following the exam. The author cannot approve. Role OPS or ADMIN. Audited.
[**createAlertDraft**](OpsApi.md#createalertdraft) | **POST** /v1/desk/ops/alert-drafts | Write an Exam Alert. It must link an official page. A second person publishes it. Role OPS or ADMIN. Audited.
[**deskBuildMocks**](OpsApi.md#deskbuildmocks) | **POST** /v1/desk/ops/mocks/build | Build or top up auto mocks from published questions, for one exam or all. done=false means call again. Role OPS or ADMIN. Audited.
[**deskContentCoverage**](OpsApi.md#deskcontentcoverage) | **GET** /v1/desk/ops/content-coverage | Per exam: topics, topics with lessons, topics with three or more published questions, official paper drafts (pending, auto-checked, approved) and published previous-year questions, sorted by the largest gap. Role OPS or ADMIN.
[**deskContentPublish**](OpsApi.md#deskcontentpublish) | **POST** /v1/desk/ops/content-publish | Publish, for one exam and in chunks, official-syllabus topics held for review (OPS or ADMIN), or lessons and practice questions waiting in review (ADMIN only). Questions stay labelled \"Practice set, not official\". The changed ids go to the Automation log, which can undo them. Audited.
[**deskDistractingApps**](OpsApi.md#deskdistractingapps) | **GET** /v1/desk/ops/distracting-apps | Every entry of the distracting apps list, hidden ones too. Role OPS or ADMIN.
[**deskMockCoverage**](OpsApi.md#deskmockcoverage) | **GET** /v1/desk/ops/mocks | Per published exam: the paper pattern against the published question pool, live mocks and what is missing. Role OPS or ADMIN.
[**discardAlertDraft**](OpsApi.md#discardalertdraft) | **POST** /v1/desk/ops/alert-drafts/{draftId}/discard | Discard a draft. Role OPS or ADMIN. Audited.
[**listDeskChanges**](OpsApi.md#listdeskchanges) | **GET** /v1/desk/ops/changes | Who changed a flag, switch or setting, when, and from what to what (from the audit log). Role OPS or ADMIN.
[**listFlags**](OpsApi.md#listflags) | **GET** /v1/desk/ops/flags | Feature flags and emergency switches. Money flags are shown locked. Role OPS or ADMIN.
[**listSettings**](OpsApi.md#listsettings) | **GET** /v1/desk/ops/settings | Runtime settings (referral rewards, check-in reward, feed limits, price note) with defaults and ranges. Role OPS or ADMIN.
[**opsSummary**](OpsApi.md#opssummary) | **GET** /v1/desk/ops/summary | Ops home: exam changes waiting, alert drafts waiting, alerts sent this week, flags on, watched official pages. Role OPS or ADMIN.
[**removeDistractingApp**](OpsApi.md#removedistractingapp) | **POST** /v1/desk/ops/distracting-apps/remove | Remove one entry. Role OPS or ADMIN. Audited.
[**runJob**](OpsApi.md#runjob) | **POST** /v1/internal/jobs/{name} | Runs one bounded chunk of a scheduled job (sunday-reports, cleanup, referral-qualify). done=false means call again. Audited.
[**saveDistractingApp**](OpsApi.md#savedistractingapp) | **POST** /v1/desk/ops/distracting-apps | Add or edit one entry. Essential apps (phone, messages, maps, banking, HeyMey) are refused. Role OPS or ADMIN. Audited.
[**sentAlerts**](OpsApi.md#sentalerts) | **GET** /v1/desk/ops/alerts | Exam Alerts already sent, newest first. Role OPS or ADMIN.
[**setFlag**](OpsApi.md#setflag) | **POST** /v1/desk/ops/flags | Turn a flag on or off. Money flags are refused. Role ADMIN. Audited.
[**setSetting**](OpsApi.md#setsetting) | **POST** /v1/desk/ops/settings | Change one setting inside its range. Unknown keys are refused. Role ADMIN. Audited with before and after.
[**setSwitch**](OpsApi.md#setswitch) | **POST** /v1/desk/ops/switches | Turn an emergency switch on (reason required) or off. Role OPS or ADMIN. Audited.


# **alertDrafts**
> AlertDrafts alertDrafts(status)

Exam Alert drafts. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = OpsApi();
final status = status_example; // String | 

try {
    final result = api_instance.alertDrafts(status);
    print(result);
} catch (e) {
    print('Exception when calling OpsApi->alertDrafts: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **status** | **String**|  | [optional] [default to 'waiting']

### Return type

[**AlertDrafts**](AlertDrafts.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **approveAlertDraft**
> AlertDraftDecided approveAlertDraft(draftId, idempotencyKey)

Publish a draft to everyone following the exam. The author cannot approve. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = OpsApi();
final draftId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.approveAlertDraft(draftId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling OpsApi->approveAlertDraft: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **draftId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**AlertDraftDecided**](AlertDraftDecided.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createAlertDraft**
> AlertDraft createAlertDraft(idempotencyKey, alertDraftBody)

Write an Exam Alert. It must link an official page. A second person publishes it. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = OpsApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final alertDraftBody = AlertDraftBody(); // AlertDraftBody | 

try {
    final result = api_instance.createAlertDraft(idempotencyKey, alertDraftBody);
    print(result);
} catch (e) {
    print('Exception when calling OpsApi->createAlertDraft: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **alertDraftBody** | [**AlertDraftBody**](AlertDraftBody.md)|  | [optional] 

### Return type

[**AlertDraft**](AlertDraft.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deskBuildMocks**
> BuildMocksResult deskBuildMocks(idempotencyKey, buildMocksBody)

Build or top up auto mocks from published questions, for one exam or all. done=false means call again. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = OpsApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final buildMocksBody = BuildMocksBody(); // BuildMocksBody | 

try {
    final result = api_instance.deskBuildMocks(idempotencyKey, buildMocksBody);
    print(result);
} catch (e) {
    print('Exception when calling OpsApi->deskBuildMocks: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **buildMocksBody** | [**BuildMocksBody**](BuildMocksBody.md)|  | [optional] 

### Return type

[**BuildMocksResult**](BuildMocksResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deskContentCoverage**
> ContentCoverage deskContentCoverage()

Per exam: topics, topics with lessons, topics with three or more published questions, official paper drafts (pending, auto-checked, approved) and published previous-year questions, sorted by the largest gap. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = OpsApi();

try {
    final result = api_instance.deskContentCoverage();
    print(result);
} catch (e) {
    print('Exception when calling OpsApi->deskContentCoverage: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**ContentCoverage**](ContentCoverage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deskContentPublish**
> ContentPublishResult deskContentPublish(idempotencyKey, contentPublishBody)

Publish, for one exam and in chunks, official-syllabus topics held for review (OPS or ADMIN), or lessons and practice questions waiting in review (ADMIN only). Questions stay labelled \"Practice set, not official\". The changed ids go to the Automation log, which can undo them. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = OpsApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final contentPublishBody = ContentPublishBody(); // ContentPublishBody | 

try {
    final result = api_instance.deskContentPublish(idempotencyKey, contentPublishBody);
    print(result);
} catch (e) {
    print('Exception when calling OpsApi->deskContentPublish: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **contentPublishBody** | [**ContentPublishBody**](ContentPublishBody.md)|  | [optional] 

### Return type

[**ContentPublishResult**](ContentPublishResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deskDistractingApps**
> DeskDistractingAppList deskDistractingApps()

Every entry of the distracting apps list, hidden ones too. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = OpsApi();

try {
    final result = api_instance.deskDistractingApps();
    print(result);
} catch (e) {
    print('Exception when calling OpsApi->deskDistractingApps: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**DeskDistractingAppList**](DeskDistractingAppList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deskMockCoverage**
> MockCoverage deskMockCoverage()

Per published exam: the paper pattern against the published question pool, live mocks and what is missing. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = OpsApi();

try {
    final result = api_instance.deskMockCoverage();
    print(result);
} catch (e) {
    print('Exception when calling OpsApi->deskMockCoverage: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**MockCoverage**](MockCoverage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **discardAlertDraft**
> AlertDraftDecided discardAlertDraft(draftId, idempotencyKey)

Discard a draft. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = OpsApi();
final draftId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.discardAlertDraft(draftId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling OpsApi->discardAlertDraft: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **draftId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**AlertDraftDecided**](AlertDraftDecided.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDeskChanges**
> DeskChanges listDeskChanges(kind, key, limit)

Who changed a flag, switch or setting, when, and from what to what (from the audit log). Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = OpsApi();
final kind = kind_example; // String | 
final key = key_example; // String | 
final limit = 56; // int | 

try {
    final result = api_instance.listDeskChanges(kind, key, limit);
    print(result);
} catch (e) {
    print('Exception when calling OpsApi->listDeskChanges: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **kind** | **String**|  | 
 **key** | **String**|  | 
 **limit** | **int**|  | [optional] [default to 10]

### Return type

[**DeskChanges**](DeskChanges.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listFlags**
> FlagsView listFlags()

Feature flags and emergency switches. Money flags are shown locked. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = OpsApi();

try {
    final result = api_instance.listFlags();
    print(result);
} catch (e) {
    print('Exception when calling OpsApi->listFlags: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**FlagsView**](FlagsView.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listSettings**
> SettingsList listSettings()

Runtime settings (referral rewards, check-in reward, feed limits, price note) with defaults and ranges. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = OpsApi();

try {
    final result = api_instance.listSettings();
    print(result);
} catch (e) {
    print('Exception when calling OpsApi->listSettings: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**SettingsList**](SettingsList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **opsSummary**
> OpsSummary opsSummary()

Ops home: exam changes waiting, alert drafts waiting, alerts sent this week, flags on, watched official pages. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = OpsApi();

try {
    final result = api_instance.opsSummary();
    print(result);
} catch (e) {
    print('Exception when calling OpsApi->opsSummary: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**OpsSummary**](OpsSummary.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **removeDistractingApp**
> DistractingAppRemoved removeDistractingApp(idempotencyKey, removeDistractingAppBody)

Remove one entry. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = OpsApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final removeDistractingAppBody = RemoveDistractingAppBody(); // RemoveDistractingAppBody | 

try {
    final result = api_instance.removeDistractingApp(idempotencyKey, removeDistractingAppBody);
    print(result);
} catch (e) {
    print('Exception when calling OpsApi->removeDistractingApp: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **removeDistractingAppBody** | [**RemoveDistractingAppBody**](RemoveDistractingAppBody.md)|  | [optional] 

### Return type

[**DistractingAppRemoved**](DistractingAppRemoved.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **runJob**
> JobResult runJob(name, xHeymeyJobsSecret)

Runs one bounded chunk of a scheduled job (sunday-reports, cleanup, referral-qualify). done=false means call again. Audited.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = OpsApi();
final name = name_example; // String | 
final xHeymeyJobsSecret = xHeymeyJobsSecret_example; // String | 

try {
    final result = api_instance.runJob(name, xHeymeyJobsSecret);
    print(result);
} catch (e) {
    print('Exception when calling OpsApi->runJob: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **name** | **String**|  | 
 **xHeymeyJobsSecret** | **String**|  | 

### Return type

[**JobResult**](JobResult.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **saveDistractingApp**
> DeskDistractingApp saveDistractingApp(idempotencyKey, saveDistractingAppBody)

Add or edit one entry. Essential apps (phone, messages, maps, banking, HeyMey) are refused. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = OpsApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final saveDistractingAppBody = SaveDistractingAppBody(); // SaveDistractingAppBody | 

try {
    final result = api_instance.saveDistractingApp(idempotencyKey, saveDistractingAppBody);
    print(result);
} catch (e) {
    print('Exception when calling OpsApi->saveDistractingApp: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **saveDistractingAppBody** | [**SaveDistractingAppBody**](SaveDistractingAppBody.md)|  | [optional] 

### Return type

[**DeskDistractingApp**](DeskDistractingApp.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **sentAlerts**
> SentAlerts sentAlerts(before)

Exam Alerts already sent, newest first. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = OpsApi();
final before = 2013-10-20T19:20:30+01:00; // DateTime | 

try {
    final result = api_instance.sentAlerts(before);
    print(result);
} catch (e) {
    print('Exception when calling OpsApi->sentAlerts: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **before** | **DateTime**|  | [optional] 

### Return type

[**SentAlerts**](SentAlerts.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setFlag**
> FlagSet setFlag(idempotencyKey, setFlagBody)

Turn a flag on or off. Money flags are refused. Role ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = OpsApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final setFlagBody = SetFlagBody(); // SetFlagBody | 

try {
    final result = api_instance.setFlag(idempotencyKey, setFlagBody);
    print(result);
} catch (e) {
    print('Exception when calling OpsApi->setFlag: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **setFlagBody** | [**SetFlagBody**](SetFlagBody.md)|  | [optional] 

### Return type

[**FlagSet**](FlagSet.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setSetting**
> SettingSet setSetting(idempotencyKey, setSettingBody)

Change one setting inside its range. Unknown keys are refused. Role ADMIN. Audited with before and after.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = OpsApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final setSettingBody = SetSettingBody(); // SetSettingBody | 

try {
    final result = api_instance.setSetting(idempotencyKey, setSettingBody);
    print(result);
} catch (e) {
    print('Exception when calling OpsApi->setSetting: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **setSettingBody** | [**SetSettingBody**](SetSettingBody.md)|  | [optional] 

### Return type

[**SettingSet**](SettingSet.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setSwitch**
> SwitchSet setSwitch(idempotencyKey, setSwitchBody)

Turn an emergency switch on (reason required) or off. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = OpsApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final setSwitchBody = SetSwitchBody(); // SetSwitchBody | 

try {
    final result = api_instance.setSwitch(idempotencyKey, setSwitchBody);
    print(result);
} catch (e) {
    print('Exception when calling OpsApi->setSwitch: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **setSwitchBody** | [**SetSwitchBody**](SetSwitchBody.md)|  | [optional] 

### Return type

[**SwitchSet**](SwitchSet.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

