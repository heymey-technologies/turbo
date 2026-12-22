//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class UpdateInstitutionBody {
  /// Returns a new [UpdateInstitutionBody] instance.
  UpdateInstitutionBody({
    this.name,
    this.contactName,
    this.contactEmail,
    this.contactPhone,
    this.status,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? name;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? contactName;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? contactEmail;

  String? contactPhone;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  InstitutionStatus? status;

  @override
  bool operator ==(Object other) => identical(this, other) || other is UpdateInstitutionBody &&
    other.name == name &&
    other.contactName == contactName &&
    other.contactEmail == contactEmail &&
    other.contactPhone == contactPhone &&
    other.status == status;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (name == null ? 0 : name!.hashCode) +
    (contactName == null ? 0 : contactName!.hashCode) +
    (contactEmail == null ? 0 : contactEmail!.hashCode) +
    (contactPhone == null ? 0 : contactPhone!.hashCode) +
    (status == null ? 0 : status!.hashCode);

  @override
  String toString() => 'UpdateInstitutionBody[name=$name, contactName=$contactName, contactEmail=$contactEmail, contactPhone=$contactPhone, status=$status]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.name != null) {
      json[r'name'] = this.name;
    } else {
      json[r'name'] = null;
    }
    if (this.contactName != null) {
      json[r'contactName'] = this.contactName;
    } else {
      json[r'contactName'] = null;
    }
    if (this.contactEmail != null) {
      json[r'contactEmail'] = this.contactEmail;
    } else {
      json[r'contactEmail'] = null;
    }
    if (this.contactPhone != null) {
      json[r'contactPhone'] = this.contactPhone;
    } else {
      json[r'contactPhone'] = null;
    }
    if (this.status != null) {
      json[r'status'] = this.status;
    } else {
      json[r'status'] = null;
    }
    return json;
  }

  /// Returns a new [UpdateInstitutionBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static UpdateInstitutionBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "UpdateInstitutionBody[$key]" is missing from JSON.');
        });
        return true;
      }());

      return UpdateInstitutionBody(
        name: mapValueOfType<String>(json, r'name'),
        contactName: mapValueOfType<String>(json, r'contactName'),
        contactEmail: mapValueOfType<String>(json, r'contactEmail'),
        contactPhone: mapValueOfType<String>(json, r'contactPhone'),
        status: InstitutionStatus.fromJson(json[r'status']),
      );
    }
    return null;
  }

  static List<UpdateInstitutionBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <UpdateInstitutionBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = UpdateInstitutionBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, UpdateInstitutionBody> mapFromJson(dynamic json) {
    final map = <String, UpdateInstitutionBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = UpdateInstitutionBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of UpdateInstitutionBody-objects as value to a dart map
  static Map<String, List<UpdateInstitutionBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<UpdateInstitutionBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = UpdateInstitutionBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

