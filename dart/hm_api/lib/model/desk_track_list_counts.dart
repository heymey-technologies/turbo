//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskTrackListCounts {
  /// Returns a new [DeskTrackListCounts] instance.
  DeskTrackListCounts({
    required this.total,
    required this.published,
    required this.verified,
    required this.fullCourse,
  });

  int total;

  int published;

  int verified;

  int fullCourse;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskTrackListCounts &&
    other.total == total &&
    other.published == published &&
    other.verified == verified &&
    other.fullCourse == fullCourse;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (total.hashCode) +
    (published.hashCode) +
    (verified.hashCode) +
    (fullCourse.hashCode);

  @override
  String toString() => 'DeskTrackListCounts[total=$total, published=$published, verified=$verified, fullCourse=$fullCourse]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'total'] = this.total;
      json[r'published'] = this.published;
      json[r'verified'] = this.verified;
      json[r'fullCourse'] = this.fullCourse;
    return json;
  }

  /// Returns a new [DeskTrackListCounts] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskTrackListCounts? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskTrackListCounts[$key]" is missing from JSON.');
        });
        assert(json[r'total'] != null, 'Required key "DeskTrackListCounts[total]" has a null value in JSON.');
        assert(json[r'published'] != null, 'Required key "DeskTrackListCounts[published]" has a null value in JSON.');
        assert(json[r'verified'] != null, 'Required key "DeskTrackListCounts[verified]" has a null value in JSON.');
        assert(json[r'fullCourse'] != null, 'Required key "DeskTrackListCounts[fullCourse]" has a null value in JSON.');
        return true;
      }());

      return DeskTrackListCounts(
        total: mapValueOfType<int>(json, r'total')!,
        published: mapValueOfType<int>(json, r'published')!,
        verified: mapValueOfType<int>(json, r'verified')!,
        fullCourse: mapValueOfType<int>(json, r'fullCourse')!,
      );
    }
    return null;
  }

  static List<DeskTrackListCounts> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskTrackListCounts>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskTrackListCounts.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskTrackListCounts> mapFromJson(dynamic json) {
    final map = <String, DeskTrackListCounts>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskTrackListCounts.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskTrackListCounts-objects as value to a dart map
  static Map<String, List<DeskTrackListCounts>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskTrackListCounts>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskTrackListCounts.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'total',
    'published',
    'verified',
    'fullCourse',
  };
}

