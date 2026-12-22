//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ProfileAnswers {
  /// Returns a new [ProfileAnswers] instance.
  ProfileAnswers({
    required this.dateOfBirth,
    required this.qualification,
    this.degreeSubject,
    this.community,
    this.pstm,
    this.specialCategories = const [],
  });

  DateTime dateOfBirth;

  Qualification qualification;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? degreeSubject;

  Community? community;

  /// Studied in Tamil medium (PSTM). TN exams only; null otherwise.
  bool? pstm;

  List<SpecialCategory> specialCategories;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ProfileAnswers &&
    other.dateOfBirth == dateOfBirth &&
    other.qualification == qualification &&
    other.degreeSubject == degreeSubject &&
    other.community == community &&
    other.pstm == pstm &&
    _deepEquality.equals(other.specialCategories, specialCategories);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (dateOfBirth.hashCode) +
    (qualification.hashCode) +
    (degreeSubject == null ? 0 : degreeSubject!.hashCode) +
    (community == null ? 0 : community!.hashCode) +
    (pstm == null ? 0 : pstm!.hashCode) +
    (specialCategories.hashCode);

  @override
  String toString() => 'ProfileAnswers[dateOfBirth=$dateOfBirth, qualification=$qualification, degreeSubject=$degreeSubject, community=$community, pstm=$pstm, specialCategories=$specialCategories]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'dateOfBirth'] = _dateFormatter.format(this.dateOfBirth.toUtc());
      json[r'qualification'] = this.qualification;
    if (this.degreeSubject != null) {
      json[r'degreeSubject'] = this.degreeSubject;
    } else {
      json[r'degreeSubject'] = null;
    }
    if (this.community != null) {
      json[r'community'] = this.community;
    } else {
      json[r'community'] = null;
    }
    if (this.pstm != null) {
      json[r'pstm'] = this.pstm;
    } else {
      json[r'pstm'] = null;
    }
      json[r'specialCategories'] = this.specialCategories;
    return json;
  }

  /// Returns a new [ProfileAnswers] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ProfileAnswers? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ProfileAnswers[$key]" is missing from JSON.');
        });
        assert(json[r'dateOfBirth'] != null, 'Required key "ProfileAnswers[dateOfBirth]" has a null value in JSON.');
        assert(json[r'qualification'] != null, 'Required key "ProfileAnswers[qualification]" has a null value in JSON.');
        return true;
      }());

      return ProfileAnswers(
        dateOfBirth: mapDateTime(json, r'dateOfBirth', r'')!,
        qualification: Qualification.fromJson(json[r'qualification'])!,
        degreeSubject: mapValueOfType<String>(json, r'degreeSubject'),
        community: Community.fromJson(json[r'community']),
        pstm: mapValueOfType<bool>(json, r'pstm'),
        specialCategories: SpecialCategory.listFromJson(json[r'specialCategories']),
      );
    }
    return null;
  }

  static List<ProfileAnswers> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ProfileAnswers>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ProfileAnswers.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ProfileAnswers> mapFromJson(dynamic json) {
    final map = <String, ProfileAnswers>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ProfileAnswers.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ProfileAnswers-objects as value to a dart map
  static Map<String, List<ProfileAnswers>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ProfileAnswers>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ProfileAnswers.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'dateOfBirth',
    'qualification',
  };
}

