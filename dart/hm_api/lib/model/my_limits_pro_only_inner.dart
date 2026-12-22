//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class MyLimitsProOnlyInner {
  /// Returns a new [MyLimitsProOnlyInner] instance.
  MyLimitsProOnlyInner({
    required this.feature,
    required this.allowed,
  });

  MyLimitsProOnlyInnerFeatureEnum feature;

  bool allowed;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MyLimitsProOnlyInner &&
    other.feature == feature &&
    other.allowed == allowed;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (feature.hashCode) +
    (allowed.hashCode);

  @override
  String toString() => 'MyLimitsProOnlyInner[feature=$feature, allowed=$allowed]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'feature'] = this.feature;
      json[r'allowed'] = this.allowed;
    return json;
  }

  /// Returns a new [MyLimitsProOnlyInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MyLimitsProOnlyInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "MyLimitsProOnlyInner[$key]" is missing from JSON.');
        });
        assert(json[r'feature'] != null, 'Required key "MyLimitsProOnlyInner[feature]" has a null value in JSON.');
        assert(json[r'allowed'] != null, 'Required key "MyLimitsProOnlyInner[allowed]" has a null value in JSON.');
        return true;
      }());

      return MyLimitsProOnlyInner(
        feature: MyLimitsProOnlyInnerFeatureEnum.fromJson(json[r'feature'])!,
        allowed: mapValueOfType<bool>(json, r'allowed')!,
      );
    }
    return null;
  }

  static List<MyLimitsProOnlyInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MyLimitsProOnlyInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MyLimitsProOnlyInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MyLimitsProOnlyInner> mapFromJson(dynamic json) {
    final map = <String, MyLimitsProOnlyInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MyLimitsProOnlyInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MyLimitsProOnlyInner-objects as value to a dart map
  static Map<String, List<MyLimitsProOnlyInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MyLimitsProOnlyInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MyLimitsProOnlyInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'feature',
    'allowed',
  };
}


class MyLimitsProOnlyInnerFeatureEnum {
  /// Instantiate a new enum with the provided [value].
  const MyLimitsProOnlyInnerFeatureEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const readinessTrend = MyLimitsProOnlyInnerFeatureEnum._(r'readiness_trend');
  static const statsFull = MyLimitsProOnlyInnerFeatureEnum._(r'stats_full');
  static const listen = MyLimitsProOnlyInnerFeatureEnum._(r'listen');
  static const postImpressions = MyLimitsProOnlyInnerFeatureEnum._(r'post_impressions');

  /// List of all possible values in this [enum][MyLimitsProOnlyInnerFeatureEnum].
  static const values = <MyLimitsProOnlyInnerFeatureEnum>[
    readinessTrend,
    statsFull,
    listen,
    postImpressions,
  ];

  static MyLimitsProOnlyInnerFeatureEnum? fromJson(dynamic value) => MyLimitsProOnlyInnerFeatureEnumTypeTransformer().decode(value);

  static List<MyLimitsProOnlyInnerFeatureEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MyLimitsProOnlyInnerFeatureEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MyLimitsProOnlyInnerFeatureEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [MyLimitsProOnlyInnerFeatureEnum] to String,
/// and [decode] dynamic data back to [MyLimitsProOnlyInnerFeatureEnum].
class MyLimitsProOnlyInnerFeatureEnumTypeTransformer {
  factory MyLimitsProOnlyInnerFeatureEnumTypeTransformer() => _instance ??= const MyLimitsProOnlyInnerFeatureEnumTypeTransformer._();

  const MyLimitsProOnlyInnerFeatureEnumTypeTransformer._();

  String encode(MyLimitsProOnlyInnerFeatureEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a MyLimitsProOnlyInnerFeatureEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  MyLimitsProOnlyInnerFeatureEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'readiness_trend': return MyLimitsProOnlyInnerFeatureEnum.readinessTrend;
        case r'stats_full': return MyLimitsProOnlyInnerFeatureEnum.statsFull;
        case r'listen': return MyLimitsProOnlyInnerFeatureEnum.listen;
        case r'post_impressions': return MyLimitsProOnlyInnerFeatureEnum.postImpressions;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [MyLimitsProOnlyInnerFeatureEnumTypeTransformer] instance.
  static MyLimitsProOnlyInnerFeatureEnumTypeTransformer? _instance;
}


