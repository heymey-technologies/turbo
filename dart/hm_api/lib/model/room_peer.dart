//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class RoomPeer {
  /// Returns a new [RoomPeer] instance.
  RoomPeer({
    required this.userId,
    required this.displayName,
    required this.isOwner,
    required this.isMe,
    required this.joinedAt,
  });

  String userId;

  String displayName;

  bool isOwner;

  bool isMe;

  DateTime joinedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RoomPeer &&
    other.userId == userId &&
    other.displayName == displayName &&
    other.isOwner == isOwner &&
    other.isMe == isMe &&
    other.joinedAt == joinedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (userId.hashCode) +
    (displayName.hashCode) +
    (isOwner.hashCode) +
    (isMe.hashCode) +
    (joinedAt.hashCode);

  @override
  String toString() => 'RoomPeer[userId=$userId, displayName=$displayName, isOwner=$isOwner, isMe=$isMe, joinedAt=$joinedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'userId'] = this.userId;
      json[r'displayName'] = this.displayName;
      json[r'isOwner'] = this.isOwner;
      json[r'isMe'] = this.isMe;
      json[r'joinedAt'] = this.joinedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [RoomPeer] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RoomPeer? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "RoomPeer[$key]" is missing from JSON.');
        });
        assert(json[r'userId'] != null, 'Required key "RoomPeer[userId]" has a null value in JSON.');
        assert(json[r'displayName'] != null, 'Required key "RoomPeer[displayName]" has a null value in JSON.');
        assert(json[r'isOwner'] != null, 'Required key "RoomPeer[isOwner]" has a null value in JSON.');
        assert(json[r'isMe'] != null, 'Required key "RoomPeer[isMe]" has a null value in JSON.');
        assert(json[r'joinedAt'] != null, 'Required key "RoomPeer[joinedAt]" has a null value in JSON.');
        return true;
      }());

      return RoomPeer(
        userId: mapValueOfType<String>(json, r'userId')!,
        displayName: mapValueOfType<String>(json, r'displayName')!,
        isOwner: mapValueOfType<bool>(json, r'isOwner')!,
        isMe: mapValueOfType<bool>(json, r'isMe')!,
        joinedAt: mapDateTime(json, r'joinedAt', r'')!,
      );
    }
    return null;
  }

  static List<RoomPeer> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RoomPeer>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RoomPeer.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RoomPeer> mapFromJson(dynamic json) {
    final map = <String, RoomPeer>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RoomPeer.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RoomPeer-objects as value to a dart map
  static Map<String, List<RoomPeer>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RoomPeer>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RoomPeer.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'userId',
    'displayName',
    'isOwner',
    'isMe',
    'joinedAt',
  };
}

