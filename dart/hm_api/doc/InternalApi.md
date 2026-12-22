# hm_api.api.InternalApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**autoPublishPaperQuestions**](InternalApi.md#autopublishpaperquestions) | **POST** /v1/internal/papers/auto-publish | Publish auto-checked questions that carry an official key answer, labelled for learners until staff verify them (D-2026-12-02-02).
[**ingestPaperNotices**](InternalApi.md#ingestpapernotices) | **POST** /v1/internal/papers/notices | Papers service reports official notices, exam dates and syllabus PDF links it found. Only official exam-body hosts are accepted. Each item waits in Desk for approval.
[**ingestPaperQuestions**](InternalApi.md#ingestpaperquestions) | **POST** /v1/internal/papers/questions | Papers service reports draft questions read from an official paper, with cropped figure pictures on Cloudinary. All start pending: nothing reaches learners before Desk approves.
[**ingestPapers**](InternalApi.md#ingestpapers) | **POST** /v1/internal/papers | Papers service reports papers it stored on Cloudinary. Only tnpsc.gov.in sources and Cloudinary files are accepted. New papers start hidden.
[**knownPapers**](InternalApi.md#knownpapers) | **GET** /v1/internal/papers/known | Official URLs of papers already stored, so the papers service fetches only new ones.
[**runJob**](InternalApi.md#runjob) | **POST** /v1/internal/jobs/{name} | Runs one bounded chunk of a scheduled job (sunday-reports, cleanup, referral-qualify). done=false means call again. Audited.


# **autoPublishPaperQuestions**
> PaperAutoPublishResult autoPublishPaperQuestions(xHeymeyPapersSecret, paperAutoPublishBody)

Publish auto-checked questions that carry an official key answer, labelled for learners until staff verify them (D-2026-12-02-02).

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = InternalApi();
final xHeymeyPapersSecret = xHeymeyPapersSecret_example; // String | 
final paperAutoPublishBody = PaperAutoPublishBody(); // PaperAutoPublishBody | 

try {
    final result = api_instance.autoPublishPaperQuestions(xHeymeyPapersSecret, paperAutoPublishBody);
    print(result);
} catch (e) {
    print('Exception when calling InternalApi->autoPublishPaperQuestions: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **xHeymeyPapersSecret** | **String**|  | 
 **paperAutoPublishBody** | [**PaperAutoPublishBody**](PaperAutoPublishBody.md)|  | [optional] 

### Return type

[**PaperAutoPublishResult**](PaperAutoPublishResult.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **ingestPaperNotices**
> PaperNoticeIngestResult ingestPaperNotices(xHeymeyPapersSecret, paperNoticeIngestBody)

Papers service reports official notices, exam dates and syllabus PDF links it found. Only official exam-body hosts are accepted. Each item waits in Desk for approval.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = InternalApi();
final xHeymeyPapersSecret = xHeymeyPapersSecret_example; // String | 
final paperNoticeIngestBody = PaperNoticeIngestBody(); // PaperNoticeIngestBody | 

try {
    final result = api_instance.ingestPaperNotices(xHeymeyPapersSecret, paperNoticeIngestBody);
    print(result);
} catch (e) {
    print('Exception when calling InternalApi->ingestPaperNotices: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **xHeymeyPapersSecret** | **String**|  | 
 **paperNoticeIngestBody** | [**PaperNoticeIngestBody**](PaperNoticeIngestBody.md)|  | [optional] 

### Return type

[**PaperNoticeIngestResult**](PaperNoticeIngestResult.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **ingestPaperQuestions**
> PaperQuestionIngestResult ingestPaperQuestions(xHeymeyPapersSecret, paperQuestionIngestBody)

Papers service reports draft questions read from an official paper, with cropped figure pictures on Cloudinary. All start pending: nothing reaches learners before Desk approves.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = InternalApi();
final xHeymeyPapersSecret = xHeymeyPapersSecret_example; // String | 
final paperQuestionIngestBody = PaperQuestionIngestBody(); // PaperQuestionIngestBody | 

try {
    final result = api_instance.ingestPaperQuestions(xHeymeyPapersSecret, paperQuestionIngestBody);
    print(result);
} catch (e) {
    print('Exception when calling InternalApi->ingestPaperQuestions: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **xHeymeyPapersSecret** | **String**|  | 
 **paperQuestionIngestBody** | [**PaperQuestionIngestBody**](PaperQuestionIngestBody.md)|  | [optional] 

### Return type

[**PaperQuestionIngestResult**](PaperQuestionIngestResult.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **ingestPapers**
> PaperIngestResult ingestPapers(xHeymeyPapersSecret, paperIngestBody)

Papers service reports papers it stored on Cloudinary. Only tnpsc.gov.in sources and Cloudinary files are accepted. New papers start hidden.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = InternalApi();
final xHeymeyPapersSecret = xHeymeyPapersSecret_example; // String | 
final paperIngestBody = PaperIngestBody(); // PaperIngestBody | 

try {
    final result = api_instance.ingestPapers(xHeymeyPapersSecret, paperIngestBody);
    print(result);
} catch (e) {
    print('Exception when calling InternalApi->ingestPapers: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **xHeymeyPapersSecret** | **String**|  | 
 **paperIngestBody** | [**PaperIngestBody**](PaperIngestBody.md)|  | [optional] 

### Return type

[**PaperIngestResult**](PaperIngestResult.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **knownPapers**
> KnownPapers knownPapers(xHeymeyPapersSecret)

Official URLs of papers already stored, so the papers service fetches only new ones.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = InternalApi();
final xHeymeyPapersSecret = xHeymeyPapersSecret_example; // String | 

try {
    final result = api_instance.knownPapers(xHeymeyPapersSecret);
    print(result);
} catch (e) {
    print('Exception when calling InternalApi->knownPapers: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **xHeymeyPapersSecret** | **String**|  | 

### Return type

[**KnownPapers**](KnownPapers.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **runJob**
> JobResult runJob(name, xHeymeyJobsSecret)

Runs one bounded chunk of a scheduled job (sunday-reports, cleanup, referral-qualify). done=false means call again. Audited.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = InternalApi();
final name = name_example; // String | 
final xHeymeyJobsSecret = xHeymeyJobsSecret_example; // String | 

try {
    final result = api_instance.runJob(name, xHeymeyJobsSecret);
    print(result);
} catch (e) {
    print('Exception when calling InternalApi->runJob: $e\n');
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

