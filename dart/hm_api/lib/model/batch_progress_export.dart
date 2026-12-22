//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class BatchProgressExport {
  /// Returns a new [BatchProgressExport] instance.
  BatchProgressExport({
    required this.filename,
    required this.csv,
  });

  String filename;

  String csv;

  @override
  bool operator ==(Object other) => identical(this, other) || other is BatchProgressExport &&
    other.filename == filename &&
    other.csv == csv;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (filename.hashCode) +
    (csv.hashCode);

  @override
  String toString() => 'BatchProgressExport[filename=$filename, csv=$csv]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'filename'] = this.filename;
      json[r'csv'] = this.csv;
    return json;
  }

  /// Returns a new [BatchProgressExport] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static BatchProgressExport? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "BatchProgressExport[$key]" is missing from JSON.');
        });
        assert(json[r'filename'] != null, 'Required key "BatchProgressExport[filename]" has a null value in JSON.');
        assert(json[r'csv'] != null, 'Required key "BatchProgressExport[csv]" has a null value in JSON.');
        return true;
      }());

      return BatchProgressExport(
        filename: mapValueOfType<String>(json, r'filename')!,
        csv: mapValueOfType<String>(json, r'csv')!,
      );
    }
    return null;
  }

  static List<BatchProgressExport> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <BatchProgressExport>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = BatchProgressExport.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, BatchProgressExport> mapFromJson(dynamic json) {
    final map = <String, BatchProgressExport>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = BatchProgressExport.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of BatchProgressExport-objects as value to a dart map
  static Map<String, List<BatchProgressExport>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<BatchProgressExport>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = BatchProgressExport.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'filename',
    'csv',
  };
}

