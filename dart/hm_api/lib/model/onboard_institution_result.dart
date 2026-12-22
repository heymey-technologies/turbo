//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class OnboardInstitutionResult {
  /// Returns a new [OnboardInstitutionResult] instance.
  OnboardInstitutionResult({
    required this.institutionId,
    required this.seatPlanCreated,
    this.invites = const [],
  });

  String institutionId;

  bool seatPlanCreated;

  List<InstitutionInviteSent> invites;

  @override
  bool operator ==(Object other) => identical(this, other) || other is OnboardInstitutionResult &&
    other.institutionId == institutionId &&
    other.seatPlanCreated == seatPlanCreated &&
    _deepEquality.equals(other.invites, invites);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (institutionId.hashCode) +
    (seatPlanCreated.hashCode) +
    (invites.hashCode);

  @override
  String toString() => 'OnboardInstitutionResult[institutionId=$institutionId, seatPlanCreated=$seatPlanCreated, invites=$invites]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'institutionId'] = this.institutionId;
      json[r'seatPlanCreated'] = this.seatPlanCreated;
      json[r'invites'] = this.invites;
    return json;
  }

  /// Returns a new [OnboardInstitutionResult] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static OnboardInstitutionResult? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "OnboardInstitutionResult[$key]" is missing from JSON.');
        });
        assert(json[r'institutionId'] != null, 'Required key "OnboardInstitutionResult[institutionId]" has a null value in JSON.');
        assert(json[r'seatPlanCreated'] != null, 'Required key "OnboardInstitutionResult[seatPlanCreated]" has a null value in JSON.');
        assert(json[r'invites'] != null, 'Required key "OnboardInstitutionResult[invites]" has a null value in JSON.');
        return true;
      }());

      return OnboardInstitutionResult(
        institutionId: mapValueOfType<String>(json, r'institutionId')!,
        seatPlanCreated: mapValueOfType<bool>(json, r'seatPlanCreated')!,
        invites: InstitutionInviteSent.listFromJson(json[r'invites']),
      );
    }
    return null;
  }

  static List<OnboardInstitutionResult> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <OnboardInstitutionResult>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = OnboardInstitutionResult.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, OnboardInstitutionResult> mapFromJson(dynamic json) {
    final map = <String, OnboardInstitutionResult>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = OnboardInstitutionResult.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of OnboardInstitutionResult-objects as value to a dart map
  static Map<String, List<OnboardInstitutionResult>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<OnboardInstitutionResult>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = OnboardInstitutionResult.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'institutionId',
    'seatPlanCreated',
    'invites',
  };
}

