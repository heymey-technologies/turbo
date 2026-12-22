# hm_api.api.MessagesApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**createDirectChatImageUpload**](MessagesApi.md#createdirectchatimageupload) | **POST** /v1/chats/direct/{chatId}/images | A short-lived signed URL to upload one chat photo (jpeg, png or webp, up to 5 MB) to private storage. Send the returned imageId in the message.
[**deleteDirectChat**](MessagesApi.md#deletedirectchat) | **DELETE** /v1/chats/direct/{chatId} | Delete the chat for me. The other person keeps their copy; a new message from them brings the chat back.
[**deleteDirectMessage**](MessagesApi.md#deletedirectmessage) | **POST** /v1/chats/direct/messages/{messageId}/delete | Delete for me, or for everyone (the sender, within 48 hours; CHAT_DELETE_EXPIRED after that).
[**listDirectChats**](MessagesApi.md#listdirectchats) | **GET** /v1/chats/direct | My one-to-one chats with something to show: last message and unread count each, newest first. Polled about once a minute.
[**listDirectMessages**](MessagesApi.md#listdirectmessages) | **GET** /v1/chats/direct/{chatId}/messages | The newest 50 messages that have not disappeared, oldest first; `after` returns only newer ones.
[**markDirectChatRead**](MessagesApi.md#markdirectchatread) | **POST** /v1/chats/direct/{chatId}/read | Mark this chat read up to now (when it is opened).
[**openDirectChat**](MessagesApi.md#opendirectchat) | **POST** /v1/chats/direct | Open (or start) my chat with one person. Allowed between people who follow each other, or when they allow messages from anyone (DM_NOT_ALLOWED otherwise).
[**pinDirectMessage**](MessagesApi.md#pindirectmessage) | **POST** /v1/chats/direct/{chatId}/pin | Pin one message of this chat, or clear the pin with null. Either person may pin.
[**reactToDirectMessage**](MessagesApi.md#reacttodirectmessage) | **POST** /v1/chats/direct/messages/{messageId}/react | React with an emoji. The same emoji again, or null, takes it back.
[**reportDirectMessage**](MessagesApi.md#reportdirectmessage) | **POST** /v1/chats/direct/messages/{messageId}/report | Report a message to the moderators. They receive the stored text and a few messages around it.
[**sendDirectMessage**](MessagesApi.md#senddirectmessage) | **POST** /v1/chats/direct/{chatId}/messages | Send a message, a reply, a forwarded text or a photo with an optional caption. Same text rules as squad chat (no phone numbers, links, emails or handles), also on a caption. Stored encrypted; it disappears after the chat timer.
[**starDirectMessage**](MessagesApi.md#stardirectmessage) | **POST** /v1/chats/direct/messages/{messageId}/star | Star or unstar a message. Stars are private to me.
[**updateDirectChat**](MessagesApi.md#updatedirectchat) | **POST** /v1/chats/direct/{chatId}/settings | Mute the chat, or set when new messages disappear: off, 24 hours or 7 days. The timer applies to messages sent from now on.


# **createDirectChatImageUpload**
> ChatImageUpload createDirectChatImageUpload(chatId, idempotencyKey, chatImageUploadBody)

A short-lived signed URL to upload one chat photo (jpeg, png or webp, up to 5 MB) to private storage. Send the returned imageId in the message.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = MessagesApi();
final chatId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final chatImageUploadBody = ChatImageUploadBody(); // ChatImageUploadBody | 

try {
    final result = api_instance.createDirectChatImageUpload(chatId, idempotencyKey, chatImageUploadBody);
    print(result);
} catch (e) {
    print('Exception when calling MessagesApi->createDirectChatImageUpload: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **chatId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **chatImageUploadBody** | [**ChatImageUploadBody**](ChatImageUploadBody.md)|  | [optional] 

### Return type

[**ChatImageUpload**](ChatImageUpload.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deleteDirectChat**
> Deleted deleteDirectChat(chatId, idempotencyKey)

Delete the chat for me. The other person keeps their copy; a new message from them brings the chat back.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = MessagesApi();
final chatId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.deleteDirectChat(chatId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling MessagesApi->deleteDirectChat: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **chatId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**Deleted**](Deleted.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deleteDirectMessage**
> Ok deleteDirectMessage(messageId, idempotencyKey, deleteMessageBody)

Delete for me, or for everyone (the sender, within 48 hours; CHAT_DELETE_EXPIRED after that).

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = MessagesApi();
final messageId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deleteMessageBody = DeleteMessageBody(); // DeleteMessageBody | 

try {
    final result = api_instance.deleteDirectMessage(messageId, idempotencyKey, deleteMessageBody);
    print(result);
} catch (e) {
    print('Exception when calling MessagesApi->deleteDirectMessage: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **messageId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **deleteMessageBody** | [**DeleteMessageBody**](DeleteMessageBody.md)|  | [optional] 

### Return type

[**Ok**](Ok.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDirectChats**
> DirectChatInbox listDirectChats()

My one-to-one chats with something to show: last message and unread count each, newest first. Polled about once a minute.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = MessagesApi();

try {
    final result = api_instance.listDirectChats();
    print(result);
} catch (e) {
    print('Exception when calling MessagesApi->listDirectChats: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**DirectChatInbox**](DirectChatInbox.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDirectMessages**
> DirectMessages listDirectMessages(chatId, after)

The newest 50 messages that have not disappeared, oldest first; `after` returns only newer ones.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = MessagesApi();
final chatId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final after = 2013-10-20T19:20:30+01:00; // DateTime | 

try {
    final result = api_instance.listDirectMessages(chatId, after);
    print(result);
} catch (e) {
    print('Exception when calling MessagesApi->listDirectMessages: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **chatId** | **String**|  | 
 **after** | **DateTime**|  | [optional] 

### Return type

[**DirectMessages**](DirectMessages.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **markDirectChatRead**
> Ok markDirectChatRead(chatId, idempotencyKey)

Mark this chat read up to now (when it is opened).

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = MessagesApi();
final chatId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.markDirectChatRead(chatId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling MessagesApi->markDirectChatRead: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **chatId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**Ok**](Ok.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **openDirectChat**
> DirectChatSummary openDirectChat(idempotencyKey, openDirectChatBody)

Open (or start) my chat with one person. Allowed between people who follow each other, or when they allow messages from anyone (DM_NOT_ALLOWED otherwise).

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = MessagesApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final openDirectChatBody = OpenDirectChatBody(); // OpenDirectChatBody | 

try {
    final result = api_instance.openDirectChat(idempotencyKey, openDirectChatBody);
    print(result);
} catch (e) {
    print('Exception when calling MessagesApi->openDirectChat: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **openDirectChatBody** | [**OpenDirectChatBody**](OpenDirectChatBody.md)|  | [optional] 

### Return type

[**DirectChatSummary**](DirectChatSummary.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **pinDirectMessage**
> Ok pinDirectMessage(chatId, idempotencyKey, directPinBody)

Pin one message of this chat, or clear the pin with null. Either person may pin.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = MessagesApi();
final chatId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final directPinBody = DirectPinBody(); // DirectPinBody | 

try {
    final result = api_instance.pinDirectMessage(chatId, idempotencyKey, directPinBody);
    print(result);
} catch (e) {
    print('Exception when calling MessagesApi->pinDirectMessage: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **chatId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **directPinBody** | [**DirectPinBody**](DirectPinBody.md)|  | [optional] 

### Return type

[**Ok**](Ok.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **reactToDirectMessage**
> Ok reactToDirectMessage(messageId, idempotencyKey, chatReactBody)

React with an emoji. The same emoji again, or null, takes it back.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = MessagesApi();
final messageId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final chatReactBody = ChatReactBody(); // ChatReactBody | 

try {
    final result = api_instance.reactToDirectMessage(messageId, idempotencyKey, chatReactBody);
    print(result);
} catch (e) {
    print('Exception when calling MessagesApi->reactToDirectMessage: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **messageId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **chatReactBody** | [**ChatReactBody**](ChatReactBody.md)|  | [optional] 

### Return type

[**Ok**](Ok.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **reportDirectMessage**
> Ok reportDirectMessage(messageId, idempotencyKey, reportChatBody)

Report a message to the moderators. They receive the stored text and a few messages around it.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = MessagesApi();
final messageId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final reportChatBody = ReportChatBody(); // ReportChatBody | 

try {
    final result = api_instance.reportDirectMessage(messageId, idempotencyKey, reportChatBody);
    print(result);
} catch (e) {
    print('Exception when calling MessagesApi->reportDirectMessage: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **messageId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **reportChatBody** | [**ReportChatBody**](ReportChatBody.md)|  | [optional] 

### Return type

[**Ok**](Ok.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **sendDirectMessage**
> DirectMessageView sendDirectMessage(chatId, idempotencyKey, sendDirectMessageBody)

Send a message, a reply, a forwarded text or a photo with an optional caption. Same text rules as squad chat (no phone numbers, links, emails or handles), also on a caption. Stored encrypted; it disappears after the chat timer.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = MessagesApi();
final chatId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final sendDirectMessageBody = SendDirectMessageBody(); // SendDirectMessageBody | 

try {
    final result = api_instance.sendDirectMessage(chatId, idempotencyKey, sendDirectMessageBody);
    print(result);
} catch (e) {
    print('Exception when calling MessagesApi->sendDirectMessage: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **chatId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **sendDirectMessageBody** | [**SendDirectMessageBody**](SendDirectMessageBody.md)|  | [optional] 

### Return type

[**DirectMessageView**](DirectMessageView.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **starDirectMessage**
> Ok starDirectMessage(messageId, idempotencyKey, starBody)

Star or unstar a message. Stars are private to me.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = MessagesApi();
final messageId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final starBody = StarBody(); // StarBody | 

try {
    final result = api_instance.starDirectMessage(messageId, idempotencyKey, starBody);
    print(result);
} catch (e) {
    print('Exception when calling MessagesApi->starDirectMessage: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **messageId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **starBody** | [**StarBody**](StarBody.md)|  | [optional] 

### Return type

[**Ok**](Ok.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateDirectChat**
> DirectChatSettings updateDirectChat(chatId, idempotencyKey, directChatSettingsBody)

Mute the chat, or set when new messages disappear: off, 24 hours or 7 days. The timer applies to messages sent from now on.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = MessagesApi();
final chatId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final directChatSettingsBody = DirectChatSettingsBody(); // DirectChatSettingsBody | 

try {
    final result = api_instance.updateDirectChat(chatId, idempotencyKey, directChatSettingsBody);
    print(result);
} catch (e) {
    print('Exception when calling MessagesApi->updateDirectChat: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **chatId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **directChatSettingsBody** | [**DirectChatSettingsBody**](DirectChatSettingsBody.md)|  | [optional] 

### Return type

[**DirectChatSettings**](DirectChatSettings.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

