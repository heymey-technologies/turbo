# hm_api.api.RoomsApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**closeRoom**](RoomsApi.md#closeroom) | **POST** /v1/rooms/{roomId}/close | End the room for everyone. The person who started it only.
[**createRoom**](RoomsApi.md#createroom) | **POST** /v1/rooms | Start a study room (2 to 6 people, 15 minutes to 15 hours). A squad room is for that squad; any other room gets an invite code.
[**deskCloseRoom**](RoomsApi.md#deskcloseroom) | **POST** /v1/desk/rooms/{roomId}/close | Close a study room from Desk (for example after a report). Audited. Role MODERATOR or ADMIN.
[**getRoom**](RoomsApi.md#getroom) | **GET** /v1/rooms/{roomId} | The room I am in: people connected now, the shared timer and the ICE servers.
[**joinRoom**](RoomsApi.md#joinroom) | **POST** /v1/rooms/join | Join a squad room by id (squad members only) or any room by its invite code. Leaves any other room.
[**leaveRoom**](RoomsApi.md#leaveroom) | **POST** /v1/rooms/{roomId}/leave | Leave the room.
[**listRoomSignals**](RoomsApi.md#listroomsignals) | **GET** /v1/rooms/{roomId}/signals | My unread signalling messages (oldest first); reading them marks them read and keeps me shown as present. Poll every 1 to 2 seconds while in the room only.
[**listRooms**](RoomsApi.md#listrooms) | **GET** /v1/rooms | Open study rooms of my squads and rooms I started or am in.
[**removeRoomPeer**](RoomsApi.md#removeroompeer) | **POST** /v1/rooms/{roomId}/remove | Remove a person from the room; they cannot rejoin it. The person who started it only.
[**reportRoom**](RoomsApi.md#reportroom) | **POST** /v1/rooms/{roomId}/report | Report a room to moderators and leave it. A room a moderator acts on is hidden and closed to new joins.
[**sendRoomSignal**](RoomsApi.md#sendroomsignal) | **POST** /v1/rooms/{roomId}/signals | Send an offer, answer, ICE candidate or bye to one person in the room (at most 8 KB). Relayed as text, never stored after 10 minutes.


# **closeRoom**
> RoomDone closeRoom(roomId, idempotencyKey)

End the room for everyone. The person who started it only.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = RoomsApi();
final roomId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.closeRoom(roomId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling RoomsApi->closeRoom: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **roomId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**RoomDone**](RoomDone.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createRoom**
> Room createRoom(idempotencyKey, createRoomBody)

Start a study room (2 to 6 people, 15 minutes to 15 hours). A squad room is for that squad; any other room gets an invite code.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = RoomsApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final createRoomBody = CreateRoomBody(); // CreateRoomBody | 

try {
    final result = api_instance.createRoom(idempotencyKey, createRoomBody);
    print(result);
} catch (e) {
    print('Exception when calling RoomsApi->createRoom: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **createRoomBody** | [**CreateRoomBody**](CreateRoomBody.md)|  | [optional] 

### Return type

[**Room**](Room.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deskCloseRoom**
> RoomDone deskCloseRoom(roomId, idempotencyKey)

Close a study room from Desk (for example after a report). Audited. Role MODERATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = RoomsApi();
final roomId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.deskCloseRoom(roomId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling RoomsApi->deskCloseRoom: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **roomId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**RoomDone**](RoomDone.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getRoom**
> RoomState getRoom(roomId)

The room I am in: people connected now, the shared timer and the ICE servers.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = RoomsApi();
final roomId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.getRoom(roomId);
    print(result);
} catch (e) {
    print('Exception when calling RoomsApi->getRoom: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **roomId** | **String**|  | 

### Return type

[**RoomState**](RoomState.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **joinRoom**
> Room joinRoom(idempotencyKey, joinRoomBody)

Join a squad room by id (squad members only) or any room by its invite code. Leaves any other room.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = RoomsApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final joinRoomBody = JoinRoomBody(); // JoinRoomBody | 

try {
    final result = api_instance.joinRoom(idempotencyKey, joinRoomBody);
    print(result);
} catch (e) {
    print('Exception when calling RoomsApi->joinRoom: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **joinRoomBody** | [**JoinRoomBody**](JoinRoomBody.md)|  | [optional] 

### Return type

[**Room**](Room.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **leaveRoom**
> RoomDone leaveRoom(roomId, idempotencyKey)

Leave the room.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = RoomsApi();
final roomId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.leaveRoom(roomId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling RoomsApi->leaveRoom: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **roomId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**RoomDone**](RoomDone.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listRoomSignals**
> RoomSignalList listRoomSignals(roomId, after)

My unread signalling messages (oldest first); reading them marks them read and keeps me shown as present. Poll every 1 to 2 seconds while in the room only.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = RoomsApi();
final roomId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final after = 2013-10-20T19:20:30+01:00; // DateTime | 

try {
    final result = api_instance.listRoomSignals(roomId, after);
    print(result);
} catch (e) {
    print('Exception when calling RoomsApi->listRoomSignals: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **roomId** | **String**|  | 
 **after** | **DateTime**|  | [optional] 

### Return type

[**RoomSignalList**](RoomSignalList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listRooms**
> RoomList listRooms()

Open study rooms of my squads and rooms I started or am in.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = RoomsApi();

try {
    final result = api_instance.listRooms();
    print(result);
} catch (e) {
    print('Exception when calling RoomsApi->listRooms: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**RoomList**](RoomList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **removeRoomPeer**
> RoomDone removeRoomPeer(roomId, idempotencyKey, removePeerBody)

Remove a person from the room; they cannot rejoin it. The person who started it only.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = RoomsApi();
final roomId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final removePeerBody = RemovePeerBody(); // RemovePeerBody | 

try {
    final result = api_instance.removeRoomPeer(roomId, idempotencyKey, removePeerBody);
    print(result);
} catch (e) {
    print('Exception when calling RoomsApi->removeRoomPeer: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **roomId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **removePeerBody** | [**RemovePeerBody**](RemovePeerBody.md)|  | [optional] 

### Return type

[**RoomDone**](RoomDone.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **reportRoom**
> RoomDone reportRoom(roomId, idempotencyKey, reportRoomBody)

Report a room to moderators and leave it. A room a moderator acts on is hidden and closed to new joins.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = RoomsApi();
final roomId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final reportRoomBody = ReportRoomBody(); // ReportRoomBody | 

try {
    final result = api_instance.reportRoom(roomId, idempotencyKey, reportRoomBody);
    print(result);
} catch (e) {
    print('Exception when calling RoomsApi->reportRoom: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **roomId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **reportRoomBody** | [**ReportRoomBody**](ReportRoomBody.md)|  | [optional] 

### Return type

[**RoomDone**](RoomDone.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **sendRoomSignal**
> SignalSent sendRoomSignal(roomId, idempotencyKey, sendSignalBody)

Send an offer, answer, ICE candidate or bye to one person in the room (at most 8 KB). Relayed as text, never stored after 10 minutes.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = RoomsApi();
final roomId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final sendSignalBody = SendSignalBody(); // SendSignalBody | 

try {
    final result = api_instance.sendRoomSignal(roomId, idempotencyKey, sendSignalBody);
    print(result);
} catch (e) {
    print('Exception when calling RoomsApi->sendRoomSignal: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **roomId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **sendSignalBody** | [**SendSignalBody**](SendSignalBody.md)|  | [optional] 

### Return type

[**SignalSent**](SignalSent.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

