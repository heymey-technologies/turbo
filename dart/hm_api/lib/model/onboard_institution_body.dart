//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class OnboardInstitutionBody {
  /// Returns a new [OnboardInstitutionBody] instance.
  OnboardInstitutionBody({
    required this.name,
    required this.type,
    required this.contactName,
    required this.contactEmail,
    this.contactPhone,
    this.seatPlan,
    this.mentors = const [],
  });

  String name;

  OnboardInstitutionBodyTypeEnum type;

  String contactName;

  String contactEmail;

  String? contactPhone;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  OnboardInstitutionBodySeatPlan? seatPlan;

  List<OnboardInstitutionBodyMentorsInner> mentors;

  @override
  bool operator ==(Object other) => identical(this, other) || other is OnboardInstitutionBody &&
    other.name == name &&
    other.type == type &&
    other.contactName == contactName &&
    other.contactEmail == contactEmail &&
    other.contactPhone == contactPhone &&
    other.seatPlan == seatPlan &&
    _deepEquality.equals(other.mentors, mentors);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (name.hashCode) +
    (type.hashCode) +
    (contactName.hashCode) +
    (contactEmail.hashCode) +
    (contactPhone == null ? 0 : contactPhone!.hashCode) +
    (seatPlan == null ? 0 : seatPlan!.hashCode) +
    (mentors.hashCode);

  @override
  String toString() => 'OnboardInstitutionBody[name=$name, type=$type, contactName=$contactName, contactEmail=$contactEmail, contactPhone=$contactPhone, seatPlan=$seatPlan, mentors=$mentors]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'name'] = this.name;
      json[r'type'] = this.type;
      json[r'contactName'] = this.contactName;
      json[r'contactEmail'] = this.contactEmail;
    if (this.contactPhone != null) {
      json[r'contactPhone'] = this.contactPhone;
    } else {
      json[r'contactPhone'] = null;
    }
    if (this.seatPlan != null) {
      json[r'seatPlan'] = this.seatPlan;
    } else {
      json[r'seatPlan'] = null;
    }
      json[r'mentors'] = this.mentors;
    return json;
  }

  /// Returns a new [OnboardInstitutionBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static OnboardInstitutionBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "OnboardInstitutionBody[$key]" is missing from JSON.');
        });
        assert(json[r'name'] != null, 'Required key "OnboardInstitutionBody[name]" has a null value in JSON.');
        assert(json[r'type'] != null, 'Required key "OnboardInstitutionBody[type]" has a null value in JSON.');
        assert(json[r'contactName'] != null, 'Required key "OnboardInstitutionBody[contactName]" has a null value in JSON.');
        assert(json[r'contactEmail'] != null, 'Required key "OnboardInstitutionBody[contactEmail]" has a null value in JSON.');
        return true;
      }());

      return OnboardInstitutionBody(
        name: mapValueOfType<String>(json, r'name')!,
        type: OnboardInstitutionBodyTypeEnum.fromJson(json[r'type'])!,
        contactName: mapValueOfType<String>(json, r'contactName')!,
        contactEmail: mapValueOfType<String>(json, r'contactEmail')!,
        contactPhone: mapValueOfType<String>(json, r'contactPhone'),
        seatPlan: OnboardInstitutionBodySeatPlan.fromJson(json[r'seatPlan']),
        mentors: OnboardInstitutionBodyMentorsInner.listFromJson(json[r'mentors']),
      );
    }
    return null;
  }

  static List<OnboardInstitutionBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <OnboardInstitutionBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = OnboardInstitutionBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, OnboardInstitutionBody> mapFromJson(dynamic json) {
    final map = <String, OnboardInstitutionBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = OnboardInstitutionBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of OnboardInstitutionBody-objects as value to a dart map
  static Map<String, List<OnboardInstitutionBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<OnboardInstitutionBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = OnboardInstitutionBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'name',
    'type',
    'contactName',
    'contactEmail',
  };
}


class OnboardInstitutionBodyTypeEnum {
  /// Instantiate a new enum with the provided [value].
  const OnboardInstitutionBodyTypeEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const school = OnboardInstitutionBodyTypeEnum._(r'school');
  static const college = OnboardInstitutionBodyTypeEnum._(r'college');
  static const coaching = OnboardInstitutionBodyTypeEnum._(r'coaching');

  /// List of all possible values in this [enum][OnboardInstitutionBodyTypeEnum].
  static const values = <OnboardInstitutionBodyTypeEnum>[
    school,
    college,
    coaching,
  ];

  static OnboardInstitutionBodyTypeEnum? fromJson(dynamic value) => OnboardInstitutionBodyTypeEnumTypeTransformer().decode(value);

  static List<OnboardInstitutionBodyTypeEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <OnboardInstitutionBodyTypeEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = OnboardInstitutionBodyTypeEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [OnboardInstitutionBodyTypeEnum] to String,
/// and [decode] dynamic data back to [OnboardInstitutionBodyTypeEnum].
class OnboardInstitutionBodyTypeEnumTypeTransformer {
  factory OnboardInstitutionBodyTypeEnumTypeTransformer() => _instance ??= const OnboardInstitutionBodyTypeEnumTypeTransformer._();

  const OnboardInstitutionBodyTypeEnumTypeTransformer._();

  String encode(OnboardInstitutionBodyTypeEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a OnboardInstitutionBodyTypeEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  OnboardInstitutionBodyTypeEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'school': return OnboardInstitutionBodyTypeEnum.school;
        case r'college': return OnboardInstitutionBodyTypeEnum.college;
        case r'coaching': return OnboardInstitutionBodyTypeEnum.coaching;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [OnboardInstitutionBodyTypeEnumTypeTransformer] instance.
  static OnboardInstitutionBodyTypeEnumTypeTransformer? _instance;
}


