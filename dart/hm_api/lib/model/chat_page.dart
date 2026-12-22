//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ChatPage {
  /// Returns a new [ChatPage] instance.
  ChatPage({
    this.items = const [],
    required this.pinned,
  });

  List<ChatMessageView> items;

  ChatPagePinned? pinned;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ChatPage &&
    _deepEquality.equals(other.items, items) &&
    other.pinned == pinned;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (items.hashCode) +
    (pinned.hashCode);

  @override
  String toString() => 'ChatPage[items=$items, pinned=$pinned]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'items'] = this.items;
      json[r'pinned'] = this.pinned;
    return json;
  }

  /// Returns a new [ChatPage] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ChatPage? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ChatPage[$key]" is missing from JSON.');
        });
        assert(json[r'items'] != null, 'Required key "ChatPage[items]" has a null value in JSON.');
        return true;
      }());

      return ChatPage(
        items: ChatMessageView.listFromJson(json[r'items']),
        pinned: ChatPagePinned.fromJson(json[r'pinned']),
      );
    }
    return null;
  }

  static List<ChatPage> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChatPage>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChatPage.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ChatPage> mapFromJson(dynamic json) {
    final map = <String, ChatPage>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ChatPage.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ChatPage-objects as value to a dart map
  static Map<String, List<ChatPage>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ChatPage>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ChatPage.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'items',
    'pinned',
  };
}

