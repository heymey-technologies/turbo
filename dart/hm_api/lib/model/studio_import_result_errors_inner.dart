//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class StudioImportResultErrorsInner {
  /// Returns a new [StudioImportResultErrorsInner] instance.
  StudioImportResultErrorsInner({
    required this.row,
    this.problems = const [],
  });

  int row;

  List<String> problems;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StudioImportResultErrorsInner &&
    other.row == row &&
    _deepEquality.equals(other.problems, problems);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (row.hashCode) +
    (problems.hashCode);

  @override
  String toString() => 'StudioImportResultErrorsInner[row=$row, problems=$problems]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'row'] = this.row;
      json[r'problems'] = this.problems;
    return json;
  }

  /// Returns a new [StudioImportResultErrorsInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StudioImportResultErrorsInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "StudioImportResultErrorsInner[$key]" is missing from JSON.');
        });
        assert(json[r'row'] != null, 'Required key "StudioImportResultErrorsInner[row]" has a null value in JSON.');
        assert(json[r'problems'] != null, 'Required key "StudioImportResultErrorsInner[problems]" has a null value in JSON.');
        return true;
      }());

      return StudioImportResultErrorsInner(
        row: mapValueOfType<int>(json, r'row')!,
        problems: json[r'problems'] is Iterable
            ? (json[r'problems'] as Iterable).cast<String>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<StudioImportResultErrorsInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StudioImportResultErrorsInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StudioImportResultErrorsInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StudioImportResultErrorsInner> mapFromJson(dynamic json) {
    final map = <String, StudioImportResultErrorsInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StudioImportResultErrorsInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StudioImportResultErrorsInner-objects as value to a dart map
  static Map<String, List<StudioImportResultErrorsInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StudioImportResultErrorsInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StudioImportResultErrorsInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'row',
    'problems',
  };
}

