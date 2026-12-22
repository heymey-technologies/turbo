//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CreateInstitutionBody {
  /// Returns a new [CreateInstitutionBody] instance.
  CreateInstitutionBody({
    required this.name,
    required this.type,
    required this.contactName,
    required this.contactEmail,
    this.contactPhone,
  });

  String name;

  InstitutionType type;

  String contactName;

  String contactEmail;

  String? contactPhone;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CreateInstitutionBody &&
    other.name == name &&
    other.type == type &&
    other.contactName == contactName &&
    other.contactEmail == contactEmail &&
    other.contactPhone == contactPhone;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (name.hashCode) +
    (type.hashCode) +
    (contactName.hashCode) +
    (contactEmail.hashCode) +
    (contactPhone == null ? 0 : contactPhone!.hashCode);

  @override
  String toString() => 'CreateInstitutionBody[name=$name, type=$type, contactName=$contactName, contactEmail=$contactEmail, contactPhone=$contactPhone]';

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
    return json;
  }

  /// Returns a new [CreateInstitutionBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CreateInstitutionBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "CreateInstitutionBody[$key]" is missing from JSON.');
        });
        assert(json[r'name'] != null, 'Required key "CreateInstitutionBody[name]" has a null value in JSON.');
        assert(json[r'type'] != null, 'Required key "CreateInstitutionBody[type]" has a null value in JSON.');
        assert(json[r'contactName'] != null, 'Required key "CreateInstitutionBody[contactName]" has a null value in JSON.');
        assert(json[r'contactEmail'] != null, 'Required key "CreateInstitutionBody[contactEmail]" has a null value in JSON.');
        return true;
      }());

      return CreateInstitutionBody(
        name: mapValueOfType<String>(json, r'name')!,
        type: InstitutionType.fromJson(json[r'type'])!,
        contactName: mapValueOfType<String>(json, r'contactName')!,
        contactEmail: mapValueOfType<String>(json, r'contactEmail')!,
        contactPhone: mapValueOfType<String>(json, r'contactPhone'),
      );
    }
    return null;
  }

  static List<CreateInstitutionBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CreateInstitutionBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CreateInstitutionBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CreateInstitutionBody> mapFromJson(dynamic json) {
    final map = <String, CreateInstitutionBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CreateInstitutionBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CreateInstitutionBody-objects as value to a dart map
  static Map<String, List<CreateInstitutionBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CreateInstitutionBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CreateInstitutionBody.listFromJson(entry.value, growable: growable,);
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

