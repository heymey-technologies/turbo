//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskPaperListCounts {
  /// Returns a new [DeskPaperListCounts] instance.
  DeskPaperListCounts({
    required this.published,
    required this.hidden,
  });

  int published;

  int hidden;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskPaperListCounts &&
    other.published == published &&
    other.hidden == hidden;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (published.hashCode) +
    (hidden.hashCode);

  @override
  String toString() => 'DeskPaperListCounts[published=$published, hidden=$hidden]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'published'] = this.published;
      json[r'hidden'] = this.hidden;
    return json;
  }

  /// Returns a new [DeskPaperListCounts] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskPaperListCounts? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskPaperListCounts[$key]" is missing from JSON.');
        });
        assert(json[r'published'] != null, 'Required key "DeskPaperListCounts[published]" has a null value in JSON.');
        assert(json[r'hidden'] != null, 'Required key "DeskPaperListCounts[hidden]" has a null value in JSON.');
        return true;
      }());

      return DeskPaperListCounts(
        published: mapValueOfType<int>(json, r'published')!,
        hidden: mapValueOfType<int>(json, r'hidden')!,
      );
    }
    return null;
  }

  static List<DeskPaperListCounts> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperListCounts>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperListCounts.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskPaperListCounts> mapFromJson(dynamic json) {
    final map = <String, DeskPaperListCounts>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskPaperListCounts.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskPaperListCounts-objects as value to a dart map
  static Map<String, List<DeskPaperListCounts>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskPaperListCounts>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskPaperListCounts.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'published',
    'hidden',
  };
}

