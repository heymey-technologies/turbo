//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SearchPerson {
  /// Returns a new [SearchPerson] instance.
  SearchPerson({
    required this.id,
    required this.displayName,
    required this.avatarId,
    this.avatarKey,
    required this.followState,
  });

  String id;

  String displayName;

  int? avatarId;

  String? avatarKey;

  FollowState followState;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SearchPerson &&
    other.id == id &&
    other.displayName == displayName &&
    other.avatarId == avatarId &&
    other.avatarKey == avatarKey &&
    other.followState == followState;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (displayName.hashCode) +
    (avatarId == null ? 0 : avatarId!.hashCode) +
    (avatarKey == null ? 0 : avatarKey!.hashCode) +
    (followState.hashCode);

  @override
  String toString() => 'SearchPerson[id=$id, displayName=$displayName, avatarId=$avatarId, avatarKey=$avatarKey, followState=$followState]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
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
      json[r'followState'] = this.followState;
    return json;
  }

  /// Returns a new [SearchPerson] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SearchPerson? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SearchPerson[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "SearchPerson[id]" has a null value in JSON.');
        assert(json[r'displayName'] != null, 'Required key "SearchPerson[displayName]" has a null value in JSON.');
        assert(json[r'followState'] != null, 'Required key "SearchPerson[followState]" has a null value in JSON.');
        return true;
      }());

      return SearchPerson(
        id: mapValueOfType<String>(json, r'id')!,
        displayName: mapValueOfType<String>(json, r'displayName')!,
        avatarId: mapValueOfType<int>(json, r'avatarId'),
        avatarKey: mapValueOfType<String>(json, r'avatarKey'),
        followState: FollowState.fromJson(json[r'followState'])!,
      );
    }
    return null;
  }

  static List<SearchPerson> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SearchPerson>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SearchPerson.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SearchPerson> mapFromJson(dynamic json) {
    final map = <String, SearchPerson>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SearchPerson.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SearchPerson-objects as value to a dart map
  static Map<String, List<SearchPerson>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SearchPerson>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SearchPerson.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'displayName',
    'avatarId',
    'followState',
  };
}

