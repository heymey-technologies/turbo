# hm_api.model.EligibilityCheckBody

## Load the model package
```dart
import 'package:hm_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**dateOfBirth** | [**DateTime**](DateTime.md) |  | 
**qualification** | [**Qualification**](Qualification.md) |  | 
**degreeSubject** | **String** |  | [optional] 
**community** | [**Community**](Community.md) |  | [optional] 
**pstm** | **bool** | Studied in Tamil medium (PSTM). TN exams only; null otherwise. | [optional] 
**specialCategories** | [**List<SpecialCategory>**](SpecialCategory.md) |  | [optional] [default to const []]
**examCodes** | **List<String>** |  | [optional] [default to const []]

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


