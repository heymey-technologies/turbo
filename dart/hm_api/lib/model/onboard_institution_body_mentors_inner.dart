//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class OnboardInstitutionBodyMentorsInner {
  /// Returns a new [OnboardInstitutionBodyMentorsInner] instance.
  OnboardInstitutionBodyMentorsInner({
    required this.email,
    this.contactName,
  });

  String email;

  String? contactName;

  @override
  bool operator ==(Object other) => identical(this, other) || other is OnboardInstitutionBodyMentorsInner &&
    other.email == email &&
    other.contactName == contactName;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (email.hashCode) +
    (contactName == null ? 0 : contactName!.hashCode);

  @override
  String toString() => 'OnboardInstitutionBodyMentorsInner[email=$email, contactName=$contactName]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'email'] = this.email;
    if (this.contactName != null) {
      json[r'contactName'] = this.contactName;
    } else {
      json[r'contactName'] = null;
    }
    return json;
  }

  /// Returns a new [OnboardInstitutionBodyMentorsInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static OnboardInstitutionBodyMentorsInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "OnboardInstitutionBodyMentorsInner[$key]" is missing from JSON.');
        });
        assert(json[r'email'] != null, 'Required key "OnboardInstitutionBodyMentorsInner[email]" has a null value in JSON.');
        return true;
      }());

      return OnboardInstitutionBodyMentorsInner(
        email: mapValueOfType<String>(json, r'email')!,
        contactName: mapValueOfType<String>(json, r'contactName'),
      );
    }
    return null;
  }

  static List<OnboardInstitutionBodyMentorsInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <OnboardInstitutionBodyMentorsInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = OnboardInstitutionBodyMentorsInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, OnboardInstitutionBodyMentorsInner> mapFromJson(dynamic json) {
    final map = <String, OnboardInstitutionBodyMentorsInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = OnboardInstitutionBodyMentorsInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of OnboardInstitutionBodyMentorsInner-objects as value to a dart map
  static Map<String, List<OnboardInstitutionBodyMentorsInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<OnboardInstitutionBodyMentorsInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = OnboardInstitutionBodyMentorsInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'email',
  };
}

