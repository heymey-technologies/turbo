//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskSyllabusSubject {
  /// Returns a new [DeskSyllabusSubject] instance.
  DeskSyllabusSubject({
    required this.code,
    required this.name,
    required this.order,
    this.topics = const [],
  });

  String code;

  String name;

  int order;

  List<DeskSyllabusTopic> topics;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskSyllabusSubject &&
    other.code == code &&
    other.name == name &&
    other.order == order &&
    _deepEquality.equals(other.topics, topics);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (code.hashCode) +
    (name.hashCode) +
    (order.hashCode) +
    (topics.hashCode);

  @override
  String toString() => 'DeskSyllabusSubject[code=$code, name=$name, order=$order, topics=$topics]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'code'] = this.code;
      json[r'name'] = this.name;
      json[r'order'] = this.order;
      json[r'topics'] = this.topics;
    return json;
  }

  /// Returns a new [DeskSyllabusSubject] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskSyllabusSubject? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskSyllabusSubject[$key]" is missing from JSON.');
        });
        assert(json[r'code'] != null, 'Required key "DeskSyllabusSubject[code]" has a null value in JSON.');
        assert(json[r'name'] != null, 'Required key "DeskSyllabusSubject[name]" has a null value in JSON.');
        assert(json[r'order'] != null, 'Required key "DeskSyllabusSubject[order]" has a null value in JSON.');
        assert(json[r'topics'] != null, 'Required key "DeskSyllabusSubject[topics]" has a null value in JSON.');
        return true;
      }());

      return DeskSyllabusSubject(
        code: mapValueOfType<String>(json, r'code')!,
        name: mapValueOfType<String>(json, r'name')!,
        order: mapValueOfType<int>(json, r'order')!,
        topics: DeskSyllabusTopic.listFromJson(json[r'topics']),
      );
    }
    return null;
  }

  static List<DeskSyllabusSubject> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskSyllabusSubject>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskSyllabusSubject.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskSyllabusSubject> mapFromJson(dynamic json) {
    final map = <String, DeskSyllabusSubject>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskSyllabusSubject.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskSyllabusSubject-objects as value to a dart map
  static Map<String, List<DeskSyllabusSubject>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskSyllabusSubject>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskSyllabusSubject.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'code',
    'name',
    'order',
    'topics',
  };
}

