//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FinanceDetail {
  /// Returns a new [FinanceDetail] instance.
  FinanceDetail({
    required this.payment,
    required this.invoice,
    required this.entitlement,
    required this.subscription,
    this.refunds = const [],
    required this.refundHint,
  });

  FinancePayment payment;

  FinanceDetailInvoice? invoice;

  FinanceDetailEntitlement? entitlement;

  FinanceDetailSubscription? subscription;

  List<FinanceRefund> refunds;

  String refundHint;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FinanceDetail &&
    other.payment == payment &&
    other.invoice == invoice &&
    other.entitlement == entitlement &&
    other.subscription == subscription &&
    _deepEquality.equals(other.refunds, refunds) &&
    other.refundHint == refundHint;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (payment.hashCode) +
    (invoice.hashCode) +
    (entitlement.hashCode) +
    (subscription.hashCode) +
    (refunds.hashCode) +
    (refundHint.hashCode);

  @override
  String toString() => 'FinanceDetail[payment=$payment, invoice=$invoice, entitlement=$entitlement, subscription=$subscription, refunds=$refunds, refundHint=$refundHint]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'payment'] = this.payment;
      json[r'invoice'] = this.invoice;
      json[r'entitlement'] = this.entitlement;
      json[r'subscription'] = this.subscription;
      json[r'refunds'] = this.refunds;
      json[r'refundHint'] = this.refundHint;
    return json;
  }

  /// Returns a new [FinanceDetail] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FinanceDetail? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FinanceDetail[$key]" is missing from JSON.');
        });
        assert(json[r'payment'] != null, 'Required key "FinanceDetail[payment]" has a null value in JSON.');
        assert(json[r'refunds'] != null, 'Required key "FinanceDetail[refunds]" has a null value in JSON.');
        assert(json[r'refundHint'] != null, 'Required key "FinanceDetail[refundHint]" has a null value in JSON.');
        return true;
      }());

      return FinanceDetail(
        payment: FinancePayment.fromJson(json[r'payment'])!,
        invoice: FinanceDetailInvoice.fromJson(json[r'invoice']),
        entitlement: FinanceDetailEntitlement.fromJson(json[r'entitlement']),
        subscription: FinanceDetailSubscription.fromJson(json[r'subscription']),
        refunds: FinanceRefund.listFromJson(json[r'refunds']),
        refundHint: mapValueOfType<String>(json, r'refundHint')!,
      );
    }
    return null;
  }

  static List<FinanceDetail> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FinanceDetail>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FinanceDetail.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FinanceDetail> mapFromJson(dynamic json) {
    final map = <String, FinanceDetail>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FinanceDetail.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FinanceDetail-objects as value to a dart map
  static Map<String, List<FinanceDetail>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FinanceDetail>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FinanceDetail.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'payment',
    'invoice',
    'entitlement',
    'subscription',
    'refunds',
    'refundHint',
  };
}

