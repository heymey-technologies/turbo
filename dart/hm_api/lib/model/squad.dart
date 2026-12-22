//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class Squad {
  /// Returns a new [Squad] instance.
  Squad({
    required this.id,
    required this.name,
    required this.description,
    required this.examCode,
    required this.district,
    required this.language,
    required this.isOpen,
    required this.memberCount,
    required this.capacity,
    required this.iconKey,
    this.nearby,
    this.sameExam,
    this.inviteCode,
  });

  String id;

  String name;

  String description;

  String examCode;

  String? district;

  String language;

  bool isOpen;

  int memberCount;

  int capacity;

  String iconKey;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? nearby;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? sameExam;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? inviteCode;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Squad &&
    other.id == id &&
    other.name == name &&
    other.description == description &&
    other.examCode == examCode &&
    other.district == district &&
    other.language == language &&
    other.isOpen == isOpen &&
    other.memberCount == memberCount &&
    other.capacity == capacity &&
    other.iconKey == iconKey &&
    other.nearby == nearby &&
    other.sameExam == sameExam &&
    other.inviteCode == inviteCode;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (name.hashCode) +
    (description.hashCode) +
    (examCode.hashCode) +
    (district == null ? 0 : district!.hashCode) +
    (language.hashCode) +
    (isOpen.hashCode) +
    (memberCount.hashCode) +
    (capacity.hashCode) +
    (iconKey.hashCode) +
    (nearby == null ? 0 : nearby!.hashCode) +
    (sameExam == null ? 0 : sameExam!.hashCode) +
    (inviteCode == null ? 0 : inviteCode!.hashCode);

  @override
  String toString() => 'Squad[id=$id, name=$name, description=$description, examCode=$examCode, district=$district, language=$language, isOpen=$isOpen, memberCount=$memberCount, capacity=$capacity, iconKey=$iconKey, nearby=$nearby, sameExam=$sameExam, inviteCode=$inviteCode]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'name'] = this.name;
      json[r'description'] = this.description;
      json[r'examCode'] = this.examCode;
    if (this.district != null) {
      json[r'district'] = this.district;
    } else {
      json[r'district'] = null;
    }
      json[r'language'] = this.language;
      json[r'isOpen'] = this.isOpen;
      json[r'memberCount'] = this.memberCount;
      json[r'capacity'] = this.capacity;
      json[r'iconKey'] = this.iconKey;
    if (this.nearby != null) {
      json[r'nearby'] = this.nearby;
    } else {
      json[r'nearby'] = null;
    }
    if (this.sameExam != null) {
      json[r'sameExam'] = this.sameExam;
    } else {
      json[r'sameExam'] = null;
    }
    if (this.inviteCode != null) {
      json[r'inviteCode'] = this.inviteCode;
    } else {
      json[r'inviteCode'] = null;
    }
    return json;
  }

  /// Returns a new [Squad] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Squad? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "Squad[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "Squad[id]" has a null value in JSON.');
        assert(json[r'name'] != null, 'Required key "Squad[name]" has a null value in JSON.');
        assert(json[r'description'] != null, 'Required key "Squad[description]" has a null value in JSON.');
        assert(json[r'examCode'] != null, 'Required key "Squad[examCode]" has a null value in JSON.');
        assert(json[r'language'] != null, 'Required key "Squad[language]" has a null value in JSON.');
        assert(json[r'isOpen'] != null, 'Required key "Squad[isOpen]" has a null value in JSON.');
        assert(json[r'memberCount'] != null, 'Required key "Squad[memberCount]" has a null value in JSON.');
        assert(json[r'capacity'] != null, 'Required key "Squad[capacity]" has a null value in JSON.');
        assert(json[r'iconKey'] != null, 'Required key "Squad[iconKey]" has a null value in JSON.');
        return true;
      }());

      return Squad(
        id: mapValueOfType<String>(json, r'id')!,
        name: mapValueOfType<String>(json, r'name')!,
        description: mapValueOfType<String>(json, r'description')!,
        examCode: mapValueOfType<String>(json, r'examCode')!,
        district: mapValueOfType<String>(json, r'district'),
        language: mapValueOfType<String>(json, r'language')!,
        isOpen: mapValueOfType<bool>(json, r'isOpen')!,
        memberCount: mapValueOfType<int>(json, r'memberCount')!,
        capacity: mapValueOfType<int>(json, r'capacity')!,
        iconKey: mapValueOfType<String>(json, r'iconKey')!,
        nearby: mapValueOfType<bool>(json, r'nearby'),
        sameExam: mapValueOfType<bool>(json, r'sameExam'),
        inviteCode: mapValueOfType<String>(json, r'inviteCode'),
      );
    }
    return null;
  }

  static List<Squad> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Squad>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Squad.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Squad> mapFromJson(dynamic json) {
    final map = <String, Squad>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Squad.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Squad-objects as value to a dart map
  static Map<String, List<Squad>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Squad>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Squad.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'name',
    'description',
    'examCode',
    'district',
    'language',
    'isOpen',
    'memberCount',
    'capacity',
    'iconKey',
  };
}

