# hm_api.model.PostComment

## Load the model package
```dart
import 'package:hm_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  | 
**body** | **String** |  | 
**author** | [**PostAuthor**](PostAuthor.md) |  | 
**isMine** | **bool** |  | 
**createdAt** | [**DateTime**](DateTime.md) |  | 
**parentCommentId** | **String** |  | 
**replyTo** | [**PostCommentReplyTo**](PostCommentReplyTo.md) |  | 
**replyCount** | **int** |  | 
**likeCount** | **int** |  | 
**likedByMe** | **bool** |  | 
**isPostAuthor** | **bool** |  | 
**canDelete** | **bool** |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


