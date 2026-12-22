//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ChatReactBody {
  /// Returns a new [ChatReactBody] instance.
  ChatReactBody({
    required this.emoji,
  });

  String? emoji;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ChatReactBody &&
    other.emoji == emoji;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (emoji == null ? 0 : emoji!.hashCode);

  @override
  String toString() => 'ChatReactBody[emoji=$emoji]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.emoji != null) {
      json[r'emoji'] = this.emoji;
    } else {
      json[r'emoji'] = null;
    }
    return json;
  }

  /// Returns a new [ChatReactBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ChatReactBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ChatReactBody[$key]" is missing from JSON.');
        });
        return true;
      }());

      return ChatReactBody(
        emoji: mapValueOfType<String>(json, r'emoji'),
      );
    }
    return null;
  }

  static List<ChatReactBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChatReactBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChatReactBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ChatReactBody> mapFromJson(dynamic json) {
    final map = <String, ChatReactBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ChatReactBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ChatReactBody-objects as value to a dart map
  static Map<String, List<ChatReactBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ChatReactBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ChatReactBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'emoji',
  };
}

