//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FinanceExport {
  /// Returns a new [FinanceExport] instance.
  FinanceExport({
    required this.filename,
    required this.rows,
    required this.csv,
  });

  String filename;

  int rows;

  String csv;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FinanceExport &&
    other.filename == filename &&
    other.rows == rows &&
    other.csv == csv;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (filename.hashCode) +
    (rows.hashCode) +
    (csv.hashCode);

  @override
  String toString() => 'FinanceExport[filename=$filename, rows=$rows, csv=$csv]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'filename'] = this.filename;
      json[r'rows'] = this.rows;
      json[r'csv'] = this.csv;
    return json;
  }

  /// Returns a new [FinanceExport] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FinanceExport? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FinanceExport[$key]" is missing from JSON.');
        });
        assert(json[r'filename'] != null, 'Required key "FinanceExport[filename]" has a null value in JSON.');
        assert(json[r'rows'] != null, 'Required key "FinanceExport[rows]" has a null value in JSON.');
        assert(json[r'csv'] != null, 'Required key "FinanceExport[csv]" has a null value in JSON.');
        return true;
      }());

      return FinanceExport(
        filename: mapValueOfType<String>(json, r'filename')!,
        rows: mapValueOfType<int>(json, r'rows')!,
        csv: mapValueOfType<String>(json, r'csv')!,
      );
    }
    return null;
  }

  static List<FinanceExport> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FinanceExport>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FinanceExport.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FinanceExport> mapFromJson(dynamic json) {
    final map = <String, FinanceExport>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FinanceExport.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FinanceExport-objects as value to a dart map
  static Map<String, List<FinanceExport>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FinanceExport>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FinanceExport.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'filename',
    'rows',
    'csv',
  };
}

