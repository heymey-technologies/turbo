# hm_api.model.PaperQuestionIngestItem

## Load the model package
```dart
import 'package:hm_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**examCode** | **String** |  | 
**year** | **int** |  | 
**questionNo** | **int** |  | 
**kind** | [**PaperQuestionKind**](PaperQuestionKind.md) |  | [optional] 
**stem** | **String** |  | 
**options** | [**List<PaperQuestionIngestItemOptionsInner>**](PaperQuestionIngestItemOptionsInner.md) |  | [default to const []]
**marks** | **num** |  | [optional] 
**parts** | [**List<PaperQuestionPart>**](PaperQuestionPart.md) |  | [optional] [default to const []]
**suggestedAnswer** | **String** |  | [optional] 
**suggestedAnswerSource** | **String** |  | [optional] 
**correctOptionId** | **String** |  | 
**answerKeySource** | **String** |  | 
**sourceUrl** | **String** |  | 
**sourceTitle** | **String** |  | 
**retrievedAt** | [**DateTime**](DateTime.md) |  | 
**imageUrls** | **List<String>** |  | [default to const []]

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


