//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskPayment {
  /// Returns a new [DeskPayment] instance.
  DeskPayment({
    required this.id,
    required this.productId,
    required this.title,
    required this.amountPaise,
    required this.status,
    required this.createdAt,
    required this.paidAt,
    required this.paymentRef,
    this.refund,
    required this.userId,
    required this.email,
    required this.invoiceNumber,
  });

  String id;

  String productId;

  String title;

  int amountPaise;

  DeskPaymentStatusEnum status;

  DateTime createdAt;

  DateTime paidAt;

  String paymentRef;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  PurchaseViewRefund? refund;

  String userId;

  String? email;

  String? invoiceNumber;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskPayment &&
    other.id == id &&
    other.productId == productId &&
    other.title == title &&
    other.amountPaise == amountPaise &&
    other.status == status &&
    other.createdAt == createdAt &&
    other.paidAt == paidAt &&
    other.paymentRef == paymentRef &&
    other.refund == refund &&
    other.userId == userId &&
    other.email == email &&
    other.invoiceNumber == invoiceNumber;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (productId.hashCode) +
    (title.hashCode) +
    (amountPaise.hashCode) +
    (status.hashCode) +
    (createdAt.hashCode) +
    (paidAt.hashCode) +
    (paymentRef.hashCode) +
    (refund == null ? 0 : refund!.hashCode) +
    (userId.hashCode) +
    (email == null ? 0 : email!.hashCode) +
    (invoiceNumber == null ? 0 : invoiceNumber!.hashCode);

  @override
  String toString() => 'DeskPayment[id=$id, productId=$productId, title=$title, amountPaise=$amountPaise, status=$status, createdAt=$createdAt, paidAt=$paidAt, paymentRef=$paymentRef, refund=$refund, userId=$userId, email=$email, invoiceNumber=$invoiceNumber]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'productId'] = this.productId;
      json[r'title'] = this.title;
      json[r'amountPaise'] = this.amountPaise;
      json[r'status'] = this.status;
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
      json[r'paidAt'] = this.paidAt.toUtc().toIso8601String();
      json[r'paymentRef'] = this.paymentRef;
    if (this.refund != null) {
      json[r'refund'] = this.refund;
    } else {
      json[r'refund'] = null;
    }
      json[r'userId'] = this.userId;
    if (this.email != null) {
      json[r'email'] = this.email;
    } else {
      json[r'email'] = null;
    }
    if (this.invoiceNumber != null) {
      json[r'invoiceNumber'] = this.invoiceNumber;
    } else {
      json[r'invoiceNumber'] = null;
    }
    return json;
  }

  /// Returns a new [DeskPayment] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskPayment? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskPayment[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "DeskPayment[id]" has a null value in JSON.');
        assert(json[r'productId'] != null, 'Required key "DeskPayment[productId]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "DeskPayment[title]" has a null value in JSON.');
        assert(json[r'amountPaise'] != null, 'Required key "DeskPayment[amountPaise]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "DeskPayment[status]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "DeskPayment[createdAt]" has a null value in JSON.');
        assert(json[r'paidAt'] != null, 'Required key "DeskPayment[paidAt]" has a null value in JSON.');
        assert(json[r'paymentRef'] != null, 'Required key "DeskPayment[paymentRef]" has a null value in JSON.');
        assert(json[r'userId'] != null, 'Required key "DeskPayment[userId]" has a null value in JSON.');
        return true;
      }());

      return DeskPayment(
        id: mapValueOfType<String>(json, r'id')!,
        productId: mapValueOfType<String>(json, r'productId')!,
        title: mapValueOfType<String>(json, r'title')!,
        amountPaise: mapValueOfType<int>(json, r'amountPaise')!,
        status: DeskPaymentStatusEnum.fromJson(json[r'status'])!,
        createdAt: mapDateTime(json, r'createdAt', r'')!,
        paidAt: mapDateTime(json, r'paidAt', r'')!,
        paymentRef: mapValueOfType<String>(json, r'paymentRef')!,
        refund: PurchaseViewRefund.fromJson(json[r'refund']),
        userId: mapValueOfType<String>(json, r'userId')!,
        email: mapValueOfType<String>(json, r'email'),
        invoiceNumber: mapValueOfType<String>(json, r'invoiceNumber'),
      );
    }
    return null;
  }

  static List<DeskPayment> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPayment>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPayment.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskPayment> mapFromJson(dynamic json) {
    final map = <String, DeskPayment>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskPayment.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskPayment-objects as value to a dart map
  static Map<String, List<DeskPayment>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskPayment>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskPayment.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'productId',
    'title',
    'amountPaise',
    'status',
    'createdAt',
    'paidAt',
    'paymentRef',
    'userId',
    'email',
    'invoiceNumber',
  };
}


class DeskPaymentStatusEnum {
  /// Instantiate a new enum with the provided [value].
  const DeskPaymentStatusEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const pending = DeskPaymentStatusEnum._(r'pending');
  static const paid = DeskPaymentStatusEnum._(r'paid');
  static const refunded = DeskPaymentStatusEnum._(r'refunded');
  static const failed = DeskPaymentStatusEnum._(r'failed');

  /// List of all possible values in this [enum][DeskPaymentStatusEnum].
  static const values = <DeskPaymentStatusEnum>[
    pending,
    paid,
    refunded,
    failed,
  ];

  static DeskPaymentStatusEnum? fromJson(dynamic value) => DeskPaymentStatusEnumTypeTransformer().decode(value);

  static List<DeskPaymentStatusEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaymentStatusEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaymentStatusEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeskPaymentStatusEnum] to String,
/// and [decode] dynamic data back to [DeskPaymentStatusEnum].
class DeskPaymentStatusEnumTypeTransformer {
  factory DeskPaymentStatusEnumTypeTransformer() => _instance ??= const DeskPaymentStatusEnumTypeTransformer._();

  const DeskPaymentStatusEnumTypeTransformer._();

  String encode(DeskPaymentStatusEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DeskPaymentStatusEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeskPaymentStatusEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'pending': return DeskPaymentStatusEnum.pending;
        case r'paid': return DeskPaymentStatusEnum.paid;
        case r'refunded': return DeskPaymentStatusEnum.refunded;
        case r'failed': return DeskPaymentStatusEnum.failed;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DeskPaymentStatusEnumTypeTransformer] instance.
  static DeskPaymentStatusEnumTypeTransformer? _instance;
}


