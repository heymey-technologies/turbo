# hm_api.model.EmailUsage

## Load the model package
```dart
import 'package:hm_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**generatedAt** | [**DateTime**](DateTime.md) |  | 
**dayKey** | **String** | Today in India, YYYY-MM-DD. | 
**recording** | [**EmailUsageRecording**](EmailUsageRecording.md) |  | 
**providers** | [**List<EmailUsageProvidersInner>**](EmailUsageProvidersInner.md) |  | [default to const []]
**purposesToday** | [**List<EmailUsageProvidersInnerByPurposeInner>**](EmailUsageProvidersInnerByPurposeInner.md) |  | [default to const []]
**abuse** | [**EmailUsageAbuse**](EmailUsageAbuse.md) |  | 
**failures** | [**List<EmailUsageFailuresInner>**](EmailUsageFailuresInner.md) |  | [default to const []]

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


