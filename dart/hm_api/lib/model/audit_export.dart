//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class AuditExport {
  /// Returns a new [AuditExport] instance.
  AuditExport({
    required this.filename,
    required this.rows,
    required this.truncated,
    required this.csv,
  });

  String filename;

  int rows;

  bool truncated;

  String csv;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AuditExport &&
    other.filename == filename &&
    other.rows == rows &&
    other.truncated == truncated &&
    other.csv == csv;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (filename.hashCode) +
    (rows.hashCode) +
    (truncated.hashCode) +
    (csv.hashCode);

  @override
  String toString() => 'AuditExport[filename=$filename, rows=$rows, truncated=$truncated, csv=$csv]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'filename'] = this.filename;
      json[r'rows'] = this.rows;
      json[r'truncated'] = this.truncated;
      json[r'csv'] = this.csv;
    return json;
  }

  /// Returns a new [AuditExport] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AuditExport? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "AuditExport[$key]" is missing from JSON.');
        });
        assert(json[r'filename'] != null, 'Required key "AuditExport[filename]" has a null value in JSON.');
        assert(json[r'rows'] != null, 'Required key "AuditExport[rows]" has a null value in JSON.');
        assert(json[r'truncated'] != null, 'Required key "AuditExport[truncated]" has a null value in JSON.');
        assert(json[r'csv'] != null, 'Required key "AuditExport[csv]" has a null value in JSON.');
        return true;
      }());

      return AuditExport(
        filename: mapValueOfType<String>(json, r'filename')!,
        rows: mapValueOfType<int>(json, r'rows')!,
        truncated: mapValueOfType<bool>(json, r'truncated')!,
        csv: mapValueOfType<String>(json, r'csv')!,
      );
    }
    return null;
  }

  static List<AuditExport> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AuditExport>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AuditExport.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AuditExport> mapFromJson(dynamic json) {
    final map = <String, AuditExport>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AuditExport.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AuditExport-objects as value to a dart map
  static Map<String, List<AuditExport>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AuditExport>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AuditExport.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'filename',
    'rows',
    'truncated',
    'csv',
  };
}

