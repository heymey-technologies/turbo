# hm_api.model.SaveCosmeticBody

## Load the model package
```dart
import 'package:hm_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**key** | **String** |  | 
**kind** | [**CosmeticKind**](CosmeticKind.md) |  | 
**name** | **String** |  | 
**description** | **String** |  | [optional] [default to '']
**rarity** | [**CosmeticRarity**](CosmeticRarity.md) |  | 
**unlockRule** | [**CosmeticUnlockRule**](CosmeticUnlockRule.md) |  | 
**pricePoints** | **int** |  | [optional] 
**priceSparks** | **int** |  | [optional] 
**minLevel** | **int** |  | [optional] 
**trophyCode** | **String** |  | [optional] 
**seasonTag** | **String** |  | [optional] 
**collection** | **String** |  | [optional] 
**artworkUrl** | **String** |  | [optional] 
**palette** | **List<String>** |  | [optional] [default to const []]
**sortOrder** | **int** |  | [optional] [default to 0]
**proOnly** | **bool** | Only for Pro learners. Must use the free unlock rule: Pro items are never priced | [optional] [default to false]
**active** | **bool** |  | [optional] [default to true]

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


