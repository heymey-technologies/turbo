# hm_api.api.ExpoApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**archiveSeasonChallenge**](ExpoApi.md#archiveseasonchallenge) | **POST** /v1/desk/challenges/{challengeId}/archive | Archive a challenge: learners can no longer start it. Role OPS or ADMIN. Audited.
[**createSeasonChallenge**](ExpoApi.md#createseasonchallenge) | **POST** /v1/desk/challenges | Create a draft challenge for any season, event or venue. Role OPS or ADMIN. Audited.
[**getExpoChecklist**](ExpoApi.md#getexpochecklist) | **GET** /v1/expo/checklist | Stall checklist: challenge passed, post made, and the sticker code once both are done (issued here, on the server).
[**getMyStickerCode**](ExpoApi.md#getmystickercode) | **GET** /v1/me/sticker-code | My sticker code, earned by finishing the stall checklist (pass the challenge, then post about it). One per person. null until earned.
[**getStallStats**](ExpoApi.md#getstallstats) | **GET** /v1/desk/stall | Stall dashboard: challenges started, submitted and passed, sticker codes issued and redeemed. Role OPS, ADMIN or SUPPORT_AGENT.
[**listExpoQuestions**](ExpoApi.md#listexpoquestions) | **GET** /v1/desk/expo/questions | Expo Challenge question bank, newest first, with active counts per set. Role OPS, ADMIN or PUBLISHER.
[**listSeasonChallenges**](ExpoApi.md#listseasonchallenges) | **GET** /v1/desk/challenges | Seasonal challenges with live attempt, pass and code counts. Role OPS, PUBLISHER or ADMIN.
[**lookupStickerCode**](ExpoApi.md#lookupstickercode) | **GET** /v1/desk/sticker-codes/{code} | Staff see a code's checklist (challenge, post preview by display name) before redeeming. Role OPS, ADMIN or SUPPORT_AGENT.
[**publishSeasonChallenge**](ExpoApi.md#publishseasonchallenge) | **POST** /v1/desk/challenges/{challengeId}/publish | Publish: needs enough active questions in its set. Role OPS or ADMIN. Audited.
[**redeemStickerCode**](ExpoApi.md#redeemstickercode) | **POST** /v1/desk/sticker-codes/redeem | Staff check a visitor's code and mark it used (one sticker per code). Role OPS, ADMIN or SUPPORT_AGENT. Audited.
[**saveExpoQuestion**](ExpoApi.md#saveexpoquestion) | **POST** /v1/desk/expo/questions | Create or edit one Expo Challenge question (audited). Saving publishes it when active; inactive questions are never drawn.
[**shareExpoResult**](ExpoApi.md#shareexporesult) | **POST** /v1/expo/share-result | Post my passed result to my feed. The server writes the text from the real score; an optional own line follows it.
[**startExpoChallenge**](ExpoApi.md#startexpochallenge) | **GET** /v1/expo/challenge | Start a 10-question stall challenge (guests allowed). Answers are never sent; the challenge expires in 15 minutes.
[**submitExpoChallenge**](ExpoApi.md#submitexpochallenge) | **POST** /v1/expo/challenge/{challengeId}/submit | Grade once on the server. A clean pass completes checklist step 1; the sticker code also needs a feed post (D-2026-11-30-10).
[**updateSeasonChallenge**](ExpoApi.md#updateseasonchallenge) | **POST** /v1/desk/challenges/{challengeId} | Change a challenge's settings. An archived challenge is locked; a live one keeps its code prefix. Role OPS or ADMIN. Audited with before and after.


# **archiveSeasonChallenge**
> SeasonChallenge archiveSeasonChallenge(challengeId, idempotencyKey)

Archive a challenge: learners can no longer start it. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ExpoApi();
final challengeId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.archiveSeasonChallenge(challengeId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling ExpoApi->archiveSeasonChallenge: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **challengeId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**SeasonChallenge**](SeasonChallenge.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createSeasonChallenge**
> SeasonChallenge createSeasonChallenge(idempotencyKey, challengeBody)

Create a draft challenge for any season, event or venue. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ExpoApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final challengeBody = ChallengeBody(); // ChallengeBody | 

try {
    final result = api_instance.createSeasonChallenge(idempotencyKey, challengeBody);
    print(result);
} catch (e) {
    print('Exception when calling ExpoApi->createSeasonChallenge: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **challengeBody** | [**ChallengeBody**](ChallengeBody.md)|  | [optional] 

### Return type

[**SeasonChallenge**](SeasonChallenge.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getExpoChecklist**
> ExpoChecklist getExpoChecklist()

Stall checklist: challenge passed, post made, and the sticker code once both are done (issued here, on the server).

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ExpoApi();

try {
    final result = api_instance.getExpoChecklist();
    print(result);
} catch (e) {
    print('Exception when calling ExpoApi->getExpoChecklist: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**ExpoChecklist**](ExpoChecklist.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getMyStickerCode**
> MyStickerCode getMyStickerCode()

My sticker code, earned by finishing the stall checklist (pass the challenge, then post about it). One per person. null until earned.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ExpoApi();

try {
    final result = api_instance.getMyStickerCode();
    print(result);
} catch (e) {
    print('Exception when calling ExpoApi->getMyStickerCode: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**MyStickerCode**](MyStickerCode.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getStallStats**
> StallStats getStallStats()

Stall dashboard: challenges started, submitted and passed, sticker codes issued and redeemed. Role OPS, ADMIN or SUPPORT_AGENT.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ExpoApi();

try {
    final result = api_instance.getStallStats();
    print(result);
} catch (e) {
    print('Exception when calling ExpoApi->getStallStats: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**StallStats**](StallStats.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listExpoQuestions**
> ExpoQuestionList listExpoQuestions(setName)

Expo Challenge question bank, newest first, with active counts per set. Role OPS, ADMIN or PUBLISHER.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ExpoApi();
final setName = setName_example; // String | 

try {
    final result = api_instance.listExpoQuestions(setName);
    print(result);
} catch (e) {
    print('Exception when calling ExpoApi->listExpoQuestions: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **setName** | **String**|  | [optional] 

### Return type

[**ExpoQuestionList**](ExpoQuestionList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listSeasonChallenges**
> SeasonChallengeList listSeasonChallenges()

Seasonal challenges with live attempt, pass and code counts. Role OPS, PUBLISHER or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ExpoApi();

try {
    final result = api_instance.listSeasonChallenges();
    print(result);
} catch (e) {
    print('Exception when calling ExpoApi->listSeasonChallenges: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**SeasonChallengeList**](SeasonChallengeList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **lookupStickerCode**
> StickerCodeLookup lookupStickerCode(code)

Staff see a code's checklist (challenge, post preview by display name) before redeeming. Role OPS, ADMIN or SUPPORT_AGENT.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ExpoApi();
final code = code_example; // String | 

try {
    final result = api_instance.lookupStickerCode(code);
    print(result);
} catch (e) {
    print('Exception when calling ExpoApi->lookupStickerCode: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **code** | **String**|  | 

### Return type

[**StickerCodeLookup**](StickerCodeLookup.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **publishSeasonChallenge**
> SeasonChallenge publishSeasonChallenge(challengeId, idempotencyKey)

Publish: needs enough active questions in its set. Role OPS or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ExpoApi();
final challengeId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.publishSeasonChallenge(challengeId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling ExpoApi->publishSeasonChallenge: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **challengeId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**SeasonChallenge**](SeasonChallenge.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **redeemStickerCode**
> StickerCodeRedeemed redeemStickerCode(idempotencyKey, redeemStickerCodeBody)

Staff check a visitor's code and mark it used (one sticker per code). Role OPS, ADMIN or SUPPORT_AGENT. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ExpoApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final redeemStickerCodeBody = RedeemStickerCodeBody(); // RedeemStickerCodeBody | 

try {
    final result = api_instance.redeemStickerCode(idempotencyKey, redeemStickerCodeBody);
    print(result);
} catch (e) {
    print('Exception when calling ExpoApi->redeemStickerCode: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **redeemStickerCodeBody** | [**RedeemStickerCodeBody**](RedeemStickerCodeBody.md)|  | [optional] 

### Return type

[**StickerCodeRedeemed**](StickerCodeRedeemed.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **saveExpoQuestion**
> ExpoQuestion saveExpoQuestion(idempotencyKey, expoQuestionInput)

Create or edit one Expo Challenge question (audited). Saving publishes it when active; inactive questions are never drawn.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ExpoApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final expoQuestionInput = ExpoQuestionInput(); // ExpoQuestionInput | 

try {
    final result = api_instance.saveExpoQuestion(idempotencyKey, expoQuestionInput);
    print(result);
} catch (e) {
    print('Exception when calling ExpoApi->saveExpoQuestion: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **expoQuestionInput** | [**ExpoQuestionInput**](ExpoQuestionInput.md)|  | [optional] 

### Return type

[**ExpoQuestion**](ExpoQuestion.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **shareExpoResult**
> ExpoChecklist shareExpoResult(idempotencyKey, shareExpoResultBody)

Post my passed result to my feed. The server writes the text from the real score; an optional own line follows it.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ExpoApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final shareExpoResultBody = ShareExpoResultBody(); // ShareExpoResultBody | 

try {
    final result = api_instance.shareExpoResult(idempotencyKey, shareExpoResultBody);
    print(result);
} catch (e) {
    print('Exception when calling ExpoApi->shareExpoResult: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **shareExpoResultBody** | [**ShareExpoResultBody**](ShareExpoResultBody.md)|  | [optional] 

### Return type

[**ExpoChecklist**](ExpoChecklist.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **startExpoChallenge**
> ExpoChallenge startExpoChallenge()

Start a 10-question stall challenge (guests allowed). Answers are never sent; the challenge expires in 15 minutes.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ExpoApi();

try {
    final result = api_instance.startExpoChallenge();
    print(result);
} catch (e) {
    print('Exception when calling ExpoApi->startExpoChallenge: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**ExpoChallenge**](ExpoChallenge.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **submitExpoChallenge**
> ExpoChallengeResult submitExpoChallenge(challengeId, idempotencyKey, submitExpoChallengeBody)

Grade once on the server. A clean pass completes checklist step 1; the sticker code also needs a feed post (D-2026-11-30-10).

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ExpoApi();
final challengeId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final submitExpoChallengeBody = SubmitExpoChallengeBody(); // SubmitExpoChallengeBody | 

try {
    final result = api_instance.submitExpoChallenge(challengeId, idempotencyKey, submitExpoChallengeBody);
    print(result);
} catch (e) {
    print('Exception when calling ExpoApi->submitExpoChallenge: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **challengeId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **submitExpoChallengeBody** | [**SubmitExpoChallengeBody**](SubmitExpoChallengeBody.md)|  | [optional] 

### Return type

[**ExpoChallengeResult**](ExpoChallengeResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateSeasonChallenge**
> SeasonChallenge updateSeasonChallenge(challengeId, idempotencyKey, challengePatchBody)

Change a challenge's settings. An archived challenge is locked; a live one keeps its code prefix. Role OPS or ADMIN. Audited with before and after.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ExpoApi();
final challengeId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final challengePatchBody = ChallengePatchBody(); // ChallengePatchBody | 

try {
    final result = api_instance.updateSeasonChallenge(challengeId, idempotencyKey, challengePatchBody);
    print(result);
} catch (e) {
    print('Exception when calling ExpoApi->updateSeasonChallenge: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **challengeId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **challengePatchBody** | [**ChallengePatchBody**](ChallengePatchBody.md)|  | [optional] 

### Return type

[**SeasonChallenge**](SeasonChallenge.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

