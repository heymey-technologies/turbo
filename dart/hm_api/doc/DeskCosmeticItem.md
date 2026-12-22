# hm_api.model.DeskCosmeticItem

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
**description** | **String** |  | 
**rarity** | [**CosmeticRarity**](CosmeticRarity.md) |  | 
**unlockRule** | [**CosmeticUnlockRule**](CosmeticUnlockRule.md) |  | 
**pricePoints** | **int** |  | 
**priceSparks** | **int** |  | 
**minLevel** | **int** |  | 
**trophyCode** | **String** |  | 
**seasonTag** | **String** |  | 
**collection** | **String** | Avatars: male or female | 
**artworkUrl** | **String** |  | 
**bundledAsset** | **String** | Avatar picture shipped inside the app, e.g. female/braids_diya.webp | 
**palette** | **List<String>** | Two to four colours the app uses to draw a frame, theme or Map skin | [default to const []]
**sortOrder** | **int** |  | 
**proOnly** | **bool** | Part of HeyMey Pro: free learners cannot use it, and it is never sold | 
**active** | **bool** |  | 
**updatedBy** | **String** |  | 
**updatedAt** | [**DateTime**](DateTime.md) |  | 
**owners** | **int** | Learners who bought it with Points or Sparks | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


