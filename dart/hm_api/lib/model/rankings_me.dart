//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class RankingsMe {
  /// Returns a new [RankingsMe] instance.
  RankingsMe({
    required this.rank,
    required this.displayName,
    required this.avatarId,
    this.avatarKey,
    required this.value,
    required this.isMe,
  });

  int rank;

  String displayName;

  int avatarId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? avatarKey;

  int value;

  bool isMe;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RankingsMe &&
    other.rank == rank &&
    other.displayName == displayName &&
    other.avatarId == avatarId &&
    other.avatarKey == avatarKey &&
    other.value == value &&
    other.isMe == isMe;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (rank.hashCode) +
    (displayName.hashCode) +
    (avatarId.hashCode) +
    (avatarKey == null ? 0 : avatarKey!.hashCode) +
    (value.hashCode) +
    (isMe.hashCode);

  @override
  String toString() => 'RankingsMe[rank=$rank, displayName=$displayName, avatarId=$avatarId, avatarKey=$avatarKey, value=$value, isMe=$isMe]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'rank'] = this.rank;
      json[r'displayName'] = this.displayName;
      json[r'avatarId'] = this.avatarId;
    if (this.avatarKey != null) {
      json[r'avatarKey'] = this.avatarKey;
    } else {
      json[r'avatarKey'] = null;
    }
      json[r'value'] = this.value;
      json[r'isMe'] = this.isMe;
    return json;
  }

  /// Returns a new [RankingsMe] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RankingsMe? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "RankingsMe[$key]" is missing from JSON.');
        });
        assert(json[r'rank'] != null, 'Required key "RankingsMe[rank]" has a null value in JSON.');
        assert(json[r'displayName'] != null, 'Required key "RankingsMe[displayName]" has a null value in JSON.');
        assert(json[r'avatarId'] != null, 'Required key "RankingsMe[avatarId]" has a null value in JSON.');
        assert(json[r'value'] != null, 'Required key "RankingsMe[value]" has a null value in JSON.');
        assert(json[r'isMe'] != null, 'Required key "RankingsMe[isMe]" has a null value in JSON.');
        return true;
      }());

      return RankingsMe(
        rank: mapValueOfType<int>(json, r'rank')!,
        displayName: mapValueOfType<String>(json, r'displayName')!,
        avatarId: mapValueOfType<int>(json, r'avatarId')!,
        avatarKey: mapValueOfType<String>(json, r'avatarKey'),
        value: mapValueOfType<int>(json, r'value')!,
        isMe: mapValueOfType<bool>(json, r'isMe')!,
      );
    }
    return null;
  }

  static List<RankingsMe> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RankingsMe>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RankingsMe.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RankingsMe> mapFromJson(dynamic json) {
    final map = <String, RankingsMe>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RankingsMe.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RankingsMe-objects as value to a dart map
  static Map<String, List<RankingsMe>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RankingsMe>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RankingsMe.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'rank',
    'displayName',
    'avatarId',
    'value',
    'isMe',
  };
}

