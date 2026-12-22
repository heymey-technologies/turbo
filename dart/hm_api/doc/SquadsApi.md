# hm_api.api.SquadsApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**addSquadMembers**](SquadsApi.md#addsquadmembers) | **POST** /v1/squads/{squadId}/members | Admins: add people I follow and who follow me back. Others are skipped with a reason.
[**answerSquadJoinRequest**](SquadsApi.md#answersquadjoinrequest) | **POST** /v1/squads/{squadId}/join-requests/{userId} | Accept or reject one request. The person is told. Captain and admins only.
[**createChatImageUpload**](SquadsApi.md#createchatimageupload) | **POST** /v1/squads/{squadId}/images | A short-lived signed URL to upload one chat photo (jpeg, png or webp, up to 5 MB) to private storage. Send the returned imageId in the message.
[**createSquad**](SquadsApi.md#createsquad) | **POST** /v1/squads | Start a squad. I become its captain.
[**deleteSquad**](SquadsApi.md#deletesquad) | **POST** /v1/squads/{squadId}/delete | Admins: delete the squad for everyone, with its messages and photos.
[**deleteSquadMessage**](SquadsApi.md#deletesquadmessage) | **POST** /v1/squads/messages/{messageId}/delete | Delete for me, or for everyone (the sender within 48 hours, an admin any time).
[**discoverSquads**](SquadsApi.md#discoversquads) | **GET** /v1/squads/discover | Open squads for me: near me (same district), for my exam, or all.
[**forwardChatMessages**](SquadsApi.md#forwardchatmessages) | **POST** /v1/chats/forward | Forward up to 5 text or shared-item messages to up to 5 squads or people. Photos are skipped.
[**getChatPresence**](SquadsApi.md#getchatpresence) | **GET** /v1/chats/presence | Active now and last seen for up to 50 people, as far as each person allows.
[**getChatPrivacy**](SquadsApi.md#getchatprivacy) | **GET** /v1/chats/privacy | My last seen and read receipt settings.
[**joinSquad**](SquadsApi.md#joinsquad) | **POST** /v1/squads/join | Join an open squad, or any squad with its invite code.
[**leaveSquad**](SquadsApi.md#leavesquad) | **POST** /v1/squads/{squadId}/leave | Leave a squad. The longest-standing member becomes admin if the last admin leaves; the squad is deleted when nobody is left.
[**markSquadRead**](SquadsApi.md#marksquadread) | **POST** /v1/squads/{squadId}/read | Mark this squad chat read up to now (when the chat is opened).
[**muteSquad**](SquadsApi.md#mutesquad) | **POST** /v1/squads/{squadId}/mute | Mute or unmute the chat badge of this squad.
[**myNudges**](SquadsApi.md#mynudges) | **GET** /v1/me/nudges | Wake-up nudges I have not seen.
[**mySquads**](SquadsApi.md#mysquads) | **GET** /v1/squads/mine | Squads I am in (up to 3), with invite codes.
[**nudgeSquadMate**](SquadsApi.md#nudgesquadmate) | **POST** /v1/squads/{squadId}/nudge | Send a friendly wake-up nudge to a squad mate (once every 6 hours each).
[**pinSquadMessage**](SquadsApi.md#pinsquadmessage) | **POST** /v1/squads/{squadId}/pin | Admins: pin one message to the top of the chat, or send messageId null to unpin.
[**postSquadMessage**](SquadsApi.md#postsquadmessage) | **POST** /v1/squads/{squadId}/messages | Send a chat message. No phone numbers, links, emails or handles.
[**rankings**](SquadsApi.md#rankings) | **GET** /v1/rankings | Study hours or Points this week or month, for my exam, district, a squad of mine, or everyone. Opted-in people only.
[**reactToSquadMessage**](SquadsApi.md#reacttosquadmessage) | **POST** /v1/squads/messages/{messageId}/react | React with an emoji. The same emoji again, or null, takes it back.
[**removeSquadMember**](SquadsApi.md#removesquadmember) | **POST** /v1/squads/{squadId}/members/{userId}/remove | Admins: remove a member. Only the captain can remove another admin.
[**reportSquadMessage**](SquadsApi.md#reportsquadmessage) | **POST** /v1/squads/messages/{messageId}/report | Report a message to the moderators.
[**requestJoinSquad**](SquadsApi.md#requestjoinsquad) | **POST** /v1/squads/{squadId}/join-requests | Ask to join a private group. The captain and admins are told.
[**searchSquads**](SquadsApi.md#searchsquads) | **GET** /v1/squads/search | Find groups by name or topic. Open and private groups show; nothing about members.
[**seenNudges**](SquadsApi.md#seennudges) | **POST** /v1/me/nudges/seen | Mark my nudges as seen.
[**setChatPrivacy**](SquadsApi.md#setchatprivacy) | **POST** /v1/chats/privacy | Choose who sees my last seen (everyone, my contacts, nobody) and turn read receipts on or off.
[**setSquadAdmin**](SquadsApi.md#setsquadadmin) | **POST** /v1/squads/{squadId}/members/{userId}/admin | Admins: make a member an admin, or take admin back.
[**setSquadPrivacy**](SquadsApi.md#setsquadprivacy) | **POST** /v1/squads/{squadId}/privacy | Show or hide when I am studying and my weekly hours in this squad.
[**shareToChat**](SquadsApi.md#sharetochat) | **POST** /v1/chats/share | Share a post, doubt or any object into a squad or one-to-one chat as a preview card. Not for under-18 accounts.
[**squadChats**](SquadsApi.md#squadchats) | **GET** /v1/squads/chats | My squad chats: last message and unread count each, newest first. Polled about once a minute.
[**squadDetail**](SquadsApi.md#squaddetail) | **GET** /v1/squads/{squadId} | A squad I am in: members, who is studying now, and weekly hours of members who share them.
[**squadJoinRequests**](SquadsApi.md#squadjoinrequests) | **GET** /v1/squads/{squadId}/join-requests | People waiting to join. Captain and admins only.
[**squadMessageInfo**](SquadsApi.md#squadmessageinfo) | **GET** /v1/squads/messages/{messageId}/info | Message info for my own message: who has it and who has seen it (seen only with read receipts on).
[**squadMessages**](SquadsApi.md#squadmessages) | **GET** /v1/squads/{squadId}/messages | Chat messages, newest 50, or those after a time (polling). Moderated messages come back hidden.
[**squadRanking**](SquadsApi.md#squadranking) | **GET** /v1/squads/ranking | This week: squads of my main exam ranked by the study hours members chose to share.
[**starSquadMessage**](SquadsApi.md#starsquadmessage) | **POST** /v1/squads/messages/{messageId}/star | Star or unstar a message. Stars are private to me.
[**starredChatMessages**](SquadsApi.md#starredchatmessages) | **GET** /v1/chats/starred | My starred squad messages, newest first.
[**updateSquadInfo**](SquadsApi.md#updatesquadinfo) | **POST** /v1/squads/{squadId}/info | Admins: change the group description or pick a new group icon from the in-app set. Adds a line to the chat.


# **addSquadMembers**
> AddSquadMembersResult addSquadMembers(squadId, idempotencyKey, addSquadMembersBody)

Admins: add people I follow and who follow me back. Others are skipped with a reason.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final squadId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final addSquadMembersBody = AddSquadMembersBody(); // AddSquadMembersBody | 

try {
    final result = api_instance.addSquadMembers(squadId, idempotencyKey, addSquadMembersBody);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->addSquadMembers: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **squadId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **addSquadMembersBody** | [**AddSquadMembersBody**](AddSquadMembersBody.md)|  | [optional] 

### Return type

[**AddSquadMembersResult**](AddSquadMembersResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **answerSquadJoinRequest**
> JoinRequestDecision answerSquadJoinRequest(squadId, userId, idempotencyKey, joinRequestDecision)

Accept or reject one request. The person is told. Captain and admins only.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final squadId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final userId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final joinRequestDecision = JoinRequestDecision(); // JoinRequestDecision | 

try {
    final result = api_instance.answerSquadJoinRequest(squadId, userId, idempotencyKey, joinRequestDecision);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->answerSquadJoinRequest: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **squadId** | **String**|  | 
 **userId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **joinRequestDecision** | [**JoinRequestDecision**](JoinRequestDecision.md)|  | [optional] 

### Return type

[**JoinRequestDecision**](JoinRequestDecision.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createChatImageUpload**
> ChatImageUpload createChatImageUpload(squadId, idempotencyKey, chatImageUploadBody)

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

final api_instance = SquadsApi();
final squadId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final chatImageUploadBody = ChatImageUploadBody(); // ChatImageUploadBody | 

try {
    final result = api_instance.createChatImageUpload(squadId, idempotencyKey, chatImageUploadBody);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->createChatImageUpload: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **squadId** | **String**|  | 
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

# **createSquad**
> Squad createSquad(idempotencyKey, createSquadBody)

Start a squad. I become its captain.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final createSquadBody = CreateSquadBody(); // CreateSquadBody | 

try {
    final result = api_instance.createSquad(idempotencyKey, createSquadBody);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->createSquad: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **createSquadBody** | [**CreateSquadBody**](CreateSquadBody.md)|  | [optional] 

### Return type

[**Squad**](Squad.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deleteSquad**
> Ok deleteSquad(squadId, idempotencyKey)

Admins: delete the squad for everyone, with its messages and photos.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final squadId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.deleteSquad(squadId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->deleteSquad: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **squadId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**Ok**](Ok.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deleteSquadMessage**
> Ok deleteSquadMessage(messageId, idempotencyKey, deleteMessageBody)

Delete for me, or for everyone (the sender within 48 hours, an admin any time).

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final messageId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deleteMessageBody = DeleteMessageBody(); // DeleteMessageBody | 

try {
    final result = api_instance.deleteSquadMessage(messageId, idempotencyKey, deleteMessageBody);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->deleteSquadMessage: $e\n');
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

# **discoverSquads**
> SquadList discoverSquads(scope, q)

Open squads for me: near me (same district), for my exam, or all.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final scope = scope_example; // String | 
final q = q_example; // String | 

try {
    final result = api_instance.discoverSquads(scope, q);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->discoverSquads: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **scope** | **String**|  | [optional] [default to 'nearby']
 **q** | **String**|  | [optional] 

### Return type

[**SquadList**](SquadList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **forwardChatMessages**
> ForwardResult forwardChatMessages(idempotencyKey, forwardBody)

Forward up to 5 text or shared-item messages to up to 5 squads or people. Photos are skipped.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final forwardBody = ForwardBody(); // ForwardBody | 

try {
    final result = api_instance.forwardChatMessages(idempotencyKey, forwardBody);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->forwardChatMessages: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **forwardBody** | [**ForwardBody**](ForwardBody.md)|  | [optional] 

### Return type

[**ForwardResult**](ForwardResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getChatPresence**
> ChatPresence getChatPresence(userIds)

Active now and last seen for up to 50 people, as far as each person allows.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final userIds = userIds_example; // String | 

try {
    final result = api_instance.getChatPresence(userIds);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->getChatPresence: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **userIds** | **String**|  | 

### Return type

[**ChatPresence**](ChatPresence.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getChatPrivacy**
> ChatPrivacy getChatPrivacy()

My last seen and read receipt settings.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();

try {
    final result = api_instance.getChatPrivacy();
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->getChatPrivacy: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**ChatPrivacy**](ChatPrivacy.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **joinSquad**
> Squad joinSquad(idempotencyKey, joinSquadBody)

Join an open squad, or any squad with its invite code.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final joinSquadBody = JoinSquadBody(); // JoinSquadBody | 

try {
    final result = api_instance.joinSquad(idempotencyKey, joinSquadBody);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->joinSquad: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **joinSquadBody** | [**JoinSquadBody**](JoinSquadBody.md)|  | [optional] 

### Return type

[**Squad**](Squad.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **leaveSquad**
> LeaveSquadResult leaveSquad(squadId, idempotencyKey)

Leave a squad. The longest-standing member becomes admin if the last admin leaves; the squad is deleted when nobody is left.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final squadId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.leaveSquad(squadId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->leaveSquad: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **squadId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**LeaveSquadResult**](LeaveSquadResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **markSquadRead**
> Ok markSquadRead(squadId, idempotencyKey)

Mark this squad chat read up to now (when the chat is opened).

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final squadId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.markSquadRead(squadId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->markSquadRead: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **squadId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**Ok**](Ok.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **muteSquad**
> Ok muteSquad(squadId, idempotencyKey, muteSquadBody)

Mute or unmute the chat badge of this squad.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final squadId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final muteSquadBody = MuteSquadBody(); // MuteSquadBody | 

try {
    final result = api_instance.muteSquad(squadId, idempotencyKey, muteSquadBody);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->muteSquad: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **squadId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **muteSquadBody** | [**MuteSquadBody**](MuteSquadBody.md)|  | [optional] 

### Return type

[**Ok**](Ok.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **myNudges**
> NudgeList myNudges()

Wake-up nudges I have not seen.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();

try {
    final result = api_instance.myNudges();
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->myNudges: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**NudgeList**](NudgeList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **mySquads**
> SquadList mySquads()

Squads I am in (up to 3), with invite codes.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();

try {
    final result = api_instance.mySquads();
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->mySquads: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**SquadList**](SquadList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **nudgeSquadMate**
> Ok nudgeSquadMate(squadId, idempotencyKey, nudgeBody)

Send a friendly wake-up nudge to a squad mate (once every 6 hours each).

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final squadId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final nudgeBody = NudgeBody(); // NudgeBody | 

try {
    final result = api_instance.nudgeSquadMate(squadId, idempotencyKey, nudgeBody);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->nudgeSquadMate: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **squadId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **nudgeBody** | [**NudgeBody**](NudgeBody.md)|  | [optional] 

### Return type

[**Ok**](Ok.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **pinSquadMessage**
> Ok pinSquadMessage(squadId, idempotencyKey, pinMessageBody)

Admins: pin one message to the top of the chat, or send messageId null to unpin.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final squadId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final pinMessageBody = PinMessageBody(); // PinMessageBody | 

try {
    final result = api_instance.pinSquadMessage(squadId, idempotencyKey, pinMessageBody);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->pinSquadMessage: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **squadId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **pinMessageBody** | [**PinMessageBody**](PinMessageBody.md)|  | [optional] 

### Return type

[**Ok**](Ok.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postSquadMessage**
> ChatMessageView postSquadMessage(squadId, idempotencyKey, postChatBody)

Send a chat message. No phone numbers, links, emails or handles.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final squadId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final postChatBody = PostChatBody(); // PostChatBody | 

try {
    final result = api_instance.postSquadMessage(squadId, idempotencyKey, postChatBody);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->postSquadMessage: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **squadId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **postChatBody** | [**PostChatBody**](PostChatBody.md)|  | [optional] 

### Return type

[**ChatMessageView**](ChatMessageView.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **rankings**
> Rankings rankings(board, period, scope, squadId)

Study hours or Points this week or month, for my exam, district, a squad of mine, or everyone. Opted-in people only.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final board = board_example; // String | 
final period = period_example; // String | 
final scope = scope_example; // String | 
final squadId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.rankings(board, period, scope, squadId);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->rankings: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **board** | **String**|  | [optional] [default to 'hours']
 **period** | **String**|  | [optional] [default to 'week']
 **scope** | **String**|  | [optional] [default to 'exam']
 **squadId** | **String**|  | [optional] 

### Return type

[**Rankings**](Rankings.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **reactToSquadMessage**
> Ok reactToSquadMessage(messageId, idempotencyKey, chatReactBody)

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

final api_instance = SquadsApi();
final messageId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final chatReactBody = ChatReactBody(); // ChatReactBody | 

try {
    final result = api_instance.reactToSquadMessage(messageId, idempotencyKey, chatReactBody);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->reactToSquadMessage: $e\n');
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

# **removeSquadMember**
> Ok removeSquadMember(squadId, userId, idempotencyKey)

Admins: remove a member. Only the captain can remove another admin.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final squadId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final userId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.removeSquadMember(squadId, userId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->removeSquadMember: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **squadId** | **String**|  | 
 **userId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**Ok**](Ok.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **reportSquadMessage**
> Ok reportSquadMessage(messageId, idempotencyKey, reportChatBody)

Report a message to the moderators.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final messageId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final reportChatBody = ReportChatBody(); // ReportChatBody | 

try {
    final result = api_instance.reportSquadMessage(messageId, idempotencyKey, reportChatBody);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->reportSquadMessage: $e\n');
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

# **requestJoinSquad**
> JoinRequestResult requestJoinSquad(squadId, idempotencyKey)

Ask to join a private group. The captain and admins are told.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final squadId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.requestJoinSquad(squadId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->requestJoinSquad: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **squadId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**JoinRequestResult**](JoinRequestResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **searchSquads**
> SquadSearchResult searchSquads(q)

Find groups by name or topic. Open and private groups show; nothing about members.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final q = q_example; // String | 

try {
    final result = api_instance.searchSquads(q);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->searchSquads: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **q** | **String**|  | 

### Return type

[**SquadSearchResult**](SquadSearchResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **seenNudges**
> Ok seenNudges(idempotencyKey)

Mark my nudges as seen.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.seenNudges(idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->seenNudges: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 

### Return type

[**Ok**](Ok.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setChatPrivacy**
> ChatPrivacy setChatPrivacy(idempotencyKey, chatPrivacyBody)

Choose who sees my last seen (everyone, my contacts, nobody) and turn read receipts on or off.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final chatPrivacyBody = ChatPrivacyBody(); // ChatPrivacyBody | 

try {
    final result = api_instance.setChatPrivacy(idempotencyKey, chatPrivacyBody);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->setChatPrivacy: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **chatPrivacyBody** | [**ChatPrivacyBody**](ChatPrivacyBody.md)|  | [optional] 

### Return type

[**ChatPrivacy**](ChatPrivacy.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setSquadAdmin**
> Ok setSquadAdmin(squadId, userId, idempotencyKey, setSquadAdminBody)

Admins: make a member an admin, or take admin back.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final squadId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final userId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final setSquadAdminBody = SetSquadAdminBody(); // SetSquadAdminBody | 

try {
    final result = api_instance.setSquadAdmin(squadId, userId, idempotencyKey, setSquadAdminBody);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->setSquadAdmin: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **squadId** | **String**|  | 
 **userId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **setSquadAdminBody** | [**SetSquadAdminBody**](SetSquadAdminBody.md)|  | [optional] 

### Return type

[**Ok**](Ok.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setSquadPrivacy**
> Ok setSquadPrivacy(squadId, idempotencyKey, showStudyingBody)

Show or hide when I am studying and my weekly hours in this squad.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final squadId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final showStudyingBody = ShowStudyingBody(); // ShowStudyingBody | 

try {
    final result = api_instance.setSquadPrivacy(squadId, idempotencyKey, showStudyingBody);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->setSquadPrivacy: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **squadId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **showStudyingBody** | [**ShowStudyingBody**](ShowStudyingBody.md)|  | [optional] 

### Return type

[**Ok**](Ok.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **shareToChat**
> ShareToChatResult shareToChat(idempotencyKey, shareToChatBody)

Share a post, doubt or any object into a squad or one-to-one chat as a preview card. Not for under-18 accounts.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final shareToChatBody = ShareToChatBody(); // ShareToChatBody | 

try {
    final result = api_instance.shareToChat(idempotencyKey, shareToChatBody);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->shareToChat: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **shareToChatBody** | [**ShareToChatBody**](ShareToChatBody.md)|  | [optional] 

### Return type

[**ShareToChatResult**](ShareToChatResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **squadChats**
> ChatInbox squadChats()

My squad chats: last message and unread count each, newest first. Polled about once a minute.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();

try {
    final result = api_instance.squadChats();
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->squadChats: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**ChatInbox**](ChatInbox.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **squadDetail**
> SquadDetail squadDetail(squadId)

A squad I am in: members, who is studying now, and weekly hours of members who share them.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final squadId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.squadDetail(squadId);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->squadDetail: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **squadId** | **String**|  | 

### Return type

[**SquadDetail**](SquadDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **squadJoinRequests**
> JoinRequestList squadJoinRequests(squadId)

People waiting to join. Captain and admins only.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final squadId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.squadJoinRequests(squadId);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->squadJoinRequests: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **squadId** | **String**|  | 

### Return type

[**JoinRequestList**](JoinRequestList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **squadMessageInfo**
> MessageInfo squadMessageInfo(messageId)

Message info for my own message: who has it and who has seen it (seen only with read receipts on).

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final messageId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.squadMessageInfo(messageId);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->squadMessageInfo: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **messageId** | **String**|  | 

### Return type

[**MessageInfo**](MessageInfo.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **squadMessages**
> ChatPage squadMessages(squadId, after, before)

Chat messages, newest 50, or those after a time (polling). Moderated messages come back hidden.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final squadId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final after = 2013-10-20T19:20:30+01:00; // DateTime | 
final before = 2013-10-20T19:20:30+01:00; // DateTime | 

try {
    final result = api_instance.squadMessages(squadId, after, before);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->squadMessages: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **squadId** | **String**|  | 
 **after** | **DateTime**|  | [optional] 
 **before** | **DateTime**|  | [optional] 

### Return type

[**ChatPage**](ChatPage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **squadRanking**
> SquadRanking squadRanking()

This week: squads of my main exam ranked by the study hours members chose to share.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();

try {
    final result = api_instance.squadRanking();
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->squadRanking: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**SquadRanking**](SquadRanking.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **starSquadMessage**
> Ok starSquadMessage(messageId, idempotencyKey, starBody)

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

final api_instance = SquadsApi();
final messageId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final starBody = StarBody(); // StarBody | 

try {
    final result = api_instance.starSquadMessage(messageId, idempotencyKey, starBody);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->starSquadMessage: $e\n');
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

# **starredChatMessages**
> StarredList starredChatMessages()

My starred squad messages, newest first.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();

try {
    final result = api_instance.starredChatMessages();
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->starredChatMessages: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**StarredList**](StarredList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateSquadInfo**
> Ok updateSquadInfo(squadId, idempotencyKey, updateSquadInfoBody)

Admins: change the group description or pick a new group icon from the in-app set. Adds a line to the chat.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = SquadsApi();
final squadId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final updateSquadInfoBody = UpdateSquadInfoBody(); // UpdateSquadInfoBody | 

try {
    final result = api_instance.updateSquadInfo(squadId, idempotencyKey, updateSquadInfoBody);
    print(result);
} catch (e) {
    print('Exception when calling SquadsApi->updateSquadInfo: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **squadId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **updateSquadInfoBody** | [**UpdateSquadInfoBody**](UpdateSquadInfoBody.md)|  | [optional] 

### Return type

[**Ok**](Ok.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

