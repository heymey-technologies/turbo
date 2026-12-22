//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskUserDetailActivityLamps {
  /// Returns a new [DeskUserDetailActivityLamps] instance.
  DeskUserDetailActivityLamps({
    required this.lit,
    required this.steady,
    required this.gold,
    required this.bright,
    required this.dimming,
    required this.dim,
  });

  int lit;

  int steady;

  int gold;

  int bright;

  int dimming;

  int dim;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskUserDetailActivityLamps &&
    other.lit == lit &&
    other.steady == steady &&
    other.gold == gold &&
    other.bright == bright &&
    other.dimming == dimming &&
    other.dim == dim;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (lit.hashCode) +
    (steady.hashCode) +
    (gold.hashCode) +
    (bright.hashCode) +
    (dimming.hashCode) +
    (dim.hashCode);

  @override
  String toString() => 'DeskUserDetailActivityLamps[lit=$lit, steady=$steady, gold=$gold, bright=$bright, dimming=$dimming, dim=$dim]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'lit'] = this.lit;
      json[r'steady'] = this.steady;
      json[r'gold'] = this.gold;
      json[r'bright'] = this.bright;
      json[r'dimming'] = this.dimming;
      json[r'dim'] = this.dim;
    return json;
  }

  /// Returns a new [DeskUserDetailActivityLamps] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskUserDetailActivityLamps? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskUserDetailActivityLamps[$key]" is missing from JSON.');
        });
        assert(json[r'lit'] != null, 'Required key "DeskUserDetailActivityLamps[lit]" has a null value in JSON.');
        assert(json[r'steady'] != null, 'Required key "DeskUserDetailActivityLamps[steady]" has a null value in JSON.');
        assert(json[r'gold'] != null, 'Required key "DeskUserDetailActivityLamps[gold]" has a null value in JSON.');
        assert(json[r'bright'] != null, 'Required key "DeskUserDetailActivityLamps[bright]" has a null value in JSON.');
        assert(json[r'dimming'] != null, 'Required key "DeskUserDetailActivityLamps[dimming]" has a null value in JSON.');
        assert(json[r'dim'] != null, 'Required key "DeskUserDetailActivityLamps[dim]" has a null value in JSON.');
        return true;
      }());

      return DeskUserDetailActivityLamps(
        lit: mapValueOfType<int>(json, r'lit')!,
        steady: mapValueOfType<int>(json, r'steady')!,
        gold: mapValueOfType<int>(json, r'gold')!,
        bright: mapValueOfType<int>(json, r'bright')!,
        dimming: mapValueOfType<int>(json, r'dimming')!,
        dim: mapValueOfType<int>(json, r'dim')!,
      );
    }
    return null;
  }

  static List<DeskUserDetailActivityLamps> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskUserDetailActivityLamps>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskUserDetailActivityLamps.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskUserDetailActivityLamps> mapFromJson(dynamic json) {
    final map = <String, DeskUserDetailActivityLamps>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskUserDetailActivityLamps.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskUserDetailActivityLamps-objects as value to a dart map
  static Map<String, List<DeskUserDetailActivityLamps>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskUserDetailActivityLamps>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskUserDetailActivityLamps.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'lit',
    'steady',
    'gold',
    'bright',
    'dimming',
    'dim',
  };
}

