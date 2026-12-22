//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CommentLikeState {
  /// Returns a new [CommentLikeState] instance.
  CommentLikeState({
    required this.likeCount,
    required this.likedByMe,
  });

  /// Minimum value: 0
  int likeCount;

  bool likedByMe;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CommentLikeState &&
    other.likeCount == likeCount &&
    other.likedByMe == likedByMe;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (likeCount.hashCode) +
    (likedByMe.hashCode);

  @override
  String toString() => 'CommentLikeState[likeCount=$likeCount, likedByMe=$likedByMe]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'likeCount'] = this.likeCount;
      json[r'likedByMe'] = this.likedByMe;
    return json;
  }

  /// Returns a new [CommentLikeState] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CommentLikeState? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "CommentLikeState[$key]" is missing from JSON.');
        });
        assert(json[r'likeCount'] != null, 'Required key "CommentLikeState[likeCount]" has a null value in JSON.');
        assert(json[r'likedByMe'] != null, 'Required key "CommentLikeState[likedByMe]" has a null value in JSON.');
        return true;
      }());

      return CommentLikeState(
        likeCount: mapValueOfType<int>(json, r'likeCount')!,
        likedByMe: mapValueOfType<bool>(json, r'likedByMe')!,
      );
    }
    return null;
  }

  static List<CommentLikeState> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CommentLikeState>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CommentLikeState.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CommentLikeState> mapFromJson(dynamic json) {
    final map = <String, CommentLikeState>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CommentLikeState.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CommentLikeState-objects as value to a dart map
  static Map<String, List<CommentLikeState>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CommentLikeState>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CommentLikeState.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'likeCount',
    'likedByMe',
  };
}

