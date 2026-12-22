# hm_api.api.BillingApi

## Load the API package
```dart
import 'package:hm_api/api.dart';
```

All URIs are relative to *https://api.heymey.app*

Method | HTTP request | Description
------------- | ------------- | -------------
[**cancelSubscription**](BillingApi.md#cancelsubscription) | **POST** /v1/billing/subscriptions/{id}/cancel | Stop auto-renew in one tap. No further charges; the time already paid for stays. Safe to repeat.
[**checkoutSeatPlan**](BillingApi.md#checkoutseatplan) | **POST** /v1/institutes/{institutionId}/seat-plans/checkout | INSTITUTION_ADMIN of this institution, or ADMIN. Creates a Razorpay order for seats x months at the Desk seat price (never an amount from the app). The plan stays pending, with no seats, until the payment is confirmed; then it starts and a receipt is issued to the institution. The buyer gets no Pro.
[**createInvoiceLink**](BillingApi.md#createinvoicelink) | **POST** /v1/me/invoices/{id}/link | A 10 minute signed link to the printable receipt page, so the phone's browser can open it (print or save as PDF there).
[**createOrder**](BillingApi.md#createorder) | **POST** /v1/billing/orders | Creates a Razorpay order for one product. The amount comes from the server's catalogue, never the app.
[**createSubscription**](BillingApi.md#createsubscription) | **POST** /v1/billing/subscriptions | Starts an auto-renewing plan (Razorpay subscription; UPI Autopay or card mandate). The amount is the server's price. Returns the Checkout parameters and the mandate terms to show first. One live subscription per kind.
[**endDeskProductPromo**](BillingApi.md#enddeskproductpromo) | **POST** /v1/desk/billing/products/{productId}/promo/end | End a promo now: the product returns to its list price. Role ADMIN. Audited.
[**exportFinancePayments**](BillingApi.md#exportfinancepayments) | **GET** /v1/desk/finance/export | CSV of paid and refunded payments in a date range. Role FINANCE or ADMIN. Audited.
[**getFinanceAttention**](BillingApi.md#getfinanceattention) | **GET** /v1/desk/finance/attention | Payments that need a person: stuck pending, recently failed, refunds Razorpay did not accept. Role FINANCE or ADMIN.
[**getFinancePayment**](BillingApi.md#getfinancepayment) | **GET** /v1/desk/finance/payments/{purchaseId} | One payment with its invoice, access, subscription and refunds. Role FINANCE or ADMIN.
[**getFinanceReconciliation**](BillingApi.md#getfinancereconciliation) | **GET** /v1/desk/finance/reconciliation | Compares recorded Razorpay payments with the access learners hold: paid without access, refunded still active, stuck. Role FINANCE or ADMIN.
[**getFinanceSummary**](BillingApi.md#getfinancesummary) | **GET** /v1/desk/finance/summary | Revenue for a date range: gross, refunded, kept, and by product. Default: last 30 days. Role FINANCE or ADMIN.
[**getMyInvoice**](BillingApi.md#getmyinvoice) | **GET** /v1/me/invoices/{id} | One of my receipts as JSON. Someone else's id is NOT_FOUND.
[**getMyInvoicePdf**](BillingApi.md#getmyinvoicepdf) | **GET** /v1/billing/invoices/{id}/pdf | One of my receipts as a PDF, for its owner only. With Razorpay test keys the page says: TEST - not a tax invoice. Someone else's id is NOT_FOUND.
[**getMySubscription**](BillingApi.md#getmysubscription) | **GET** /v1/me/subscription | My plan, Pro end date, Sparks balance and receipts.
[**listDeskPayments**](BillingApi.md#listdeskpayments) | **GET** /v1/desk/payments | Desk Finance: payments, newest first, with totals. Role FINANCE or ADMIN.
[**listDeskProducts**](BillingApi.md#listdeskproducts) | **GET** /v1/desk/billing/products | Desk Finance plans and prices: every product, switched off ones too, with the price note. Role FINANCE or ADMIN.
[**listFinancePayments**](BillingApi.md#listfinancepayments) | **GET** /v1/desk/finance/payments | Razorpay payments, newest first, filtered by status, plan and date, paged by cursor. Role FINANCE or ADMIN.
[**listMyInvoices**](BillingApi.md#listmyinvoices) | **GET** /v1/me/invoices | My payment receipts, newest first. A refunded one carries its refund receipt.
[**listProducts**](BillingApi.md#listproducts) | **GET** /v1/billing/products | What can be bought, with final prices in paise (nothing is added at checkout).
[**razorpayWebhook**](BillingApi.md#razorpaywebhook) | **POST** /v1/webhooks/razorpay | Razorpay events (payment.captured, payment.failed, refund.processed, payment.dispute.created/lost/won, subscription.*). The source of truth for payments.
[**refundFinancePayment**](BillingApi.md#refundfinancepayment) | **POST** /v1/desk/finance/payments/{purchaseId}/refund | Refund a payment through Razorpay (server side). Follows the documented rule: double charge or not delivered in full; Sparks only when the law requires; other reasons are Admin only. Audited.
[**requestSelfRefund**](BillingApi.md#requestselfrefund) | **POST** /v1/me/purchases/{id}/refund | Full refund from the app, no staff step: the first Pro purchase within 7 days if fewer than 3 full mock tests were started since. Sparks packs are not refundable from the app. Pro ends at once and auto-renew stops.
[**setDeskProductPromo**](BillingApi.md#setdeskproductpromo) | **POST** /v1/desk/billing/products/{productId}/promo | Start or change a real promo: list price, current price, optional label and end time. Role ADMIN. Needs `confirm` = the product code. Audited.
[**updateDeskProduct**](BillingApi.md#updatedeskproduct) | **POST** /v1/desk/billing/products/{productId} | Edit a product's title, description, badge, price or on/off. Role ADMIN. A price change needs `confirm` = the product code. Audited.
[**verifyPayment**](BillingApi.md#verifypayment) | **POST** /v1/billing/orders/{orderId}/verify | Checks Razorpay's payment signature and grants the product. Safe to repeat; the webhook grants it too.
[**verifyPlayPurchase**](BillingApi.md#verifyplaypurchase) | **POST** /v1/billing/play/verify | Play Store build only: checks a Google Play purchase token with Google and grants the one-time product once. The token must carry this account's id. Off (PAYMENTS_NOT_SET_UP) until the founder turns on Play Billing.
[**verifySubscription**](BillingApi.md#verifysubscription) | **POST** /v1/billing/subscriptions/{id}/verify | Checks Razorpay's signature (payment_id|subscription_id) after Checkout. Grants the first charge once it is captured; otherwise the webhook does.
[**viewInvoiceDocument**](BillingApi.md#viewinvoicedocument) | **GET** /v1/invoices/doc/{token} | Printable HTML receipt for a link token. With ?format=pdf the same receipt as a PDF file.


# **cancelSubscription**
> MySubscription cancelSubscription(id, idempotencyKey)

Stop auto-renew in one tap. No further charges; the time already paid for stays. Safe to repeat.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();
final id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.cancelSubscription(id, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->cancelSubscription: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**MySubscription**](MySubscription.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **checkoutSeatPlan**
> SeatPlanCheckout checkoutSeatPlan(institutionId, idempotencyKey, seatPlanCheckoutBody)

INSTITUTION_ADMIN of this institution, or ADMIN. Creates a Razorpay order for seats x months at the Desk seat price (never an amount from the app). The plan stays pending, with no seats, until the payment is confirmed; then it starts and a receipt is issued to the institution. The buyer gets no Pro.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();
final institutionId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final seatPlanCheckoutBody = SeatPlanCheckoutBody(); // SeatPlanCheckoutBody | 

try {
    final result = api_instance.checkoutSeatPlan(institutionId, idempotencyKey, seatPlanCheckoutBody);
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->checkoutSeatPlan: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **institutionId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **seatPlanCheckoutBody** | [**SeatPlanCheckoutBody**](SeatPlanCheckoutBody.md)|  | [optional] 

### Return type

[**SeatPlanCheckout**](SeatPlanCheckout.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createInvoiceLink**
> InvoiceLink createInvoiceLink(id, idempotencyKey)

A 10 minute signed link to the printable receipt page, so the phone's browser can open it (print or save as PDF there).

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();
final id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.createInvoiceLink(id, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->createInvoiceLink: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**InvoiceLink**](InvoiceLink.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createOrder**
> CheckoutOrder createOrder(idempotencyKey, createOrderBody)

Creates a Razorpay order for one product. The amount comes from the server's catalogue, never the app.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final createOrderBody = CreateOrderBody(); // CreateOrderBody | 

try {
    final result = api_instance.createOrder(idempotencyKey, createOrderBody);
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->createOrder: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **createOrderBody** | [**CreateOrderBody**](CreateOrderBody.md)|  | [optional] 

### Return type

[**CheckoutOrder**](CheckoutOrder.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createSubscription**
> SubscriptionCheckout createSubscription(idempotencyKey, createSubscriptionBody)

Starts an auto-renewing plan (Razorpay subscription; UPI Autopay or card mandate). The amount is the server's price. Returns the Checkout parameters and the mandate terms to show first. One live subscription per kind.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final createSubscriptionBody = CreateSubscriptionBody(); // CreateSubscriptionBody | 

try {
    final result = api_instance.createSubscription(idempotencyKey, createSubscriptionBody);
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->createSubscription: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **createSubscriptionBody** | [**CreateSubscriptionBody**](CreateSubscriptionBody.md)|  | [optional] 

### Return type

[**SubscriptionCheckout**](SubscriptionCheckout.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **endDeskProductPromo**
> DeskProduct endDeskProductPromo(productId, idempotencyKey)

End a promo now: the product returns to its list price. Role ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();
final productId = productId_example; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.endDeskProductPromo(productId, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->endDeskProductPromo: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **productId** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**DeskProduct**](DeskProduct.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **exportFinancePayments**
> FinanceExport exportFinancePayments(from, to)

CSV of paid and refunded payments in a date range. Role FINANCE or ADMIN. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();
final from = 2013-10-20T19:20:30+01:00; // DateTime | 
final to = 2013-10-20T19:20:30+01:00; // DateTime | 

try {
    final result = api_instance.exportFinancePayments(from, to);
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->exportFinancePayments: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **from** | **DateTime**|  | [optional] 
 **to** | **DateTime**|  | [optional] 

### Return type

[**FinanceExport**](FinanceExport.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getFinanceAttention**
> FinanceAttention getFinanceAttention()

Payments that need a person: stuck pending, recently failed, refunds Razorpay did not accept. Role FINANCE or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();

try {
    final result = api_instance.getFinanceAttention();
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->getFinanceAttention: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**FinanceAttention**](FinanceAttention.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getFinancePayment**
> FinanceDetail getFinancePayment(purchaseId)

One payment with its invoice, access, subscription and refunds. Role FINANCE or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();
final purchaseId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.getFinancePayment(purchaseId);
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->getFinancePayment: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **purchaseId** | **String**|  | 

### Return type

[**FinanceDetail**](FinanceDetail.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getFinanceReconciliation**
> FinanceReconciliation getFinanceReconciliation(from, to)

Compares recorded Razorpay payments with the access learners hold: paid without access, refunded still active, stuck. Role FINANCE or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();
final from = 2013-10-20T19:20:30+01:00; // DateTime | 
final to = 2013-10-20T19:20:30+01:00; // DateTime | 

try {
    final result = api_instance.getFinanceReconciliation(from, to);
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->getFinanceReconciliation: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **from** | **DateTime**|  | [optional] 
 **to** | **DateTime**|  | [optional] 

### Return type

[**FinanceReconciliation**](FinanceReconciliation.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getFinanceSummary**
> FinanceSummary getFinanceSummary(from, to)

Revenue for a date range: gross, refunded, kept, and by product. Default: last 30 days. Role FINANCE or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();
final from = 2013-10-20T19:20:30+01:00; // DateTime | 
final to = 2013-10-20T19:20:30+01:00; // DateTime | 

try {
    final result = api_instance.getFinanceSummary(from, to);
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->getFinanceSummary: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **from** | **DateTime**|  | [optional] 
 **to** | **DateTime**|  | [optional] 

### Return type

[**FinanceSummary**](FinanceSummary.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getMyInvoice**
> InvoiceView getMyInvoice(id)

One of my receipts as JSON. Someone else's id is NOT_FOUND.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();
final id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.getMyInvoice(id);
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->getMyInvoice: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**InvoiceView**](InvoiceView.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getMyInvoicePdf**
> String getMyInvoicePdf(id)

One of my receipts as a PDF, for its owner only. With Razorpay test keys the page says: TEST - not a tax invoice. Someone else's id is NOT_FOUND.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();
final id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.getMyInvoicePdf(id);
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->getMyInvoicePdf: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

**String**

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/pdf, application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getMySubscription**
> MySubscription getMySubscription()

My plan, Pro end date, Sparks balance and receipts.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();

try {
    final result = api_instance.getMySubscription();
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->getMySubscription: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**MySubscription**](MySubscription.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDeskPayments**
> DeskPaymentList listDeskPayments()

Desk Finance: payments, newest first, with totals. Role FINANCE or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();

try {
    final result = api_instance.listDeskPayments();
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->listDeskPayments: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**DeskPaymentList**](DeskPaymentList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDeskProducts**
> DeskProductList listDeskProducts()

Desk Finance plans and prices: every product, switched off ones too, with the price note. Role FINANCE or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();

try {
    final result = api_instance.listDeskProducts();
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->listDeskProducts: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**DeskProductList**](DeskProductList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listFinancePayments**
> FinancePaymentPage listFinancePayments(status, plan, from, to, before, limit)

Razorpay payments, newest first, filtered by status, plan and date, paged by cursor. Role FINANCE or ADMIN.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();
final status = status_example; // String | 
final plan = plan_example; // String | 
final from = 2013-10-20T19:20:30+01:00; // DateTime | 
final to = 2013-10-20T19:20:30+01:00; // DateTime | 
final before = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final limit = 56; // int | 

try {
    final result = api_instance.listFinancePayments(status, plan, from, to, before, limit);
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->listFinancePayments: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **status** | **String**|  | [optional] 
 **plan** | **String**|  | [optional] 
 **from** | **DateTime**|  | [optional] 
 **to** | **DateTime**|  | [optional] 
 **before** | **String**|  | [optional] 
 **limit** | **int**|  | [optional] [default to 25]

### Return type

[**FinancePaymentPage**](FinancePaymentPage.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listMyInvoices**
> InvoiceList listMyInvoices()

My payment receipts, newest first. A refunded one carries its refund receipt.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();

try {
    final result = api_instance.listMyInvoices();
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->listMyInvoices: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**InvoiceList**](InvoiceList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listProducts**
> ProductList listProducts()

What can be bought, with final prices in paise (nothing is added at checkout).

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = BillingApi();

try {
    final result = api_instance.listProducts();
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->listProducts: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**ProductList**](ProductList.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **razorpayWebhook**
> RazorpayWebhookAck razorpayWebhook(xRazorpaySignature, requestBody)

Razorpay events (payment.captured, payment.failed, refund.processed, payment.dispute.created/lost/won, subscription.*). The source of truth for payments.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = BillingApi();
final xRazorpaySignature = xRazorpaySignature_example; // String | 
final requestBody = Map<String, Object>(); // Map<String, Object> | 

try {
    final result = api_instance.razorpayWebhook(xRazorpaySignature, requestBody);
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->razorpayWebhook: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **xRazorpaySignature** | **String**|  | 
 **requestBody** | [**Map<String, Object>**](Object.md)|  | [optional] 

### Return type

[**RazorpayWebhookAck**](RazorpayWebhookAck.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **refundFinancePayment**
> RefundResult refundFinancePayment(purchaseId, idempotencyKey, refundBody)

Refund a payment through Razorpay (server side). Follows the documented rule: double charge or not delivered in full; Sparks only when the law requires; other reasons are Admin only. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();
final purchaseId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final refundBody = RefundBody(); // RefundBody | 

try {
    final result = api_instance.refundFinancePayment(purchaseId, idempotencyKey, refundBody);
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->refundFinancePayment: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **purchaseId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **refundBody** | [**RefundBody**](RefundBody.md)|  | [optional] 

### Return type

[**RefundResult**](RefundResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **requestSelfRefund**
> SelfRefundResult requestSelfRefund(id, idempotencyKey)

Full refund from the app, no staff step: the first Pro purchase within 7 days if fewer than 3 full mock tests were started since. Sparks packs are not refundable from the app. Pro ends at once and auto-renew stops.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();
final id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.requestSelfRefund(id, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->requestSelfRefund: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **idempotencyKey** | **String**|  | 

### Return type

[**SelfRefundResult**](SelfRefundResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setDeskProductPromo**
> DeskProduct setDeskProductPromo(productId, idempotencyKey, setPromoBody)

Start or change a real promo: list price, current price, optional label and end time. Role ADMIN. Needs `confirm` = the product code. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();
final productId = productId_example; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final setPromoBody = SetPromoBody(); // SetPromoBody | 

try {
    final result = api_instance.setDeskProductPromo(productId, idempotencyKey, setPromoBody);
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->setDeskProductPromo: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **productId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **setPromoBody** | [**SetPromoBody**](SetPromoBody.md)|  | [optional] 

### Return type

[**DeskProduct**](DeskProduct.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateDeskProduct**
> DeskProduct updateDeskProduct(productId, idempotencyKey, updateProductBody)

Edit a product's title, description, badge, price or on/off. Role ADMIN. A price change needs `confirm` = the product code. Audited.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();
final productId = productId_example; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final updateProductBody = UpdateProductBody(); // UpdateProductBody | 

try {
    final result = api_instance.updateDeskProduct(productId, idempotencyKey, updateProductBody);
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->updateDeskProduct: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **productId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **updateProductBody** | [**UpdateProductBody**](UpdateProductBody.md)|  | [optional] 

### Return type

[**DeskProduct**](DeskProduct.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **verifyPayment**
> VerifyResult verifyPayment(orderId, idempotencyKey, verifyPaymentBody)

Checks Razorpay's payment signature and grants the product. Safe to repeat; the webhook grants it too.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();
final orderId = orderId_example; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final verifyPaymentBody = VerifyPaymentBody(); // VerifyPaymentBody | 

try {
    final result = api_instance.verifyPayment(orderId, idempotencyKey, verifyPaymentBody);
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->verifyPayment: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **orderId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **verifyPaymentBody** | [**VerifyPaymentBody**](VerifyPaymentBody.md)|  | [optional] 

### Return type

[**VerifyResult**](VerifyResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **verifyPlayPurchase**
> PlayVerifyResult verifyPlayPurchase(idempotencyKey, verifyPlayPurchaseBody)

Play Store build only: checks a Google Play purchase token with Google and grants the one-time product once. The token must carry this account's id. Off (PAYMENTS_NOT_SET_UP) until the founder turns on Play Billing.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final verifyPlayPurchaseBody = VerifyPlayPurchaseBody(); // VerifyPlayPurchaseBody | 

try {
    final result = api_instance.verifyPlayPurchase(idempotencyKey, verifyPlayPurchaseBody);
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->verifyPlayPurchase: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **verifyPlayPurchaseBody** | [**VerifyPlayPurchaseBody**](VerifyPlayPurchaseBody.md)|  | [optional] 

### Return type

[**PlayVerifyResult**](PlayVerifyResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **verifySubscription**
> SubscriptionVerifyResult verifySubscription(id, idempotencyKey, verifyPaymentBody)

Checks Razorpay's signature (payment_id|subscription_id) after Checkout. Grants the first charge once it is captured; otherwise the webhook does.

### Example
```dart
import 'package:hm_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = BillingApi();
final id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final verifyPaymentBody = VerifyPaymentBody(); // VerifyPaymentBody | 

try {
    final result = api_instance.verifySubscription(id, idempotencyKey, verifyPaymentBody);
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->verifySubscription: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **verifyPaymentBody** | [**VerifyPaymentBody**](VerifyPaymentBody.md)|  | [optional] 

### Return type

[**SubscriptionVerifyResult**](SubscriptionVerifyResult.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **viewInvoiceDocument**
> String viewInvoiceDocument(token, format)

Printable HTML receipt for a link token. With ?format=pdf the same receipt as a PDF file.

### Example
```dart
import 'package:hm_api/api.dart';

final api_instance = BillingApi();
final token = token_example; // String | 
final format = format_example; // String | 

try {
    final result = api_instance.viewInvoiceDocument(token, format);
    print(result);
} catch (e) {
    print('Exception when calling BillingApi->viewInvoiceDocument: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **token** | **String**|  | 
 **format** | **String**|  | [optional] 

### Return type

**String**

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: text/html, application/pdf, application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

