//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CosmeticCatalogue {
  /// Returns a new [CosmeticCatalogue] instance.
  CosmeticCatalogue({
    this.items = const [],
    required this.points,
    required this.sparks,
    required this.level,
    this.equipped = const {},
  });

  List<CosmeticView> items;

  int points;

  int sparks;

  int level;

  /// Equipped item key by kind (frame, skin, theme, map_skin, background)
  Map<String, String> equipped;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CosmeticCatalogue &&
    _deepEquality.equals(other.items, items) &&
    other.points == points &&
    other.sparks == sparks &&
    other.level == level &&
    _deepEquality.equals(other.equipped, equipped);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (items.hashCode) +
    (points.hashCode) +
    (sparks.hashCode) +
    (level.hashCode) +
    (equipped.hashCode);

  @override
  String toString() => 'CosmeticCatalogue[items=$items, points=$points, sparks=$sparks, level=$level, equipped=$equipped]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'items'] = this.items;
      json[r'points'] = this.points;
      json[r'sparks'] = this.sparks;
      json[r'level'] = this.level;
      json[r'equipped'] = this.equipped;
    return json;
  }

  /// Returns a new [CosmeticCatalogue] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CosmeticCatalogue? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "CosmeticCatalogue[$key]" is missing from JSON.');
        });
        assert(json[r'items'] != null, 'Required key "CosmeticCatalogue[items]" has a null value in JSON.');
        assert(json[r'points'] != null, 'Required key "CosmeticCatalogue[points]" has a null value in JSON.');
        assert(json[r'sparks'] != null, 'Required key "CosmeticCatalogue[sparks]" has a null value in JSON.');
        assert(json[r'level'] != null, 'Required key "CosmeticCatalogue[level]" has a null value in JSON.');
        assert(json[r'equipped'] != null, 'Required key "CosmeticCatalogue[equipped]" has a null value in JSON.');
        return true;
      }());

      return CosmeticCatalogue(
        items: CosmeticView.listFromJson(json[r'items']),
        points: mapValueOfType<int>(json, r'points')!,
        sparks: mapValueOfType<int>(json, r'sparks')!,
        level: mapValueOfType<int>(json, r'level')!,
        equipped: mapCastOfType<String, String>(json, r'equipped')!,
      );
    }
    return null;
  }

  static List<CosmeticCatalogue> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CosmeticCatalogue>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CosmeticCatalogue.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CosmeticCatalogue> mapFromJson(dynamic json) {
    final map = <String, CosmeticCatalogue>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CosmeticCatalogue.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CosmeticCatalogue-objects as value to a dart map
  static Map<String, List<CosmeticCatalogue>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CosmeticCatalogue>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CosmeticCatalogue.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'items',
    'points',
    'sparks',
    'level',
    'equipped',
  };
}

