//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class MyLimits {
  /// Returns a new [MyLimits] instance.
  MyLimits({
    required this.pro,
    required this.level,
    required this.levelGate,
    this.limits = const [],
    this.proOnly = const [],
  });

  bool pro;

  int level;

  int levelGate;

  List<FeatureLimit> limits;

  List<MyLimitsProOnlyInner> proOnly;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MyLimits &&
    other.pro == pro &&
    other.level == level &&
    other.levelGate == levelGate &&
    _deepEquality.equals(other.limits, limits) &&
    _deepEquality.equals(other.proOnly, proOnly);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (pro.hashCode) +
    (level.hashCode) +
    (levelGate.hashCode) +
    (limits.hashCode) +
    (proOnly.hashCode);

  @override
  String toString() => 'MyLimits[pro=$pro, level=$level, levelGate=$levelGate, limits=$limits, proOnly=$proOnly]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'pro'] = this.pro;
      json[r'level'] = this.level;
      json[r'levelGate'] = this.levelGate;
      json[r'limits'] = this.limits;
      json[r'proOnly'] = this.proOnly;
    return json;
  }

  /// Returns a new [MyLimits] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MyLimits? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "MyLimits[$key]" is missing from JSON.');
        });
        assert(json[r'pro'] != null, 'Required key "MyLimits[pro]" has a null value in JSON.');
        assert(json[r'level'] != null, 'Required key "MyLimits[level]" has a null value in JSON.');
        assert(json[r'levelGate'] != null, 'Required key "MyLimits[levelGate]" has a null value in JSON.');
        assert(json[r'limits'] != null, 'Required key "MyLimits[limits]" has a null value in JSON.');
        assert(json[r'proOnly'] != null, 'Required key "MyLimits[proOnly]" has a null value in JSON.');
        return true;
      }());

      return MyLimits(
        pro: mapValueOfType<bool>(json, r'pro')!,
        level: mapValueOfType<int>(json, r'level')!,
        levelGate: mapValueOfType<int>(json, r'levelGate')!,
        limits: FeatureLimit.listFromJson(json[r'limits']),
        proOnly: MyLimitsProOnlyInner.listFromJson(json[r'proOnly']),
      );
    }
    return null;
  }

  static List<MyLimits> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MyLimits>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MyLimits.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MyLimits> mapFromJson(dynamic json) {
    final map = <String, MyLimits>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MyLimits.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MyLimits-objects as value to a dart map
  static Map<String, List<MyLimits>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MyLimits>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MyLimits.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'pro',
    'level',
    'levelGate',
    'limits',
    'proOnly',
  };
}

