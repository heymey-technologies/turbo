//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PurchaseView {
  /// Returns a new [PurchaseView] instance.
  PurchaseView({
    required this.id,
    required this.productId,
    required this.title,
    required this.amountPaise,
    required this.status,
    required this.createdAt,
    required this.paidAt,
    required this.paymentRef,
    this.refund,
  });

  String id;

  String productId;

  String title;

  int? amountPaise;

  PurchaseViewStatusEnum status;

  DateTime createdAt;

  DateTime? paidAt;

  String? paymentRef;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  PurchaseViewRefund? refund;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PurchaseView &&
    other.id == id &&
    other.productId == productId &&
    other.title == title &&
    other.amountPaise == amountPaise &&
    other.status == status &&
    other.createdAt == createdAt &&
    other.paidAt == paidAt &&
    other.paymentRef == paymentRef &&
    other.refund == refund;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (productId.hashCode) +
    (title.hashCode) +
    (amountPaise == null ? 0 : amountPaise!.hashCode) +
    (status.hashCode) +
    (createdAt.hashCode) +
    (paidAt == null ? 0 : paidAt!.hashCode) +
    (paymentRef == null ? 0 : paymentRef!.hashCode) +
    (refund == null ? 0 : refund!.hashCode);

  @override
  String toString() => 'PurchaseView[id=$id, productId=$productId, title=$title, amountPaise=$amountPaise, status=$status, createdAt=$createdAt, paidAt=$paidAt, paymentRef=$paymentRef, refund=$refund]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'productId'] = this.productId;
      json[r'title'] = this.title;
    if (this.amountPaise != null) {
      json[r'amountPaise'] = this.amountPaise;
    } else {
      json[r'amountPaise'] = null;
    }
      json[r'status'] = this.status;
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
    if (this.paidAt != null) {
      json[r'paidAt'] = this.paidAt!.toUtc().toIso8601String();
    } else {
      json[r'paidAt'] = null;
    }
    if (this.paymentRef != null) {
      json[r'paymentRef'] = this.paymentRef;
    } else {
      json[r'paymentRef'] = null;
    }
    if (this.refund != null) {
      json[r'refund'] = this.refund;
    } else {
      json[r'refund'] = null;
    }
    return json;
  }

  /// Returns a new [PurchaseView] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PurchaseView? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PurchaseView[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "PurchaseView[id]" has a null value in JSON.');
        assert(json[r'productId'] != null, 'Required key "PurchaseView[productId]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "PurchaseView[title]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "PurchaseView[status]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "PurchaseView[createdAt]" has a null value in JSON.');
        return true;
      }());

      return PurchaseView(
        id: mapValueOfType<String>(json, r'id')!,
        productId: mapValueOfType<String>(json, r'productId')!,
        title: mapValueOfType<String>(json, r'title')!,
        amountPaise: mapValueOfType<int>(json, r'amountPaise'),
        status: PurchaseViewStatusEnum.fromJson(json[r'status'])!,
        createdAt: mapDateTime(json, r'createdAt', r'')!,
        paidAt: mapDateTime(json, r'paidAt', r''),
        paymentRef: mapValueOfType<String>(json, r'paymentRef'),
        refund: PurchaseViewRefund.fromJson(json[r'refund']),
      );
    }
    return null;
  }

  static List<PurchaseView> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PurchaseView>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PurchaseView.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PurchaseView> mapFromJson(dynamic json) {
    final map = <String, PurchaseView>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PurchaseView.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PurchaseView-objects as value to a dart map
  static Map<String, List<PurchaseView>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PurchaseView>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PurchaseView.listFromJson(entry.value, growable: growable,);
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
  };
}


class PurchaseViewStatusEnum {
  /// Instantiate a new enum with the provided [value].
  const PurchaseViewStatusEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const pending = PurchaseViewStatusEnum._(r'pending');
  static const paid = PurchaseViewStatusEnum._(r'paid');
  static const refunded = PurchaseViewStatusEnum._(r'refunded');
  static const failed = PurchaseViewStatusEnum._(r'failed');

  /// List of all possible values in this [enum][PurchaseViewStatusEnum].
  static const values = <PurchaseViewStatusEnum>[
    pending,
    paid,
    refunded,
    failed,
  ];

  static PurchaseViewStatusEnum? fromJson(dynamic value) => PurchaseViewStatusEnumTypeTransformer().decode(value);

  static List<PurchaseViewStatusEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PurchaseViewStatusEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PurchaseViewStatusEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [PurchaseViewStatusEnum] to String,
/// and [decode] dynamic data back to [PurchaseViewStatusEnum].
class PurchaseViewStatusEnumTypeTransformer {
  factory PurchaseViewStatusEnumTypeTransformer() => _instance ??= const PurchaseViewStatusEnumTypeTransformer._();

  const PurchaseViewStatusEnumTypeTransformer._();

  String encode(PurchaseViewStatusEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a PurchaseViewStatusEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  PurchaseViewStatusEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'pending': return PurchaseViewStatusEnum.pending;
        case r'paid': return PurchaseViewStatusEnum.paid;
        case r'refunded': return PurchaseViewStatusEnum.refunded;
        case r'failed': return PurchaseViewStatusEnum.failed;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [PurchaseViewStatusEnumTypeTransformer] instance.
  static PurchaseViewStatusEnumTypeTransformer? _instance;
}


