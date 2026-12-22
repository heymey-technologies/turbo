//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class BillingApi {
  BillingApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Stop auto-renew in one tap. No further charges; the time already paid for stays. Safe to repeat.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> cancelSubscriptionWithHttpInfo(String id, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/billing/subscriptions/{id}/cancel'
      .replaceAll('{id}', id);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Stop auto-renew in one tap. No further charges; the time already paid for stays. Safe to repeat.
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<MySubscription?> cancelSubscription(String id, String idempotencyKey,) async {
    final response = await cancelSubscriptionWithHttpInfo(id, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'MySubscription',) as MySubscription;
    
    }
    return null;
  }

  /// INSTITUTION_ADMIN of this institution, or ADMIN. Creates a Razorpay order for seats x months at the Desk seat price (never an amount from the app). The plan stays pending, with no seats, until the payment is confirmed; then it starts and a receipt is issued to the institution. The buyer gets no Pro.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SeatPlanCheckoutBody] seatPlanCheckoutBody:
  Future<Response> checkoutSeatPlanWithHttpInfo(String institutionId, String idempotencyKey, { SeatPlanCheckoutBody? seatPlanCheckoutBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/institutes/{institutionId}/seat-plans/checkout'
      .replaceAll('{institutionId}', institutionId);

    // ignore: prefer_final_locals
    Object? postBody = seatPlanCheckoutBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// INSTITUTION_ADMIN of this institution, or ADMIN. Creates a Razorpay order for seats x months at the Desk seat price (never an amount from the app). The plan stays pending, with no seats, until the payment is confirmed; then it starts and a receipt is issued to the institution. The buyer gets no Pro.
  ///
  /// Parameters:
  ///
  /// * [String] institutionId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SeatPlanCheckoutBody] seatPlanCheckoutBody:
  Future<SeatPlanCheckout?> checkoutSeatPlan(String institutionId, String idempotencyKey, { SeatPlanCheckoutBody? seatPlanCheckoutBody, }) async {
    final response = await checkoutSeatPlanWithHttpInfo(institutionId, idempotencyKey,  seatPlanCheckoutBody: seatPlanCheckoutBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SeatPlanCheckout',) as SeatPlanCheckout;
    
    }
    return null;
  }

  /// A 10 minute signed link to the printable receipt page, so the phone's browser can open it (print or save as PDF there).
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> createInvoiceLinkWithHttpInfo(String id, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/invoices/{id}/link'
      .replaceAll('{id}', id);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// A 10 minute signed link to the printable receipt page, so the phone's browser can open it (print or save as PDF there).
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<InvoiceLink?> createInvoiceLink(String id, String idempotencyKey,) async {
    final response = await createInvoiceLinkWithHttpInfo(id, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InvoiceLink',) as InvoiceLink;
    
    }
    return null;
  }

  /// Creates a Razorpay order for one product. The amount comes from the server's catalogue, never the app.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CreateOrderBody] createOrderBody:
  Future<Response> createOrderWithHttpInfo(String idempotencyKey, { CreateOrderBody? createOrderBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/billing/orders';

    // ignore: prefer_final_locals
    Object? postBody = createOrderBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Creates a Razorpay order for one product. The amount comes from the server's catalogue, never the app.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CreateOrderBody] createOrderBody:
  Future<CheckoutOrder?> createOrder(String idempotencyKey, { CreateOrderBody? createOrderBody, }) async {
    final response = await createOrderWithHttpInfo(idempotencyKey,  createOrderBody: createOrderBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CheckoutOrder',) as CheckoutOrder;
    
    }
    return null;
  }

  /// Starts an auto-renewing plan (Razorpay subscription; UPI Autopay or card mandate). The amount is the server's price. Returns the Checkout parameters and the mandate terms to show first. One live subscription per kind.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CreateSubscriptionBody] createSubscriptionBody:
  Future<Response> createSubscriptionWithHttpInfo(String idempotencyKey, { CreateSubscriptionBody? createSubscriptionBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/billing/subscriptions';

    // ignore: prefer_final_locals
    Object? postBody = createSubscriptionBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Starts an auto-renewing plan (Razorpay subscription; UPI Autopay or card mandate). The amount is the server's price. Returns the Checkout parameters and the mandate terms to show first. One live subscription per kind.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [CreateSubscriptionBody] createSubscriptionBody:
  Future<SubscriptionCheckout?> createSubscription(String idempotencyKey, { CreateSubscriptionBody? createSubscriptionBody, }) async {
    final response = await createSubscriptionWithHttpInfo(idempotencyKey,  createSubscriptionBody: createSubscriptionBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SubscriptionCheckout',) as SubscriptionCheckout;
    
    }
    return null;
  }

  /// End a promo now: the product returns to its list price. Role ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] productId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> endDeskProductPromoWithHttpInfo(String productId, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/billing/products/{productId}/promo/end'
      .replaceAll('{productId}', productId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// End a promo now: the product returns to its list price. Role ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] productId (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<DeskProduct?> endDeskProductPromo(String productId, String idempotencyKey,) async {
    final response = await endDeskProductPromoWithHttpInfo(productId, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskProduct',) as DeskProduct;
    
    }
    return null;
  }

  /// CSV of paid and refunded payments in a date range. Role FINANCE or ADMIN. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  Future<Response> exportFinancePaymentsWithHttpInfo({ DateTime? from, DateTime? to, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/finance/export';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (from != null) {
      queryParams.addAll(_queryParams('', 'from', from));
    }
    if (to != null) {
      queryParams.addAll(_queryParams('', 'to', to));
    }

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// CSV of paid and refunded payments in a date range. Role FINANCE or ADMIN. Audited.
  ///
  /// Parameters:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  Future<FinanceExport?> exportFinancePayments({ DateTime? from, DateTime? to, }) async {
    final response = await exportFinancePaymentsWithHttpInfo( from: from, to: to, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FinanceExport',) as FinanceExport;
    
    }
    return null;
  }

  /// Payments that need a person: stuck pending, recently failed, refunds Razorpay did not accept. Role FINANCE or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getFinanceAttentionWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/finance/attention';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Payments that need a person: stuck pending, recently failed, refunds Razorpay did not accept. Role FINANCE or ADMIN.
  Future<FinanceAttention?> getFinanceAttention() async {
    final response = await getFinanceAttentionWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FinanceAttention',) as FinanceAttention;
    
    }
    return null;
  }

  /// One payment with its invoice, access, subscription and refunds. Role FINANCE or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] purchaseId (required):
  Future<Response> getFinancePaymentWithHttpInfo(String purchaseId,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/finance/payments/{purchaseId}'
      .replaceAll('{purchaseId}', purchaseId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// One payment with its invoice, access, subscription and refunds. Role FINANCE or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] purchaseId (required):
  Future<FinanceDetail?> getFinancePayment(String purchaseId,) async {
    final response = await getFinancePaymentWithHttpInfo(purchaseId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FinanceDetail',) as FinanceDetail;
    
    }
    return null;
  }

  /// Compares recorded Razorpay payments with the access learners hold: paid without access, refunded still active, stuck. Role FINANCE or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  Future<Response> getFinanceReconciliationWithHttpInfo({ DateTime? from, DateTime? to, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/finance/reconciliation';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (from != null) {
      queryParams.addAll(_queryParams('', 'from', from));
    }
    if (to != null) {
      queryParams.addAll(_queryParams('', 'to', to));
    }

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Compares recorded Razorpay payments with the access learners hold: paid without access, refunded still active, stuck. Role FINANCE or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  Future<FinanceReconciliation?> getFinanceReconciliation({ DateTime? from, DateTime? to, }) async {
    final response = await getFinanceReconciliationWithHttpInfo( from: from, to: to, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FinanceReconciliation',) as FinanceReconciliation;
    
    }
    return null;
  }

  /// Revenue for a date range: gross, refunded, kept, and by product. Default: last 30 days. Role FINANCE or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  Future<Response> getFinanceSummaryWithHttpInfo({ DateTime? from, DateTime? to, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/finance/summary';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (from != null) {
      queryParams.addAll(_queryParams('', 'from', from));
    }
    if (to != null) {
      queryParams.addAll(_queryParams('', 'to', to));
    }

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Revenue for a date range: gross, refunded, kept, and by product. Default: last 30 days. Role FINANCE or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  Future<FinanceSummary?> getFinanceSummary({ DateTime? from, DateTime? to, }) async {
    final response = await getFinanceSummaryWithHttpInfo( from: from, to: to, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FinanceSummary',) as FinanceSummary;
    
    }
    return null;
  }

  /// One of my receipts as JSON. Someone else's id is NOT_FOUND.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  Future<Response> getMyInvoiceWithHttpInfo(String id,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/invoices/{id}'
      .replaceAll('{id}', id);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// One of my receipts as JSON. Someone else's id is NOT_FOUND.
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  Future<InvoiceView?> getMyInvoice(String id,) async {
    final response = await getMyInvoiceWithHttpInfo(id,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InvoiceView',) as InvoiceView;
    
    }
    return null;
  }

  /// One of my receipts as a PDF, for its owner only. With Razorpay test keys the page says: TEST - not a tax invoice. Someone else's id is NOT_FOUND.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  Future<Response> getMyInvoicePdfWithHttpInfo(String id,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/billing/invoices/{id}/pdf'
      .replaceAll('{id}', id);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// One of my receipts as a PDF, for its owner only. With Razorpay test keys the page says: TEST - not a tax invoice. Someone else's id is NOT_FOUND.
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  Future<String?> getMyInvoicePdf(String id,) async {
    final response = await getMyInvoicePdfWithHttpInfo(id,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'String',) as String;
    
    }
    return null;
  }

  /// My plan, Pro end date, Sparks balance and receipts.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getMySubscriptionWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/subscription';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// My plan, Pro end date, Sparks balance and receipts.
  Future<MySubscription?> getMySubscription() async {
    final response = await getMySubscriptionWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'MySubscription',) as MySubscription;
    
    }
    return null;
  }

  /// Desk Finance: payments, newest first, with totals. Role FINANCE or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listDeskPaymentsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/payments';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Desk Finance: payments, newest first, with totals. Role FINANCE or ADMIN.
  Future<DeskPaymentList?> listDeskPayments() async {
    final response = await listDeskPaymentsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskPaymentList',) as DeskPaymentList;
    
    }
    return null;
  }

  /// Desk Finance plans and prices: every product, switched off ones too, with the price note. Role FINANCE or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listDeskProductsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/billing/products';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Desk Finance plans and prices: every product, switched off ones too, with the price note. Role FINANCE or ADMIN.
  Future<DeskProductList?> listDeskProducts() async {
    final response = await listDeskProductsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskProductList',) as DeskProductList;
    
    }
    return null;
  }

  /// Razorpay payments, newest first, filtered by status, plan and date, paged by cursor. Role FINANCE or ADMIN.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] status:
  ///
  /// * [String] plan:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  ///
  /// * [String] before:
  ///
  /// * [int] limit:
  Future<Response> listFinancePaymentsWithHttpInfo({ String? status, String? plan, DateTime? from, DateTime? to, String? before, int? limit, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/finance/payments';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (status != null) {
      queryParams.addAll(_queryParams('', 'status', status));
    }
    if (plan != null) {
      queryParams.addAll(_queryParams('', 'plan', plan));
    }
    if (from != null) {
      queryParams.addAll(_queryParams('', 'from', from));
    }
    if (to != null) {
      queryParams.addAll(_queryParams('', 'to', to));
    }
    if (before != null) {
      queryParams.addAll(_queryParams('', 'before', before));
    }
    if (limit != null) {
      queryParams.addAll(_queryParams('', 'limit', limit));
    }

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Razorpay payments, newest first, filtered by status, plan and date, paged by cursor. Role FINANCE or ADMIN.
  ///
  /// Parameters:
  ///
  /// * [String] status:
  ///
  /// * [String] plan:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  ///
  /// * [String] before:
  ///
  /// * [int] limit:
  Future<FinancePaymentPage?> listFinancePayments({ String? status, String? plan, DateTime? from, DateTime? to, String? before, int? limit, }) async {
    final response = await listFinancePaymentsWithHttpInfo( status: status, plan: plan, from: from, to: to, before: before, limit: limit, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'FinancePaymentPage',) as FinancePaymentPage;
    
    }
    return null;
  }

  /// My payment receipts, newest first. A refunded one carries its refund receipt.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listMyInvoicesWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/invoices';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// My payment receipts, newest first. A refunded one carries its refund receipt.
  Future<InvoiceList?> listMyInvoices() async {
    final response = await listMyInvoicesWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InvoiceList',) as InvoiceList;
    
    }
    return null;
  }

  /// What can be bought, with final prices in paise (nothing is added at checkout).
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listProductsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/billing/products';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// What can be bought, with final prices in paise (nothing is added at checkout).
  Future<ProductList?> listProducts() async {
    final response = await listProductsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ProductList',) as ProductList;
    
    }
    return null;
  }

  /// Razorpay events (payment.captured, payment.failed, refund.processed, payment.dispute.created/lost/won, subscription.*). The source of truth for payments.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] xRazorpaySignature (required):
  ///
  /// * [Map<String, Object>] requestBody:
  Future<Response> razorpayWebhookWithHttpInfo(String xRazorpaySignature, { Map<String, Object>? requestBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/webhooks/razorpay';

    // ignore: prefer_final_locals
    Object? postBody = requestBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'x-razorpay-signature'] = parameterToString(xRazorpaySignature);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Razorpay events (payment.captured, payment.failed, refund.processed, payment.dispute.created/lost/won, subscription.*). The source of truth for payments.
  ///
  /// Parameters:
  ///
  /// * [String] xRazorpaySignature (required):
  ///
  /// * [Map<String, Object>] requestBody:
  Future<RazorpayWebhookAck?> razorpayWebhook(String xRazorpaySignature, { Map<String, Object>? requestBody, }) async {
    final response = await razorpayWebhookWithHttpInfo(xRazorpaySignature,  requestBody: requestBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'RazorpayWebhookAck',) as RazorpayWebhookAck;
    
    }
    return null;
  }

  /// Refund a payment through Razorpay (server side). Follows the documented rule: double charge or not delivered in full; Sparks only when the law requires; other reasons are Admin only. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] purchaseId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [RefundBody] refundBody:
  Future<Response> refundFinancePaymentWithHttpInfo(String purchaseId, String idempotencyKey, { RefundBody? refundBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/finance/payments/{purchaseId}/refund'
      .replaceAll('{purchaseId}', purchaseId);

    // ignore: prefer_final_locals
    Object? postBody = refundBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Refund a payment through Razorpay (server side). Follows the documented rule: double charge or not delivered in full; Sparks only when the law requires; other reasons are Admin only. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] purchaseId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [RefundBody] refundBody:
  Future<RefundResult?> refundFinancePayment(String purchaseId, String idempotencyKey, { RefundBody? refundBody, }) async {
    final response = await refundFinancePaymentWithHttpInfo(purchaseId, idempotencyKey,  refundBody: refundBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'RefundResult',) as RefundResult;
    
    }
    return null;
  }

  /// Full refund from the app, no staff step: the first Pro purchase within 7 days if fewer than 3 full mock tests were started since. Sparks packs are not refundable from the app. Pro ends at once and auto-renew stops.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<Response> requestSelfRefundWithHttpInfo(String id, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/purchases/{id}/refund'
      .replaceAll('{id}', id);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Full refund from the app, no staff step: the first Pro purchase within 7 days if fewer than 3 full mock tests were started since. Sparks packs are not refundable from the app. Pro ends at once and auto-renew stops.
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] idempotencyKey (required):
  Future<SelfRefundResult?> requestSelfRefund(String id, String idempotencyKey,) async {
    final response = await requestSelfRefundWithHttpInfo(id, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SelfRefundResult',) as SelfRefundResult;
    
    }
    return null;
  }

  /// Start or change a real promo: list price, current price, optional label and end time. Role ADMIN. Needs `confirm` = the product code. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] productId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SetPromoBody] setPromoBody:
  Future<Response> setDeskProductPromoWithHttpInfo(String productId, String idempotencyKey, { SetPromoBody? setPromoBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/billing/products/{productId}/promo'
      .replaceAll('{productId}', productId);

    // ignore: prefer_final_locals
    Object? postBody = setPromoBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Start or change a real promo: list price, current price, optional label and end time. Role ADMIN. Needs `confirm` = the product code. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] productId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [SetPromoBody] setPromoBody:
  Future<DeskProduct?> setDeskProductPromo(String productId, String idempotencyKey, { SetPromoBody? setPromoBody, }) async {
    final response = await setDeskProductPromoWithHttpInfo(productId, idempotencyKey,  setPromoBody: setPromoBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskProduct',) as DeskProduct;
    
    }
    return null;
  }

  /// Edit a product's title, description, badge, price or on/off. Role ADMIN. A price change needs `confirm` = the product code. Audited.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] productId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [UpdateProductBody] updateProductBody:
  Future<Response> updateDeskProductWithHttpInfo(String productId, String idempotencyKey, { UpdateProductBody? updateProductBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/desk/billing/products/{productId}'
      .replaceAll('{productId}', productId);

    // ignore: prefer_final_locals
    Object? postBody = updateProductBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Edit a product's title, description, badge, price or on/off. Role ADMIN. A price change needs `confirm` = the product code. Audited.
  ///
  /// Parameters:
  ///
  /// * [String] productId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [UpdateProductBody] updateProductBody:
  Future<DeskProduct?> updateDeskProduct(String productId, String idempotencyKey, { UpdateProductBody? updateProductBody, }) async {
    final response = await updateDeskProductWithHttpInfo(productId, idempotencyKey,  updateProductBody: updateProductBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeskProduct',) as DeskProduct;
    
    }
    return null;
  }

  /// Checks Razorpay's payment signature and grants the product. Safe to repeat; the webhook grants it too.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] orderId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [VerifyPaymentBody] verifyPaymentBody:
  Future<Response> verifyPaymentWithHttpInfo(String orderId, String idempotencyKey, { VerifyPaymentBody? verifyPaymentBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/billing/orders/{orderId}/verify'
      .replaceAll('{orderId}', orderId);

    // ignore: prefer_final_locals
    Object? postBody = verifyPaymentBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Checks Razorpay's payment signature and grants the product. Safe to repeat; the webhook grants it too.
  ///
  /// Parameters:
  ///
  /// * [String] orderId (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [VerifyPaymentBody] verifyPaymentBody:
  Future<VerifyResult?> verifyPayment(String orderId, String idempotencyKey, { VerifyPaymentBody? verifyPaymentBody, }) async {
    final response = await verifyPaymentWithHttpInfo(orderId, idempotencyKey,  verifyPaymentBody: verifyPaymentBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'VerifyResult',) as VerifyResult;
    
    }
    return null;
  }

  /// Play Store build only: checks a Google Play purchase token with Google and grants the one-time product once. The token must carry this account's id. Off (PAYMENTS_NOT_SET_UP) until the founder turns on Play Billing.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [VerifyPlayPurchaseBody] verifyPlayPurchaseBody:
  Future<Response> verifyPlayPurchaseWithHttpInfo(String idempotencyKey, { VerifyPlayPurchaseBody? verifyPlayPurchaseBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/billing/play/verify';

    // ignore: prefer_final_locals
    Object? postBody = verifyPlayPurchaseBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Play Store build only: checks a Google Play purchase token with Google and grants the one-time product once. The token must carry this account's id. Off (PAYMENTS_NOT_SET_UP) until the founder turns on Play Billing.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [VerifyPlayPurchaseBody] verifyPlayPurchaseBody:
  Future<PlayVerifyResult?> verifyPlayPurchase(String idempotencyKey, { VerifyPlayPurchaseBody? verifyPlayPurchaseBody, }) async {
    final response = await verifyPlayPurchaseWithHttpInfo(idempotencyKey,  verifyPlayPurchaseBody: verifyPlayPurchaseBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PlayVerifyResult',) as PlayVerifyResult;
    
    }
    return null;
  }

  /// Checks Razorpay's signature (payment_id|subscription_id) after Checkout. Grants the first charge once it is captured; otherwise the webhook does.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [VerifyPaymentBody] verifyPaymentBody:
  Future<Response> verifySubscriptionWithHttpInfo(String id, String idempotencyKey, { VerifyPaymentBody? verifyPaymentBody, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/billing/subscriptions/{id}/verify'
      .replaceAll('{id}', id);

    // ignore: prefer_final_locals
    Object? postBody = verifyPaymentBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'idempotency-key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Checks Razorpay's signature (payment_id|subscription_id) after Checkout. Grants the first charge once it is captured; otherwise the webhook does.
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] idempotencyKey (required):
  ///
  /// * [VerifyPaymentBody] verifyPaymentBody:
  Future<SubscriptionVerifyResult?> verifySubscription(String id, String idempotencyKey, { VerifyPaymentBody? verifyPaymentBody, }) async {
    final response = await verifySubscriptionWithHttpInfo(id, idempotencyKey,  verifyPaymentBody: verifyPaymentBody, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SubscriptionVerifyResult',) as SubscriptionVerifyResult;
    
    }
    return null;
  }

  /// Printable HTML receipt for a link token. With ?format=pdf the same receipt as a PDF file.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] token (required):
  ///
  /// * [String] format:
  Future<Response> viewInvoiceDocumentWithHttpInfo(String token, { String? format, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/invoices/doc/{token}'
      .replaceAll('{token}', token);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (format != null) {
      queryParams.addAll(_queryParams('', 'format', format));
    }

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Printable HTML receipt for a link token. With ?format=pdf the same receipt as a PDF file.
  ///
  /// Parameters:
  ///
  /// * [String] token (required):
  ///
  /// * [String] format:
  Future<String?> viewInvoiceDocument(String token, { String? format, }) async {
    final response = await viewInvoiceDocumentWithHttpInfo(token,  format: format, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'String',) as String;
    
    }
    return null;
  }
}
