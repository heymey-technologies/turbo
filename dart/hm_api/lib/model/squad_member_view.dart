//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SquadMemberView {
  /// Returns a new [SquadMemberView] instance.
  SquadMemberView({
    required this.userId,
    required this.displayName,
    required this.role,
    required this.isMe,
    required this.studyingNow,
    required this.studyingSubject,
    required this.weekFocusMinutes,
    required this.showStudying,
    required this.online,
    required this.lastSeenAt,
  });

  String userId;

  String displayName;

  String role;

  bool isMe;

  bool studyingNow;

  String? studyingSubject;

  int? weekFocusMinutes;

  bool showStudying;

  bool online;

  DateTime? lastSeenAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SquadMemberView &&
    other.userId == userId &&
    other.displayName == displayName &&
    other.role == role &&
    other.isMe == isMe &&
    other.studyingNow == studyingNow &&
    other.studyingSubject == studyingSubject &&
    other.weekFocusMinutes == weekFocusMinutes &&
    other.showStudying == showStudying &&
    other.online == online &&
    other.lastSeenAt == lastSeenAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (userId.hashCode) +
    (displayName.hashCode) +
    (role.hashCode) +
    (isMe.hashCode) +
    (studyingNow.hashCode) +
    (studyingSubject == null ? 0 : studyingSubject!.hashCode) +
    (weekFocusMinutes == null ? 0 : weekFocusMinutes!.hashCode) +
    (showStudying.hashCode) +
    (online.hashCode) +
    (lastSeenAt == null ? 0 : lastSeenAt!.hashCode);

  @override
  String toString() => 'SquadMemberView[userId=$userId, displayName=$displayName, role=$role, isMe=$isMe, studyingNow=$studyingNow, studyingSubject=$studyingSubject, weekFocusMinutes=$weekFocusMinutes, showStudying=$showStudying, online=$online, lastSeenAt=$lastSeenAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'userId'] = this.userId;
      json[r'displayName'] = this.displayName;
      json[r'role'] = this.role;
      json[r'isMe'] = this.isMe;
      json[r'studyingNow'] = this.studyingNow;
    if (this.studyingSubject != null) {
      json[r'studyingSubject'] = this.studyingSubject;
    } else {
      json[r'studyingSubject'] = null;
    }
    if (this.weekFocusMinutes != null) {
      json[r'weekFocusMinutes'] = this.weekFocusMinutes;
    } else {
      json[r'weekFocusMinutes'] = null;
    }
      json[r'showStudying'] = this.showStudying;
      json[r'online'] = this.online;
    if (this.lastSeenAt != null) {
      json[r'lastSeenAt'] = this.lastSeenAt!.toUtc().toIso8601String();
    } else {
      json[r'lastSeenAt'] = null;
    }
    return json;
  }

  /// Returns a new [SquadMemberView] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SquadMemberView? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SquadMemberView[$key]" is missing from JSON.');
        });
        assert(json[r'userId'] != null, 'Required key "SquadMemberView[userId]" has a null value in JSON.');
        assert(json[r'displayName'] != null, 'Required key "SquadMemberView[displayName]" has a null value in JSON.');
        assert(json[r'role'] != null, 'Required key "SquadMemberView[role]" has a null value in JSON.');
        assert(json[r'isMe'] != null, 'Required key "SquadMemberView[isMe]" has a null value in JSON.');
        assert(json[r'studyingNow'] != null, 'Required key "SquadMemberView[studyingNow]" has a null value in JSON.');
        assert(json[r'showStudying'] != null, 'Required key "SquadMemberView[showStudying]" has a null value in JSON.');
        assert(json[r'online'] != null, 'Required key "SquadMemberView[online]" has a null value in JSON.');
        return true;
      }());

      return SquadMemberView(
        userId: mapValueOfType<String>(json, r'userId')!,
        displayName: mapValueOfType<String>(json, r'displayName')!,
        role: mapValueOfType<String>(json, r'role')!,
        isMe: mapValueOfType<bool>(json, r'isMe')!,
        studyingNow: mapValueOfType<bool>(json, r'studyingNow')!,
        studyingSubject: mapValueOfType<String>(json, r'studyingSubject'),
        weekFocusMinutes: mapValueOfType<int>(json, r'weekFocusMinutes'),
        showStudying: mapValueOfType<bool>(json, r'showStudying')!,
        online: mapValueOfType<bool>(json, r'online')!,
        lastSeenAt: mapDateTime(json, r'lastSeenAt', r''),
      );
    }
    return null;
  }

  static List<SquadMemberView> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SquadMemberView>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SquadMemberView.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SquadMemberView> mapFromJson(dynamic json) {
    final map = <String, SquadMemberView>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SquadMemberView.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SquadMemberView-objects as value to a dart map
  static Map<String, List<SquadMemberView>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SquadMemberView>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SquadMemberView.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'userId',
    'displayName',
    'role',
    'isMe',
    'studyingNow',
    'studyingSubject',
    'weekFocusMinutes',
    'showStudying',
    'online',
    'lastSeenAt',
  };
}

