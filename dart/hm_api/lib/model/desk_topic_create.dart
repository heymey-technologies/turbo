//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskTopicCreate {
  /// Returns a new [DeskTopicCreate] instance.
  DeskTopicCreate({
    required this.subjectCode,
    required this.name,
    required this.level,
    this.examCodes = const [],
  });

  String subjectCode;

  String name;

  TopicLevel level;

  List<String> examCodes;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskTopicCreate &&
    other.subjectCode == subjectCode &&
    other.name == name &&
    other.level == level &&
    _deepEquality.equals(other.examCodes, examCodes);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (subjectCode.hashCode) +
    (name.hashCode) +
    (level.hashCode) +
    (examCodes.hashCode);

  @override
  String toString() => 'DeskTopicCreate[subjectCode=$subjectCode, name=$name, level=$level, examCodes=$examCodes]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'subjectCode'] = this.subjectCode;
      json[r'name'] = this.name;
      json[r'level'] = this.level;
      json[r'examCodes'] = this.examCodes;
    return json;
  }

  /// Returns a new [DeskTopicCreate] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskTopicCreate? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskTopicCreate[$key]" is missing from JSON.');
        });
        assert(json[r'subjectCode'] != null, 'Required key "DeskTopicCreate[subjectCode]" has a null value in JSON.');
        assert(json[r'name'] != null, 'Required key "DeskTopicCreate[name]" has a null value in JSON.');
        assert(json[r'level'] != null, 'Required key "DeskTopicCreate[level]" has a null value in JSON.');
        assert(json[r'examCodes'] != null, 'Required key "DeskTopicCreate[examCodes]" has a null value in JSON.');
        return true;
      }());

      return DeskTopicCreate(
        subjectCode: mapValueOfType<String>(json, r'subjectCode')!,
        name: mapValueOfType<String>(json, r'name')!,
        level: TopicLevel.fromJson(json[r'level'])!,
        examCodes: json[r'examCodes'] is Iterable
            ? (json[r'examCodes'] as Iterable).cast<String>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<DeskTopicCreate> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskTopicCreate>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskTopicCreate.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskTopicCreate> mapFromJson(dynamic json) {
    final map = <String, DeskTopicCreate>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskTopicCreate.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskTopicCreate-objects as value to a dart map
  static Map<String, List<DeskTopicCreate>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskTopicCreate>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskTopicCreate.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'subjectCode',
    'name',
    'level',
    'examCodes',
  };
}

