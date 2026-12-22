# hm_api.model.FeedPost

## Load the model package
```dart
import 'package:hm_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  | 
**kind** | **String** |  | 
**body** | **String** |  | 
**imageUrl** | **String** |  | 
**images** | [**List<PostImage>**](PostImage.md) |  | [default to const []]
**trackCode** | **String** |  | 
**author** | [**PostAuthor**](PostAuthor.md) |  | 
**likeCount** | **int** |  | 
**reactions** | [**ReactionCounts**](ReactionCounts.md) |  | 
**myReaction** | [**ReactionType**](ReactionType.md) |  | 
**impressions** | **int** |  | 
**commentCount** | **int** |  | 
**repostCount** | **int** |  | 
**likedByMe** | **bool** |  | 
**savedByMe** | **bool** |  | 
**repostedByMe** | **bool** |  | 
**isMine** | **bool** |  | 
**createdAt** | [**DateTime**](DateTime.md) |  | 
**editedAt** | [**DateTime**](DateTime.md) |  | 
**boosted** | **bool** |  | 
**repostOf** | [**FeedPostRepostOf**](FeedPostRepostOf.md) |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


