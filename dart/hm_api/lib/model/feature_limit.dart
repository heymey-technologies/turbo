//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FeatureLimit {
  /// Returns a new [FeatureLimit] instance.
  FeatureLimit({
    required this.feature,
    required this.limit,
    required this.used,
    required this.remaining,
    required this.period,
    required this.resetsAt,
    required this.reached,
    required this.proFeature,
  });

  FeatureLimitFeatureEnum feature;

  /// Minimum value: 0
  int? limit;

  /// Minimum value: 0
  int used;

  /// Minimum value: 0
  int? remaining;

  FeatureLimitPeriodEnum period;

  DateTime? resetsAt;

  bool reached;

  bool proFeature;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FeatureLimit &&
    other.feature == feature &&
    other.limit == limit &&
    other.used == used &&
    other.remaining == remaining &&
    other.period == period &&
    other.resetsAt == resetsAt &&
    other.reached == reached &&
    other.proFeature == proFeature;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (feature.hashCode) +
    (limit == null ? 0 : limit!.hashCode) +
    (used.hashCode) +
    (remaining == null ? 0 : remaining!.hashCode) +
    (period.hashCode) +
    (resetsAt == null ? 0 : resetsAt!.hashCode) +
    (reached.hashCode) +
    (proFeature.hashCode);

  @override
  String toString() => 'FeatureLimit[feature=$feature, limit=$limit, used=$used, remaining=$remaining, period=$period, resetsAt=$resetsAt, reached=$reached, proFeature=$proFeature]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'feature'] = this.feature;
    if (this.limit != null) {
      json[r'limit'] = this.limit;
    } else {
      json[r'limit'] = null;
    }
      json[r'used'] = this.used;
    if (this.remaining != null) {
      json[r'remaining'] = this.remaining;
    } else {
      json[r'remaining'] = null;
    }
      json[r'period'] = this.period;
    if (this.resetsAt != null) {
      json[r'resetsAt'] = this.resetsAt!.toUtc().toIso8601String();
    } else {
      json[r'resetsAt'] = null;
    }
      json[r'reached'] = this.reached;
      json[r'proFeature'] = this.proFeature;
    return json;
  }

  /// Returns a new [FeatureLimit] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FeatureLimit? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FeatureLimit[$key]" is missing from JSON.');
        });
        assert(json[r'feature'] != null, 'Required key "FeatureLimit[feature]" has a null value in JSON.');
        assert(json[r'used'] != null, 'Required key "FeatureLimit[used]" has a null value in JSON.');
        assert(json[r'period'] != null, 'Required key "FeatureLimit[period]" has a null value in JSON.');
        assert(json[r'reached'] != null, 'Required key "FeatureLimit[reached]" has a null value in JSON.');
        assert(json[r'proFeature'] != null, 'Required key "FeatureLimit[proFeature]" has a null value in JSON.');
        return true;
      }());

      return FeatureLimit(
        feature: FeatureLimitFeatureEnum.fromJson(json[r'feature'])!,
        limit: mapValueOfType<int>(json, r'limit'),
        used: mapValueOfType<int>(json, r'used')!,
        remaining: mapValueOfType<int>(json, r'remaining'),
        period: FeatureLimitPeriodEnum.fromJson(json[r'period'])!,
        resetsAt: mapDateTime(json, r'resetsAt', r''),
        reached: mapValueOfType<bool>(json, r'reached')!,
        proFeature: mapValueOfType<bool>(json, r'proFeature')!,
      );
    }
    return null;
  }

  static List<FeatureLimit> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FeatureLimit>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FeatureLimit.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FeatureLimit> mapFromJson(dynamic json) {
    final map = <String, FeatureLimit>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FeatureLimit.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FeatureLimit-objects as value to a dart map
  static Map<String, List<FeatureLimit>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FeatureLimit>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FeatureLimit.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'feature',
    'limit',
    'used',
    'remaining',
    'period',
    'resetsAt',
    'reached',
    'proFeature',
  };
}


class FeatureLimitFeatureEnum {
  /// Instantiate a new enum with the provided [value].
  const FeatureLimitFeatureEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const practice = FeatureLimitFeatureEnum._(r'practice');
  static const tracks = FeatureLimitFeatureEnum._(r'tracks');
  static const mocks = FeatureLimitFeatureEnum._(r'mocks');
  static const mistakes = FeatureLimitFeatureEnum._(r'mistakes');
  static const aiDoubt = FeatureLimitFeatureEnum._(r'ai_doubt');

  /// List of all possible values in this [enum][FeatureLimitFeatureEnum].
  static const values = <FeatureLimitFeatureEnum>[
    practice,
    tracks,
    mocks,
    mistakes,
    aiDoubt,
  ];

  static FeatureLimitFeatureEnum? fromJson(dynamic value) => FeatureLimitFeatureEnumTypeTransformer().decode(value);

  static List<FeatureLimitFeatureEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FeatureLimitFeatureEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FeatureLimitFeatureEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [FeatureLimitFeatureEnum] to String,
/// and [decode] dynamic data back to [FeatureLimitFeatureEnum].
class FeatureLimitFeatureEnumTypeTransformer {
  factory FeatureLimitFeatureEnumTypeTransformer() => _instance ??= const FeatureLimitFeatureEnumTypeTransformer._();

  const FeatureLimitFeatureEnumTypeTransformer._();

  String encode(FeatureLimitFeatureEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a FeatureLimitFeatureEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  FeatureLimitFeatureEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'practice': return FeatureLimitFeatureEnum.practice;
        case r'tracks': return FeatureLimitFeatureEnum.tracks;
        case r'mocks': return FeatureLimitFeatureEnum.mocks;
        case r'mistakes': return FeatureLimitFeatureEnum.mistakes;
        case r'ai_doubt': return FeatureLimitFeatureEnum.aiDoubt;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [FeatureLimitFeatureEnumTypeTransformer] instance.
  static FeatureLimitFeatureEnumTypeTransformer? _instance;
}



class FeatureLimitPeriodEnum {
  /// Instantiate a new enum with the provided [value].
  const FeatureLimitPeriodEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const day = FeatureLimitPeriodEnum._(r'day');
  static const week = FeatureLimitPeriodEnum._(r'week');
  static const total = FeatureLimitPeriodEnum._(r'total');

  /// List of all possible values in this [enum][FeatureLimitPeriodEnum].
  static const values = <FeatureLimitPeriodEnum>[
    day,
    week,
    total,
  ];

  static FeatureLimitPeriodEnum? fromJson(dynamic value) => FeatureLimitPeriodEnumTypeTransformer().decode(value);

  static List<FeatureLimitPeriodEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FeatureLimitPeriodEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FeatureLimitPeriodEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [FeatureLimitPeriodEnum] to String,
/// and [decode] dynamic data back to [FeatureLimitPeriodEnum].
class FeatureLimitPeriodEnumTypeTransformer {
  factory FeatureLimitPeriodEnumTypeTransformer() => _instance ??= const FeatureLimitPeriodEnumTypeTransformer._();

  const FeatureLimitPeriodEnumTypeTransformer._();

  String encode(FeatureLimitPeriodEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a FeatureLimitPeriodEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  FeatureLimitPeriodEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'day': return FeatureLimitPeriodEnum.day;
        case r'week': return FeatureLimitPeriodEnum.week;
        case r'total': return FeatureLimitPeriodEnum.total;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [FeatureLimitPeriodEnumTypeTransformer] instance.
  static FeatureLimitPeriodEnumTypeTransformer? _instance;
}


