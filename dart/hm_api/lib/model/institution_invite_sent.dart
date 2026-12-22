//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class InstitutionInviteSent {
  /// Returns a new [InstitutionInviteSent] instance.
  InstitutionInviteSent({
    required this.invite,
    required this.delivered,
  });

  InstitutionInvite invite;

  bool delivered;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InstitutionInviteSent &&
    other.invite == invite &&
    other.delivered == delivered;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (invite.hashCode) +
    (delivered.hashCode);

  @override
  String toString() => 'InstitutionInviteSent[invite=$invite, delivered=$delivered]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'invite'] = this.invite;
      json[r'delivered'] = this.delivered;
    return json;
  }

  /// Returns a new [InstitutionInviteSent] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InstitutionInviteSent? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "InstitutionInviteSent[$key]" is missing from JSON.');
        });
        assert(json[r'invite'] != null, 'Required key "InstitutionInviteSent[invite]" has a null value in JSON.');
        assert(json[r'delivered'] != null, 'Required key "InstitutionInviteSent[delivered]" has a null value in JSON.');
        return true;
      }());

      return InstitutionInviteSent(
        invite: InstitutionInvite.fromJson(json[r'invite'])!,
        delivered: mapValueOfType<bool>(json, r'delivered')!,
      );
    }
    return null;
  }

  static List<InstitutionInviteSent> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InstitutionInviteSent>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InstitutionInviteSent.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InstitutionInviteSent> mapFromJson(dynamic json) {
    final map = <String, InstitutionInviteSent>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InstitutionInviteSent.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InstitutionInviteSent-objects as value to a dart map
  static Map<String, List<InstitutionInviteSent>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InstitutionInviteSent>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InstitutionInviteSent.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'invite',
    'delivered',
  };
}

