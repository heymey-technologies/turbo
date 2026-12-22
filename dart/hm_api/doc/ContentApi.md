# hm_api.api.ContentApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**addDeskPaper**](ContentApi.md#adddeskpaper) | **POST** /v1/desk/papers/add | Add one official paper by its address, or upload the PDF when the site refuses automated downloads. The download is queued; the papers service fetches it with a browser agent only because a person asked. Role OPS or ADMIN. Audited.
[**approveAutoCheckedPaperQuestions**](ContentApi.md#approveautocheckedpaperquestions) | **POST** /v1/desk/paper-questions/approve-auto-checked | Approve the pending questions that passed every automatic check, up to `limit`. Role REVIEWER, OPS or ADMIN. Each approval is audited.
[**assignDeskPapers**](ContentApi.md#assigndeskpapers) | **POST** /v1/desk/papers/assign | Put papers on an exam (or accept each suggestion) and queue their download. Role OPS or ADMIN. Audited.
[**autoPublishPaperQuestions**](ContentApi.md#autopublishpaperquestions) | **POST** /v1/internal/papers/auto-publish | Publish auto-checked questions that carry an official key answer, labelled for learners until staff verify them (D-2026-12-02-02).
[**bulkDeskPapers**](ContentApi.md#bulkdeskpapers) | **POST** /v1/desk/papers/bulk | Publish or unpublish many papers: chosen ids, or everything matching a filter in chunks of up to 200. Publishing needs confirmReviewed; papers without a year, an official source or a stored file are skipped. Role OPS or ADMIN. Audited.
[**bulkDeskQuestions**](ContentApi.md#bulkdeskquestions) | **POST** /v1/desk/questions/bulk | Verify and activate, reject or move many questions at once: a chosen page of ids, or every question matching a filter in chunks of up to 200 (send the returned nextAfterId until done). Verify and reject need REVIEWER or ADMIN; move needs REVIEWER, OPS or ADMIN. Items that are not ready are skipped with a reason. A dry run only counts. Audited.
[**bulkUnpublishPaperQuestions**](ContentApi.md#bulkunpublishpaperquestions) | **POST** /v1/desk/paper-questions/bulk-unpublish | Take auto-published questions off learners and back to the review queue. Role REVIEWER, OPS or ADMIN. Audited.
[**bulkVerifyPaperQuestions**](ContentApi.md#bulkverifypaperquestions) | **POST** /v1/desk/paper-questions/bulk-verify | Mark auto-published questions as checked by staff (removes the learner label). Role REVIEWER, OPS or ADMIN. Audited.
[**confirmDeskPaperQuestionTopic**](ContentApi.md#confirmdeskpaperquestiontopic) | **POST** /v1/desk/paper-questions/{id}/topic | Confirm, change or clear the topic of a draft question. Role REVIEWER, OPS or ADMIN. Audited.
[**decideDeskPaperQuestion**](ContentApi.md#decidedeskpaperquestion) | **POST** /v1/desk/paper-questions/{id}/decision | Approve or reject a pending question. Only approved questions reach learners. Audited.
[**deskPapers**](ContentApi.md#deskpapers) | **GET** /v1/desk/papers | All fetched papers with their status. Role OPS or ADMIN.
[**getDeskPaperCoverage**](ContentApi.md#getdeskpapercoverage) | **GET** /v1/desk/papers/coverage | Per exam: papers found, downloaded, parsed, drafted, approved and live, with the sources that feed it. Role OPS or ADMIN.
[**getLesson**](ContentApi.md#getlesson) | **GET** /v1/topics/{topicId}/lesson | 
[**getPaperSet**](ContentApi.md#getpaperset) | **GET** /v1/papers/sets | Official question papers of a descriptive stage (UPSC Mains: Essay, General Studies I-IV, qualifying and optional papers) for one year, read-only. No mock.
[**ingestPaperNotices**](ContentApi.md#ingestpapernotices) | **POST** /v1/internal/papers/notices | Papers service reports official notices, exam dates and syllabus PDF links it found. Only official exam-body hosts are accepted. Each item waits in Desk for approval.
[**ingestPaperQuestions**](ContentApi.md#ingestpaperquestions) | **POST** /v1/internal/papers/questions | Papers service reports draft questions read from an official paper, with cropped figure pictures on Cloudinary. All start pending: nothing reaches learners before Desk approves.
[**ingestPapers**](ContentApi.md#ingestpapers) | **POST** /v1/internal/papers | Papers service reports papers it stored on Cloudinary. Only tnpsc.gov.in sources and Cloudinary files are accepted. New papers start hidden.
[**knownPapers**](ContentApi.md#knownpapers) | **GET** /v1/internal/papers/known | Official URLs of papers already stored, so the papers service fetches only new ones.
[**lessonForReview**](ContentApi.md#lessonforreview) | **GET** /v1/desk/review/lessons/{lessonId} | One lesson with its source. Role REVIEWER or ADMIN.
[**listAutomationLog**](ContentApi.md#listautomationlog) | **GET** /v1/desk/automation-log | Everything the automation did (questions and alerts published, take-downs, topic tags), newest first. Role OPS or ADMIN.
[**listContentPacks**](ContentApi.md#listcontentpacks) | **GET** /v1/content/packs | Offline packs for an exam with SHA-256 checksums (§39). Free users: free packs only.
[**listDeskPaperQuestions**](ContentApi.md#listdeskpaperquestions) | **GET** /v1/desk/paper-questions | Questions read from official papers, by review status. Role REVIEWER, OPS or ADMIN.
[**listDeskPaperSources**](ContentApi.md#listdeskpapersources) | **GET** /v1/desk/paper-sources | Official sources the papers service crawls, with robots status, last result and counts. Role OPS or ADMIN.
[**listDeskQuestions**](ContentApi.md#listdeskquestions) | **GET** /v1/desk/questions | Every question in the bank with filters (track, subject, topic, status, difficulty, language, source, year, picture, text) and paging. Content editors see their own. Roles CREATOR, REVIEWER, OPS, ADMIN.
[**listDeskUnplacedPapers**](ContentApi.md#listdeskunplacedpapers) | **GET** /v1/desk/papers/unplaced | Papers the crawler could not place on an exam (tnpsc-other, trb-tn-other) with a suggested exam. Role OPS or ADMIN.
[**listPaperQuestions**](ContentApi.md#listpaperquestions) | **GET** /v1/papers/questions | Approved questions read from official papers for an exam. Pictures appear only when the setting papers.publish_figures is on.
[**listPapers**](ContentApi.md#listpapers) | **GET** /v1/papers | Previous year question papers and answer keys from tnpsc.gov.in, newest year first. Published papers only.
[**papersServiceStatus**](ContentApi.md#papersservicestatus) | **GET** /v1/desk/papers/service | Whether the papers service is set up and awake, and its last run. Role OPS or ADMIN.
[**questionForReview**](ContentApi.md#questionforreview) | **GET** /v1/desk/review/questions/{questionId} | One question with its marked answer and source. Role REVIEWER or ADMIN.
[**rekeyPapersService**](ContentApi.md#rekeypapersservice) | **POST** /v1/desk/papers/rekey | Ask the papers service to read stuck answer keys again and pair them with their papers. Role OPS or ADMIN. Audited.
[**reportQuestion**](ContentApi.md#reportquestion) | **POST** /v1/questions/{questionId}/reports | Report a problem with a question (§19.4 Q34). Goes to the content fix loop.
[**reviewDecide**](ContentApi.md#reviewdecide) | **POST** /v1/desk/review/decisions | Verify (publishes), send back with a note, or reject with a note. Role REVIEWER or ADMIN. Audited.
[**reviewQueue**](ContentApi.md#reviewqueue) | **GET** /v1/desk/review/queue | Questions and lessons waiting for review, oldest first. Role REVIEWER or ADMIN.
[**reviewReports**](ContentApi.md#reviewreports) | **GET** /v1/desk/review/reports | Correction log: aspirants' Report a mistake, newest first. Role REVIEWER or ADMIN.
[**reviewSummary**](ContentApi.md#reviewsummary) | **GET** /v1/desk/review/summary | Review Desk counts. Role REVIEWER or ADMIN.
[**runDeskPaperSource**](ContentApi.md#rundeskpapersource) | **POST** /v1/desk/paper-sources/{id}/run | Queue a crawl of one source now. Role OPS or ADMIN. Audited. Refused for a disabled source.
[**runPapersService**](ContentApi.md#runpapersservice) | **POST** /v1/desk/papers/run | Ask the papers service to fetch new official papers from tnpsc.gov.in now. Role OPS or ADMIN. Audited.
[**setDeskPaperSourceEnabled**](ContentApi.md#setdeskpapersourceenabled) | **POST** /v1/desk/paper-sources/{id}/enabled | Turn a source on or off. Role OPS or ADMIN. Audited.
[**setPaperStatus**](ContentApi.md#setpaperstatus) | **POST** /v1/desk/papers/{paperId}/status | Publish or hide a paper. Role OPS or ADMIN. Audited.
[**setReportStatus**](ContentApi.md#setreportstatus) | **POST** /v1/desk/review/reports/{reportId}/status | Mark a report triaged, fixed or not a mistake. Role REVIEWER or ADMIN. Audited.
[**signDeskMediaUpload**](ContentApi.md#signdeskmediaupload) | **POST** /v1/desk/media/sign | A short-lived signed Cloudinary upload for a question or option picture (compressed to WebP, longest side 1280). The API secret never leaves the server. Roles CREATOR, REVIEWER, OPS, ADMIN.
[**studioImport**](ContentApi.md#studioimport) | **POST** /v1/desk/studio/import | Bulk import up to 200 questions as drafts. Invalid rows are skipped and reported. Never publishes. Role CREATOR or ADMIN. Audited.
[**studioItems**](ContentApi.md#studioitems) | **GET** /v1/desk/studio/items | My questions and lessons, newest first. Role CREATOR or ADMIN.
[**studioLesson**](ContentApi.md#studiolesson) | **GET** /v1/desk/studio/lessons/{lessonId} | One of my lessons for editing. Role CREATOR or ADMIN.
[**studioQuestion**](ContentApi.md#studioquestion) | **GET** /v1/desk/studio/questions/{questionId} | One of my questions for editing. Role CREATOR or ADMIN.
[**studioSaveLesson**](ContentApi.md#studiosavelesson) | **POST** /v1/desk/studio/lessons | Create or edit a lesson draft; submit=true sends it for review. Role CREATOR or ADMIN. Audited.
[**studioSaveQuestion**](ContentApi.md#studiosavequestion) | **POST** /v1/desk/studio/questions | Create (no id) or edit (id, drafts only) a question draft; submit=true sends it for review. Role CREATOR or ADMIN. Audited.
[**studioSubmit**](ContentApi.md#studiosubmit) | **POST** /v1/desk/studio/submit | Send a draft for review. Role CREATOR or ADMIN. Audited.
[**studioSummary**](ContentApi.md#studiosummary) | **GET** /v1/desk/studio/summary | Studio counts for my items (all items for Admin). Role CREATOR or ADMIN.
[**studioTopics**](ContentApi.md#studiotopics) | **GET** /v1/desk/studio/topics | Topics of an exam, for the editor's topic picker. Role CREATOR or ADMIN.
[**undoAutomation**](ContentApi.md#undoautomation) | **POST** /v1/desk/automation-log/undo | Undo listed automatic actions (each at most once). Role OPS or ADMIN. Audited.
[**updateDeskPaperQuestion**](ContentApi.md#updatedeskpaperquestion) | **PATCH** /v1/desk/paper-questions/{id} | Fix the text, options, answer or pictures of a pending question. Audited.


# **addDeskPaper**
> DeskPaperAddResult addDeskPaper(idempotencyKey, deskPaperAddBody)

Add one official paper by its address, or upload the PDF when the site refuses automated downloads. The download is queued; the papers service fetches it with a browser agent only because a person asked. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskPaperAddBody = DeskPaperAddBody(); // DeskPaperAddBody | 

try {
    final result = api_instance.addDeskPaper(idempotencyKey, deskPaperAddBody);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->addDeskPaper: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskPaperAddBody** | [**DeskPaperAddBody**](DeskPaperAddBody.md)|  | [optional] 

### Return type

[**DeskPaperAddResult**](DeskPaperAddResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **approveAutoCheckedPaperQuestions**
> DeskPaperAutoApproveResult approveAutoCheckedPaperQuestions(idempotencyKey, deskPaperAutoApproveBody)

Approve the pending questions that passed every automatic check, up to `limit`. Role REVIEWER, OPS or ADMIN. Each approval is audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskPaperAutoApproveBody = DeskPaperAutoApproveBody(); // DeskPaperAutoApproveBody | 

try {
    final result = api_instance.approveAutoCheckedPaperQuestions(idempotencyKey, deskPaperAutoApproveBody);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->approveAutoCheckedPaperQuestions: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskPaperAutoApproveBody** | [**DeskPaperAutoApproveBody**](DeskPaperAutoApproveBody.md)|  | [optional] 

### Return type

[**DeskPaperAutoApproveResult**](DeskPaperAutoApproveResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **assignDeskPapers**
> DeskPaperAssignResult assignDeskPapers(idempotencyKey, deskPaperAssignBody)

Put papers on an exam (or accept each suggestion) and queue their download. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskPaperAssignBody = DeskPaperAssignBody(); // DeskPaperAssignBody | 

try {
    final result = api_instance.assignDeskPapers(idempotencyKey, deskPaperAssignBody);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->assignDeskPapers: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskPaperAssignBody** | [**DeskPaperAssignBody**](DeskPaperAssignBody.md)|  | [optional] 

### Return type

[**DeskPaperAssignResult**](DeskPaperAssignResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **autoPublishPaperQuestions**
> PaperAutoPublishResult autoPublishPaperQuestions(xHeymeyPapersSecret, paperAutoPublishBody)

Publish auto-checked questions that carry an official key answer, labelled for learners until staff verify them (D-2026-12-02-02).

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = ContentApi();
final xHeymeyPapersSecret = xHeymeyPapersSecret_example; // String | 
final paperAutoPublishBody = PaperAutoPublishBody(); // PaperAutoPublishBody | 

try {
    final result = api_instance.autoPublishPaperQuestions(xHeymeyPapersSecret, paperAutoPublishBody);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->autoPublishPaperQuestions: $e\n');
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

# **bulkDeskPapers**
> BulkResult bulkDeskPapers(idempotencyKey, deskPaperBulkBody)

Publish or unpublish many papers: chosen ids, or everything matching a filter in chunks of up to 200. Publishing needs confirmReviewed; papers without a year, an official source or a stored file are skipped. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskPaperBulkBody = DeskPaperBulkBody(); // DeskPaperBulkBody | 

try {
    final result = api_instance.bulkDeskPapers(idempotencyKey, deskPaperBulkBody);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->bulkDeskPapers: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskPaperBulkBody** | [**DeskPaperBulkBody**](DeskPaperBulkBody.md)|  | [optional] 

### Return type

[**BulkResult**](BulkResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **bulkDeskQuestions**
> BulkResult bulkDeskQuestions(idempotencyKey, deskQuestionBulkBody)

Verify and activate, reject or move many questions at once: a chosen page of ids, or every question matching a filter in chunks of up to 200 (send the returned nextAfterId until done). Verify and reject need REVIEWER or ADMIN; move needs REVIEWER, OPS or ADMIN. Items that are not ready are skipped with a reason. A dry run only counts. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskQuestionBulkBody = DeskQuestionBulkBody(); // DeskQuestionBulkBody | 

try {
    final result = api_instance.bulkDeskQuestions(idempotencyKey, deskQuestionBulkBody);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->bulkDeskQuestions: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskQuestionBulkBody** | [**DeskQuestionBulkBody**](DeskQuestionBulkBody.md)|  | [optional] 

### Return type

[**BulkResult**](BulkResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **bulkUnpublishPaperQuestions**
> DeskPaperBulkResult bulkUnpublishPaperQuestions(idempotencyKey, deskPaperBulkFilter)

Take auto-published questions off learners and back to the review queue. Role REVIEWER, OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskPaperBulkFilter = DeskPaperBulkFilter(); // DeskPaperBulkFilter | 

try {
    final result = api_instance.bulkUnpublishPaperQuestions(idempotencyKey, deskPaperBulkFilter);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->bulkUnpublishPaperQuestions: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskPaperBulkFilter** | [**DeskPaperBulkFilter**](DeskPaperBulkFilter.md)|  | [optional] 

### Return type

[**DeskPaperBulkResult**](DeskPaperBulkResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **bulkVerifyPaperQuestions**
> DeskPaperBulkResult bulkVerifyPaperQuestions(idempotencyKey, deskPaperBulkFilter)

Mark auto-published questions as checked by staff (removes the learner label). Role REVIEWER, OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskPaperBulkFilter = DeskPaperBulkFilter(); // DeskPaperBulkFilter | 

try {
    final result = api_instance.bulkVerifyPaperQuestions(idempotencyKey, deskPaperBulkFilter);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->bulkVerifyPaperQuestions: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskPaperBulkFilter** | [**DeskPaperBulkFilter**](DeskPaperBulkFilter.md)|  | [optional] 

### Return type

[**DeskPaperBulkResult**](DeskPaperBulkResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **confirmDeskPaperQuestionTopic**
> DeskPaperTopicResult confirmDeskPaperQuestionTopic(id, idempotencyKey, deskPaperTopicBody)

Confirm, change or clear the topic of a draft question. Role REVIEWER, OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskPaperTopicBody = DeskPaperTopicBody(); // DeskPaperTopicBody | 

try {
    final result = api_instance.confirmDeskPaperQuestionTopic(id, idempotencyKey, deskPaperTopicBody);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->confirmDeskPaperQuestionTopic: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **deskPaperTopicBody** | [**DeskPaperTopicBody**](DeskPaperTopicBody.md)|  | [optional] 

### Return type

[**DeskPaperTopicResult**](DeskPaperTopicResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **decideDeskPaperQuestion**
> DeskPaperQuestion decideDeskPaperQuestion(id, idempotencyKey, deskPaperQuestionDecision)

Approve or reject a pending question. Only approved questions reach learners. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskPaperQuestionDecision = DeskPaperQuestionDecision(); // DeskPaperQuestionDecision | 

try {
    final result = api_instance.decideDeskPaperQuestion(id, idempotencyKey, deskPaperQuestionDecision);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->decideDeskPaperQuestion: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **deskPaperQuestionDecision** | [**DeskPaperQuestionDecision**](DeskPaperQuestionDecision.md)|  | [optional] 

### Return type

[**DeskPaperQuestion**](DeskPaperQuestion.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deskPapers**
> DeskPaperList deskPapers(status, examCode, year, kind, q, offset, limit)

All fetched papers with their status. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final status = status_example; // String | 
final examCode = examCode_example; // String | 
final year = 56; // int | 
final kind = kind_example; // String | 
final q = q_example; // String | 
final offset = 56; // int | 
final limit = 56; // int | 

try {
    final result = api_instance.deskPapers(status, examCode, year, kind, q, offset, limit);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->deskPapers: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **status** | **String**|  | [optional] 
 **examCode** | **String**|  | [optional] 
 **year** | **int**|  | [optional] 
 **kind** | **String**|  | [optional] 
 **q** | **String**|  | [optional] 
 **offset** | **int**|  | [optional] [default to 0]
 **limit** | **int**|  | [optional] [default to 25]

### Return type

[**DeskPaperList**](DeskPaperList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getDeskPaperCoverage**
> DeskPaperCoverage getDeskPaperCoverage()

Per exam: papers found, downloaded, parsed, drafted, approved and live, with the sources that feed it. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();

try {
    final result = api_instance.getDeskPaperCoverage();
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->getDeskPaperCoverage: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**DeskPaperCoverage**](DeskPaperCoverage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getLesson**
> Lesson getLesson(topicId)



### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = ContentApi();
final topicId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.getLesson(topicId);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->getLesson: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **topicId** | **String**|  | 

### Return type

[**Lesson**](Lesson.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getPaperSet**
> PaperSet getPaperSet(examCode, stage, year)

Official question papers of a descriptive stage (UPSC Mains: Essay, General Studies I-IV, qualifying and optional papers) for one year, read-only. No mock.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final examCode = examCode_example; // String | 
final stage = stage_example; // String | 
final year = 56; // int | 

try {
    final result = api_instance.getPaperSet(examCode, stage, year);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->getPaperSet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **examCode** | **String**|  | 
 **stage** | **String**|  | [optional] [default to 'mains']
 **year** | **int**|  | [optional] 

### Return type

[**PaperSet**](PaperSet.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **ingestPaperNotices**
> PaperNoticeIngestResult ingestPaperNotices(xHeymeyPapersSecret, paperNoticeIngestBody)

Papers service reports official notices, exam dates and syllabus PDF links it found. Only official exam-body hosts are accepted. Each item waits in Desk for approval.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = ContentApi();
final xHeymeyPapersSecret = xHeymeyPapersSecret_example; // String | 
final paperNoticeIngestBody = PaperNoticeIngestBody(); // PaperNoticeIngestBody | 

try {
    final result = api_instance.ingestPaperNotices(xHeymeyPapersSecret, paperNoticeIngestBody);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->ingestPaperNotices: $e\n');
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

final api_instance = ContentApi();
final xHeymeyPapersSecret = xHeymeyPapersSecret_example; // String | 
final paperQuestionIngestBody = PaperQuestionIngestBody(); // PaperQuestionIngestBody | 

try {
    final result = api_instance.ingestPaperQuestions(xHeymeyPapersSecret, paperQuestionIngestBody);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->ingestPaperQuestions: $e\n');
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

final api_instance = ContentApi();
final xHeymeyPapersSecret = xHeymeyPapersSecret_example; // String | 
final paperIngestBody = PaperIngestBody(); // PaperIngestBody | 

try {
    final result = api_instance.ingestPapers(xHeymeyPapersSecret, paperIngestBody);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->ingestPapers: $e\n');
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

final api_instance = ContentApi();
final xHeymeyPapersSecret = xHeymeyPapersSecret_example; // String | 

try {
    final result = api_instance.knownPapers(xHeymeyPapersSecret);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->knownPapers: $e\n');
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

# **lessonForReview**
> LessonForReview lessonForReview(lessonId)

One lesson with its source. Role REVIEWER or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final lessonId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.lessonForReview(lessonId);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->lessonForReview: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **lessonId** | **String**|  | 

### Return type

[**LessonForReview**](LessonForReview.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listAutomationLog**
> DeskAutomationList listAutomationLog(kind, undone, limit, offset)

Everything the automation did (questions and alerts published, take-downs, topic tags), newest first. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final kind = ; // AutomationKind | 
final undone = undone_example; // String | 
final limit = 56; // int | 
final offset = 56; // int | 

try {
    final result = api_instance.listAutomationLog(kind, undone, limit, offset);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->listAutomationLog: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **kind** | [**AutomationKind**](.md)|  | [optional] 
 **undone** | **String**|  | [optional] 
 **limit** | **int**|  | [optional] [default to 50]
 **offset** | **int**|  | [optional] [default to 0]

### Return type

[**DeskAutomationList**](DeskAutomationList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listContentPacks**
> ContentPackList listContentPacks(examCode)

Offline packs for an exam with SHA-256 checksums (§39). Free users: free packs only.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final examCode = examCode_example; // String | 

try {
    final result = api_instance.listContentPacks(examCode);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->listContentPacks: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **examCode** | **String**|  | 

### Return type

[**ContentPackList**](ContentPackList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDeskPaperQuestions**
> DeskPaperQuestionList listDeskPaperQuestions(status, examCode, limit, cursor, sort, maxConfidence, duplicatesOnly, reviewState)

Questions read from official papers, by review status. Role REVIEWER, OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final status = ; // PaperQuestionStatus | 
final examCode = examCode_example; // String | 
final limit = 56; // int | 
final cursor = cursor_example; // String | 
final sort = sort_example; // String | 
final maxConfidence = 8.14; // num | 
final duplicatesOnly = duplicatesOnly_example; // String | 
final reviewState = ; // PaperReviewState | 

try {
    final result = api_instance.listDeskPaperQuestions(status, examCode, limit, cursor, sort, maxConfidence, duplicatesOnly, reviewState);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->listDeskPaperQuestions: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **status** | [**PaperQuestionStatus**](.md)|  | [optional] 
 **examCode** | **String**|  | [optional] 
 **limit** | **int**|  | [optional] [default to 30]
 **cursor** | **String**|  | [optional] 
 **sort** | **String**|  | [optional] [default to 'default']
 **maxConfidence** | **num**|  | [optional] 
 **duplicatesOnly** | **String**|  | [optional] 
 **reviewState** | [**PaperReviewState**](.md)|  | [optional] 

### Return type

[**DeskPaperQuestionList**](DeskPaperQuestionList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDeskPaperSources**
> DeskPaperSourceList listDeskPaperSources()

Official sources the papers service crawls, with robots status, last result and counts. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();

try {
    final result = api_instance.listDeskPaperSources();
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->listDeskPaperSources: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**DeskPaperSourceList**](DeskPaperSourceList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDeskQuestions**
> DeskQuestionPage listDeskQuestions(examCode, subjectCode, topicId, status, difficulty, language, sourceKind, year, hasImage, q, offset, limit)

Every question in the bank with filters (track, subject, topic, status, difficulty, language, source, year, picture, text) and paging. Content editors see their own. Roles CREATOR, REVIEWER, OPS, ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final examCode = examCode_example; // String | 
final subjectCode = subjectCode_example; // String | 
final topicId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final status = ; // DeskQuestionStatus | 
final difficulty = 56; // int | 
final language = language_example; // String | 
final sourceKind = sourceKind_example; // String | 
final year = 56; // int | 
final hasImage = hasImage_example; // String | 
final q = q_example; // String | 
final offset = 56; // int | 
final limit = 56; // int | 

try {
    final result = api_instance.listDeskQuestions(examCode, subjectCode, topicId, status, difficulty, language, sourceKind, year, hasImage, q, offset, limit);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->listDeskQuestions: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **examCode** | **String**|  | [optional] 
 **subjectCode** | **String**|  | [optional] 
 **topicId** | **String**|  | [optional] 
 **status** | [**DeskQuestionStatus**](.md)|  | [optional] 
 **difficulty** | **int**|  | [optional] 
 **language** | **String**|  | [optional] 
 **sourceKind** | **String**|  | [optional] 
 **year** | **int**|  | [optional] 
 **hasImage** | **String**|  | [optional] 
 **q** | **String**|  | [optional] 
 **offset** | **int**|  | [optional] [default to 0]
 **limit** | **int**|  | [optional] [default to 25]

### Return type

[**DeskQuestionPage**](DeskQuestionPage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDeskUnplacedPapers**
> DeskUnplacedList listDeskUnplacedPapers(sourceId, offset, limit)

Papers the crawler could not place on an exam (tnpsc-other, trb-tn-other) with a suggested exam. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final sourceId = sourceId_example; // String | 
final offset = 56; // int | 
final limit = 56; // int | 

try {
    final result = api_instance.listDeskUnplacedPapers(sourceId, offset, limit);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->listDeskUnplacedPapers: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **sourceId** | **String**|  | [optional] 
 **offset** | **int**|  | [optional] [default to 0]
 **limit** | **int**|  | [optional] [default to 50]

### Return type

[**DeskUnplacedList**](DeskUnplacedList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listPaperQuestions**
> PaperQuestionList listPaperQuestions(examCode, year, kind, limit)

Approved questions read from official papers for an exam. Pictures appear only when the setting papers.publish_figures is on.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final examCode = examCode_example; // String | 
final year = 56; // int | 
final kind = ; // PaperQuestionKind | 
final limit = 56; // int | 

try {
    final result = api_instance.listPaperQuestions(examCode, year, kind, limit);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->listPaperQuestions: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **examCode** | **String**|  | 
 **year** | **int**|  | [optional] 
 **kind** | [**PaperQuestionKind**](.md)|  | [optional] 
 **limit** | **int**|  | [optional] [default to 100]

### Return type

[**PaperQuestionList**](PaperQuestionList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listPapers**
> PaperList listPapers(examCode, year)

Previous year question papers and answer keys from tnpsc.gov.in, newest year first. Published papers only.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final examCode = examCode_example; // String | 
final year = 56; // int | 

try {
    final result = api_instance.listPapers(examCode, year);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->listPapers: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **examCode** | **String**|  | [optional] 
 **year** | **int**|  | [optional] 

### Return type

[**PaperList**](PaperList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **papersServiceStatus**
> PapersServiceStatus papersServiceStatus()

Whether the papers service is set up and awake, and its last run. Role OPS or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();

try {
    final result = api_instance.papersServiceStatus();
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->papersServiceStatus: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**PapersServiceStatus**](PapersServiceStatus.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **questionForReview**
> QuestionForReview questionForReview(questionId)

One question with its marked answer and source. Role REVIEWER or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final questionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.questionForReview(questionId);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->questionForReview: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **questionId** | **String**|  | 

### Return type

[**QuestionForReview**](QuestionForReview.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **rekeyPapersService**
> PapersRekeyResult rekeyPapersService(idempotencyKey)

Ask the papers service to read stuck answer keys again and pair them with their papers. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.rekeyPapersService(idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->rekeyPapersService: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 

### Return type

[**PapersRekeyResult**](PapersRekeyResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **reportQuestion**
> QuestionReportAck reportQuestion(questionId, idempotencyKey, questionReportBody)

Report a problem with a question (§19.4 Q34). Goes to the content fix loop.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final questionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final questionReportBody = QuestionReportBody(); // QuestionReportBody | 

try {
    final result = api_instance.reportQuestion(questionId, idempotencyKey, questionReportBody);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->reportQuestion: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **questionId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **questionReportBody** | [**QuestionReportBody**](QuestionReportBody.md)|  | [optional] 

### Return type

[**QuestionReportAck**](QuestionReportAck.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **reviewDecide**
> ReviewDecisionResult reviewDecide(idempotencyKey, reviewDecisionBody)

Verify (publishes), send back with a note, or reject with a note. Role REVIEWER or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final reviewDecisionBody = ReviewDecisionBody(); // ReviewDecisionBody | 

try {
    final result = api_instance.reviewDecide(idempotencyKey, reviewDecisionBody);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->reviewDecide: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **reviewDecisionBody** | [**ReviewDecisionBody**](ReviewDecisionBody.md)|  | [optional] 

### Return type

[**ReviewDecisionResult**](ReviewDecisionResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **reviewQueue**
> ReviewQueuePage reviewQueue(kind, status, q, offset, limit)

Questions and lessons waiting for review, oldest first. Role REVIEWER or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final kind = ; // ReviewKind | 
final status = status_example; // String | 
final q = q_example; // String | 
final offset = 56; // int | 
final limit = 56; // int | 

try {
    final result = api_instance.reviewQueue(kind, status, q, offset, limit);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->reviewQueue: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **kind** | [**ReviewKind**](.md)|  | [optional] 
 **status** | **String**|  | [optional] 
 **q** | **String**|  | [optional] 
 **offset** | **int**|  | [optional] [default to 0]
 **limit** | **int**|  | [optional] [default to 20]

### Return type

[**ReviewQueuePage**](ReviewQueuePage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **reviewReports**
> ReviewReportPage reviewReports(status, offset, limit)

Correction log: aspirants' Report a mistake, newest first. Role REVIEWER or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final status = ; // ReportStatus | 
final offset = 56; // int | 
final limit = 56; // int | 

try {
    final result = api_instance.reviewReports(status, offset, limit);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->reviewReports: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **status** | [**ReportStatus**](.md)|  | [optional] 
 **offset** | **int**|  | [optional] [default to 0]
 **limit** | **int**|  | [optional] [default to 20]

### Return type

[**ReviewReportPage**](ReviewReportPage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **reviewSummary**
> ReviewSummary reviewSummary()

Review Desk counts. Role REVIEWER or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();

try {
    final result = api_instance.reviewSummary();
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->reviewSummary: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**ReviewSummary**](ReviewSummary.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **runDeskPaperSource**
> DeskPaperSourceRunResult runDeskPaperSource(id, idempotencyKey)

Queue a crawl of one source now. Role OPS or ADMIN. Audited. Refused for a disabled source.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final id = id_example; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.runDeskPaperSource(id, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->runDeskPaperSource: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**DeskPaperSourceRunResult**](DeskPaperSourceRunResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **runPapersService**
> PapersRunResult runPapersService(idempotencyKey)

Ask the papers service to fetch new official papers from tnpsc.gov.in now. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.runPapersService(idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->runPapersService: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 

### Return type

[**PapersRunResult**](PapersRunResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setDeskPaperSourceEnabled**
> DeskPaperSourceEnableResult setDeskPaperSourceEnabled(id, idempotencyKey, deskPaperSourceEnableBody)

Turn a source on or off. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final id = id_example; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskPaperSourceEnableBody = DeskPaperSourceEnableBody(); // DeskPaperSourceEnableBody | 

try {
    final result = api_instance.setDeskPaperSourceEnabled(id, idempotencyKey, deskPaperSourceEnableBody);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->setDeskPaperSourceEnabled: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **deskPaperSourceEnableBody** | [**DeskPaperSourceEnableBody**](DeskPaperSourceEnableBody.md)|  | [optional] 

### Return type

[**DeskPaperSourceEnableResult**](DeskPaperSourceEnableResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setPaperStatus**
> PaperStatusResult setPaperStatus(paperId, idempotencyKey, paperStatusBody)

Publish or hide a paper. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final paperId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final paperStatusBody = PaperStatusBody(); // PaperStatusBody | 

try {
    final result = api_instance.setPaperStatus(paperId, idempotencyKey, paperStatusBody);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->setPaperStatus: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **paperId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **paperStatusBody** | [**PaperStatusBody**](PaperStatusBody.md)|  | [optional] 

### Return type

[**PaperStatusResult**](PaperStatusResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setReportStatus**
> ReportStatusResult setReportStatus(reportId, idempotencyKey, reportStatusBody)

Mark a report triaged, fixed or not a mistake. Role REVIEWER or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final reportId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final reportStatusBody = ReportStatusBody(); // ReportStatusBody | 

try {
    final result = api_instance.setReportStatus(reportId, idempotencyKey, reportStatusBody);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->setReportStatus: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **reportId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **reportStatusBody** | [**ReportStatusBody**](ReportStatusBody.md)|  | [optional] 

### Return type

[**ReportStatusResult**](ReportStatusResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **signDeskMediaUpload**
> MediaSignature signDeskMediaUpload(idempotencyKey, mediaSignBody)

A short-lived signed Cloudinary upload for a question or option picture (compressed to WebP, longest side 1280). The API secret never leaves the server. Roles CREATOR, REVIEWER, OPS, ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final mediaSignBody = MediaSignBody(); // MediaSignBody | 

try {
    final result = api_instance.signDeskMediaUpload(idempotencyKey, mediaSignBody);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->signDeskMediaUpload: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **mediaSignBody** | [**MediaSignBody**](MediaSignBody.md)|  | [optional] 

### Return type

[**MediaSignature**](MediaSignature.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **studioImport**
> StudioImportResult studioImport(idempotencyKey, studioImportBody)

Bulk import up to 200 questions as drafts. Invalid rows are skipped and reported. Never publishes. Role CREATOR or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final studioImportBody = StudioImportBody(); // StudioImportBody | 

try {
    final result = api_instance.studioImport(idempotencyKey, studioImportBody);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->studioImport: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **studioImportBody** | [**StudioImportBody**](StudioImportBody.md)|  | [optional] 

### Return type

[**StudioImportResult**](StudioImportResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **studioItems**
> StudioPage studioItems(status, offset, limit)

My questions and lessons, newest first. Role CREATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final status = status_example; // String | 
final offset = 56; // int | 
final limit = 56; // int | 

try {
    final result = api_instance.studioItems(status, offset, limit);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->studioItems: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **status** | **String**|  | [optional] 
 **offset** | **int**|  | [optional] [default to 0]
 **limit** | **int**|  | [optional] [default to 20]

### Return type

[**StudioPage**](StudioPage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **studioLesson**
> LessonForReview studioLesson(lessonId)

One of my lessons for editing. Role CREATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final lessonId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.studioLesson(lessonId);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->studioLesson: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **lessonId** | **String**|  | 

### Return type

[**LessonForReview**](LessonForReview.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **studioQuestion**
> QuestionForReview studioQuestion(questionId)

One of my questions for editing. Role CREATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final questionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.studioQuestion(questionId);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->studioQuestion: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **questionId** | **String**|  | 

### Return type

[**QuestionForReview**](QuestionForReview.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **studioSaveLesson**
> StudioSaved studioSaveLesson(idempotencyKey, saveLessonBody)

Create or edit a lesson draft; submit=true sends it for review. Role CREATOR or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final saveLessonBody = SaveLessonBody(); // SaveLessonBody | 

try {
    final result = api_instance.studioSaveLesson(idempotencyKey, saveLessonBody);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->studioSaveLesson: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **saveLessonBody** | [**SaveLessonBody**](SaveLessonBody.md)|  | [optional] 

### Return type

[**StudioSaved**](StudioSaved.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **studioSaveQuestion**
> StudioSaved studioSaveQuestion(idempotencyKey, saveQuestionBody)

Create (no id) or edit (id, drafts only) a question draft; submit=true sends it for review. Role CREATOR or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final saveQuestionBody = SaveQuestionBody(); // SaveQuestionBody | 

try {
    final result = api_instance.studioSaveQuestion(idempotencyKey, saveQuestionBody);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->studioSaveQuestion: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **saveQuestionBody** | [**SaveQuestionBody**](SaveQuestionBody.md)|  | [optional] 

### Return type

[**StudioSaved**](StudioSaved.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **studioSubmit**
> StudioSaved studioSubmit(idempotencyKey, studioSubmitBody)

Send a draft for review. Role CREATOR or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final studioSubmitBody = StudioSubmitBody(); // StudioSubmitBody | 

try {
    final result = api_instance.studioSubmit(idempotencyKey, studioSubmitBody);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->studioSubmit: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **studioSubmitBody** | [**StudioSubmitBody**](StudioSubmitBody.md)|  | [optional] 

### Return type

[**StudioSaved**](StudioSaved.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **studioSummary**
> StudioCounts studioSummary()

Studio counts for my items (all items for Admin). Role CREATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();

try {
    final result = api_instance.studioSummary();
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->studioSummary: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**StudioCounts**](StudioCounts.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **studioTopics**
> StudioTopics studioTopics(examCode)

Topics of an exam, for the editor's topic picker. Role CREATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final examCode = examCode_example; // String | 

try {
    final result = api_instance.studioTopics(examCode);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->studioTopics: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **examCode** | **String**|  | 

### Return type

[**StudioTopics**](StudioTopics.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **undoAutomation**
> DeskAutomationUndoResult undoAutomation(idempotencyKey, deskAutomationUndoBody)

Undo listed automatic actions (each at most once). Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskAutomationUndoBody = DeskAutomationUndoBody(); // DeskAutomationUndoBody | 

try {
    final result = api_instance.undoAutomation(idempotencyKey, deskAutomationUndoBody);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->undoAutomation: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskAutomationUndoBody** | [**DeskAutomationUndoBody**](DeskAutomationUndoBody.md)|  | [optional] 

### Return type

[**DeskAutomationUndoResult**](DeskAutomationUndoResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateDeskPaperQuestion**
> DeskPaperQuestion updateDeskPaperQuestion(id, idempotencyKey, deskPaperQuestionPatch)

Fix the text, options, answer or pictures of a pending question. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ContentApi();
final id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskPaperQuestionPatch = DeskPaperQuestionPatch(); // DeskPaperQuestionPatch | 

try {
    final result = api_instance.updateDeskPaperQuestion(id, idempotencyKey, deskPaperQuestionPatch);
    print(result);
} catch (e) {
    print('Exception when calling ContentApi->updateDeskPaperQuestion: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **deskPaperQuestionPatch** | [**DeskPaperQuestionPatch**](DeskPaperQuestionPatch.md)|  | [optional] 

### Return type

[**DeskPaperQuestion**](DeskPaperQuestion.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

