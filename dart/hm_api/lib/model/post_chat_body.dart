//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PostChatBody {
  /// Returns a new [PostChatBody] instance.
  PostChatBody({
    this.body = '',
    this.replyToId,
    this.imageId,
  });

  String body;

  String? replyToId;

  String? imageId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PostChatBody &&
    other.body == body &&
    other.replyToId == replyToId &&
    other.imageId == imageId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (body.hashCode) +
    (replyToId == null ? 0 : replyToId!.hashCode) +
    (imageId == null ? 0 : imageId!.hashCode);

  @override
  String toString() => 'PostChatBody[body=$body, replyToId=$replyToId, imageId=$imageId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'body'] = this.body;
    if (this.replyToId != null) {
      json[r'replyToId'] = this.replyToId;
    } else {
      json[r'replyToId'] = null;
    }
    if (this.imageId != null) {
      json[r'imageId'] = this.imageId;
    } else {
      json[r'imageId'] = null;
    }
    return json;
  }

  /// Returns a new [PostChatBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PostChatBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PostChatBody[$key]" is missing from JSON.');
        });
        return true;
      }());

      return PostChatBody(
        body: mapValueOfType<String>(json, r'body') ?? '',
        replyToId: mapValueOfType<String>(json, r'replyToId'),
        imageId: mapValueOfType<String>(json, r'imageId'),
      );
    }
    return null;
  }

  static List<PostChatBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PostChatBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PostChatBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PostChatBody> mapFromJson(dynamic json) {
    final map = <String, PostChatBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PostChatBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PostChatBody-objects as value to a dart map
  static Map<String, List<PostChatBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PostChatBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PostChatBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

