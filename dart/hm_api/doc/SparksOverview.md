# hm_api.model.SparksOverview

## Load the model package
```dart
import 'package:hm_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**sold** | **int** | Sparks credited by verified purchases, all time | 
**spent** | **int** | Sparks spent on cosmetics, all time | 
**reversed** | **int** | Sparks taken back after refunds | 
**outstanding** | **int** | Sparks held by learners now | 
**holders** | **int** | Learners with a Sparks balance above zero | 
**last30Days** | [**SparksOverviewLast30Days**](SparksOverviewLast30Days.md) |  | 
**topItems** | [**List<SparksOverviewTopItemsInner>**](SparksOverviewTopItemsInner.md) |  | [default to const []]

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


