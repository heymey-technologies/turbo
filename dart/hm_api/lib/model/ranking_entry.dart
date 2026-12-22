//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class RankingEntry {
  /// Returns a new [RankingEntry] instance.
  RankingEntry({
    required this.rank,
    required this.displayName,
    required this.avatarId,
    this.avatarKey,
    required this.value,
    required this.isMe,
  });

  int rank;

  String displayName;

  int? avatarId;

  String? avatarKey;

  int value;

  bool isMe;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RankingEntry &&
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
    (avatarId == null ? 0 : avatarId!.hashCode) +
    (avatarKey == null ? 0 : avatarKey!.hashCode) +
    (value.hashCode) +
    (isMe.hashCode);

  @override
  String toString() => 'RankingEntry[rank=$rank, displayName=$displayName, avatarId=$avatarId, avatarKey=$avatarKey, value=$value, isMe=$isMe]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'rank'] = this.rank;
      json[r'displayName'] = this.displayName;
    if (this.avatarId != null) {
      json[r'avatarId'] = this.avatarId;
    } else {
      json[r'avatarId'] = null;
    }
    if (this.avatarKey != null) {
      json[r'avatarKey'] = this.avatarKey;
    } else {
      json[r'avatarKey'] = null;
    }
      json[r'value'] = this.value;
      json[r'isMe'] = this.isMe;
    return json;
  }

  /// Returns a new [RankingEntry] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RankingEntry? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "RankingEntry[$key]" is missing from JSON.');
        });
        assert(json[r'rank'] != null, 'Required key "RankingEntry[rank]" has a null value in JSON.');
        assert(json[r'displayName'] != null, 'Required key "RankingEntry[displayName]" has a null value in JSON.');
        assert(json[r'value'] != null, 'Required key "RankingEntry[value]" has a null value in JSON.');
        assert(json[r'isMe'] != null, 'Required key "RankingEntry[isMe]" has a null value in JSON.');
        return true;
      }());

      return RankingEntry(
        rank: mapValueOfType<int>(json, r'rank')!,
        displayName: mapValueOfType<String>(json, r'displayName')!,
        avatarId: mapValueOfType<int>(json, r'avatarId'),
        avatarKey: mapValueOfType<String>(json, r'avatarKey'),
        value: mapValueOfType<int>(json, r'value')!,
        isMe: mapValueOfType<bool>(json, r'isMe')!,
      );
    }
    return null;
  }

  static List<RankingEntry> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RankingEntry>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RankingEntry.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RankingEntry> mapFromJson(dynamic json) {
    final map = <String, RankingEntry>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RankingEntry.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RankingEntry-objects as value to a dart map
  static Map<String, List<RankingEntry>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RankingEntry>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RankingEntry.listFromJson(entry.value, growable: growable,);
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

