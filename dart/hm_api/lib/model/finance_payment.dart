//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FinancePayment {
  /// Returns a new [FinancePayment] instance.
  FinancePayment({
    required this.id,
    required this.userId,
    required this.email,
    required this.productId,
    required this.productTitle,
    required this.productKind,
    required this.orderId,
    required this.paymentId,
    required this.amountPaise,
    required this.refundedPaise,
    required this.status,
    required this.createdAt,
    required this.paidAt,
    required this.invoiceNumber,
  });

  String id;

  String userId;

  String? email;

  String productId;

  String productTitle;

  String productKind;

  String orderId;

  String? paymentId;

  int? amountPaise;

  int refundedPaise;

  String status;

  DateTime createdAt;

  DateTime? paidAt;

  String? invoiceNumber;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FinancePayment &&
    other.id == id &&
    other.userId == userId &&
    other.email == email &&
    other.productId == productId &&
    other.productTitle == productTitle &&
    other.productKind == productKind &&
    other.orderId == orderId &&
    other.paymentId == paymentId &&
    other.amountPaise == amountPaise &&
    other.refundedPaise == refundedPaise &&
    other.status == status &&
    other.createdAt == createdAt &&
    other.paidAt == paidAt &&
    other.invoiceNumber == invoiceNumber;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (userId.hashCode) +
    (email == null ? 0 : email!.hashCode) +
    (productId.hashCode) +
    (productTitle.hashCode) +
    (productKind.hashCode) +
    (orderId.hashCode) +
    (paymentId == null ? 0 : paymentId!.hashCode) +
    (amountPaise == null ? 0 : amountPaise!.hashCode) +
    (refundedPaise.hashCode) +
    (status.hashCode) +
    (createdAt.hashCode) +
    (paidAt == null ? 0 : paidAt!.hashCode) +
    (invoiceNumber == null ? 0 : invoiceNumber!.hashCode);

  @override
  String toString() => 'FinancePayment[id=$id, userId=$userId, email=$email, productId=$productId, productTitle=$productTitle, productKind=$productKind, orderId=$orderId, paymentId=$paymentId, amountPaise=$amountPaise, refundedPaise=$refundedPaise, status=$status, createdAt=$createdAt, paidAt=$paidAt, invoiceNumber=$invoiceNumber]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'userId'] = this.userId;
    if (this.email != null) {
      json[r'email'] = this.email;
    } else {
      json[r'email'] = null;
    }
      json[r'productId'] = this.productId;
      json[r'productTitle'] = this.productTitle;
      json[r'productKind'] = this.productKind;
      json[r'orderId'] = this.orderId;
    if (this.paymentId != null) {
      json[r'paymentId'] = this.paymentId;
    } else {
      json[r'paymentId'] = null;
    }
    if (this.amountPaise != null) {
      json[r'amountPaise'] = this.amountPaise;
    } else {
      json[r'amountPaise'] = null;
    }
      json[r'refundedPaise'] = this.refundedPaise;
      json[r'status'] = this.status;
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
    if (this.paidAt != null) {
      json[r'paidAt'] = this.paidAt!.toUtc().toIso8601String();
    } else {
      json[r'paidAt'] = null;
    }
    if (this.invoiceNumber != null) {
      json[r'invoiceNumber'] = this.invoiceNumber;
    } else {
      json[r'invoiceNumber'] = null;
    }
    return json;
  }

  /// Returns a new [FinancePayment] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FinancePayment? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FinancePayment[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "FinancePayment[id]" has a null value in JSON.');
        assert(json[r'userId'] != null, 'Required key "FinancePayment[userId]" has a null value in JSON.');
        assert(json[r'productId'] != null, 'Required key "FinancePayment[productId]" has a null value in JSON.');
        assert(json[r'productTitle'] != null, 'Required key "FinancePayment[productTitle]" has a null value in JSON.');
        assert(json[r'productKind'] != null, 'Required key "FinancePayment[productKind]" has a null value in JSON.');
        assert(json[r'orderId'] != null, 'Required key "FinancePayment[orderId]" has a null value in JSON.');
        assert(json[r'refundedPaise'] != null, 'Required key "FinancePayment[refundedPaise]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "FinancePayment[status]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "FinancePayment[createdAt]" has a null value in JSON.');
        return true;
      }());

      return FinancePayment(
        id: mapValueOfType<String>(json, r'id')!,
        userId: mapValueOfType<String>(json, r'userId')!,
        email: mapValueOfType<String>(json, r'email'),
        productId: mapValueOfType<String>(json, r'productId')!,
        productTitle: mapValueOfType<String>(json, r'productTitle')!,
        productKind: mapValueOfType<String>(json, r'productKind')!,
        orderId: mapValueOfType<String>(json, r'orderId')!,
        paymentId: mapValueOfType<String>(json, r'paymentId'),
        amountPaise: mapValueOfType<int>(json, r'amountPaise'),
        refundedPaise: mapValueOfType<int>(json, r'refundedPaise')!,
        status: mapValueOfType<String>(json, r'status')!,
        createdAt: mapDateTime(json, r'createdAt', r'')!,
        paidAt: mapDateTime(json, r'paidAt', r''),
        invoiceNumber: mapValueOfType<String>(json, r'invoiceNumber'),
      );
    }
    return null;
  }

  static List<FinancePayment> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FinancePayment>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FinancePayment.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FinancePayment> mapFromJson(dynamic json) {
    final map = <String, FinancePayment>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FinancePayment.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FinancePayment-objects as value to a dart map
  static Map<String, List<FinancePayment>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FinancePayment>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FinancePayment.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'userId',
    'email',
    'productId',
    'productTitle',
    'productKind',
    'orderId',
    'paymentId',
    'amountPaise',
    'refundedPaise',
    'status',
    'createdAt',
    'paidAt',
    'invoiceNumber',
  };
}

