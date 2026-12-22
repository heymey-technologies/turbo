# hm_api.model.EmailUsageProvidersInner

## Load the model package
```dart
import 'package:hm_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**provider** | **String** |  | 
**configured** | **bool** |  | 
**role** | **String** |  | 
**dailyLimit** | **int** |  | 
**used** | **int** |  | 
**percentUsed** | **int** |  | 
**remaining** | **int** |  | 
**level** | **String** |  | 
**today** | [**EmailUsageProvidersInnerToday**](EmailUsageProvidersInnerToday.md) |  | 
**days** | [**List<EmailUsageProvidersInnerDaysInner>**](EmailUsageProvidersInnerDaysInner.md) |  | [default to const []]
**byPurpose** | [**List<EmailUsageProvidersInnerByPurposeInner>**](EmailUsageProvidersInnerByPurposeInner.md) |  | [default to const []]

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


