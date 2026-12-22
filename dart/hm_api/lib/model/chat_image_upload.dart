//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ChatImageUpload {
  /// Returns a new [ChatImageUpload] instance.
  ChatImageUpload({
    required this.imageId,
    required this.uploadUrl,
    required this.expiresAt,
    required this.maxBytes,
  });

  String imageId;

  String uploadUrl;

  DateTime expiresAt;

  int maxBytes;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ChatImageUpload &&
    other.imageId == imageId &&
    other.uploadUrl == uploadUrl &&
    other.expiresAt == expiresAt &&
    other.maxBytes == maxBytes;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (imageId.hashCode) +
    (uploadUrl.hashCode) +
    (expiresAt.hashCode) +
    (maxBytes.hashCode);

  @override
  String toString() => 'ChatImageUpload[imageId=$imageId, uploadUrl=$uploadUrl, expiresAt=$expiresAt, maxBytes=$maxBytes]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'imageId'] = this.imageId;
      json[r'uploadUrl'] = this.uploadUrl;
      json[r'expiresAt'] = this.expiresAt.toUtc().toIso8601String();
      json[r'maxBytes'] = this.maxBytes;
    return json;
  }

  /// Returns a new [ChatImageUpload] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ChatImageUpload? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ChatImageUpload[$key]" is missing from JSON.');
        });
        assert(json[r'imageId'] != null, 'Required key "ChatImageUpload[imageId]" has a null value in JSON.');
        assert(json[r'uploadUrl'] != null, 'Required key "ChatImageUpload[uploadUrl]" has a null value in JSON.');
        assert(json[r'expiresAt'] != null, 'Required key "ChatImageUpload[expiresAt]" has a null value in JSON.');
        assert(json[r'maxBytes'] != null, 'Required key "ChatImageUpload[maxBytes]" has a null value in JSON.');
        return true;
      }());

      return ChatImageUpload(
        imageId: mapValueOfType<String>(json, r'imageId')!,
        uploadUrl: mapValueOfType<String>(json, r'uploadUrl')!,
        expiresAt: mapDateTime(json, r'expiresAt', r'')!,
        maxBytes: mapValueOfType<int>(json, r'maxBytes')!,
      );
    }
    return null;
  }

  static List<ChatImageUpload> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChatImageUpload>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChatImageUpload.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ChatImageUpload> mapFromJson(dynamic json) {
    final map = <String, ChatImageUpload>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ChatImageUpload.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ChatImageUpload-objects as value to a dart map
  static Map<String, List<ChatImageUpload>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ChatImageUpload>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ChatImageUpload.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'imageId',
    'uploadUrl',
    'expiresAt',
    'maxBytes',
  };
}

