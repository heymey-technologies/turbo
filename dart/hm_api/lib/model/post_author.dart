//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PostAuthor {
  /// Returns a new [PostAuthor] instance.
  PostAuthor({
    required this.id,
    required this.displayName,
    required this.avatarId,
    this.avatarKey,
  });

  String id;

  String displayName;

  int? avatarId;

  String? avatarKey;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PostAuthor &&
    other.id == id &&
    other.displayName == displayName &&
    other.avatarId == avatarId &&
    other.avatarKey == avatarKey;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (displayName.hashCode) +
    (avatarId == null ? 0 : avatarId!.hashCode) +
    (avatarKey == null ? 0 : avatarKey!.hashCode);

  @override
  String toString() => 'PostAuthor[id=$id, displayName=$displayName, avatarId=$avatarId, avatarKey=$avatarKey]';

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
    return json;
  }

  /// Returns a new [PostAuthor] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PostAuthor? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PostAuthor[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "PostAuthor[id]" has a null value in JSON.');
        assert(json[r'displayName'] != null, 'Required key "PostAuthor[displayName]" has a null value in JSON.');
        return true;
      }());

      return PostAuthor(
        id: mapValueOfType<String>(json, r'id')!,
        displayName: mapValueOfType<String>(json, r'displayName')!,
        avatarId: mapValueOfType<int>(json, r'avatarId'),
        avatarKey: mapValueOfType<String>(json, r'avatarKey'),
      );
    }
    return null;
  }

  static List<PostAuthor> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PostAuthor>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PostAuthor.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PostAuthor> mapFromJson(dynamic json) {
    final map = <String, PostAuthor>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PostAuthor.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PostAuthor-objects as value to a dart map
  static Map<String, List<PostAuthor>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PostAuthor>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PostAuthor.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'displayName',
    'avatarId',
  };
}

