//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class EmailUsageFailuresInner {
  /// Returns a new [EmailUsageFailuresInner] instance.
  EmailUsageFailuresInner({
    required this.at,
    required this.provider,
    required this.purpose,
    required this.errorCode,
  });

  DateTime at;

  String provider;

  String purpose;

  String errorCode;

  @override
  bool operator ==(Object other) => identical(this, other) || other is EmailUsageFailuresInner &&
    other.at == at &&
    other.provider == provider &&
    other.purpose == purpose &&
    other.errorCode == errorCode;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (at.hashCode) +
    (provider.hashCode) +
    (purpose.hashCode) +
    (errorCode.hashCode);

  @override
  String toString() => 'EmailUsageFailuresInner[at=$at, provider=$provider, purpose=$purpose, errorCode=$errorCode]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'at'] = this.at.toUtc().toIso8601String();
      json[r'provider'] = this.provider;
      json[r'purpose'] = this.purpose;
      json[r'errorCode'] = this.errorCode;
    return json;
  }

  /// Returns a new [EmailUsageFailuresInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static EmailUsageFailuresInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "EmailUsageFailuresInner[$key]" is missing from JSON.');
        });
        assert(json[r'at'] != null, 'Required key "EmailUsageFailuresInner[at]" has a null value in JSON.');
        assert(json[r'provider'] != null, 'Required key "EmailUsageFailuresInner[provider]" has a null value in JSON.');
        assert(json[r'purpose'] != null, 'Required key "EmailUsageFailuresInner[purpose]" has a null value in JSON.');
        assert(json[r'errorCode'] != null, 'Required key "EmailUsageFailuresInner[errorCode]" has a null value in JSON.');
        return true;
      }());

      return EmailUsageFailuresInner(
        at: mapDateTime(json, r'at', r'')!,
        provider: mapValueOfType<String>(json, r'provider')!,
        purpose: mapValueOfType<String>(json, r'purpose')!,
        errorCode: mapValueOfType<String>(json, r'errorCode')!,
      );
    }
    return null;
  }

  static List<EmailUsageFailuresInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <EmailUsageFailuresInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = EmailUsageFailuresInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, EmailUsageFailuresInner> mapFromJson(dynamic json) {
    final map = <String, EmailUsageFailuresInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = EmailUsageFailuresInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of EmailUsageFailuresInner-objects as value to a dart map
  static Map<String, List<EmailUsageFailuresInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<EmailUsageFailuresInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = EmailUsageFailuresInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'at',
    'provider',
    'purpose',
    'errorCode',
  };
}

