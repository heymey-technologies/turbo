//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ChatInbox {
  /// Returns a new [ChatInbox] instance.
  ChatInbox({
    this.items = const [],
    required this.totalUnread,
  });

  List<ChatInboxItemsInner> items;

  int totalUnread;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ChatInbox &&
    _deepEquality.equals(other.items, items) &&
    other.totalUnread == totalUnread;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (items.hashCode) +
    (totalUnread.hashCode);

  @override
  String toString() => 'ChatInbox[items=$items, totalUnread=$totalUnread]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'items'] = this.items;
      json[r'totalUnread'] = this.totalUnread;
    return json;
  }

  /// Returns a new [ChatInbox] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ChatInbox? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ChatInbox[$key]" is missing from JSON.');
        });
        assert(json[r'items'] != null, 'Required key "ChatInbox[items]" has a null value in JSON.');
        assert(json[r'totalUnread'] != null, 'Required key "ChatInbox[totalUnread]" has a null value in JSON.');
        return true;
      }());

      return ChatInbox(
        items: ChatInboxItemsInner.listFromJson(json[r'items']),
        totalUnread: mapValueOfType<int>(json, r'totalUnread')!,
      );
    }
    return null;
  }

  static List<ChatInbox> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChatInbox>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChatInbox.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ChatInbox> mapFromJson(dynamic json) {
    final map = <String, ChatInbox>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ChatInbox.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ChatInbox-objects as value to a dart map
  static Map<String, List<ChatInbox>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ChatInbox>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ChatInbox.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'items',
    'totalUnread',
  };
}

