# hm_api.model.MockCoverageRow

## Load the model package
```dart
import 'package:hm_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**examCode** | **String** |  | 
**examName** | **String** |  | 
**paperName** | **String** |  | 
**sections** | [**List<MockCoverageRowSectionsInner>**](MockCoverageRowSectionsInner.md) |  | [default to const []]
**fullPossible** | **bool** |  | 
**liveFull** | **int** |  | 
**liveFree** | **int** |  | 
**liveSectional** | **int** |  | 
**archived** | **int** |  | 
**practice** | **bool** |  | 
**missing** | **String** |  | 
**issues** | **List<String>** | Problems with the paper pattern (no time limit, question count off). Full tests are paused while any remain. | [default to const []]
**notes** | **List<String>** | Worth knowing, not blocking, for example a practice pattern. | [default to const []]
**liveIssues** | **List<String>** | Live full tests that do not match the pattern, first five. | [default to const []]
**durationMinutes** | **int** |  | 
**totalQuestions** | **int** |  | 
**difficulty** | [**MockCoverageRowDifficulty**](MockCoverageRowDifficulty.md) |  | 
**needsHard** | **int** | Hard questions still missing for one full test at the Desk difficulty mix. | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


