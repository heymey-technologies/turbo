//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class RefundReason {
  /// Instantiate a new enum with the provided [value].
  const RefundReason._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const duplicateCharge = RefundReason._(r'duplicate_charge');
  static const notDelivered = RefundReason._(r'not_delivered');
  static const legal = RefundReason._(r'legal');
  static const goodwill = RefundReason._(r'goodwill');
  static const other = RefundReason._(r'other');

  /// List of all possible values in this [enum][RefundReason].
  static const values = <RefundReason>[
    duplicateCharge,
    notDelivered,
    legal,
    goodwill,
    other,
  ];

  static RefundReason? fromJson(dynamic value) => RefundReasonTypeTransformer().decode(value);

  static List<RefundReason> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RefundReason>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RefundReason.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [RefundReason] to String,
/// and [decode] dynamic data back to [RefundReason].
class RefundReasonTypeTransformer {
  factory RefundReasonTypeTransformer() => _instance ??= const RefundReasonTypeTransformer._();

  const RefundReasonTypeTransformer._();

  String encode(RefundReason data) => data.value;

  /// Decodes a [dynamic value][data] to a RefundReason.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  RefundReason? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'duplicate_charge': return RefundReason.duplicateCharge;
        case r'not_delivered': return RefundReason.notDelivered;
        case r'legal': return RefundReason.legal;
        case r'goodwill': return RefundReason.goodwill;
        case r'other': return RefundReason.other;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [RefundReasonTypeTransformer] instance.
  static RefundReasonTypeTransformer? _instance;
}

