//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class TicketPriority {
  /// Instantiate a new enum with the provided [value].
  const TicketPriority._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const high = TicketPriority._(r'high');
  static const normal = TicketPriority._(r'normal');
  static const low = TicketPriority._(r'low');

  /// List of all possible values in this [enum][TicketPriority].
  static const values = <TicketPriority>[
    high,
    normal,
    low,
  ];

  static TicketPriority? fromJson(dynamic value) => TicketPriorityTypeTransformer().decode(value);

  static List<TicketPriority> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <TicketPriority>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = TicketPriority.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [TicketPriority] to String,
/// and [decode] dynamic data back to [TicketPriority].
class TicketPriorityTypeTransformer {
  factory TicketPriorityTypeTransformer() => _instance ??= const TicketPriorityTypeTransformer._();

  const TicketPriorityTypeTransformer._();

  String encode(TicketPriority data) => data.value;

  /// Decodes a [dynamic value][data] to a TicketPriority.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  TicketPriority? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'high': return TicketPriority.high;
        case r'normal': return TicketPriority.normal;
        case r'low': return TicketPriority.low;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [TicketPriorityTypeTransformer] instance.
  static TicketPriorityTypeTransformer? _instance;
}

