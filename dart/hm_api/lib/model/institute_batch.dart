//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class InstituteBatch {
  /// Returns a new [InstituteBatch] instance.
  InstituteBatch({
    required this.id,
    required this.name,
    required this.examCode,
    required this.examDate,
    required this.archived,
    required this.inviteCode,
    required this.inviteExpiresAt,
    required this.learners,
  });

  String id;

  String name;

  String examCode;

  DateTime? examDate;

  bool archived;

  String? inviteCode;

  DateTime? inviteExpiresAt;

  int learners;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InstituteBatch &&
    other.id == id &&
    other.name == name &&
    other.examCode == examCode &&
    other.examDate == examDate &&
    other.archived == archived &&
    other.inviteCode == inviteCode &&
    other.inviteExpiresAt == inviteExpiresAt &&
    other.learners == learners;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (name.hashCode) +
    (examCode.hashCode) +
    (examDate == null ? 0 : examDate!.hashCode) +
    (archived.hashCode) +
    (inviteCode == null ? 0 : inviteCode!.hashCode) +
    (inviteExpiresAt == null ? 0 : inviteExpiresAt!.hashCode) +
    (learners.hashCode);

  @override
  String toString() => 'InstituteBatch[id=$id, name=$name, examCode=$examCode, examDate=$examDate, archived=$archived, inviteCode=$inviteCode, inviteExpiresAt=$inviteExpiresAt, learners=$learners]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'name'] = this.name;
      json[r'examCode'] = this.examCode;
    if (this.examDate != null) {
      json[r'examDate'] = _dateFormatter.format(this.examDate!.toUtc());
    } else {
      json[r'examDate'] = null;
    }
      json[r'archived'] = this.archived;
    if (this.inviteCode != null) {
      json[r'inviteCode'] = this.inviteCode;
    } else {
      json[r'inviteCode'] = null;
    }
    if (this.inviteExpiresAt != null) {
      json[r'inviteExpiresAt'] = this.inviteExpiresAt!.toUtc().toIso8601String();
    } else {
      json[r'inviteExpiresAt'] = null;
    }
      json[r'learners'] = this.learners;
    return json;
  }

  /// Returns a new [InstituteBatch] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InstituteBatch? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "InstituteBatch[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "InstituteBatch[id]" has a null value in JSON.');
        assert(json[r'name'] != null, 'Required key "InstituteBatch[name]" has a null value in JSON.');
        assert(json[r'examCode'] != null, 'Required key "InstituteBatch[examCode]" has a null value in JSON.');
        assert(json[r'archived'] != null, 'Required key "InstituteBatch[archived]" has a null value in JSON.');
        assert(json[r'learners'] != null, 'Required key "InstituteBatch[learners]" has a null value in JSON.');
        return true;
      }());

      return InstituteBatch(
        id: mapValueOfType<String>(json, r'id')!,
        name: mapValueOfType<String>(json, r'name')!,
        examCode: mapValueOfType<String>(json, r'examCode')!,
        examDate: mapDateTime(json, r'examDate', r''),
        archived: mapValueOfType<bool>(json, r'archived')!,
        inviteCode: mapValueOfType<String>(json, r'inviteCode'),
        inviteExpiresAt: mapDateTime(json, r'inviteExpiresAt', r''),
        learners: mapValueOfType<int>(json, r'learners')!,
      );
    }
    return null;
  }

  static List<InstituteBatch> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InstituteBatch>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InstituteBatch.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InstituteBatch> mapFromJson(dynamic json) {
    final map = <String, InstituteBatch>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InstituteBatch.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InstituteBatch-objects as value to a dart map
  static Map<String, List<InstituteBatch>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InstituteBatch>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InstituteBatch.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'name',
    'examCode',
    'examDate',
    'archived',
    'inviteCode',
    'inviteExpiresAt',
    'learners',
  };
}

