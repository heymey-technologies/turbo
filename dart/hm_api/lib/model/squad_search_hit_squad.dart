//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SquadSearchHitSquad {
  /// Returns a new [SquadSearchHitSquad] instance.
  SquadSearchHitSquad({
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

  @override
  bool operator ==(Object other) => identical(this, other) || other is SquadSearchHitSquad &&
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
    other.sameExam == sameExam;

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
    (sameExam == null ? 0 : sameExam!.hashCode);

  @override
  String toString() => 'SquadSearchHitSquad[id=$id, name=$name, description=$description, examCode=$examCode, district=$district, language=$language, isOpen=$isOpen, memberCount=$memberCount, capacity=$capacity, iconKey=$iconKey, nearby=$nearby, sameExam=$sameExam]';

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
    return json;
  }

  /// Returns a new [SquadSearchHitSquad] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SquadSearchHitSquad? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SquadSearchHitSquad[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "SquadSearchHitSquad[id]" has a null value in JSON.');
        assert(json[r'name'] != null, 'Required key "SquadSearchHitSquad[name]" has a null value in JSON.');
        assert(json[r'description'] != null, 'Required key "SquadSearchHitSquad[description]" has a null value in JSON.');
        assert(json[r'examCode'] != null, 'Required key "SquadSearchHitSquad[examCode]" has a null value in JSON.');
        assert(json[r'language'] != null, 'Required key "SquadSearchHitSquad[language]" has a null value in JSON.');
        assert(json[r'isOpen'] != null, 'Required key "SquadSearchHitSquad[isOpen]" has a null value in JSON.');
        assert(json[r'memberCount'] != null, 'Required key "SquadSearchHitSquad[memberCount]" has a null value in JSON.');
        assert(json[r'capacity'] != null, 'Required key "SquadSearchHitSquad[capacity]" has a null value in JSON.');
        assert(json[r'iconKey'] != null, 'Required key "SquadSearchHitSquad[iconKey]" has a null value in JSON.');
        return true;
      }());

      return SquadSearchHitSquad(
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
      );
    }
    return null;
  }

  static List<SquadSearchHitSquad> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SquadSearchHitSquad>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SquadSearchHitSquad.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SquadSearchHitSquad> mapFromJson(dynamic json) {
    final map = <String, SquadSearchHitSquad>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SquadSearchHitSquad.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SquadSearchHitSquad-objects as value to a dart map
  static Map<String, List<SquadSearchHitSquad>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SquadSearchHitSquad>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SquadSearchHitSquad.listFromJson(entry.value, growable: growable,);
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

