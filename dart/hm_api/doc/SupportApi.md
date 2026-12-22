# hm_api.api.SupportApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**deleteSavedReply**](SupportApi.md#deletesavedreply) | **POST** /v1/desk/support/saved-replies/{replyId}/delete | Delete a saved reply. Audited. Role SUPPORT_AGENT or ADMIN.
[**myTicket**](SupportApi.md#myticket) | **GET** /v1/support/tickets/{ticketId} | One of my help requests with replies (internal notes are never included).
[**myTickets**](SupportApi.md#mytickets) | **GET** /v1/support/tickets | My help requests, newest first.
[**openTicket**](SupportApi.md#openticket) | **POST** /v1/support/tickets | Ask for help. Billing requests start at high priority. Never include card details.
[**replyToMyTicket**](SupportApi.md#replytomyticket) | **POST** /v1/support/tickets/{ticketId}/replies | Reply to my help request. Reopens a solved request.
[**requestHelpImageUpload**](SupportApi.md#requesthelpimageupload) | **POST** /v1/support/images | A signed upload URL for one Help photo (jpeg, png or webp, up to 5 MB, up to 3 per request). Claimed when the request or reply is sent.
[**saveSavedReply**](SupportApi.md#savesavedreply) | **POST** /v1/desk/support/saved-replies | Create or edit a saved reply. Audited. Role SUPPORT_AGENT or ADMIN.
[**savedReplies**](SupportApi.md#savedreplies) | **GET** /v1/desk/support/saved-replies | Saved replies, most used first. Role SUPPORT_AGENT or ADMIN.
[**supportInbox**](SupportApi.md#supportinbox) | **GET** /v1/desk/support/tickets | Support inbox. Role SUPPORT_AGENT or ADMIN.
[**supportReply**](SupportApi.md#supportreply) | **POST** /v1/desk/support/tickets/{ticketId}/replies | Reply to the user, or add an internal note. Can solve the ticket. Audited. Role SUPPORT_AGENT or ADMIN.
[**supportRevealEmail**](SupportApi.md#supportrevealemail) | **POST** /v1/desk/support/tickets/{ticketId}/reveal-email | Show the user's email to the agent. Audited. Role SUPPORT_AGENT or ADMIN.
[**supportSummary**](SupportApi.md#supportsummary) | **GET** /v1/desk/support/summary | Support counts and median first reply this week. Role SUPPORT_AGENT or ADMIN.
[**supportTicket**](SupportApi.md#supportticket) | **GET** /v1/desk/support/tickets/{ticketId} | One ticket with internal notes; the user's email is masked. Role SUPPORT_AGENT or ADMIN.
[**supportUpdate**](SupportApi.md#supportupdate) | **POST** /v1/desk/support/tickets/update | Assign, unassign, set status or priority on one or more tickets. Audited. Role SUPPORT_AGENT or ADMIN.


# **deleteSavedReply**
> ReplyDeleted deleteSavedReply(replyId, idempotencyKey)

Delete a saved reply. Audited. Role SUPPORT_AGENT or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SupportApi();
final replyId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.deleteSavedReply(replyId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling SupportApi->deleteSavedReply: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **replyId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**ReplyDeleted**](ReplyDeleted.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **myTicket**
> MyTicketThread myTicket(ticketId)

One of my help requests with replies (internal notes are never included).

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SupportApi();
final ticketId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.myTicket(ticketId);
    print(result);
} catch (e) {
    print('Exception when calling SupportApi->myTicket: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ticketId** | **String**|  | 

### Return type

[**MyTicketThread**](MyTicketThread.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **myTickets**
> MyTickets myTickets()

My help requests, newest first.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SupportApi();

try {
    final result = api_instance.myTickets();
    print(result);
} catch (e) {
    print('Exception when calling SupportApi->myTickets: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**MyTickets**](MyTickets.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **openTicket**
> MyTicketThread openTicket(idempotencyKey, openTicketBody)

Ask for help. Billing requests start at high priority. Never include card details.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SupportApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final openTicketBody = OpenTicketBody(); // OpenTicketBody | 

try {
    final result = api_instance.openTicket(idempotencyKey, openTicketBody);
    print(result);
} catch (e) {
    print('Exception when calling SupportApi->openTicket: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **openTicketBody** | [**OpenTicketBody**](OpenTicketBody.md)|  | [optional] 

### Return type

[**MyTicketThread**](MyTicketThread.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **replyToMyTicket**
> MyTicketThread replyToMyTicket(ticketId, idempotencyKey, ticketReplyBody)

Reply to my help request. Reopens a solved request.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SupportApi();
final ticketId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final ticketReplyBody = TicketReplyBody(); // TicketReplyBody | 

try {
    final result = api_instance.replyToMyTicket(ticketId, idempotencyKey, ticketReplyBody);
    print(result);
} catch (e) {
    print('Exception when calling SupportApi->replyToMyTicket: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ticketId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **ticketReplyBody** | [**TicketReplyBody**](TicketReplyBody.md)|  | [optional] 

### Return type

[**MyTicketThread**](MyTicketThread.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **requestHelpImageUpload**
> TicketImageUpload requestHelpImageUpload(ticketImageUploadBody)

A signed upload URL for one Help photo (jpeg, png or webp, up to 5 MB, up to 3 per request). Claimed when the request or reply is sent.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SupportApi();
final ticketImageUploadBody = TicketImageUploadBody(); // TicketImageUploadBody | 

try {
    final result = api_instance.requestHelpImageUpload(ticketImageUploadBody);
    print(result);
} catch (e) {
    print('Exception when calling SupportApi->requestHelpImageUpload: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ticketImageUploadBody** | [**TicketImageUploadBody**](TicketImageUploadBody.md)|  | [optional] 

### Return type

[**TicketImageUpload**](TicketImageUpload.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **saveSavedReply**
> SavedReply saveSavedReply(idempotencyKey, saveReplyBody)

Create or edit a saved reply. Audited. Role SUPPORT_AGENT or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SupportApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final saveReplyBody = SaveReplyBody(); // SaveReplyBody | 

try {
    final result = api_instance.saveSavedReply(idempotencyKey, saveReplyBody);
    print(result);
} catch (e) {
    print('Exception when calling SupportApi->saveSavedReply: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **saveReplyBody** | [**SaveReplyBody**](SaveReplyBody.md)|  | [optional] 

### Return type

[**SavedReply**](SavedReply.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **savedReplies**
> SavedReplies savedReplies()

Saved replies, most used first. Role SUPPORT_AGENT or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SupportApi();

try {
    final result = api_instance.savedReplies();
    print(result);
} catch (e) {
    print('Exception when calling SupportApi->savedReplies: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**SavedReplies**](SavedReplies.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **supportInbox**
> SupportInbox supportInbox(view, category, offset, limit)

Support inbox. Role SUPPORT_AGENT or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SupportApi();
final view = view_example; // String | 
final category = ; // TicketCategory | 
final offset = 56; // int | 
final limit = 56; // int | 

try {
    final result = api_instance.supportInbox(view, category, offset, limit);
    print(result);
} catch (e) {
    print('Exception when calling SupportApi->supportInbox: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **view** | **String**|  | [optional] [default to 'open']
 **category** | [**TicketCategory**](.md)|  | [optional] 
 **offset** | **int**|  | [optional] [default to 0]
 **limit** | **int**|  | [optional] [default to 30]

### Return type

[**SupportInbox**](SupportInbox.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **supportReply**
> DeskTicket supportReply(ticketId, idempotencyKey, deskReplyBody)

Reply to the user, or add an internal note. Can solve the ticket. Audited. Role SUPPORT_AGENT or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SupportApi();
final ticketId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskReplyBody = DeskReplyBody(); // DeskReplyBody | 

try {
    final result = api_instance.supportReply(ticketId, idempotencyKey, deskReplyBody);
    print(result);
} catch (e) {
    print('Exception when calling SupportApi->supportReply: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ticketId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **deskReplyBody** | [**DeskReplyBody**](DeskReplyBody.md)|  | [optional] 

### Return type

[**DeskTicket**](DeskTicket.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **supportRevealEmail**
> RevealedEmail supportRevealEmail(ticketId, idempotencyKey)

Show the user's email to the agent. Audited. Role SUPPORT_AGENT or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SupportApi();
final ticketId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.supportRevealEmail(ticketId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling SupportApi->supportRevealEmail: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ticketId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**RevealedEmail**](RevealedEmail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **supportSummary**
> SupportSummary supportSummary()

Support counts and median first reply this week. Role SUPPORT_AGENT or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SupportApi();

try {
    final result = api_instance.supportSummary();
    print(result);
} catch (e) {
    print('Exception when calling SupportApi->supportSummary: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**SupportSummary**](SupportSummary.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **supportTicket**
> DeskTicket supportTicket(ticketId)

One ticket with internal notes; the user's email is masked. Role SUPPORT_AGENT or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SupportApi();
final ticketId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.supportTicket(ticketId);
    print(result);
} catch (e) {
    print('Exception when calling SupportApi->supportTicket: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ticketId** | **String**|  | 

### Return type

[**DeskTicket**](DeskTicket.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **supportUpdate**
> TicketUpdated supportUpdate(idempotencyKey, ticketUpdateBody)

Assign, unassign, set status or priority on one or more tickets. Audited. Role SUPPORT_AGENT or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SupportApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final ticketUpdateBody = TicketUpdateBody(); // TicketUpdateBody | 

try {
    final result = api_instance.supportUpdate(idempotencyKey, ticketUpdateBody);
    print(result);
} catch (e) {
    print('Exception when calling SupportApi->supportUpdate: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **ticketUpdateBody** | [**TicketUpdateBody**](TicketUpdateBody.md)|  | [optional] 

### Return type

[**TicketUpdated**](TicketUpdated.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

