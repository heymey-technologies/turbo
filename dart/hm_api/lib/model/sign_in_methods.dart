//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SignInMethods {
  /// Returns a new [SignInMethods] instance.
  SignInMethods({
    required this.password,
    required this.google,
    required this.passkey,
    required this.emailCodes,
  });

  bool password;

  bool google;

  bool passkey;

  bool emailCodes;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SignInMethods &&
    other.password == password &&
    other.google == google &&
    other.passkey == passkey &&
    other.emailCodes == emailCodes;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (password.hashCode) +
    (google.hashCode) +
    (passkey.hashCode) +
    (emailCodes.hashCode);

  @override
  String toString() => 'SignInMethods[password=$password, google=$google, passkey=$passkey, emailCodes=$emailCodes]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'password'] = this.password;
      json[r'google'] = this.google;
      json[r'passkey'] = this.passkey;
      json[r'emailCodes'] = this.emailCodes;
    return json;
  }

  /// Returns a new [SignInMethods] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SignInMethods? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SignInMethods[$key]" is missing from JSON.');
        });
        assert(json[r'password'] != null, 'Required key "SignInMethods[password]" has a null value in JSON.');
        assert(json[r'google'] != null, 'Required key "SignInMethods[google]" has a null value in JSON.');
        assert(json[r'passkey'] != null, 'Required key "SignInMethods[passkey]" has a null value in JSON.');
        assert(json[r'emailCodes'] != null, 'Required key "SignInMethods[emailCodes]" has a null value in JSON.');
        return true;
      }());

      return SignInMethods(
        password: mapValueOfType<bool>(json, r'password')!,
        google: mapValueOfType<bool>(json, r'google')!,
        passkey: mapValueOfType<bool>(json, r'passkey')!,
        emailCodes: mapValueOfType<bool>(json, r'emailCodes')!,
      );
    }
    return null;
  }

  static List<SignInMethods> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SignInMethods>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SignInMethods.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SignInMethods> mapFromJson(dynamic json) {
    final map = <String, SignInMethods>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SignInMethods.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SignInMethods-objects as value to a dart map
  static Map<String, List<SignInMethods>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SignInMethods>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SignInMethods.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'password',
    'google',
    'passkey',
    'emailCodes',
  };
}

