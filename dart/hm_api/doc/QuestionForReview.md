# hm_api.model.QuestionForReview

## Load the model package
```dart
import 'package:hm_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  | 
**topicId** | **String** |  | 
**topicLabel** | **String** |  | 
**status** | **String** |  | 
**difficulty** | **int** |  | 
**language** | **String** |  | 
**pyq** | [**QuestionForReviewPyq**](QuestionForReviewPyq.md) |  | 
**version** | **int** |  | 
**stem** | **String** |  | 
**imageUrl** | **String** |  | 
**imageAlt** | **String** |  | 
**options** | [**List<QuestionForReviewOptionsInner>**](QuestionForReviewOptionsInner.md) |  | [default to const []]
**correctOptionIds** | **List<String>** |  | [default to const []]
**explanationMarkdown** | **String** |  | 
**source_** | [**QuestionForReviewSource**](QuestionForReviewSource.md) |  | 
**createdAt** | [**DateTime**](DateTime.md) |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


