# hm_api.model.DeskPaperQuestion

## Load the model package
```dart
import 'package:hm_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  | 
**examCode** | **String** |  | 
**year** | **int** |  | 
**questionNo** | **int** |  | 
**stem** | **String** |  | 
**options** | [**List<PaperQuestionIngestItemOptionsInner>**](PaperQuestionIngestItemOptionsInner.md) |  | [default to const []]
**correctOptionId** | **String** |  | 
**answerKeySource** | **String** |  | 
**sourceUrl** | **String** |  | 
**sourceTitle** | **String** |  | 
**retrievedAt** | **String** |  | 
**imageUrls** | **List<String>** |  | [default to const []]
**status** | [**PaperQuestionStatus**](PaperQuestionStatus.md) |  | 
**reviewNote** | **String** |  | 
**kind** | [**PaperQuestionKind**](PaperQuestionKind.md) |  | 
**marks** | **num** |  | 
**parts** | [**List<PaperQuestionPart>**](PaperQuestionPart.md) |  | [default to const []]
**suggestedAnswer** | **String** |  | 
**suggestedAnswerSource** | **String** |  | 
**questionId** | **String** |  | 
**review** | [**DeskPaperReview**](DeskPaperReview.md) |  | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


