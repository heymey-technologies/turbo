//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CreateBatchBody {
  /// Returns a new [CreateBatchBody] instance.
  CreateBatchBody({
    required this.name,
    required this.examCode,
    this.examDate,
  });

  String name;

  String examCode;

  DateTime? examDate;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CreateBatchBody &&
    other.name == name &&
    other.examCode == examCode &&
    other.examDate == examDate;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (name.hashCode) +
    (examCode.hashCode) +
    (examDate == null ? 0 : examDate!.hashCode);

  @override
  String toString() => 'CreateBatchBody[name=$name, examCode=$examCode, examDate=$examDate]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'name'] = this.name;
      json[r'examCode'] = this.examCode;
    if (this.examDate != null) {
      json[r'examDate'] = _dateFormatter.format(this.examDate!.toUtc());
    } else {
      json[r'examDate'] = null;
    }
    return json;
  }

  /// Returns a new [CreateBatchBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CreateBatchBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "CreateBatchBody[$key]" is missing from JSON.');
        });
        assert(json[r'name'] != null, 'Required key "CreateBatchBody[name]" has a null value in JSON.');
        assert(json[r'examCode'] != null, 'Required key "CreateBatchBody[examCode]" has a null value in JSON.');
        return true;
      }());

      return CreateBatchBody(
        name: mapValueOfType<String>(json, r'name')!,
        examCode: mapValueOfType<String>(json, r'examCode')!,
        examDate: mapDateTime(json, r'examDate', r''),
      );
    }
    return null;
  }

  static List<CreateBatchBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CreateBatchBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CreateBatchBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CreateBatchBody> mapFromJson(dynamic json) {
    final map = <String, CreateBatchBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CreateBatchBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CreateBatchBody-objects as value to a dart map
  static Map<String, List<CreateBatchBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CreateBatchBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CreateBatchBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'name',
    'examCode',
  };
}

