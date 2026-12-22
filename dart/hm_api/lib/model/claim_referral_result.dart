//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ClaimReferralResult {
  /// Returns a new [ClaimReferralResult] instance.
  ClaimReferralResult({
    required this.claimed,
    required this.status,
  });

  bool claimed;

  InviteStatus status;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ClaimReferralResult &&
    other.claimed == claimed &&
    other.status == status;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (claimed.hashCode) +
    (status.hashCode);

  @override
  String toString() => 'ClaimReferralResult[claimed=$claimed, status=$status]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'claimed'] = this.claimed;
      json[r'status'] = this.status;
    return json;
  }

  /// Returns a new [ClaimReferralResult] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ClaimReferralResult? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ClaimReferralResult[$key]" is missing from JSON.');
        });
        assert(json[r'claimed'] != null, 'Required key "ClaimReferralResult[claimed]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "ClaimReferralResult[status]" has a null value in JSON.');
        return true;
      }());

      return ClaimReferralResult(
        claimed: mapValueOfType<bool>(json, r'claimed')!,
        status: InviteStatus.fromJson(json[r'status'])!,
      );
    }
    return null;
  }

  static List<ClaimReferralResult> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ClaimReferralResult>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ClaimReferralResult.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ClaimReferralResult> mapFromJson(dynamic json) {
    final map = <String, ClaimReferralResult>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ClaimReferralResult.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ClaimReferralResult-objects as value to a dart map
  static Map<String, List<ClaimReferralResult>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ClaimReferralResult>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ClaimReferralResult.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'claimed',
    'status',
  };
}

