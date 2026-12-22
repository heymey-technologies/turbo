# hm_api.api.InstitutionsApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**acceptInstitutionInvite**](InstitutionsApi.md#acceptinstitutioninvite) | **POST** /v1/institution-invites/accept | The signed-in invitee accepts. The signed-in email must be the invited one. Works once.
[**addDeskInstitutionAdmin**](InstitutionsApi.md#adddeskinstitutionadmin) | **POST** /v1/desk/institutions/{institutionId}/admins | Role ADMIN. Make a person an admin of this institution only. Audited.
[**cancelDeskSeatPlan**](InstitutionsApi.md#canceldeskseatplan) | **POST** /v1/desk/institutions/{institutionId}/seat-plans/{planId}/cancel | Role ADMIN. Cancel a seat plan: its seats are removed and their Pro from the seat is revoked. Audited.
[**checkoutSeatPlan**](InstitutionsApi.md#checkoutseatplan) | **POST** /v1/institutes/{institutionId}/seat-plans/checkout | INSTITUTION_ADMIN of this institution, or ADMIN. Creates a Razorpay order for seats x months at the Desk seat price (never an amount from the app). The plan stays pending, with no seats, until the payment is confirmed; then it starts and a receipt is issued to the institution. The buyer gets no Pro.
[**createDeskBatch**](InstitutionsApi.md#createdeskbatch) | **POST** /v1/desk/institutions/{institutionId}/batches | Create a batch with its first invite code. ADMIN, or an INSTITUTION_ADMIN of this institution. Audited.
[**createDeskInstitution**](InstitutionsApi.md#createdeskinstitution) | **POST** /v1/desk/institutions | Role ADMIN. Create an institution. Audited.
[**createDeskSeatPlan**](InstitutionsApi.md#createdeskseatplan) | **POST** /v1/desk/institutions/{institutionId}/seat-plans | Role ADMIN. Record a seat plan after an invoice or offline payment. Audited. Price falls back to seats x the Desk default seat price.
[**exportDeskBatchProgress**](InstitutionsApi.md#exportdeskbatchprogress) | **GET** /v1/desk/institutions/{institutionId}/batches/{batchId}/export | The same progress as plain-text CSV: consenting learners only, display names only. Audited.
[**getDeskBatchProgress**](InstitutionsApi.md#getdeskbatchprogress) | **GET** /v1/desk/institutions/{institutionId}/batches/{batchId}/progress | This week's batch totals and one row per learner who agreed to share. Display names only. Audited.
[**getDeskInstitution**](InstitutionsApi.md#getdeskinstitution) | **GET** /v1/desk/institutions/{institutionId} | Batches, seat plans, seat usage and admins. ADMIN, or an INSTITUTION_ADMIN of this institution.
[**getDeskInstitutionOnboarding**](InstitutionsApi.md#getdeskinstitutiononboarding) | **GET** /v1/desk/institutions/{institutionId}/onboarding | Onboarding status (invited, accepted, active) and the invitations of one institution.
[**getMyInstitute**](InstitutionsApi.md#getmyinstitute) | **GET** /v1/me/institute | My institute batch and what it can see, or null when I am not in one.
[**inviteDeskInstitutionPerson**](InstitutionsApi.md#invitedeskinstitutionperson) | **POST** /v1/desk/institutions/{institutionId}/invites | Invite an administrator (ADMIN only) or a mentor by email. Audited.
[**joinInstitute**](InstitutionsApi.md#joininstitute) | **POST** /v1/institutes/join | Join a batch with an institute code. Needs consent = true and the current notice version. Sharing starts only now.
[**leaveInstitute**](InstitutionsApi.md#leaveinstitute) | **POST** /v1/me/institute/leave | Leave my institute batch. Sharing stops at once and the institute seat's Pro ends.
[**listDeskInstitutions**](InstitutionsApi.md#listdeskinstitutions) | **GET** /v1/desk/institutions | ADMIN: every institution. INSTITUTION_ADMIN: only the institutions they administer.
[**onboardDeskInstitution**](InstitutionsApi.md#onboarddeskinstitution) | **POST** /v1/desk/institutions/onboard | Role ADMIN. Create an institution with its administrator contact, optional first seat plan and mentors, and email each invitation with a single-use, expiring set-up link. Audited.
[**previewInstituteCode**](InstitutionsApi.md#previewinstitutecode) | **POST** /v1/institutes/preview | Look up an institute code: which institute and batch it is for, and exactly what would be shared. Nothing is joined.
[**previewInstitutionInvite**](InstitutionsApi.md#previewinstitutioninvite) | **POST** /v1/institution-invites/preview | What the set-up page shows before sign-in: the institution, the role and a masked email. The token is in the body, never the URL.
[**removeDeskInstitutionAdmin**](InstitutionsApi.md#removedeskinstitutionadmin) | **POST** /v1/desk/institutions/{institutionId}/admins/{userId}/remove | Role ADMIN. Take away a person's admin access to this institution. Audited.
[**removeDeskSeat**](InstitutionsApi.md#removedeskseat) | **POST** /v1/desk/institutions/{institutionId}/seats/{seatId}/remove | Remove a learner's seat. ADMIN, or an INSTITUTION_ADMIN of this institution. Sharing stops and the seat's Pro is revoked. Audited.
[**resendDeskInstitutionInvite**](InstitutionsApi.md#resenddeskinstitutioninvite) | **POST** /v1/desk/institutions/{institutionId}/invites/{inviteId}/resend | Send the invitation again with a fresh link. The earlier link stops working. Audited.
[**revokeDeskInstitutionInvite**](InstitutionsApi.md#revokedeskinstitutioninvite) | **POST** /v1/desk/institutions/{institutionId}/invites/{inviteId}/revoke | Cancel an invitation; its link stops working. Audited.
[**rotateDeskBatchInvite**](InstitutionsApi.md#rotatedeskbatchinvite) | **POST** /v1/desk/institutions/{institutionId}/batches/{batchId}/invite | Make a new invite code for a batch. The old one stops working. Audited.
[**updateDeskBatch**](InstitutionsApi.md#updatedeskbatch) | **POST** /v1/desk/institutions/{institutionId}/batches/{batchId} | Rename, change the exam date, or archive a batch. Archiving revokes its invite code. Audited.
[**updateDeskInstitution**](InstitutionsApi.md#updatedeskinstitution) | **POST** /v1/desk/institutions/{institutionId} | Role ADMIN. Edit contact details or suspend or reactivate. Suspending ends no seat; it stops new joins. Audited.


# **acceptInstitutionInvite**
> InviteAccepted acceptInstitutionInvite(idempotencyKey, invitePreviewBody)

The signed-in invitee accepts. The signed-in email must be the invited one. Works once.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final invitePreviewBody = InvitePreviewBody(); // InvitePreviewBody | 

try {
    final result = api_instance.acceptInstitutionInvite(idempotencyKey, invitePreviewBody);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->acceptInstitutionInvite: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **invitePreviewBody** | [**InvitePreviewBody**](InvitePreviewBody.md)|  | [optional] 

### Return type

[**InviteAccepted**](InviteAccepted.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **addDeskInstitutionAdmin**
> InstitutionOk addDeskInstitutionAdmin(institutionId, idempotencyKey, addInstitutionAdminBody)

Role ADMIN. Make a person an admin of this institution only. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final addInstitutionAdminBody = AddInstitutionAdminBody(); // AddInstitutionAdminBody | 

try {
    final result = api_instance.addDeskInstitutionAdmin(institutionId, idempotencyKey, addInstitutionAdminBody);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->addDeskInstitutionAdmin: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **addInstitutionAdminBody** | [**AddInstitutionAdminBody**](AddInstitutionAdminBody.md)|  | [optional] 

### Return type

[**InstitutionOk**](InstitutionOk.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **cancelDeskSeatPlan**
> InstitutionOk cancelDeskSeatPlan(institutionId, planId, idempotencyKey)

Role ADMIN. Cancel a seat plan: its seats are removed and their Pro from the seat is revoked. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final planId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.cancelDeskSeatPlan(institutionId, planId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->cancelDeskSeatPlan: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **planId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**InstitutionOk**](InstitutionOk.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **checkoutSeatPlan**
> SeatPlanCheckout checkoutSeatPlan(institutionId, idempotencyKey, seatPlanCheckoutBody)

INSTITUTION_ADMIN of this institution, or ADMIN. Creates a Razorpay order for seats x months at the Desk seat price (never an amount from the app). The plan stays pending, with no seats, until the payment is confirmed; then it starts and a receipt is issued to the institution. The buyer gets no Pro.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final seatPlanCheckoutBody = SeatPlanCheckoutBody(); // SeatPlanCheckoutBody | 

try {
    final result = api_instance.checkoutSeatPlan(institutionId, idempotencyKey, seatPlanCheckoutBody);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->checkoutSeatPlan: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **seatPlanCheckoutBody** | [**SeatPlanCheckoutBody**](SeatPlanCheckoutBody.md)|  | [optional] 

### Return type

[**SeatPlanCheckout**](SeatPlanCheckout.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createDeskBatch**
> InstituteBatch createDeskBatch(institutionId, idempotencyKey, createBatchBody)

Create a batch with its first invite code. ADMIN, or an INSTITUTION_ADMIN of this institution. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final createBatchBody = CreateBatchBody(); // CreateBatchBody | 

try {
    final result = api_instance.createDeskBatch(institutionId, idempotencyKey, createBatchBody);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->createDeskBatch: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **createBatchBody** | [**CreateBatchBody**](CreateBatchBody.md)|  | [optional] 

### Return type

[**InstituteBatch**](InstituteBatch.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createDeskInstitution**
> InstitutionDetail createDeskInstitution(idempotencyKey, createInstitutionBody)

Role ADMIN. Create an institution. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final createInstitutionBody = CreateInstitutionBody(); // CreateInstitutionBody | 

try {
    final result = api_instance.createDeskInstitution(idempotencyKey, createInstitutionBody);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->createDeskInstitution: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **createInstitutionBody** | [**CreateInstitutionBody**](CreateInstitutionBody.md)|  | [optional] 

### Return type

[**InstitutionDetail**](InstitutionDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createDeskSeatPlan**
> SeatPlanRow createDeskSeatPlan(institutionId, idempotencyKey, createSeatPlanBody)

Role ADMIN. Record a seat plan after an invoice or offline payment. Audited. Price falls back to seats x the Desk default seat price.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final createSeatPlanBody = CreateSeatPlanBody(); // CreateSeatPlanBody | 

try {
    final result = api_instance.createDeskSeatPlan(institutionId, idempotencyKey, createSeatPlanBody);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->createDeskSeatPlan: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **createSeatPlanBody** | [**CreateSeatPlanBody**](CreateSeatPlanBody.md)|  | [optional] 

### Return type

[**SeatPlanRow**](SeatPlanRow.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **exportDeskBatchProgress**
> BatchProgressExport exportDeskBatchProgress(institutionId, batchId)

The same progress as plain-text CSV: consenting learners only, display names only. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final batchId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.exportDeskBatchProgress(institutionId, batchId);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->exportDeskBatchProgress: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **batchId** | **String**|  | 

### Return type

[**BatchProgressExport**](BatchProgressExport.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getDeskBatchProgress**
> BatchProgress getDeskBatchProgress(institutionId, batchId)

This week's batch totals and one row per learner who agreed to share. Display names only. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final batchId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.getDeskBatchProgress(institutionId, batchId);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->getDeskBatchProgress: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **batchId** | **String**|  | 

### Return type

[**BatchProgress**](BatchProgress.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getDeskInstitution**
> InstitutionDetail getDeskInstitution(institutionId)

Batches, seat plans, seat usage and admins. ADMIN, or an INSTITUTION_ADMIN of this institution.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.getDeskInstitution(institutionId);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->getDeskInstitution: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 

### Return type

[**InstitutionDetail**](InstitutionDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getDeskInstitutionOnboarding**
> InstitutionOnboarding getDeskInstitutionOnboarding(institutionId)

Onboarding status (invited, accepted, active) and the invitations of one institution.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.getDeskInstitutionOnboarding(institutionId);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->getDeskInstitutionOnboarding: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 

### Return type

[**InstitutionOnboarding**](InstitutionOnboarding.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getMyInstitute**
> MyInstituteResponse getMyInstitute()

My institute batch and what it can see, or null when I am not in one.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();

try {
    final result = api_instance.getMyInstitute();
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->getMyInstitute: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**MyInstituteResponse**](MyInstituteResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **inviteDeskInstitutionPerson**
> InstitutionInviteSent inviteDeskInstitutionPerson(institutionId, idempotencyKey, institutionInviteBody)

Invite an administrator (ADMIN only) or a mentor by email. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final institutionInviteBody = InstitutionInviteBody(); // InstitutionInviteBody | 

try {
    final result = api_instance.inviteDeskInstitutionPerson(institutionId, idempotencyKey, institutionInviteBody);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->inviteDeskInstitutionPerson: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **institutionInviteBody** | [**InstitutionInviteBody**](InstitutionInviteBody.md)|  | [optional] 

### Return type

[**InstitutionInviteSent**](InstitutionInviteSent.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **joinInstitute**
> MyInstituteResponse joinInstitute(idempotencyKey, joinInstituteBody)

Join a batch with an institute code. Needs consent = true and the current notice version. Sharing starts only now.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final joinInstituteBody = JoinInstituteBody(); // JoinInstituteBody | 

try {
    final result = api_instance.joinInstitute(idempotencyKey, joinInstituteBody);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->joinInstitute: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **joinInstituteBody** | [**JoinInstituteBody**](JoinInstituteBody.md)|  | [optional] 

### Return type

[**MyInstituteResponse**](MyInstituteResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **leaveInstitute**
> LeaveInstituteResult leaveInstitute(idempotencyKey)

Leave my institute batch. Sharing stops at once and the institute seat's Pro ends.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.leaveInstitute(idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->leaveInstitute: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 

### Return type

[**LeaveInstituteResult**](LeaveInstituteResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDeskInstitutions**
> InstitutionList listDeskInstitutions()

ADMIN: every institution. INSTITUTION_ADMIN: only the institutions they administer.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();

try {
    final result = api_instance.listDeskInstitutions();
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->listDeskInstitutions: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**InstitutionList**](InstitutionList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **onboardDeskInstitution**
> OnboardInstitutionResult onboardDeskInstitution(idempotencyKey, onboardInstitutionBody)

Role ADMIN. Create an institution with its administrator contact, optional first seat plan and mentors, and email each invitation with a single-use, expiring set-up link. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final onboardInstitutionBody = OnboardInstitutionBody(); // OnboardInstitutionBody | 

try {
    final result = api_instance.onboardDeskInstitution(idempotencyKey, onboardInstitutionBody);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->onboardDeskInstitution: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **onboardInstitutionBody** | [**OnboardInstitutionBody**](OnboardInstitutionBody.md)|  | [optional] 

### Return type

[**OnboardInstitutionResult**](OnboardInstitutionResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **previewInstituteCode**
> InstitutePreview previewInstituteCode(instituteCodeBody)

Look up an institute code: which institute and batch it is for, and exactly what would be shared. Nothing is joined.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final instituteCodeBody = InstituteCodeBody(); // InstituteCodeBody | 

try {
    final result = api_instance.previewInstituteCode(instituteCodeBody);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->previewInstituteCode: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **instituteCodeBody** | [**InstituteCodeBody**](InstituteCodeBody.md)|  | [optional] 

### Return type

[**InstitutePreview**](InstitutePreview.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **previewInstitutionInvite**
> InvitePreview previewInstitutionInvite(invitePreviewBody)

What the set-up page shows before sign-in: the institution, the role and a masked email. The token is in the body, never the URL.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = InstitutionsApi();
final invitePreviewBody = InvitePreviewBody(); // InvitePreviewBody | 

try {
    final result = api_instance.previewInstitutionInvite(invitePreviewBody);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->previewInstitutionInvite: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **invitePreviewBody** | [**InvitePreviewBody**](InvitePreviewBody.md)|  | [optional] 

### Return type

[**InvitePreview**](InvitePreview.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **removeDeskInstitutionAdmin**
> InstitutionOk removeDeskInstitutionAdmin(institutionId, userId, idempotencyKey)

Role ADMIN. Take away a person's admin access to this institution. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final userId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.removeDeskInstitutionAdmin(institutionId, userId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->removeDeskInstitutionAdmin: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **userId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**InstitutionOk**](InstitutionOk.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **removeDeskSeat**
> InstitutionOk removeDeskSeat(institutionId, seatId, idempotencyKey)

Remove a learner's seat. ADMIN, or an INSTITUTION_ADMIN of this institution. Sharing stops and the seat's Pro is revoked. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final seatId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.removeDeskSeat(institutionId, seatId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->removeDeskSeat: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **seatId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**InstitutionOk**](InstitutionOk.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **resendDeskInstitutionInvite**
> InstitutionInviteSent resendDeskInstitutionInvite(institutionId, inviteId, idempotencyKey)

Send the invitation again with a fresh link. The earlier link stops working. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final inviteId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.resendDeskInstitutionInvite(institutionId, inviteId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->resendDeskInstitutionInvite: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **inviteId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**InstitutionInviteSent**](InstitutionInviteSent.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **revokeDeskInstitutionInvite**
> InstitutionInviteRevoked revokeDeskInstitutionInvite(institutionId, inviteId, idempotencyKey)

Cancel an invitation; its link stops working. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final inviteId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.revokeDeskInstitutionInvite(institutionId, inviteId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->revokeDeskInstitutionInvite: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **inviteId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**InstitutionInviteRevoked**](InstitutionInviteRevoked.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **rotateDeskBatchInvite**
> InstituteBatch rotateDeskBatchInvite(institutionId, batchId, idempotencyKey, rotateInviteBody)

Make a new invite code for a batch. The old one stops working. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final batchId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final rotateInviteBody = RotateInviteBody(); // RotateInviteBody | 

try {
    final result = api_instance.rotateDeskBatchInvite(institutionId, batchId, idempotencyKey, rotateInviteBody);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->rotateDeskBatchInvite: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **batchId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **rotateInviteBody** | [**RotateInviteBody**](RotateInviteBody.md)|  | [optional] 

### Return type

[**InstituteBatch**](InstituteBatch.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateDeskBatch**
> InstituteBatch updateDeskBatch(institutionId, batchId, idempotencyKey, updateBatchBody)

Rename, change the exam date, or archive a batch. Archiving revokes its invite code. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final batchId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final updateBatchBody = UpdateBatchBody(); // UpdateBatchBody | 

try {
    final result = api_instance.updateDeskBatch(institutionId, batchId, idempotencyKey, updateBatchBody);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->updateDeskBatch: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **batchId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **updateBatchBody** | [**UpdateBatchBody**](UpdateBatchBody.md)|  | [optional] 

### Return type

[**InstituteBatch**](InstituteBatch.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateDeskInstitution**
> InstitutionDetail updateDeskInstitution(institutionId, idempotencyKey, updateInstitutionBody)

Role ADMIN. Edit contact details or suspend or reactivate. Suspending ends no seat; it stops new joins. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstitutionsApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final updateInstitutionBody = UpdateInstitutionBody(); // UpdateInstitutionBody | 

try {
    final result = api_instance.updateDeskInstitution(institutionId, idempotencyKey, updateInstitutionBody);
    print(result);
} catch (e) {
    print('Exception when calling InstitutionsApi->updateDeskInstitution: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **updateInstitutionBody** | [**UpdateInstitutionBody**](UpdateInstitutionBody.md)|  | [optional] 

### Return type

[**InstitutionDetail**](InstitutionDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

