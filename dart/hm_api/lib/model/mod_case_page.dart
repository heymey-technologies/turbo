//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ModCasePage {
  /// Returns a new [ModCasePage] instance.
  ModCasePage({
    this.items = const [],
    required this.total,
    this.guidelines = const [],
  });

  List<ModCase> items;

  int total;

  List<String> guidelines;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ModCasePage &&
    _deepEquality.equals(other.items, items) &&
    other.total == total &&
    _deepEquality.equals(other.guidelines, guidelines);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (items.hashCode) +
    (total.hashCode) +
    (guidelines.hashCode);

  @override
  String toString() => 'ModCasePage[items=$items, total=$total, guidelines=$guidelines]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'items'] = this.items;
      json[r'total'] = this.total;
      json[r'guidelines'] = this.guidelines;
    return json;
  }

  /// Returns a new [ModCasePage] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ModCasePage? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ModCasePage[$key]" is missing from JSON.');
        });
        assert(json[r'items'] != null, 'Required key "ModCasePage[items]" has a null value in JSON.');
        assert(json[r'total'] != null, 'Required key "ModCasePage[total]" has a null value in JSON.');
        assert(json[r'guidelines'] != null, 'Required key "ModCasePage[guidelines]" has a null value in JSON.');
        return true;
      }());

      return ModCasePage(
        items: ModCase.listFromJson(json[r'items']),
        total: mapValueOfType<int>(json, r'total')!,
        guidelines: json[r'guidelines'] is Iterable
            ? (json[r'guidelines'] as Iterable).cast<String>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<ModCasePage> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ModCasePage>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ModCasePage.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ModCasePage> mapFromJson(dynamic json) {
    final map = <String, ModCasePage>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ModCasePage.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ModCasePage-objects as value to a dart map
  static Map<String, List<ModCasePage>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ModCasePage>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ModCasePage.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'items',
    'total',
    'guidelines',
  };
}

