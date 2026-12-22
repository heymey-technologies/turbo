//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskPaperBulkFilter {
  /// Returns a new [DeskPaperBulkFilter] instance.
  DeskPaperBulkFilter({
    this.examCode,
    this.year,
    this.sourceUrl,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? examCode;

  /// Minimum value: 1990
  /// Maximum value: 2100
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? year;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? sourceUrl;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskPaperBulkFilter &&
    other.examCode == examCode &&
    other.year == year &&
    other.sourceUrl == sourceUrl;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (examCode == null ? 0 : examCode!.hashCode) +
    (year == null ? 0 : year!.hashCode) +
    (sourceUrl == null ? 0 : sourceUrl!.hashCode);

  @override
  String toString() => 'DeskPaperBulkFilter[examCode=$examCode, year=$year, sourceUrl=$sourceUrl]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.examCode != null) {
      json[r'examCode'] = this.examCode;
    } else {
      json[r'examCode'] = null;
    }
    if (this.year != null) {
      json[r'year'] = this.year;
    } else {
      json[r'year'] = null;
    }
    if (this.sourceUrl != null) {
      json[r'sourceUrl'] = this.sourceUrl;
    } else {
      json[r'sourceUrl'] = null;
    }
    return json;
  }

  /// Returns a new [DeskPaperBulkFilter] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskPaperBulkFilter? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskPaperBulkFilter[$key]" is missing from JSON.');
        });
        return true;
      }());

      return DeskPaperBulkFilter(
        examCode: mapValueOfType<String>(json, r'examCode'),
        year: mapValueOfType<int>(json, r'year'),
        sourceUrl: mapValueOfType<String>(json, r'sourceUrl'),
      );
    }
    return null;
  }

  static List<DeskPaperBulkFilter> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperBulkFilter>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperBulkFilter.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskPaperBulkFilter> mapFromJson(dynamic json) {
    final map = <String, DeskPaperBulkFilter>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskPaperBulkFilter.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskPaperBulkFilter-objects as value to a dart map
  static Map<String, List<DeskPaperBulkFilter>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskPaperBulkFilter>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskPaperBulkFilter.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

