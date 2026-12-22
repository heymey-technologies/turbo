//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class MyInstitute {
  /// Returns a new [MyInstitute] instance.
  MyInstitute({
    required this.institutionName,
    required this.institutionType,
    required this.batchName,
    required this.examCode,
    required this.joinedAt,
    required this.consentAt,
    required this.seatEndsAt,
    required this.notice,
  });

  String institutionName;

  InstitutionType institutionType;

  String batchName;

  String examCode;

  DateTime joinedAt;

  DateTime consentAt;

  DateTime seatEndsAt;

  InstituteNotice notice;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MyInstitute &&
    other.institutionName == institutionName &&
    other.institutionType == institutionType &&
    other.batchName == batchName &&
    other.examCode == examCode &&
    other.joinedAt == joinedAt &&
    other.consentAt == consentAt &&
    other.seatEndsAt == seatEndsAt &&
    other.notice == notice;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (institutionName.hashCode) +
    (institutionType.hashCode) +
    (batchName.hashCode) +
    (examCode.hashCode) +
    (joinedAt.hashCode) +
    (consentAt.hashCode) +
    (seatEndsAt.hashCode) +
    (notice.hashCode);

  @override
  String toString() => 'MyInstitute[institutionName=$institutionName, institutionType=$institutionType, batchName=$batchName, examCode=$examCode, joinedAt=$joinedAt, consentAt=$consentAt, seatEndsAt=$seatEndsAt, notice=$notice]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'institutionName'] = this.institutionName;
      json[r'institutionType'] = this.institutionType;
      json[r'batchName'] = this.batchName;
      json[r'examCode'] = this.examCode;
      json[r'joinedAt'] = this.joinedAt.toUtc().toIso8601String();
      json[r'consentAt'] = this.consentAt.toUtc().toIso8601String();
      json[r'seatEndsAt'] = this.seatEndsAt.toUtc().toIso8601String();
      json[r'notice'] = this.notice;
    return json;
  }

  /// Returns a new [MyInstitute] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MyInstitute? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "MyInstitute[$key]" is missing from JSON.');
        });
        assert(json[r'institutionName'] != null, 'Required key "MyInstitute[institutionName]" has a null value in JSON.');
        assert(json[r'institutionType'] != null, 'Required key "MyInstitute[institutionType]" has a null value in JSON.');
        assert(json[r'batchName'] != null, 'Required key "MyInstitute[batchName]" has a null value in JSON.');
        assert(json[r'examCode'] != null, 'Required key "MyInstitute[examCode]" has a null value in JSON.');
        assert(json[r'joinedAt'] != null, 'Required key "MyInstitute[joinedAt]" has a null value in JSON.');
        assert(json[r'consentAt'] != null, 'Required key "MyInstitute[consentAt]" has a null value in JSON.');
        assert(json[r'seatEndsAt'] != null, 'Required key "MyInstitute[seatEndsAt]" has a null value in JSON.');
        assert(json[r'notice'] != null, 'Required key "MyInstitute[notice]" has a null value in JSON.');
        return true;
      }());

      return MyInstitute(
        institutionName: mapValueOfType<String>(json, r'institutionName')!,
        institutionType: InstitutionType.fromJson(json[r'institutionType'])!,
        batchName: mapValueOfType<String>(json, r'batchName')!,
        examCode: mapValueOfType<String>(json, r'examCode')!,
        joinedAt: mapDateTime(json, r'joinedAt', r'')!,
        consentAt: mapDateTime(json, r'consentAt', r'')!,
        seatEndsAt: mapDateTime(json, r'seatEndsAt', r'')!,
        notice: InstituteNotice.fromJson(json[r'notice'])!,
      );
    }
    return null;
  }

  static List<MyInstitute> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MyInstitute>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MyInstitute.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MyInstitute> mapFromJson(dynamic json) {
    final map = <String, MyInstitute>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MyInstitute.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MyInstitute-objects as value to a dart map
  static Map<String, List<MyInstitute>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MyInstitute>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MyInstitute.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'institutionName',
    'institutionType',
    'batchName',
    'examCode',
    'joinedAt',
    'consentAt',
    'seatEndsAt',
    'notice',
  };
}

