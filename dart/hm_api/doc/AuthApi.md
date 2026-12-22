# hm_api.api.AuthApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**deleteAccount**](AuthApi.md#deleteaccount) | **POST** /v1/auth/delete-account | Confirm account deletion with a `delete_account` code. 7-day grace period (§38.7).
[**deletePasskey**](AuthApi.md#deletepasskey) | **DELETE** /v1/auth/passkeys/{credentialId} | Remove a passkey (a lost or replaced phone).
[**enrollDeskTotp**](AuthApi.md#enrolldesktotp) | **POST** /v1/auth/desk/totp/enroll | First Desk sign-in: create the authenticator secret for this staff/partner account.
[**getSignInMethods**](AuthApi.md#getsigninmethods) | **GET** /v1/auth/methods | Which sign-in options this server has configured.
[**listPasskeys**](AuthApi.md#listpasskeys) | **GET** /v1/auth/passkeys | This account's passkeys.
[**loginWithPassword**](AuthApi.md#loginwithpassword) | **POST** /v1/auth/password/login | Email + password. Same INVALID_CREDENTIALS answer for an unknown email or a wrong password.
[**logout**](AuthApi.md#logout) | **POST** /v1/auth/logout | End this session.
[**logoutAll**](AuthApi.md#logoutall) | **POST** /v1/auth/logout-all | Log out of all devices.
[**passkeyLogin**](AuthApi.md#passkeylogin) | **POST** /v1/auth/passkey/login | Finish a passkey sign-in.
[**passkeyLoginOptions**](AuthApi.md#passkeyloginoptions) | **POST** /v1/auth/passkey/login/options | Start a passkey sign-in (discoverable credentials, no email needed).
[**passkeyRegister**](AuthApi.md#passkeyregister) | **POST** /v1/auth/passkey/register | Finish adding a passkey.
[**passkeyRegisterOptions**](AuthApi.md#passkeyregisteroptions) | **POST** /v1/auth/passkey/register/options | Start adding a passkey to this account.
[**refreshSession**](AuthApi.md#refreshsession) | **POST** /v1/auth/refresh | Rotate the refresh token. Re-using an old one revokes the whole session family.
[**requestOtp**](AuthApi.md#requestotp) | **POST** /v1/auth/otp/request | Send a 6-digit code. The answer and its timing are the same whether or not the email has an account. Refusals are RATE_LIMITED (Retry-After), EMAIL_NOT_ALLOWED (throwaway or undeliverable domain), CHALLENGE_REQUIRED (web bot check) and EMAIL_QUOTA_EXHAUSTED (daily send budget used; use Google or a passkey).
[**resetPassword**](AuthApi.md#resetpassword) | **POST** /v1/auth/password/reset | Forgot password: a `password_reset` code + new password. Ends every other session and signs in here.
[**setPassword**](AuthApi.md#setpassword) | **POST** /v1/auth/password/set | Set the first password, right after the first email code. Change it later with the reset flow.
[**signInWithGoogle**](AuthApi.md#signinwithgoogle) | **POST** /v1/auth/google | Continue with Google: a verified Google ID token signs in, or creates the account for a new email.
[**startGuestSession**](AuthApi.md#startguestsession) | **POST** /v1/auth/guest | Try HeyMey without an email (18+ only). Guest sessions last 30 days; sign in with email to keep progress.
[**verifyDeskTotp**](AuthApi.md#verifydesktotp) | **POST** /v1/auth/desk/totp/verify | Complete Desk sign-in with the authenticator code.
[**verifyOtp**](AuthApi.md#verifyotp) | **POST** /v1/auth/otp/verify | Exchange email + code for a session bound to this device (or a Desk 2FA challenge). With a guest token it keeps the guest progress (see guestProgress).


# **deleteAccount**
> DeleteAccountResponse deleteAccount(idempotencyKey, deleteAccountBody)

Confirm account deletion with a `delete_account` code. 7-day grace period (§38.7).

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = AuthApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deleteAccountBody = DeleteAccountBody(); // DeleteAccountBody | 

try {
    final result = api_instance.deleteAccount(idempotencyKey, deleteAccountBody);
    print(result);
} catch (e) {
    print('Exception when calling AuthApi->deleteAccount: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deleteAccountBody** | [**DeleteAccountBody**](DeleteAccountBody.md)|  | [optional] 

### Return type

[**DeleteAccountResponse**](DeleteAccountResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deletePasskey**
> OkResponse deletePasskey(credentialId, idempotencyKey)

Remove a passkey (a lost or replaced phone).

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = AuthApi();
final credentialId = credentialId_example; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.deletePasskey(credentialId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling AuthApi->deletePasskey: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **credentialId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**OkResponse**](OkResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **enrollDeskTotp**
> DeskTotpEnrollResponse enrollDeskTotp(idempotencyKey, deskTotpEnrollBody)

First Desk sign-in: create the authenticator secret for this staff/partner account.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = AuthApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskTotpEnrollBody = DeskTotpEnrollBody(); // DeskTotpEnrollBody | 

try {
    final result = api_instance.enrollDeskTotp(idempotencyKey, deskTotpEnrollBody);
    print(result);
} catch (e) {
    print('Exception when calling AuthApi->enrollDeskTotp: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskTotpEnrollBody** | [**DeskTotpEnrollBody**](DeskTotpEnrollBody.md)|  | [optional] 

### Return type

[**DeskTotpEnrollResponse**](DeskTotpEnrollResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getSignInMethods**
> SignInMethods getSignInMethods()

Which sign-in options this server has configured.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = AuthApi();

try {
    final result = api_instance.getSignInMethods();
    print(result);
} catch (e) {
    print('Exception when calling AuthApi->getSignInMethods: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**SignInMethods**](SignInMethods.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listPasskeys**
> PasskeyList listPasskeys()

This account's passkeys.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = AuthApi();

try {
    final result = api_instance.listPasskeys();
    print(result);
} catch (e) {
    print('Exception when calling AuthApi->listPasskeys: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**PasskeyList**](PasskeyList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **loginWithPassword**
> OtpVerifyResponse loginWithPassword(idempotencyKey, passwordLoginBody)

Email + password. Same INVALID_CREDENTIALS answer for an unknown email or a wrong password.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = AuthApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final passwordLoginBody = PasswordLoginBody(); // PasswordLoginBody | 

try {
    final result = api_instance.loginWithPassword(idempotencyKey, passwordLoginBody);
    print(result);
} catch (e) {
    print('Exception when calling AuthApi->loginWithPassword: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **passwordLoginBody** | [**PasswordLoginBody**](PasswordLoginBody.md)|  | [optional] 

### Return type

[**OtpVerifyResponse**](OtpVerifyResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **logout**
> OkResponse logout(idempotencyKey)

End this session.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = AuthApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.logout(idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling AuthApi->logout: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 

### Return type

[**OkResponse**](OkResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **logoutAll**
> OkResponse logoutAll(idempotencyKey)

Log out of all devices.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = AuthApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.logoutAll(idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling AuthApi->logoutAll: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 

### Return type

[**OkResponse**](OkResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **passkeyLogin**
> SessionGranted passkeyLogin(idempotencyKey, passkeyLoginBody)

Finish a passkey sign-in.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = AuthApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final passkeyLoginBody = PasskeyLoginBody(); // PasskeyLoginBody | 

try {
    final result = api_instance.passkeyLogin(idempotencyKey, passkeyLoginBody);
    print(result);
} catch (e) {
    print('Exception when calling AuthApi->passkeyLogin: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **passkeyLoginBody** | [**PasskeyLoginBody**](PasskeyLoginBody.md)|  | [optional] 

### Return type

[**SessionGranted**](SessionGranted.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **passkeyLoginOptions**
> PasskeyOptions passkeyLoginOptions(idempotencyKey)

Start a passkey sign-in (discoverable credentials, no email needed).

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = AuthApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.passkeyLoginOptions(idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling AuthApi->passkeyLoginOptions: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 

### Return type

[**PasskeyOptions**](PasskeyOptions.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **passkeyRegister**
> PasskeyRegistered passkeyRegister(idempotencyKey, passkeyRegisterBody)

Finish adding a passkey.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = AuthApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final passkeyRegisterBody = PasskeyRegisterBody(); // PasskeyRegisterBody | 

try {
    final result = api_instance.passkeyRegister(idempotencyKey, passkeyRegisterBody);
    print(result);
} catch (e) {
    print('Exception when calling AuthApi->passkeyRegister: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **passkeyRegisterBody** | [**PasskeyRegisterBody**](PasskeyRegisterBody.md)|  | [optional] 

### Return type

[**PasskeyRegistered**](PasskeyRegistered.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **passkeyRegisterOptions**
> PasskeyOptions passkeyRegisterOptions(idempotencyKey)

Start adding a passkey to this account.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = AuthApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.passkeyRegisterOptions(idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling AuthApi->passkeyRegisterOptions: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 

### Return type

[**PasskeyOptions**](PasskeyOptions.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **refreshSession**
> TokenPair refreshSession(idempotencyKey, refreshBody)

Rotate the refresh token. Re-using an old one revokes the whole session family.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = AuthApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final refreshBody = RefreshBody(); // RefreshBody | 

try {
    final result = api_instance.refreshSession(idempotencyKey, refreshBody);
    print(result);
} catch (e) {
    print('Exception when calling AuthApi->refreshSession: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **refreshBody** | [**RefreshBody**](RefreshBody.md)|  | [optional] 

### Return type

[**TokenPair**](TokenPair.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **requestOtp**
> OtpRequestResponse requestOtp(idempotencyKey, otpRequestBody)

Send a 6-digit code. The answer and its timing are the same whether or not the email has an account. Refusals are RATE_LIMITED (Retry-After), EMAIL_NOT_ALLOWED (throwaway or undeliverable domain), CHALLENGE_REQUIRED (web bot check) and EMAIL_QUOTA_EXHAUSTED (daily send budget used; use Google or a passkey).

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = AuthApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final otpRequestBody = OtpRequestBody(); // OtpRequestBody | 

try {
    final result = api_instance.requestOtp(idempotencyKey, otpRequestBody);
    print(result);
} catch (e) {
    print('Exception when calling AuthApi->requestOtp: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **otpRequestBody** | [**OtpRequestBody**](OtpRequestBody.md)|  | [optional] 

### Return type

[**OtpRequestResponse**](OtpRequestResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **resetPassword**
> SessionGranted resetPassword(idempotencyKey, passwordResetBody)

Forgot password: a `password_reset` code + new password. Ends every other session and signs in here.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = AuthApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final passwordResetBody = PasswordResetBody(); // PasswordResetBody | 

try {
    final result = api_instance.resetPassword(idempotencyKey, passwordResetBody);
    print(result);
} catch (e) {
    print('Exception when calling AuthApi->resetPassword: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **passwordResetBody** | [**PasswordResetBody**](PasswordResetBody.md)|  | [optional] 

### Return type

[**SessionGranted**](SessionGranted.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setPassword**
> OkResponse setPassword(idempotencyKey, setPasswordBody)

Set the first password, right after the first email code. Change it later with the reset flow.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = AuthApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final setPasswordBody = SetPasswordBody(); // SetPasswordBody | 

try {
    final result = api_instance.setPassword(idempotencyKey, setPasswordBody);
    print(result);
} catch (e) {
    print('Exception when calling AuthApi->setPassword: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **setPasswordBody** | [**SetPasswordBody**](SetPasswordBody.md)|  | [optional] 

### Return type

[**OkResponse**](OkResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **signInWithGoogle**
> SessionGranted signInWithGoogle(idempotencyKey, googleSignInBody)

Continue with Google: a verified Google ID token signs in, or creates the account for a new email.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = AuthApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final googleSignInBody = GoogleSignInBody(); // GoogleSignInBody | 

try {
    final result = api_instance.signInWithGoogle(idempotencyKey, googleSignInBody);
    print(result);
} catch (e) {
    print('Exception when calling AuthApi->signInWithGoogle: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **googleSignInBody** | [**GoogleSignInBody**](GoogleSignInBody.md)|  | [optional] 

### Return type

[**SessionGranted**](SessionGranted.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **startGuestSession**
> TokenPair startGuestSession(idempotencyKey, guestSessionBody)

Try HeyMey without an email (18+ only). Guest sessions last 30 days; sign in with email to keep progress.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = AuthApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final guestSessionBody = GuestSessionBody(); // GuestSessionBody | 

try {
    final result = api_instance.startGuestSession(idempotencyKey, guestSessionBody);
    print(result);
} catch (e) {
    print('Exception when calling AuthApi->startGuestSession: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **guestSessionBody** | [**GuestSessionBody**](GuestSessionBody.md)|  | [optional] 

### Return type

[**TokenPair**](TokenPair.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **verifyDeskTotp**
> SessionGranted verifyDeskTotp(idempotencyKey, deskTotpVerifyBody)

Complete Desk sign-in with the authenticator code.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = AuthApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskTotpVerifyBody = DeskTotpVerifyBody(); // DeskTotpVerifyBody | 

try {
    final result = api_instance.verifyDeskTotp(idempotencyKey, deskTotpVerifyBody);
    print(result);
} catch (e) {
    print('Exception when calling AuthApi->verifyDeskTotp: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskTotpVerifyBody** | [**DeskTotpVerifyBody**](DeskTotpVerifyBody.md)|  | [optional] 

### Return type

[**SessionGranted**](SessionGranted.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **verifyOtp**
> OtpVerifyResponse verifyOtp(idempotencyKey, otpVerifyBody)

Exchange email + code for a session bound to this device (or a Desk 2FA challenge). With a guest token it keeps the guest progress (see guestProgress).

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = AuthApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final otpVerifyBody = OtpVerifyBody(); // OtpVerifyBody | 

try {
    final result = api_instance.verifyOtp(idempotencyKey, otpVerifyBody);
    print(result);
} catch (e) {
    print('Exception when calling AuthApi->verifyOtp: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **otpVerifyBody** | [**OtpVerifyBody**](OtpVerifyBody.md)|  | [optional] 

### Return type

[**OtpVerifyResponse**](OtpVerifyResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

