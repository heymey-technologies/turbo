//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DoubtAllowance {
  /// Returns a new [DoubtAllowance] instance.
  DoubtAllowance({
    required this.period,
    required this.limit,
    required this.used,
    required this.remaining,
  });

  DoubtAllowancePeriodEnum period;

  int limit;

  int used;

  int remaining;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DoubtAllowance &&
    other.period == period &&
    other.limit == limit &&
    other.used == used &&
    other.remaining == remaining;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (period.hashCode) +
    (limit.hashCode) +
    (used.hashCode) +
    (remaining.hashCode);

  @override
  String toString() => 'DoubtAllowance[period=$period, limit=$limit, used=$used, remaining=$remaining]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'period'] = this.period;
      json[r'limit'] = this.limit;
      json[r'used'] = this.used;
      json[r'remaining'] = this.remaining;
    return json;
  }

  /// Returns a new [DoubtAllowance] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DoubtAllowance? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DoubtAllowance[$key]" is missing from JSON.');
        });
        assert(json[r'period'] != null, 'Required key "DoubtAllowance[period]" has a null value in JSON.');
        assert(json[r'limit'] != null, 'Required key "DoubtAllowance[limit]" has a null value in JSON.');
        assert(json[r'used'] != null, 'Required key "DoubtAllowance[used]" has a null value in JSON.');
        assert(json[r'remaining'] != null, 'Required key "DoubtAllowance[remaining]" has a null value in JSON.');
        return true;
      }());

      return DoubtAllowance(
        period: DoubtAllowancePeriodEnum.fromJson(json[r'period'])!,
        limit: mapValueOfType<int>(json, r'limit')!,
        used: mapValueOfType<int>(json, r'used')!,
        remaining: mapValueOfType<int>(json, r'remaining')!,
      );
    }
    return null;
  }

  static List<DoubtAllowance> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DoubtAllowance>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DoubtAllowance.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DoubtAllowance> mapFromJson(dynamic json) {
    final map = <String, DoubtAllowance>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DoubtAllowance.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DoubtAllowance-objects as value to a dart map
  static Map<String, List<DoubtAllowance>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DoubtAllowance>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DoubtAllowance.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'period',
    'limit',
    'used',
    'remaining',
  };
}


class DoubtAllowancePeriodEnum {
  /// Instantiate a new enum with the provided [value].
  const DoubtAllowancePeriodEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const day = DoubtAllowancePeriodEnum._(r'day');
  static const month = DoubtAllowancePeriodEnum._(r'month');

  /// List of all possible values in this [enum][DoubtAllowancePeriodEnum].
  static const values = <DoubtAllowancePeriodEnum>[
    day,
    month,
  ];

  static DoubtAllowancePeriodEnum? fromJson(dynamic value) => DoubtAllowancePeriodEnumTypeTransformer().decode(value);

  static List<DoubtAllowancePeriodEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DoubtAllowancePeriodEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DoubtAllowancePeriodEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DoubtAllowancePeriodEnum] to String,
/// and [decode] dynamic data back to [DoubtAllowancePeriodEnum].
class DoubtAllowancePeriodEnumTypeTransformer {
  factory DoubtAllowancePeriodEnumTypeTransformer() => _instance ??= const DoubtAllowancePeriodEnumTypeTransformer._();

  const DoubtAllowancePeriodEnumTypeTransformer._();

  String encode(DoubtAllowancePeriodEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DoubtAllowancePeriodEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DoubtAllowancePeriodEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'day': return DoubtAllowancePeriodEnum.day;
        case r'month': return DoubtAllowancePeriodEnum.month;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DoubtAllowancePeriodEnumTypeTransformer] instance.
  static DoubtAllowancePeriodEnumTypeTransformer? _instance;
}


