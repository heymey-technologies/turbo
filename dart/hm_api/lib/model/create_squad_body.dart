//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CreateSquadBody {
  /// Returns a new [CreateSquadBody] instance.
  CreateSquadBody({
    required this.name,
    this.description = '',
    required this.examCode,
    this.district,
    this.language,
    this.isOpen = true,
  });

  String name;

  String description;

  String examCode;

  String? district;

  CreateSquadBodyLanguageEnum? language;

  bool isOpen;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CreateSquadBody &&
    other.name == name &&
    other.description == description &&
    other.examCode == examCode &&
    other.district == district &&
    other.language == language &&
    other.isOpen == isOpen;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (name.hashCode) +
    (description.hashCode) +
    (examCode.hashCode) +
    (district == null ? 0 : district!.hashCode) +
    (language == null ? 0 : language!.hashCode) +
    (isOpen.hashCode);

  @override
  String toString() => 'CreateSquadBody[name=$name, description=$description, examCode=$examCode, district=$district, language=$language, isOpen=$isOpen]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'name'] = this.name;
      json[r'description'] = this.description;
      json[r'examCode'] = this.examCode;
    if (this.district != null) {
      json[r'district'] = this.district;
    } else {
      json[r'district'] = null;
    }
    if (this.language != null) {
      json[r'language'] = this.language;
    } else {
      json[r'language'] = null;
    }
      json[r'isOpen'] = this.isOpen;
    return json;
  }

  /// Returns a new [CreateSquadBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CreateSquadBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "CreateSquadBody[$key]" is missing from JSON.');
        });
        assert(json[r'name'] != null, 'Required key "CreateSquadBody[name]" has a null value in JSON.');
        assert(json[r'examCode'] != null, 'Required key "CreateSquadBody[examCode]" has a null value in JSON.');
        return true;
      }());

      return CreateSquadBody(
        name: mapValueOfType<String>(json, r'name')!,
        description: mapValueOfType<String>(json, r'description') ?? '',
        examCode: mapValueOfType<String>(json, r'examCode')!,
        district: mapValueOfType<String>(json, r'district'),
        language: CreateSquadBodyLanguageEnum.fromJson(json[r'language']),
        isOpen: mapValueOfType<bool>(json, r'isOpen') ?? true,
      );
    }
    return null;
  }

  static List<CreateSquadBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CreateSquadBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CreateSquadBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CreateSquadBody> mapFromJson(dynamic json) {
    final map = <String, CreateSquadBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CreateSquadBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CreateSquadBody-objects as value to a dart map
  static Map<String, List<CreateSquadBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CreateSquadBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CreateSquadBody.listFromJson(entry.value, growable: growable,);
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


class CreateSquadBodyLanguageEnum {
  /// Instantiate a new enum with the provided [value].
  const CreateSquadBodyLanguageEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const en = CreateSquadBodyLanguageEnum._(r'en');
  static const ta = CreateSquadBodyLanguageEnum._(r'ta');

  /// List of all possible values in this [enum][CreateSquadBodyLanguageEnum].
  static const values = <CreateSquadBodyLanguageEnum>[
    en,
    ta,
  ];

  static CreateSquadBodyLanguageEnum? fromJson(dynamic value) => CreateSquadBodyLanguageEnumTypeTransformer().decode(value);

  static List<CreateSquadBodyLanguageEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CreateSquadBodyLanguageEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CreateSquadBodyLanguageEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [CreateSquadBodyLanguageEnum] to String,
/// and [decode] dynamic data back to [CreateSquadBodyLanguageEnum].
class CreateSquadBodyLanguageEnumTypeTransformer {
  factory CreateSquadBodyLanguageEnumTypeTransformer() => _instance ??= const CreateSquadBodyLanguageEnumTypeTransformer._();

  const CreateSquadBodyLanguageEnumTypeTransformer._();

  String encode(CreateSquadBodyLanguageEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a CreateSquadBodyLanguageEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  CreateSquadBodyLanguageEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'en': return CreateSquadBodyLanguageEnum.en;
        case r'ta': return CreateSquadBodyLanguageEnum.ta;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [CreateSquadBodyLanguageEnumTypeTransformer] instance.
  static CreateSquadBodyLanguageEnumTypeTransformer? _instance;
}


