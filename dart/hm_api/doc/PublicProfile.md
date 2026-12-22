# hm_api.model.PublicProfile

## Load the model package
```dart
import 'package:hm_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  | 
**displayName** | **String** |  | 
**avatarId** | **int** |  | 
**avatarKey** | **String** |  | [optional] 
**trackCode** | **String** |  | 
**followers** | **int** |  | 
**following** | **int** |  | 
**posts** | **int** |  | 
**followedByMe** | **bool** |  | 
**followState** | [**FollowState**](FollowState.md) |  | 
**bio** | **String** |  | 
**isPrivate** | **bool** |  | 
**canMessage** | **bool** |  | 
**postsHidden** | **bool** |  | 
**isMe** | **bool** |  | 
**recentPosts** | [**List<FeedPost>**](FeedPost.md) |  | [default to const []]

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


