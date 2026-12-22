# hm_api.api.PlatformApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getAppVersion**](PlatformApi.md#getappversion) | **GET** /v1/app/version | The newest Android build for the channel (GitHub APK or Google Play), the minimum build that may still run, release notes and where to get it. Policy is set in Desk (App updates).
[**getHealth**](PlatformApi.md#gethealth) | **GET** /v1/health | Liveness + dependency checks


# **getAppVersion**
> AppVersion getAppVersion(platform, channel)

The newest Android build for the channel (GitHub APK or Google Play), the minimum build that may still run, release notes and where to get it. Policy is set in Desk (App updates).

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = PlatformApi();
final platform = platform_example; // String | 
final channel = channel_example; // String | 

try {
    final result = api_instance.getAppVersion(platform, channel);
    print(result);
} catch (e) {
    print('Exception when calling PlatformApi->getAppVersion: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **platform** | **String**|  | [optional] [default to 'android']
 **channel** | **String**|  | [optional] [default to 'sideload']

### Return type

[**AppVersion**](AppVersion.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getHealth**
> HealthResponse getHealth()

Liveness + dependency checks

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = PlatformApi();

try {
    final result = api_instance.getHealth();
    print(result);
} catch (e) {
    print('Exception when calling PlatformApi->getHealth: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**HealthResponse**](HealthResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

