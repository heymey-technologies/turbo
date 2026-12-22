//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class StudioPage {
  /// Returns a new [StudioPage] instance.
  StudioPage({
    this.items = const [],
    required this.total,
  });

  List<StudioItem> items;

  int total;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StudioPage &&
    _deepEquality.equals(other.items, items) &&
    other.total == total;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (items.hashCode) +
    (total.hashCode);

  @override
  String toString() => 'StudioPage[items=$items, total=$total]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'items'] = this.items;
      json[r'total'] = this.total;
    return json;
  }

  /// Returns a new [StudioPage] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StudioPage? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "StudioPage[$key]" is missing from JSON.');
        });
        assert(json[r'items'] != null, 'Required key "StudioPage[items]" has a null value in JSON.');
        assert(json[r'total'] != null, 'Required key "StudioPage[total]" has a null value in JSON.');
        return true;
      }());

      return StudioPage(
        items: StudioItem.listFromJson(json[r'items']),
        total: mapValueOfType<int>(json, r'total')!,
      );
    }
    return null;
  }

  static List<StudioPage> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StudioPage>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StudioPage.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StudioPage> mapFromJson(dynamic json) {
    final map = <String, StudioPage>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StudioPage.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StudioPage-objects as value to a dart map
  static Map<String, List<StudioPage>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StudioPage>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StudioPage.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'items',
    'total',
  };
}

