//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class AiUsageOverviewBudgetAlertsReachedInner {
  /// Returns a new [AiUsageOverviewBudgetAlertsReachedInner] instance.
  AiUsageOverviewBudgetAlertsReachedInner({
    required this.unit,
    required this.threshold,
  });

  AiUsageOverviewBudgetAlertsReachedInnerUnitEnum unit;

  /// Minimum value: 50
  /// Maximum value: 100
  int threshold;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AiUsageOverviewBudgetAlertsReachedInner &&
    other.unit == unit &&
    other.threshold == threshold;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (unit.hashCode) +
    (threshold.hashCode);

  @override
  String toString() => 'AiUsageOverviewBudgetAlertsReachedInner[unit=$unit, threshold=$threshold]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'unit'] = this.unit;
      json[r'threshold'] = this.threshold;
    return json;
  }

  /// Returns a new [AiUsageOverviewBudgetAlertsReachedInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AiUsageOverviewBudgetAlertsReachedInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "AiUsageOverviewBudgetAlertsReachedInner[$key]" is missing from JSON.');
        });
        assert(json[r'unit'] != null, 'Required key "AiUsageOverviewBudgetAlertsReachedInner[unit]" has a null value in JSON.');
        assert(json[r'threshold'] != null, 'Required key "AiUsageOverviewBudgetAlertsReachedInner[threshold]" has a null value in JSON.');
        return true;
      }());

      return AiUsageOverviewBudgetAlertsReachedInner(
        unit: AiUsageOverviewBudgetAlertsReachedInnerUnitEnum.fromJson(json[r'unit'])!,
        threshold: mapValueOfType<int>(json, r'threshold')!,
      );
    }
    return null;
  }

  static List<AiUsageOverviewBudgetAlertsReachedInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AiUsageOverviewBudgetAlertsReachedInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AiUsageOverviewBudgetAlertsReachedInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AiUsageOverviewBudgetAlertsReachedInner> mapFromJson(dynamic json) {
    final map = <String, AiUsageOverviewBudgetAlertsReachedInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AiUsageOverviewBudgetAlertsReachedInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AiUsageOverviewBudgetAlertsReachedInner-objects as value to a dart map
  static Map<String, List<AiUsageOverviewBudgetAlertsReachedInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AiUsageOverviewBudgetAlertsReachedInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AiUsageOverviewBudgetAlertsReachedInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'unit',
    'threshold',
  };
}


class AiUsageOverviewBudgetAlertsReachedInnerUnitEnum {
  /// Instantiate a new enum with the provided [value].
  const AiUsageOverviewBudgetAlertsReachedInnerUnitEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const tokens = AiUsageOverviewBudgetAlertsReachedInnerUnitEnum._(r'tokens');
  static const cost = AiUsageOverviewBudgetAlertsReachedInnerUnitEnum._(r'cost');

  /// List of all possible values in this [enum][AiUsageOverviewBudgetAlertsReachedInnerUnitEnum].
  static const values = <AiUsageOverviewBudgetAlertsReachedInnerUnitEnum>[
    tokens,
    cost,
  ];

  static AiUsageOverviewBudgetAlertsReachedInnerUnitEnum? fromJson(dynamic value) => AiUsageOverviewBudgetAlertsReachedInnerUnitEnumTypeTransformer().decode(value);

  static List<AiUsageOverviewBudgetAlertsReachedInnerUnitEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AiUsageOverviewBudgetAlertsReachedInnerUnitEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AiUsageOverviewBudgetAlertsReachedInnerUnitEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [AiUsageOverviewBudgetAlertsReachedInnerUnitEnum] to String,
/// and [decode] dynamic data back to [AiUsageOverviewBudgetAlertsReachedInnerUnitEnum].
class AiUsageOverviewBudgetAlertsReachedInnerUnitEnumTypeTransformer {
  factory AiUsageOverviewBudgetAlertsReachedInnerUnitEnumTypeTransformer() => _instance ??= const AiUsageOverviewBudgetAlertsReachedInnerUnitEnumTypeTransformer._();

  const AiUsageOverviewBudgetAlertsReachedInnerUnitEnumTypeTransformer._();

  String encode(AiUsageOverviewBudgetAlertsReachedInnerUnitEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a AiUsageOverviewBudgetAlertsReachedInnerUnitEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  AiUsageOverviewBudgetAlertsReachedInnerUnitEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'tokens': return AiUsageOverviewBudgetAlertsReachedInnerUnitEnum.tokens;
        case r'cost': return AiUsageOverviewBudgetAlertsReachedInnerUnitEnum.cost;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [AiUsageOverviewBudgetAlertsReachedInnerUnitEnumTypeTransformer] instance.
  static AiUsageOverviewBudgetAlertsReachedInnerUnitEnumTypeTransformer? _instance;
}


