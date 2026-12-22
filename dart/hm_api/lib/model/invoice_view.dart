//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class InvoiceView {
  /// Returns a new [InvoiceView] instance.
  InvoiceView({
    required this.id,
    required this.purchaseId,
    required this.number,
    required this.issuedAt,
    required this.title,
    required this.totalPaise,
    required this.sellerName,
    required this.sellerRegistration,
    required this.supportEmail,
    required this.buyerName,
    required this.buyerEmail,
    required this.paymentRef,
    required this.paymentMethod,
    required this.periodStart,
    required this.periodEnd,
    required this.refundReceipt,
  });

  String id;

  String purchaseId;

  String number;

  DateTime issuedAt;

  String title;

  int totalPaise;

  String sellerName;

  String sellerRegistration;

  String supportEmail;

  String? buyerName;

  String? buyerEmail;

  String? paymentRef;

  String? paymentMethod;

  DateTime? periodStart;

  DateTime? periodEnd;

  InvoiceViewRefundReceipt? refundReceipt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InvoiceView &&
    other.id == id &&
    other.purchaseId == purchaseId &&
    other.number == number &&
    other.issuedAt == issuedAt &&
    other.title == title &&
    other.totalPaise == totalPaise &&
    other.sellerName == sellerName &&
    other.sellerRegistration == sellerRegistration &&
    other.supportEmail == supportEmail &&
    other.buyerName == buyerName &&
    other.buyerEmail == buyerEmail &&
    other.paymentRef == paymentRef &&
    other.paymentMethod == paymentMethod &&
    other.periodStart == periodStart &&
    other.periodEnd == periodEnd &&
    other.refundReceipt == refundReceipt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (purchaseId.hashCode) +
    (number.hashCode) +
    (issuedAt.hashCode) +
    (title.hashCode) +
    (totalPaise.hashCode) +
    (sellerName.hashCode) +
    (sellerRegistration.hashCode) +
    (supportEmail.hashCode) +
    (buyerName == null ? 0 : buyerName!.hashCode) +
    (buyerEmail == null ? 0 : buyerEmail!.hashCode) +
    (paymentRef == null ? 0 : paymentRef!.hashCode) +
    (paymentMethod == null ? 0 : paymentMethod!.hashCode) +
    (periodStart == null ? 0 : periodStart!.hashCode) +
    (periodEnd == null ? 0 : periodEnd!.hashCode) +
    (refundReceipt.hashCode);

  @override
  String toString() => 'InvoiceView[id=$id, purchaseId=$purchaseId, number=$number, issuedAt=$issuedAt, title=$title, totalPaise=$totalPaise, sellerName=$sellerName, sellerRegistration=$sellerRegistration, supportEmail=$supportEmail, buyerName=$buyerName, buyerEmail=$buyerEmail, paymentRef=$paymentRef, paymentMethod=$paymentMethod, periodStart=$periodStart, periodEnd=$periodEnd, refundReceipt=$refundReceipt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'purchaseId'] = this.purchaseId;
      json[r'number'] = this.number;
      json[r'issuedAt'] = this.issuedAt.toUtc().toIso8601String();
      json[r'title'] = this.title;
      json[r'totalPaise'] = this.totalPaise;
      json[r'sellerName'] = this.sellerName;
      json[r'sellerRegistration'] = this.sellerRegistration;
      json[r'supportEmail'] = this.supportEmail;
    if (this.buyerName != null) {
      json[r'buyerName'] = this.buyerName;
    } else {
      json[r'buyerName'] = null;
    }
    if (this.buyerEmail != null) {
      json[r'buyerEmail'] = this.buyerEmail;
    } else {
      json[r'buyerEmail'] = null;
    }
    if (this.paymentRef != null) {
      json[r'paymentRef'] = this.paymentRef;
    } else {
      json[r'paymentRef'] = null;
    }
    if (this.paymentMethod != null) {
      json[r'paymentMethod'] = this.paymentMethod;
    } else {
      json[r'paymentMethod'] = null;
    }
    if (this.periodStart != null) {
      json[r'periodStart'] = this.periodStart!.toUtc().toIso8601String();
    } else {
      json[r'periodStart'] = null;
    }
    if (this.periodEnd != null) {
      json[r'periodEnd'] = this.periodEnd!.toUtc().toIso8601String();
    } else {
      json[r'periodEnd'] = null;
    }
      json[r'refundReceipt'] = this.refundReceipt;
    return json;
  }

  /// Returns a new [InvoiceView] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InvoiceView? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "InvoiceView[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "InvoiceView[id]" has a null value in JSON.');
        assert(json[r'purchaseId'] != null, 'Required key "InvoiceView[purchaseId]" has a null value in JSON.');
        assert(json[r'number'] != null, 'Required key "InvoiceView[number]" has a null value in JSON.');
        assert(json[r'issuedAt'] != null, 'Required key "InvoiceView[issuedAt]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "InvoiceView[title]" has a null value in JSON.');
        assert(json[r'totalPaise'] != null, 'Required key "InvoiceView[totalPaise]" has a null value in JSON.');
        assert(json[r'sellerName'] != null, 'Required key "InvoiceView[sellerName]" has a null value in JSON.');
        assert(json[r'sellerRegistration'] != null, 'Required key "InvoiceView[sellerRegistration]" has a null value in JSON.');
        assert(json[r'supportEmail'] != null, 'Required key "InvoiceView[supportEmail]" has a null value in JSON.');
        return true;
      }());

      return InvoiceView(
        id: mapValueOfType<String>(json, r'id')!,
        purchaseId: mapValueOfType<String>(json, r'purchaseId')!,
        number: mapValueOfType<String>(json, r'number')!,
        issuedAt: mapDateTime(json, r'issuedAt', r'')!,
        title: mapValueOfType<String>(json, r'title')!,
        totalPaise: mapValueOfType<int>(json, r'totalPaise')!,
        sellerName: mapValueOfType<String>(json, r'sellerName')!,
        sellerRegistration: mapValueOfType<String>(json, r'sellerRegistration')!,
        supportEmail: mapValueOfType<String>(json, r'supportEmail')!,
        buyerName: mapValueOfType<String>(json, r'buyerName'),
        buyerEmail: mapValueOfType<String>(json, r'buyerEmail'),
        paymentRef: mapValueOfType<String>(json, r'paymentRef'),
        paymentMethod: mapValueOfType<String>(json, r'paymentMethod'),
        periodStart: mapDateTime(json, r'periodStart', r''),
        periodEnd: mapDateTime(json, r'periodEnd', r''),
        refundReceipt: InvoiceViewRefundReceipt.fromJson(json[r'refundReceipt']),
      );
    }
    return null;
  }

  static List<InvoiceView> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InvoiceView>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InvoiceView.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InvoiceView> mapFromJson(dynamic json) {
    final map = <String, InvoiceView>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InvoiceView.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InvoiceView-objects as value to a dart map
  static Map<String, List<InvoiceView>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InvoiceView>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InvoiceView.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'purchaseId',
    'number',
    'issuedAt',
    'title',
    'totalPaise',
    'sellerName',
    'sellerRegistration',
    'supportEmail',
    'buyerName',
    'buyerEmail',
    'paymentRef',
    'paymentMethod',
    'periodStart',
    'periodEnd',
    'refundReceipt',
  };
}

