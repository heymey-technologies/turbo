# hm_api.api.AuditApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**exportAudit**](AuditApi.md#exportaudit) | **GET** /v1/desk/admin/audit/export | CSV of audit entries matching the filters (up to 5,000, newest first). Role ADMIN. The export itself is audited.
[**searchAudit**](AuditApi.md#searchaudit) | **GET** /v1/desk/admin/audit | Audit log, newest first. Read-only. Role ADMIN.


# **exportAudit**
> AuditExport exportAudit(action, actorId, entityType, severity, q, from, to)

CSV of audit entries matching the filters (up to 5,000, newest first). Role ADMIN. The export itself is audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = AuditApi();
final action = action_example; // String | 
final actorId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final entityType = entityType_example; // String | 
final severity = severity_example; // String | 
final q = q_example; // String | 
final from = 2013-10-20T19:20:30+01:00; // DateTime | 
final to = 2013-10-20T19:20:30+01:00; // DateTime | 

try {
    final result = api_instance.exportAudit(action, actorId, entityType, severity, q, from, to);
    print(result);
} catch (e) {
    print('Exception when calling AuditApi->exportAudit: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **action** | **String**|  | [optional] 
 **actorId** | **String**|  | [optional] 
 **entityType** | **String**|  | [optional] 
 **severity** | **String**|  | [optional] 
 **q** | **String**|  | [optional] 
 **from** | **DateTime**|  | [optional] 
 **to** | **DateTime**|  | [optional] 

### Return type

[**AuditExport**](AuditExport.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **searchAudit**
> AuditPage searchAudit(action, actorId, target, entityType, severity, q, from, to, before, limit)

Audit log, newest first. Read-only. Role ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = AuditApi();
final action = action_example; // String | 
final actorId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final target = target_example; // String | 
final entityType = entityType_example; // String | 
final severity = severity_example; // String | 
final q = q_example; // String | 
final from = 2013-10-20T19:20:30+01:00; // DateTime | 
final to = 2013-10-20T19:20:30+01:00; // DateTime | 
final before = before_example; // String | 
final limit = 56; // int | 

try {
    final result = api_instance.searchAudit(action, actorId, target, entityType, severity, q, from, to, before, limit);
    print(result);
} catch (e) {
    print('Exception when calling AuditApi->searchAudit: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **action** | **String**|  | [optional] 
 **actorId** | **String**|  | [optional] 
 **target** | **String**|  | [optional] 
 **entityType** | **String**|  | [optional] 
 **severity** | **String**|  | [optional] 
 **q** | **String**|  | [optional] 
 **from** | **DateTime**|  | [optional] 
 **to** | **DateTime**|  | [optional] 
 **before** | **String**|  | [optional] 
 **limit** | **int**|  | [optional] [default to 50]

### Return type

[**AuditPage**](AuditPage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

