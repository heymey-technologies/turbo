# hm_api.model.QuestionDraft

## Load the model package
```dart
import 'package:hm_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**topicId** | **String** |  | 
**stem** | **String** |  | 
**imageUrl** | **String** |  | [optional] 
**imageAlt** | **String** |  | [optional] 
**options** | [**List<QuestionDraftOptionsInner>**](QuestionDraftOptionsInner.md) |  | [default to const []]
**correctOptionIds** | **List<String>** |  | [default to const []]
**explanationMarkdown** | **String** |  | 
**difficulty** | **int** |  | 
**language** | **String** |  | 
**source_** | [**QuestionDraftSource**](QuestionDraftSource.md) |  | 
**pyq** | [**QuestionDraftPyq**](QuestionDraftPyq.md) |  | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


