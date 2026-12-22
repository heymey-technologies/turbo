# hm_api.model.CosmeticView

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
**trophyTitle** | **String** |  | 
**owned** | **bool** | Free items, earned items and bought items are all owned | 
**equipped** | **bool** |  | 
**canBuy** | **bool** | True when the item has a price and the learner has not bought it yet | 
**lockedReason** | **String** | Plain English: what to do to unlock it. null when owned | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


