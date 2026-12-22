# hm_api.api.GuardianApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**approveGuardianRequest**](GuardianApi.md#approveguardianrequest) | **POST** /v1/guardian/approve | The guardian, signed in with the email the code was sent to, approves. The code, the email and the notice version must all match. 5 wrong tries lock the code.
[**createGuardianRequest**](GuardianApi.md#createguardianrequest) | **POST** /v1/guardian/requests | A young person aged 13 to 17 asks a guardian to approve. Emails the guardian a one-time approval code. Stores no account. Answers the same whether or not the guardian email has an account.
[**declineGuardianRequest**](GuardianApi.md#declineguardianrequest) | **POST** /v1/guardian/decline | The guardian says no. The pending request is erased at once.
[**deleteGuardianChild**](GuardianApi.md#deleteguardianchild) | **POST** /v1/guardian/children/{childId}/delete | Withdraw consent and delete the child's account (7-day grace like any deletion; the account is closed at once). Needs the emailed code (OTP purpose guardian_action).
[**deskGuardianLink**](GuardianApi.md#deskguardianlink) | **GET** /v1/desk/guardian/{childId} | Guardian link state for a child account (SUPPORT_AGENT or ADMIN). No guardian email or name.
[**deskGuardianRevoke**](GuardianApi.md#deskguardianrevoke) | **POST** /v1/desk/guardian/{childId}/revoke | Revoke a guardian link on the guardian's request: the child's account is closed and scheduled for deletion. Audited with the reason.
[**getGuardianChildSummary**](GuardianApi.md#getguardianchildsummary) | **GET** /v1/guardian/children/{childId}/summary | Study hours, lamps and last active. Never messages, posts or answers.
[**getGuardianNotice**](GuardianApi.md#getguardiannotice) | **GET** /v1/guardian/notice | The consent notice a guardian reads before approving. Versioned; the version is sent back when approving.
[**getGuardianRequestStatus**](GuardianApi.md#getguardianrequeststatus) | **GET** /v1/guardian/requests/status | Has the guardian approved yet? The X-Guardian-Pairing header carries '<requestId>.<secret>'.
[**getMyGuardian**](GuardianApi.md#getmyguardian) | **GET** /v1/me/guardian | For an under-18 account: has a guardian approved, and until when the account is restricted.
[**listGuardianChildren**](GuardianApi.md#listguardianchildren) | **GET** /v1/guardian/children | The young people this person has approved.
[**pauseGuardianChild**](GuardianApi.md#pauseguardianchild) | **POST** /v1/guardian/children/{childId}/pause | Pause the account: the child is signed out and cannot sign in until it is resumed.
[**resumeGuardianChild**](GuardianApi.md#resumeguardianchild) | **POST** /v1/guardian/children/{childId}/resume | Resume a paused account.


# **approveGuardianRequest**
> GuardianApproved approveGuardianRequest(idempotencyKey, guardianApproveBody)

The guardian, signed in with the email the code was sent to, approves. The code, the email and the notice version must all match. 5 wrong tries lock the code.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = GuardianApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final guardianApproveBody = GuardianApproveBody(); // GuardianApproveBody | 

try {
    final result = api_instance.approveGuardianRequest(idempotencyKey, guardianApproveBody);
    print(result);
} catch (e) {
    print('Exception when calling GuardianApi->approveGuardianRequest: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **guardianApproveBody** | [**GuardianApproveBody**](GuardianApproveBody.md)|  | [optional] 

### Return type

[**GuardianApproved**](GuardianApproved.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createGuardianRequest**
> GuardianRequestCreated createGuardianRequest(idempotencyKey, createGuardianRequestBody)

A young person aged 13 to 17 asks a guardian to approve. Emails the guardian a one-time approval code. Stores no account. Answers the same whether or not the guardian email has an account.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = GuardianApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final createGuardianRequestBody = CreateGuardianRequestBody(); // CreateGuardianRequestBody | 

try {
    final result = api_instance.createGuardianRequest(idempotencyKey, createGuardianRequestBody);
    print(result);
} catch (e) {
    print('Exception when calling GuardianApi->createGuardianRequest: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **createGuardianRequestBody** | [**CreateGuardianRequestBody**](CreateGuardianRequestBody.md)|  | [optional] 

### Return type

[**GuardianRequestCreated**](GuardianRequestCreated.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **declineGuardianRequest**
> DeclineGuardianRequest200Response declineGuardianRequest(idempotencyKey, guardianDeclineBody)

The guardian says no. The pending request is erased at once.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = GuardianApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final guardianDeclineBody = GuardianDeclineBody(); // GuardianDeclineBody | 

try {
    final result = api_instance.declineGuardianRequest(idempotencyKey, guardianDeclineBody);
    print(result);
} catch (e) {
    print('Exception when calling GuardianApi->declineGuardianRequest: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **guardianDeclineBody** | [**GuardianDeclineBody**](GuardianDeclineBody.md)|  | [optional] 

### Return type

[**DeclineGuardianRequest200Response**](DeclineGuardianRequest200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deleteGuardianChild**
> GuardianDeleteChildResult deleteGuardianChild(childId, idempotencyKey, guardianDeleteChildBody)

Withdraw consent and delete the child's account (7-day grace like any deletion; the account is closed at once). Needs the emailed code (OTP purpose guardian_action).

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = GuardianApi();
final childId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final guardianDeleteChildBody = GuardianDeleteChildBody(); // GuardianDeleteChildBody | 

try {
    final result = api_instance.deleteGuardianChild(childId, idempotencyKey, guardianDeleteChildBody);
    print(result);
} catch (e) {
    print('Exception when calling GuardianApi->deleteGuardianChild: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **childId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **guardianDeleteChildBody** | [**GuardianDeleteChildBody**](GuardianDeleteChildBody.md)|  | [optional] 

### Return type

[**GuardianDeleteChildResult**](GuardianDeleteChildResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deskGuardianLink**
> DeskGuardianLink deskGuardianLink(childId)

Guardian link state for a child account (SUPPORT_AGENT or ADMIN). No guardian email or name.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = GuardianApi();
final childId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.deskGuardianLink(childId);
    print(result);
} catch (e) {
    print('Exception when calling GuardianApi->deskGuardianLink: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **childId** | **String**|  | 

### Return type

[**DeskGuardianLink**](DeskGuardianLink.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deskGuardianRevoke**
> DeskGuardianLink deskGuardianRevoke(childId, idempotencyKey, deskGuardianRevokeBody)

Revoke a guardian link on the guardian's request: the child's account is closed and scheduled for deletion. Audited with the reason.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = GuardianApi();
final childId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskGuardianRevokeBody = DeskGuardianRevokeBody(); // DeskGuardianRevokeBody | 

try {
    final result = api_instance.deskGuardianRevoke(childId, idempotencyKey, deskGuardianRevokeBody);
    print(result);
} catch (e) {
    print('Exception when calling GuardianApi->deskGuardianRevoke: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **childId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **deskGuardianRevokeBody** | [**DeskGuardianRevokeBody**](DeskGuardianRevokeBody.md)|  | [optional] 

### Return type

[**DeskGuardianLink**](DeskGuardianLink.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getGuardianChildSummary**
> GuardianChildSummary getGuardianChildSummary(childId)

Study hours, lamps and last active. Never messages, posts or answers.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = GuardianApi();
final childId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.getGuardianChildSummary(childId);
    print(result);
} catch (e) {
    print('Exception when calling GuardianApi->getGuardianChildSummary: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **childId** | **String**|  | 

### Return type

[**GuardianChildSummary**](GuardianChildSummary.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getGuardianNotice**
> GuardianNotice getGuardianNotice()

The consent notice a guardian reads before approving. Versioned; the version is sent back when approving.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = GuardianApi();

try {
    final result = api_instance.getGuardianNotice();
    print(result);
} catch (e) {
    print('Exception when calling GuardianApi->getGuardianNotice: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**GuardianNotice**](GuardianNotice.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getGuardianRequestStatus**
> GuardianRequestStatus getGuardianRequestStatus(xGuardianPairing)

Has the guardian approved yet? The X-Guardian-Pairing header carries '<requestId>.<secret>'.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = GuardianApi();
final xGuardianPairing = xGuardianPairing_example; // String | 

try {
    final result = api_instance.getGuardianRequestStatus(xGuardianPairing);
    print(result);
} catch (e) {
    print('Exception when calling GuardianApi->getGuardianRequestStatus: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **xGuardianPairing** | **String**|  | 

### Return type

[**GuardianRequestStatus**](GuardianRequestStatus.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getMyGuardian**
> MyGuardian getMyGuardian()

For an under-18 account: has a guardian approved, and until when the account is restricted.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = GuardianApi();

try {
    final result = api_instance.getMyGuardian();
    print(result);
} catch (e) {
    print('Exception when calling GuardianApi->getMyGuardian: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**MyGuardian**](MyGuardian.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listGuardianChildren**
> GuardianChildList listGuardianChildren()

The young people this person has approved.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = GuardianApi();

try {
    final result = api_instance.listGuardianChildren();
    print(result);
} catch (e) {
    print('Exception when calling GuardianApi->listGuardianChildren: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**GuardianChildList**](GuardianChildList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **pauseGuardianChild**
> GuardianChild pauseGuardianChild(childId, idempotencyKey)

Pause the account: the child is signed out and cannot sign in until it is resumed.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = GuardianApi();
final childId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.pauseGuardianChild(childId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling GuardianApi->pauseGuardianChild: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **childId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**GuardianChild**](GuardianChild.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **resumeGuardianChild**
> GuardianChild resumeGuardianChild(childId, idempotencyKey)

Resume a paused account.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = GuardianApi();
final childId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.resumeGuardianChild(childId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling GuardianApi->resumeGuardianChild: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **childId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**GuardianChild**](GuardianChild.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

