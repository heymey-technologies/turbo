//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class StudioTopicsTopicsInner {
  /// Returns a new [StudioTopicsTopicsInner] instance.
  StudioTopicsTopicsInner({
    required this.id,
    required this.name,
    required this.subject,
    required this.subjectCode,
  });

  String id;

  String name;

  String subject;

  String subjectCode;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StudioTopicsTopicsInner &&
    other.id == id &&
    other.name == name &&
    other.subject == subject &&
    other.subjectCode == subjectCode;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (name.hashCode) +
    (subject.hashCode) +
    (subjectCode.hashCode);

  @override
  String toString() => 'StudioTopicsTopicsInner[id=$id, name=$name, subject=$subject, subjectCode=$subjectCode]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'name'] = this.name;
      json[r'subject'] = this.subject;
      json[r'subjectCode'] = this.subjectCode;
    return json;
  }

  /// Returns a new [StudioTopicsTopicsInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StudioTopicsTopicsInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "StudioTopicsTopicsInner[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "StudioTopicsTopicsInner[id]" has a null value in JSON.');
        assert(json[r'name'] != null, 'Required key "StudioTopicsTopicsInner[name]" has a null value in JSON.');
        assert(json[r'subject'] != null, 'Required key "StudioTopicsTopicsInner[subject]" has a null value in JSON.');
        assert(json[r'subjectCode'] != null, 'Required key "StudioTopicsTopicsInner[subjectCode]" has a null value in JSON.');
        return true;
      }());

      return StudioTopicsTopicsInner(
        id: mapValueOfType<String>(json, r'id')!,
        name: mapValueOfType<String>(json, r'name')!,
        subject: mapValueOfType<String>(json, r'subject')!,
        subjectCode: mapValueOfType<String>(json, r'subjectCode')!,
      );
    }
    return null;
  }

  static List<StudioTopicsTopicsInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StudioTopicsTopicsInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StudioTopicsTopicsInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StudioTopicsTopicsInner> mapFromJson(dynamic json) {
    final map = <String, StudioTopicsTopicsInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StudioTopicsTopicsInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StudioTopicsTopicsInner-objects as value to a dart map
  static Map<String, List<StudioTopicsTopicsInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StudioTopicsTopicsInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StudioTopicsTopicsInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'name',
    'subject',
    'subjectCode',
  };
}

