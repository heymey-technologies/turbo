//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class AiUsageOverviewBreakersInner {
  /// Returns a new [AiUsageOverviewBreakersInner] instance.
  AiUsageOverviewBreakersInner({
    required this.model,
    required this.state,
    required this.scope,
  });

  String model;

  String state;

  AiUsageOverviewBreakersInnerScopeEnum scope;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AiUsageOverviewBreakersInner &&
    other.model == model &&
    other.state == state &&
    other.scope == scope;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (model.hashCode) +
    (state.hashCode) +
    (scope.hashCode);

  @override
  String toString() => 'AiUsageOverviewBreakersInner[model=$model, state=$state, scope=$scope]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'model'] = this.model;
      json[r'state'] = this.state;
      json[r'scope'] = this.scope;
    return json;
  }

  /// Returns a new [AiUsageOverviewBreakersInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AiUsageOverviewBreakersInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "AiUsageOverviewBreakersInner[$key]" is missing from JSON.');
        });
        assert(json[r'model'] != null, 'Required key "AiUsageOverviewBreakersInner[model]" has a null value in JSON.');
        assert(json[r'state'] != null, 'Required key "AiUsageOverviewBreakersInner[state]" has a null value in JSON.');
        assert(json[r'scope'] != null, 'Required key "AiUsageOverviewBreakersInner[scope]" has a null value in JSON.');
        return true;
      }());

      return AiUsageOverviewBreakersInner(
        model: mapValueOfType<String>(json, r'model')!,
        state: mapValueOfType<String>(json, r'state')!,
        scope: AiUsageOverviewBreakersInnerScopeEnum.fromJson(json[r'scope'])!,
      );
    }
    return null;
  }

  static List<AiUsageOverviewBreakersInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AiUsageOverviewBreakersInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AiUsageOverviewBreakersInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AiUsageOverviewBreakersInner> mapFromJson(dynamic json) {
    final map = <String, AiUsageOverviewBreakersInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AiUsageOverviewBreakersInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AiUsageOverviewBreakersInner-objects as value to a dart map
  static Map<String, List<AiUsageOverviewBreakersInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AiUsageOverviewBreakersInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AiUsageOverviewBreakersInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'model',
    'state',
    'scope',
  };
}


class AiUsageOverviewBreakersInnerScopeEnum {
  /// Instantiate a new enum with the provided [value].
  const AiUsageOverviewBreakersInnerScopeEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const thisInstance = AiUsageOverviewBreakersInnerScopeEnum._(r'this_instance');

  /// List of all possible values in this [enum][AiUsageOverviewBreakersInnerScopeEnum].
  static const values = <AiUsageOverviewBreakersInnerScopeEnum>[
    thisInstance,
  ];

  static AiUsageOverviewBreakersInnerScopeEnum? fromJson(dynamic value) => AiUsageOverviewBreakersInnerScopeEnumTypeTransformer().decode(value);

  static List<AiUsageOverviewBreakersInnerScopeEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AiUsageOverviewBreakersInnerScopeEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AiUsageOverviewBreakersInnerScopeEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [AiUsageOverviewBreakersInnerScopeEnum] to String,
/// and [decode] dynamic data back to [AiUsageOverviewBreakersInnerScopeEnum].
class AiUsageOverviewBreakersInnerScopeEnumTypeTransformer {
  factory AiUsageOverviewBreakersInnerScopeEnumTypeTransformer() => _instance ??= const AiUsageOverviewBreakersInnerScopeEnumTypeTransformer._();

  const AiUsageOverviewBreakersInnerScopeEnumTypeTransformer._();

  String encode(AiUsageOverviewBreakersInnerScopeEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a AiUsageOverviewBreakersInnerScopeEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  AiUsageOverviewBreakersInnerScopeEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'this_instance': return AiUsageOverviewBreakersInnerScopeEnum.thisInstance;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [AiUsageOverviewBreakersInnerScopeEnumTypeTransformer] instance.
  static AiUsageOverviewBreakersInnerScopeEnumTypeTransformer? _instance;
}


