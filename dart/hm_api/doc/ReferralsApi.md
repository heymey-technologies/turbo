# hm_api.api.ReferralsApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**claimReferral**](ReferralsApi.md#claimreferral) | **POST** /v1/referrals/claim | Use a friend's invite code once, soon after signing up. Not your own code; guests cannot claim.
[**getMyReferral**](ReferralsApi.md#getmyreferral) | **GET** /v1/me/referral | My invite code and link, and how my invites are going. Checks and pays rewards that are due (Points only).


# **claimReferral**
> ClaimReferralResult claimReferral(idempotencyKey, claimReferralBody)

Use a friend's invite code once, soon after signing up. Not your own code; guests cannot claim.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ReferralsApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final claimReferralBody = ClaimReferralBody(); // ClaimReferralBody | 

try {
    final result = api_instance.claimReferral(idempotencyKey, claimReferralBody);
    print(result);
} catch (e) {
    print('Exception when calling ReferralsApi->claimReferral: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **claimReferralBody** | [**ClaimReferralBody**](ClaimReferralBody.md)|  | [optional] 

### Return type

[**ClaimReferralResult**](ClaimReferralResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getMyReferral**
> MyReferral getMyReferral()

My invite code and link, and how my invites are going. Checks and pays rewards that are due (Points only).

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ReferralsApi();

try {
    final result = api_instance.getMyReferral();
    print(result);
} catch (e) {
    print('Exception when calling ReferralsApi->getMyReferral: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**MyReferral**](MyReferral.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

