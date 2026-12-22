//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SquadDetail {
  /// Returns a new [SquadDetail] instance.
  SquadDetail({
    required this.squad,
    this.members = const [],
    required this.myShowStudying,
    required this.muted,
    required this.isAdmin,
  });

  Squad squad;

  List<SquadMemberView> members;

  bool myShowStudying;

  bool muted;

  bool isAdmin;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SquadDetail &&
    other.squad == squad &&
    _deepEquality.equals(other.members, members) &&
    other.myShowStudying == myShowStudying &&
    other.muted == muted &&
    other.isAdmin == isAdmin;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (squad.hashCode) +
    (members.hashCode) +
    (myShowStudying.hashCode) +
    (muted.hashCode) +
    (isAdmin.hashCode);

  @override
  String toString() => 'SquadDetail[squad=$squad, members=$members, myShowStudying=$myShowStudying, muted=$muted, isAdmin=$isAdmin]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'squad'] = this.squad;
      json[r'members'] = this.members;
      json[r'myShowStudying'] = this.myShowStudying;
      json[r'muted'] = this.muted;
      json[r'isAdmin'] = this.isAdmin;
    return json;
  }

  /// Returns a new [SquadDetail] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SquadDetail? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SquadDetail[$key]" is missing from JSON.');
        });
        assert(json[r'squad'] != null, 'Required key "SquadDetail[squad]" has a null value in JSON.');
        assert(json[r'members'] != null, 'Required key "SquadDetail[members]" has a null value in JSON.');
        assert(json[r'myShowStudying'] != null, 'Required key "SquadDetail[myShowStudying]" has a null value in JSON.');
        assert(json[r'muted'] != null, 'Required key "SquadDetail[muted]" has a null value in JSON.');
        assert(json[r'isAdmin'] != null, 'Required key "SquadDetail[isAdmin]" has a null value in JSON.');
        return true;
      }());

      return SquadDetail(
        squad: Squad.fromJson(json[r'squad'])!,
        members: SquadMemberView.listFromJson(json[r'members']),
        myShowStudying: mapValueOfType<bool>(json, r'myShowStudying')!,
        muted: mapValueOfType<bool>(json, r'muted')!,
        isAdmin: mapValueOfType<bool>(json, r'isAdmin')!,
      );
    }
    return null;
  }

  static List<SquadDetail> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SquadDetail>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SquadDetail.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SquadDetail> mapFromJson(dynamic json) {
    final map = <String, SquadDetail>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SquadDetail.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SquadDetail-objects as value to a dart map
  static Map<String, List<SquadDetail>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SquadDetail>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SquadDetail.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'squad',
    'members',
    'myShowStudying',
    'muted',
    'isAdmin',
  };
}

