# hm_api.api.FeedApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**addComment**](FeedApi.md#addcomment) | **POST** /v1/posts/{postId}/comments | 
[**addReply**](FeedApi.md#addreply) | **POST** /v1/comments/{commentId}/replies | Reply to a comment or to a reply (it attaches to the top-level comment). @name mentions notify real accounts once.
[**answerFollowRequest**](FeedApi.md#answerfollowrequest) | **POST** /v1/me/follow-requests/{userId} | Accept (they become my follower) or reject a follow request.
[**boostOffer**](FeedApi.md#boostoffer) | **GET** /v1/boost/offer | 
[**boostPost**](FeedApi.md#boostpost) | **POST** /v1/posts/{postId}/boost | 
[**boostStatus**](FeedApi.md#booststatus) | **GET** /v1/posts/{postId}/boost | 
[**bulkDeskFeed**](FeedApi.md#bulkdeskfeed) | **POST** /v1/desk/feed/bulk | Hide or restore up to 100 posts. Hiding needs a community-guideline reason. Role MODERATOR or ADMIN. Audited.
[**createPost**](FeedApi.md#createpost) | **POST** /v1/posts | Write a post, a doubt or a question, with up to 4 images from POST /v1/posts/uploads. No phone numbers, emails or off-app handles.
[**createPostUpload**](FeedApi.md#createpostupload) | **POST** /v1/posts/uploads | Ask for a short-lived signed URL to upload one post image (JPEG, PNG or WebP, at most 5 MB). The app strips EXIF and resizes first.
[**deleteComment**](FeedApi.md#deletecomment) | **DELETE** /v1/comments/{commentId} | 
[**deletePost**](FeedApi.md#deletepost) | **DELETE** /v1/posts/{postId} | 
[**editPost**](FeedApi.md#editpost) | **PATCH** /v1/posts/{postId} | 
[**followPerson**](FeedApi.md#followperson) | **POST** /v1/people/{userId}/follow | 
[**getFeed**](FeedApi.md#getfeed) | **GET** /v1/feed | For you (my exam track) or Mates (people I follow and me), newest first.
[**getFollowRequestCount**](FeedApi.md#getfollowrequestcount) | **GET** /v1/me/follow-requests/count | How many follow requests are waiting for me.
[**getMySocialSettings**](FeedApi.md#getmysocialsettings) | **GET** /v1/me/social | My bio, whether my account is private, and whether anyone may message me.
[**getPost**](FeedApi.md#getpost) | **GET** /v1/posts/{postId} | 
[**getPublicProfile**](FeedApi.md#getpublicprofile) | **GET** /v1/people/{userId} | A learner's public profile: display name, avatar, exam, counts and recent posts.
[**hideDeskFeedItem**](FeedApi.md#hidedeskfeeditem) | **POST** /v1/desk/feed/hide | Hide a post or comment a moderator found. Files a moderation case decided as hide, so learners stop seeing it and the author sees the guideline reason. Audited. Role MODERATOR or ADMIN.
[**likeComment**](FeedApi.md#likecomment) | **POST** /v1/comments/{commentId}/like | 
[**likePost**](FeedApi.md#likepost) | **POST** /v1/posts/{postId}/like | 
[**listComments**](FeedApi.md#listcomments) | **GET** /v1/posts/{postId}/comments | 
[**listDeskFeed**](FeedApi.md#listdeskfeed) | **GET** /v1/desk/feed | Desk Feed (plan v2 Phase 4): newest learner posts, read-only, display names only, with whether a moderator hid each. Role MODERATOR or ADMIN.
[**listFollowRequests**](FeedApi.md#listfollowrequests) | **GET** /v1/me/follow-requests | People waiting for me to accept their follow (private account), newest first.
[**listFollowers**](FeedApi.md#listfollowers) | **GET** /v1/people/{userId}/followers | Who follows this learner, newest first, 20 at a time. Display names only. People under 18 never appear.
[**listFollowing**](FeedApi.md#listfollowing) | **GET** /v1/people/{userId}/following | Who this learner follows, newest first, 20 at a time. Display names only. People under 18 never appear.
[**listReplies**](FeedApi.md#listreplies) | **GET** /v1/comments/{commentId}/replies | Replies under a top-level comment, oldest first, paged with a cursor. Private accounts' posts only for followers.
[**listSuggestedPeople**](FeedApi.md#listsuggestedpeople) | **GET** /v1/people/suggested | Suggested accounts: real adult accounts, same exam first, never people I follow. Empty when there is no one to suggest.
[**mySavedPosts**](FeedApi.md#mysavedposts) | **GET** /v1/me/saved-posts | 
[**putMySocialSettings**](FeedApi.md#putmysocialsettings) | **PUT** /v1/me/social | Change my bio or the private-account and message switches. Only the fields sent change.
[**reactToPost**](FeedApi.md#reacttopost) | **POST** /v1/posts/{postId}/react | Set my reaction (like, support, love, insightful, funny, sad), change it, or remove it with null.
[**recordPostViews**](FeedApi.md#recordpostviews) | **POST** /v1/posts/views | Posts that stayed on my screen for at least a second. Counted once per viewer per day; only authors see the totals.
[**reportPost**](FeedApi.md#reportpost) | **POST** /v1/posts/report | Report a post or comment to Desk Moderation.
[**repost**](FeedApi.md#repost) | **POST** /v1/posts/{postId}/repost | 
[**savePost**](FeedApi.md#savepost) | **POST** /v1/posts/{postId}/save | 
[**search**](FeedApi.md#search) | **GET** /v1/search | Find learners by display name and posts by words or exam (at most 20 of each).
[**sharePost**](FeedApi.md#sharepost) | **POST** /v1/posts/share | Share a real study moment (a session, a lamp, a mock score) after the learner taps Share.
[**unrepost**](FeedApi.md#unrepost) | **DELETE** /v1/posts/{postId}/repost | 


# **addComment**
> PostComment addComment(postId, idempotencyKey, commentBody)



### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final postId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final commentBody = CommentBody(); // CommentBody | 

try {
    final result = api_instance.addComment(postId, idempotencyKey, commentBody);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->addComment: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **postId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **commentBody** | [**CommentBody**](CommentBody.md)|  | [optional] 

### Return type

[**PostComment**](PostComment.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **addReply**
> PostComment addReply(commentId, idempotencyKey, commentBody)

Reply to a comment or to a reply (it attaches to the top-level comment). @name mentions notify real accounts once.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final commentId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final commentBody = CommentBody(); // CommentBody | 

try {
    final result = api_instance.addReply(commentId, idempotencyKey, commentBody);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->addReply: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **commentId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **commentBody** | [**CommentBody**](CommentBody.md)|  | [optional] 

### Return type

[**PostComment**](PostComment.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **answerFollowRequest**
> FollowRequestAnswer answerFollowRequest(userId, idempotencyKey, followRequestAnswerBody)

Accept (they become my follower) or reject a follow request.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final userId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final followRequestAnswerBody = FollowRequestAnswerBody(); // FollowRequestAnswerBody | 

try {
    final result = api_instance.answerFollowRequest(userId, idempotencyKey, followRequestAnswerBody);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->answerFollowRequest: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **userId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **followRequestAnswerBody** | [**FollowRequestAnswerBody**](FollowRequestAnswerBody.md)|  | [optional] 

### Return type

[**FollowRequestAnswer**](FollowRequestAnswer.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **boostOffer**
> BoostOffer boostOffer()



### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();

try {
    final result = api_instance.boostOffer();
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->boostOffer: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**BoostOffer**](BoostOffer.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **boostPost**
> FeedPost boostPost(postId, idempotencyKey)



### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final postId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.boostPost(postId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->boostPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **postId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**FeedPost**](FeedPost.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **boostStatus**
> BoostStatus boostStatus(postId)



### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final postId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.boostStatus(postId);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->boostStatus: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **postId** | **String**|  | 

### Return type

[**BoostStatus**](BoostStatus.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **bulkDeskFeed**
> DeskFeedBulkResult bulkDeskFeed(idempotencyKey, deskFeedBulkBody)

Hide or restore up to 100 posts. Hiding needs a community-guideline reason. Role MODERATOR or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskFeedBulkBody = DeskFeedBulkBody(); // DeskFeedBulkBody | 

try {
    final result = api_instance.bulkDeskFeed(idempotencyKey, deskFeedBulkBody);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->bulkDeskFeed: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskFeedBulkBody** | [**DeskFeedBulkBody**](DeskFeedBulkBody.md)|  | [optional] 

### Return type

[**DeskFeedBulkResult**](DeskFeedBulkResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createPost**
> FeedPost createPost(idempotencyKey, createPostBody)

Write a post, a doubt or a question, with up to 4 images from POST /v1/posts/uploads. No phone numbers, emails or off-app handles.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final createPostBody = CreatePostBody(); // CreatePostBody | 

try {
    final result = api_instance.createPost(idempotencyKey, createPostBody);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->createPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **createPostBody** | [**CreatePostBody**](CreatePostBody.md)|  | [optional] 

### Return type

[**FeedPost**](FeedPost.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createPostUpload**
> PostUploadTicket createPostUpload(idempotencyKey, postUploadBody)

Ask for a short-lived signed URL to upload one post image (JPEG, PNG or WebP, at most 5 MB). The app strips EXIF and resizes first.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final postUploadBody = PostUploadBody(); // PostUploadBody | 

try {
    final result = api_instance.createPostUpload(idempotencyKey, postUploadBody);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->createPostUpload: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **postUploadBody** | [**PostUploadBody**](PostUploadBody.md)|  | [optional] 

### Return type

[**PostUploadTicket**](PostUploadTicket.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deleteComment**
> Deleted deleteComment(commentId, idempotencyKey)



### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final commentId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.deleteComment(commentId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->deleteComment: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **commentId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**Deleted**](Deleted.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deletePost**
> Deleted deletePost(postId, idempotencyKey)



### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final postId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.deletePost(postId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->deletePost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **postId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**Deleted**](Deleted.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **editPost**
> FeedPost editPost(postId, idempotencyKey, editPostBody)



### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final postId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final editPostBody = EditPostBody(); // EditPostBody | 

try {
    final result = api_instance.editPost(postId, idempotencyKey, editPostBody);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->editPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **postId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **editPostBody** | [**EditPostBody**](EditPostBody.md)|  | [optional] 

### Return type

[**FeedPost**](FeedPost.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **followPerson**
> PublicProfile followPerson(userId, idempotencyKey, toggleBody)



### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final userId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final toggleBody = ToggleBody(); // ToggleBody | 

try {
    final result = api_instance.followPerson(userId, idempotencyKey, toggleBody);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->followPerson: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **userId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **toggleBody** | [**ToggleBody**](ToggleBody.md)|  | [optional] 

### Return type

[**PublicProfile**](PublicProfile.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getFeed**
> FeedPage getFeed()

For you (my exam track) or Mates (people I follow and me), newest first.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();

try {
    final result = api_instance.getFeed();
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->getFeed: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**FeedPage**](FeedPage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getFollowRequestCount**
> FollowRequestCount getFollowRequestCount()

How many follow requests are waiting for me.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();

try {
    final result = api_instance.getFollowRequestCount();
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->getFollowRequestCount: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**FollowRequestCount**](FollowRequestCount.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getMySocialSettings**
> SocialSettings getMySocialSettings()

My bio, whether my account is private, and whether anyone may message me.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();

try {
    final result = api_instance.getMySocialSettings();
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->getMySocialSettings: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**SocialSettings**](SocialSettings.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getPost**
> FeedPost getPost(postId)



### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final postId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.getPost(postId);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->getPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **postId** | **String**|  | 

### Return type

[**FeedPost**](FeedPost.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getPublicProfile**
> PublicProfile getPublicProfile(userId)

A learner's public profile: display name, avatar, exam, counts and recent posts.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final userId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.getPublicProfile(userId);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->getPublicProfile: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **userId** | **String**|  | 

### Return type

[**PublicProfile**](PublicProfile.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **hideDeskFeedItem**
> DeskFeedHidden hideDeskFeedItem(idempotencyKey, deskFeedHideBody)

Hide a post or comment a moderator found. Files a moderation case decided as hide, so learners stop seeing it and the author sees the guideline reason. Audited. Role MODERATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final deskFeedHideBody = DeskFeedHideBody(); // DeskFeedHideBody | 

try {
    final result = api_instance.hideDeskFeedItem(idempotencyKey, deskFeedHideBody);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->hideDeskFeedItem: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **deskFeedHideBody** | [**DeskFeedHideBody**](DeskFeedHideBody.md)|  | [optional] 

### Return type

[**DeskFeedHidden**](DeskFeedHidden.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **likeComment**
> CommentLikeState likeComment(commentId, idempotencyKey, toggleBody)



### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final commentId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final toggleBody = ToggleBody(); // ToggleBody | 

try {
    final result = api_instance.likeComment(commentId, idempotencyKey, toggleBody);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->likeComment: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **commentId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **toggleBody** | [**ToggleBody**](ToggleBody.md)|  | [optional] 

### Return type

[**CommentLikeState**](CommentLikeState.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **likePost**
> FeedPost likePost(postId, idempotencyKey, toggleBody)



### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final postId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final toggleBody = ToggleBody(); // ToggleBody | 

try {
    final result = api_instance.likePost(postId, idempotencyKey, toggleBody);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->likePost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **postId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **toggleBody** | [**ToggleBody**](ToggleBody.md)|  | [optional] 

### Return type

[**FeedPost**](FeedPost.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listComments**
> CommentPage listComments(postId)



### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final postId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.listComments(postId);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->listComments: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **postId** | **String**|  | 

### Return type

[**CommentPage**](CommentPage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDeskFeed**
> DeskFeedPage listDeskFeed(cursor, limit, offset, from, to, kind, trackCode, status, author, q)

Desk Feed (plan v2 Phase 4): newest learner posts, read-only, display names only, with whether a moderator hid each. Role MODERATOR or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final cursor = cursor_example; // String | 
final limit = 56; // int | 
final offset = 56; // int | 
final from = 2013-10-20T19:20:30+01:00; // DateTime | 
final to = 2013-10-20T19:20:30+01:00; // DateTime | 
final kind = kind_example; // String | 
final trackCode = trackCode_example; // String | 
final status = status_example; // String | 
final author = author_example; // String | 
final q = q_example; // String | 

try {
    final result = api_instance.listDeskFeed(cursor, limit, offset, from, to, kind, trackCode, status, author, q);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->listDeskFeed: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **cursor** | **String**|  | [optional] 
 **limit** | **int**|  | [optional] [default to 20]
 **offset** | **int**|  | [optional] 
 **from** | **DateTime**|  | [optional] 
 **to** | **DateTime**|  | [optional] 
 **kind** | **String**|  | [optional] 
 **trackCode** | **String**|  | [optional] 
 **status** | **String**|  | [optional] 
 **author** | **String**|  | [optional] 
 **q** | **String**|  | [optional] 

### Return type

[**DeskFeedPage**](DeskFeedPage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listFollowRequests**
> PersonPage listFollowRequests(cursor, limit)

People waiting for me to accept their follow (private account), newest first.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final cursor = cursor_example; // String | 
final limit = 56; // int | 

try {
    final result = api_instance.listFollowRequests(cursor, limit);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->listFollowRequests: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **cursor** | **String**|  | [optional] 
 **limit** | **int**|  | [optional] [default to 20]

### Return type

[**PersonPage**](PersonPage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listFollowers**
> PersonPage listFollowers(userId, cursor, limit)

Who follows this learner, newest first, 20 at a time. Display names only. People under 18 never appear.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final userId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final cursor = cursor_example; // String | 
final limit = 56; // int | 

try {
    final result = api_instance.listFollowers(userId, cursor, limit);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->listFollowers: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **userId** | **String**|  | 
 **cursor** | **String**|  | [optional] 
 **limit** | **int**|  | [optional] [default to 20]

### Return type

[**PersonPage**](PersonPage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listFollowing**
> PersonPage listFollowing(userId, cursor, limit)

Who this learner follows, newest first, 20 at a time. Display names only. People under 18 never appear.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final userId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final cursor = cursor_example; // String | 
final limit = 56; // int | 

try {
    final result = api_instance.listFollowing(userId, cursor, limit);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->listFollowing: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **userId** | **String**|  | 
 **cursor** | **String**|  | [optional] 
 **limit** | **int**|  | [optional] [default to 20]

### Return type

[**PersonPage**](PersonPage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listReplies**
> CommentPage listReplies(commentId)

Replies under a top-level comment, oldest first, paged with a cursor. Private accounts' posts only for followers.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final commentId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.listReplies(commentId);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->listReplies: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **commentId** | **String**|  | 

### Return type

[**CommentPage**](CommentPage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listSuggestedPeople**
> PersonPage listSuggestedPeople()

Suggested accounts: real adult accounts, same exam first, never people I follow. Empty when there is no one to suggest.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();

try {
    final result = api_instance.listSuggestedPeople();
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->listSuggestedPeople: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**PersonPage**](PersonPage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **mySavedPosts**
> FeedPage mySavedPosts()



### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();

try {
    final result = api_instance.mySavedPosts();
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->mySavedPosts: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**FeedPage**](FeedPage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **putMySocialSettings**
> SocialSettings putMySocialSettings(idempotencyKey, putSocialSettingsBody)

Change my bio or the private-account and message switches. Only the fields sent change.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final putSocialSettingsBody = PutSocialSettingsBody(); // PutSocialSettingsBody | 

try {
    final result = api_instance.putMySocialSettings(idempotencyKey, putSocialSettingsBody);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->putMySocialSettings: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **putSocialSettingsBody** | [**PutSocialSettingsBody**](PutSocialSettingsBody.md)|  | [optional] 

### Return type

[**SocialSettings**](SocialSettings.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **reactToPost**
> FeedPost reactToPost(postId, idempotencyKey, reactBody)

Set my reaction (like, support, love, insightful, funny, sad), change it, or remove it with null.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final postId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final reactBody = ReactBody(); // ReactBody | 

try {
    final result = api_instance.reactToPost(postId, idempotencyKey, reactBody);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->reactToPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **postId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **reactBody** | [**ReactBody**](ReactBody.md)|  | [optional] 

### Return type

[**FeedPost**](FeedPost.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **recordPostViews**
> PostViewsRecorded recordPostViews(idempotencyKey, postViewsBody)

Posts that stayed on my screen for at least a second. Counted once per viewer per day; only authors see the totals.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final postViewsBody = PostViewsBody(); // PostViewsBody | 

try {
    final result = api_instance.recordPostViews(idempotencyKey, postViewsBody);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->recordPostViews: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **postViewsBody** | [**PostViewsBody**](PostViewsBody.md)|  | [optional] 

### Return type

[**PostViewsRecorded**](PostViewsRecorded.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **reportPost**
> ReportedResult reportPost(idempotencyKey, reportPostBody)

Report a post or comment to Desk Moderation.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final reportPostBody = ReportPostBody(); // ReportPostBody | 

try {
    final result = api_instance.reportPost(idempotencyKey, reportPostBody);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->reportPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **reportPostBody** | [**ReportPostBody**](ReportPostBody.md)|  | [optional] 

### Return type

[**ReportedResult**](ReportedResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **repost**
> FeedPost repost(postId, idempotencyKey)



### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final postId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.repost(postId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->repost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **postId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**FeedPost**](FeedPost.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **savePost**
> FeedPost savePost(postId, idempotencyKey, toggleBody)



### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final postId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final toggleBody = ToggleBody(); // ToggleBody | 

try {
    final result = api_instance.savePost(postId, idempotencyKey, toggleBody);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->savePost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **postId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **toggleBody** | [**ToggleBody**](ToggleBody.md)|  | [optional] 

### Return type

[**FeedPost**](FeedPost.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **search**
> SearchResult search(q, type)

Find learners by display name and posts by words or exam (at most 20 of each).

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final q = q_example; // String | 
final type = type_example; // String | 

try {
    final result = api_instance.search(q, type);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->search: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **q** | **String**|  | 
 **type** | **String**|  | [optional] [default to 'all']

### Return type

[**SearchResult**](SearchResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **sharePost**
> FeedPost sharePost(idempotencyKey, sharePostBody)

Share a real study moment (a session, a lamp, a mock score) after the learner taps Share.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final sharePostBody = SharePostBody(); // SharePostBody | 

try {
    final result = api_instance.sharePost(idempotencyKey, sharePostBody);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->sharePost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **sharePostBody** | [**SharePostBody**](SharePostBody.md)|  | [optional] 

### Return type

[**FeedPost**](FeedPost.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **unrepost**
> FeedPost unrepost(postId, idempotencyKey)



### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = FeedApi();
final postId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.unrepost(postId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling FeedApi->unrepost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **postId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**FeedPost**](FeedPost.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

