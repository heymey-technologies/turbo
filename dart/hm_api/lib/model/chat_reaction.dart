//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ChatReaction {
  /// Returns a new [ChatReaction] instance.
  ChatReaction({
    required this.emoji,
    required this.count,
    required this.mine,
  });

  String emoji;

  int count;

  bool mine;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ChatReaction &&
    other.emoji == emoji &&
    other.count == count &&
    other.mine == mine;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (emoji.hashCode) +
    (count.hashCode) +
    (mine.hashCode);

  @override
  String toString() => 'ChatReaction[emoji=$emoji, count=$count, mine=$mine]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'emoji'] = this.emoji;
      json[r'count'] = this.count;
      json[r'mine'] = this.mine;
    return json;
  }

  /// Returns a new [ChatReaction] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ChatReaction? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ChatReaction[$key]" is missing from JSON.');
        });
        assert(json[r'emoji'] != null, 'Required key "ChatReaction[emoji]" has a null value in JSON.');
        assert(json[r'count'] != null, 'Required key "ChatReaction[count]" has a null value in JSON.');
        assert(json[r'mine'] != null, 'Required key "ChatReaction[mine]" has a null value in JSON.');
        return true;
      }());

      return ChatReaction(
        emoji: mapValueOfType<String>(json, r'emoji')!,
        count: mapValueOfType<int>(json, r'count')!,
        mine: mapValueOfType<bool>(json, r'mine')!,
      );
    }
    return null;
  }

  static List<ChatReaction> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChatReaction>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChatReaction.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ChatReaction> mapFromJson(dynamic json) {
    final map = <String, ChatReaction>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ChatReaction.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ChatReaction-objects as value to a dart map
  static Map<String, List<ChatReaction>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ChatReaction>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ChatReaction.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'emoji',
    'count',
    'mine',
  };
}

