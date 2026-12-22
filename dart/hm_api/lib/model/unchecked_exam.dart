//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class UncheckedExam {
  /// Returns a new [UncheckedExam] instance.
  UncheckedExam({
    required this.examCode,
    required this.examName,
    required this.conductingBody,
    required this.officialUrl,
  });

  String examCode;

  String examName;

  String conductingBody;

  String officialUrl;

  @override
  bool operator ==(Object other) => identical(this, other) || other is UncheckedExam &&
    other.examCode == examCode &&
    other.examName == examName &&
    other.conductingBody == conductingBody &&
    other.officialUrl == officialUrl;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (examCode.hashCode) +
    (examName.hashCode) +
    (conductingBody.hashCode) +
    (officialUrl.hashCode);

  @override
  String toString() => 'UncheckedExam[examCode=$examCode, examName=$examName, conductingBody=$conductingBody, officialUrl=$officialUrl]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'examCode'] = this.examCode;
      json[r'examName'] = this.examName;
      json[r'conductingBody'] = this.conductingBody;
      json[r'officialUrl'] = this.officialUrl;
    return json;
  }

  /// Returns a new [UncheckedExam] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static UncheckedExam? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "UncheckedExam[$key]" is missing from JSON.');
        });
        assert(json[r'examCode'] != null, 'Required key "UncheckedExam[examCode]" has a null value in JSON.');
        assert(json[r'examName'] != null, 'Required key "UncheckedExam[examName]" has a null value in JSON.');
        assert(json[r'conductingBody'] != null, 'Required key "UncheckedExam[conductingBody]" has a null value in JSON.');
        assert(json[r'officialUrl'] != null, 'Required key "UncheckedExam[officialUrl]" has a null value in JSON.');
        return true;
      }());

      return UncheckedExam(
        examCode: mapValueOfType<String>(json, r'examCode')!,
        examName: mapValueOfType<String>(json, r'examName')!,
        conductingBody: mapValueOfType<String>(json, r'conductingBody')!,
        officialUrl: mapValueOfType<String>(json, r'officialUrl')!,
      );
    }
    return null;
  }

  static List<UncheckedExam> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <UncheckedExam>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = UncheckedExam.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, UncheckedExam> mapFromJson(dynamic json) {
    final map = <String, UncheckedExam>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = UncheckedExam.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of UncheckedExam-objects as value to a dart map
  static Map<String, List<UncheckedExam>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<UncheckedExam>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = UncheckedExam.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'examCode',
    'examName',
    'conductingBody',
    'officialUrl',
  };
}

