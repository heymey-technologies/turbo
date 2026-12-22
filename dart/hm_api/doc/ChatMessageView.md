# hm_api.model.ChatMessageView

## Load the model package
```dart
import 'package:hm_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  | 
**userId** | **String** |  | 
**displayName** | **String** |  | 
**kind** | **String** |  | 
**body** | **String** |  | 
**hidden** | **bool** |  | 
**deleted** | **bool** |  | 
**mine** | **bool** |  | 
**createdAt** | [**DateTime**](DateTime.md) |  | 
**tick** | **String** |  | 
**replyTo** | [**ChatQuote**](ChatQuote.md) |  | 
**forwarded** | **bool** |  | 
**reactions** | [**List<ChatReaction>**](ChatReaction.md) |  | [default to const []]
**starred** | **bool** |  | 
**imageUrl** | **String** |  | 
**share** | [**ChatShareCard**](ChatShareCard.md) |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


