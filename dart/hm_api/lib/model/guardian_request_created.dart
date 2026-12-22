//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class GuardianRequestCreated {
  /// Returns a new [GuardianRequestCreated] instance.
  GuardianRequestCreated({
    required this.requestId,
    required this.pairingSecret,
    required this.expiresAt,
    required this.resendAfterSeconds,
  });

  String requestId;

  String pairingSecret;

  DateTime expiresAt;

  int resendAfterSeconds;

  @override
  bool operator ==(Object other) => identical(this, other) || other is GuardianRequestCreated &&
    other.requestId == requestId &&
    other.pairingSecret == pairingSecret &&
    other.expiresAt == expiresAt &&
    other.resendAfterSeconds == resendAfterSeconds;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (requestId.hashCode) +
    (pairingSecret.hashCode) +
    (expiresAt.hashCode) +
    (resendAfterSeconds.hashCode);

  @override
  String toString() => 'GuardianRequestCreated[requestId=$requestId, pairingSecret=$pairingSecret, expiresAt=$expiresAt, resendAfterSeconds=$resendAfterSeconds]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'requestId'] = this.requestId;
      json[r'pairingSecret'] = this.pairingSecret;
      json[r'expiresAt'] = this.expiresAt.toUtc().toIso8601String();
      json[r'resendAfterSeconds'] = this.resendAfterSeconds;
    return json;
  }

  /// Returns a new [GuardianRequestCreated] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static GuardianRequestCreated? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "GuardianRequestCreated[$key]" is missing from JSON.');
        });
        assert(json[r'requestId'] != null, 'Required key "GuardianRequestCreated[requestId]" has a null value in JSON.');
        assert(json[r'pairingSecret'] != null, 'Required key "GuardianRequestCreated[pairingSecret]" has a null value in JSON.');
        assert(json[r'expiresAt'] != null, 'Required key "GuardianRequestCreated[expiresAt]" has a null value in JSON.');
        assert(json[r'resendAfterSeconds'] != null, 'Required key "GuardianRequestCreated[resendAfterSeconds]" has a null value in JSON.');
        return true;
      }());

      return GuardianRequestCreated(
        requestId: mapValueOfType<String>(json, r'requestId')!,
        pairingSecret: mapValueOfType<String>(json, r'pairingSecret')!,
        expiresAt: mapDateTime(json, r'expiresAt', r'')!,
        resendAfterSeconds: mapValueOfType<int>(json, r'resendAfterSeconds')!,
      );
    }
    return null;
  }

  static List<GuardianRequestCreated> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <GuardianRequestCreated>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = GuardianRequestCreated.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, GuardianRequestCreated> mapFromJson(dynamic json) {
    final map = <String, GuardianRequestCreated>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = GuardianRequestCreated.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of GuardianRequestCreated-objects as value to a dart map
  static Map<String, List<GuardianRequestCreated>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<GuardianRequestCreated>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = GuardianRequestCreated.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'requestId',
    'pairingSecret',
    'expiresAt',
    'resendAfterSeconds',
  };
}

