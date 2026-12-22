//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class SeatPlanStatus {
  /// Instantiate a new enum with the provided [value].
  const SeatPlanStatus._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const pending = SeatPlanStatus._(r'pending');
  static const active = SeatPlanStatus._(r'active');
  static const cancelled = SeatPlanStatus._(r'cancelled');

  /// List of all possible values in this [enum][SeatPlanStatus].
  static const values = <SeatPlanStatus>[
    pending,
    active,
    cancelled,
  ];

  static SeatPlanStatus? fromJson(dynamic value) => SeatPlanStatusTypeTransformer().decode(value);

  static List<SeatPlanStatus> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SeatPlanStatus>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SeatPlanStatus.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [SeatPlanStatus] to String,
/// and [decode] dynamic data back to [SeatPlanStatus].
class SeatPlanStatusTypeTransformer {
  factory SeatPlanStatusTypeTransformer() => _instance ??= const SeatPlanStatusTypeTransformer._();

  const SeatPlanStatusTypeTransformer._();

  String encode(SeatPlanStatus data) => data.value;

  /// Decodes a [dynamic value][data] to a SeatPlanStatus.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  SeatPlanStatus? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'pending': return SeatPlanStatus.pending;
        case r'active': return SeatPlanStatus.active;
        case r'cancelled': return SeatPlanStatus.cancelled;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [SeatPlanStatusTypeTransformer] instance.
  static SeatPlanStatusTypeTransformer? _instance;
}

