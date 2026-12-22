# hm_api.api.CalendarApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**createCalendarFeed**](CalendarApi.md#createcalendarfeed) | **POST** /v1/me/calendar-feed | Make a new private calendar link (replaces the old one). Subscribe to it from Google Calendar (Other calendars, From URL) or any calendar app.
[**getCalendarFeed**](CalendarApi.md#getcalendarfeed) | **GET** /v1/me/calendar-feed | Whether I have a calendar subscription link. The link itself is shown only when made.
[**getCalendarFeedIcs**](CalendarApi.md#getcalendarfeedics) | **GET** /v1/calendar/{token}.ics | The calendar (iCalendar, RFC 5545) for a private link: exam dates and planned study blocks for 14 days. Cached 15 minutes.
[**revokeCalendarFeed**](CalendarApi.md#revokecalendarfeed) | **POST** /v1/me/calendar-feed/revoke | Turn off my calendar link. Calendars subscribed to it stop updating.


# **createCalendarFeed**
> CalendarFeedLink createCalendarFeed(idempotencyKey)

Make a new private calendar link (replaces the old one). Subscribe to it from Google Calendar (Other calendars, From URL) or any calendar app.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = CalendarApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.createCalendarFeed(idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling CalendarApi->createCalendarFeed: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 

### Return type

[**CalendarFeedLink**](CalendarFeedLink.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getCalendarFeed**
> CalendarFeedStatus getCalendarFeed()

Whether I have a calendar subscription link. The link itself is shown only when made.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = CalendarApi();

try {
    final result = api_instance.getCalendarFeed();
    print(result);
} catch (e) {
    print('Exception when calling CalendarApi->getCalendarFeed: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**CalendarFeedStatus**](CalendarFeedStatus.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getCalendarFeedIcs**
> String getCalendarFeedIcs(token)

The calendar (iCalendar, RFC 5545) for a private link: exam dates and planned study blocks for 14 days. Cached 15 minutes.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = CalendarApi();
final token = token_example; // String | 

try {
    final result = api_instance.getCalendarFeedIcs(token);
    print(result);
} catch (e) {
    print('Exception when calling CalendarApi->getCalendarFeedIcs: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **token** | **String**|  | 

### Return type

**String**

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: text/calendar, application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **revokeCalendarFeed**
> RoomDone revokeCalendarFeed(idempotencyKey)

Turn off my calendar link. Calendars subscribed to it stop updating.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = CalendarApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.revokeCalendarFeed(idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling CalendarApi->revokeCalendarFeed: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 

### Return type

[**RoomDone**](RoomDone.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

