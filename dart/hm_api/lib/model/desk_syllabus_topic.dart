//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskSyllabusTopic {
  /// Returns a new [DeskSyllabusTopic] instance.
  DeskSyllabusTopic({
    required this.id,
    required this.code,
    required this.name,
    required this.level,
    required this.order,
    required this.retired,
    this.examCodes = const [],
  });

  String id;

  String code;

  String name;

  TopicLevel level;

  int order;

  bool retired;

  List<String> examCodes;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskSyllabusTopic &&
    other.id == id &&
    other.code == code &&
    other.name == name &&
    other.level == level &&
    other.order == order &&
    other.retired == retired &&
    _deepEquality.equals(other.examCodes, examCodes);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (code.hashCode) +
    (name.hashCode) +
    (level.hashCode) +
    (order.hashCode) +
    (retired.hashCode) +
    (examCodes.hashCode);

  @override
  String toString() => 'DeskSyllabusTopic[id=$id, code=$code, name=$name, level=$level, order=$order, retired=$retired, examCodes=$examCodes]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'code'] = this.code;
      json[r'name'] = this.name;
      json[r'level'] = this.level;
      json[r'order'] = this.order;
      json[r'retired'] = this.retired;
      json[r'examCodes'] = this.examCodes;
    return json;
  }

  /// Returns a new [DeskSyllabusTopic] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskSyllabusTopic? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskSyllabusTopic[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "DeskSyllabusTopic[id]" has a null value in JSON.');
        assert(json[r'code'] != null, 'Required key "DeskSyllabusTopic[code]" has a null value in JSON.');
        assert(json[r'name'] != null, 'Required key "DeskSyllabusTopic[name]" has a null value in JSON.');
        assert(json[r'level'] != null, 'Required key "DeskSyllabusTopic[level]" has a null value in JSON.');
        assert(json[r'order'] != null, 'Required key "DeskSyllabusTopic[order]" has a null value in JSON.');
        assert(json[r'retired'] != null, 'Required key "DeskSyllabusTopic[retired]" has a null value in JSON.');
        assert(json[r'examCodes'] != null, 'Required key "DeskSyllabusTopic[examCodes]" has a null value in JSON.');
        return true;
      }());

      return DeskSyllabusTopic(
        id: mapValueOfType<String>(json, r'id')!,
        code: mapValueOfType<String>(json, r'code')!,
        name: mapValueOfType<String>(json, r'name')!,
        level: TopicLevel.fromJson(json[r'level'])!,
        order: mapValueOfType<int>(json, r'order')!,
        retired: mapValueOfType<bool>(json, r'retired')!,
        examCodes: json[r'examCodes'] is Iterable
            ? (json[r'examCodes'] as Iterable).cast<String>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<DeskSyllabusTopic> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskSyllabusTopic>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskSyllabusTopic.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskSyllabusTopic> mapFromJson(dynamic json) {
    final map = <String, DeskSyllabusTopic>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskSyllabusTopic.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskSyllabusTopic-objects as value to a dart map
  static Map<String, List<DeskSyllabusTopic>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskSyllabusTopic>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskSyllabusTopic.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'code',
    'name',
    'level',
    'order',
    'retired',
    'examCodes',
  };
}

