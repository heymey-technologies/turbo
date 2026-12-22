//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ChatInboxItemsInner {
  /// Returns a new [ChatInboxItemsInner] instance.
  ChatInboxItemsInner({
    required this.squadId,
    required this.name,
    required this.examCode,
    required this.unread,
    required this.iconKey,
    required this.muted,
    required this.last,
  });

  String squadId;

  String name;

  String examCode;

  int unread;

  String iconKey;

  bool muted;

  ChatInboxItemsInnerLast? last;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ChatInboxItemsInner &&
    other.squadId == squadId &&
    other.name == name &&
    other.examCode == examCode &&
    other.unread == unread &&
    other.iconKey == iconKey &&
    other.muted == muted &&
    other.last == last;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (squadId.hashCode) +
    (name.hashCode) +
    (examCode.hashCode) +
    (unread.hashCode) +
    (iconKey.hashCode) +
    (muted.hashCode) +
    (last.hashCode);

  @override
  String toString() => 'ChatInboxItemsInner[squadId=$squadId, name=$name, examCode=$examCode, unread=$unread, iconKey=$iconKey, muted=$muted, last=$last]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'squadId'] = this.squadId;
      json[r'name'] = this.name;
      json[r'examCode'] = this.examCode;
      json[r'unread'] = this.unread;
      json[r'iconKey'] = this.iconKey;
      json[r'muted'] = this.muted;
      json[r'last'] = this.last;
    return json;
  }

  /// Returns a new [ChatInboxItemsInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ChatInboxItemsInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ChatInboxItemsInner[$key]" is missing from JSON.');
        });
        assert(json[r'squadId'] != null, 'Required key "ChatInboxItemsInner[squadId]" has a null value in JSON.');
        assert(json[r'name'] != null, 'Required key "ChatInboxItemsInner[name]" has a null value in JSON.');
        assert(json[r'examCode'] != null, 'Required key "ChatInboxItemsInner[examCode]" has a null value in JSON.');
        assert(json[r'unread'] != null, 'Required key "ChatInboxItemsInner[unread]" has a null value in JSON.');
        assert(json[r'iconKey'] != null, 'Required key "ChatInboxItemsInner[iconKey]" has a null value in JSON.');
        assert(json[r'muted'] != null, 'Required key "ChatInboxItemsInner[muted]" has a null value in JSON.');
        return true;
      }());

      return ChatInboxItemsInner(
        squadId: mapValueOfType<String>(json, r'squadId')!,
        name: mapValueOfType<String>(json, r'name')!,
        examCode: mapValueOfType<String>(json, r'examCode')!,
        unread: mapValueOfType<int>(json, r'unread')!,
        iconKey: mapValueOfType<String>(json, r'iconKey')!,
        muted: mapValueOfType<bool>(json, r'muted')!,
        last: ChatInboxItemsInnerLast.fromJson(json[r'last']),
      );
    }
    return null;
  }

  static List<ChatInboxItemsInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChatInboxItemsInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChatInboxItemsInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ChatInboxItemsInner> mapFromJson(dynamic json) {
    final map = <String, ChatInboxItemsInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ChatInboxItemsInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ChatInboxItemsInner-objects as value to a dart map
  static Map<String, List<ChatInboxItemsInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ChatInboxItemsInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ChatInboxItemsInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'squadId',
    'name',
    'examCode',
    'unread',
    'iconKey',
    'muted',
    'last',
  };
}

