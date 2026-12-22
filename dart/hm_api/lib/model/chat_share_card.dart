//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ChatShareCard {
  /// Returns a new [ChatShareCard] instance.
  ChatShareCard({
    required this.objectType,
    required this.objectId,
    required this.title,
    required this.subtitle,
  });

  String objectType;

  String objectId;

  String title;

  String? subtitle;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ChatShareCard &&
    other.objectType == objectType &&
    other.objectId == objectId &&
    other.title == title &&
    other.subtitle == subtitle;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (objectType.hashCode) +
    (objectId.hashCode) +
    (title.hashCode) +
    (subtitle == null ? 0 : subtitle!.hashCode);

  @override
  String toString() => 'ChatShareCard[objectType=$objectType, objectId=$objectId, title=$title, subtitle=$subtitle]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'objectType'] = this.objectType;
      json[r'objectId'] = this.objectId;
      json[r'title'] = this.title;
    if (this.subtitle != null) {
      json[r'subtitle'] = this.subtitle;
    } else {
      json[r'subtitle'] = null;
    }
    return json;
  }

  /// Returns a new [ChatShareCard] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ChatShareCard? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ChatShareCard[$key]" is missing from JSON.');
        });
        assert(json[r'objectType'] != null, 'Required key "ChatShareCard[objectType]" has a null value in JSON.');
        assert(json[r'objectId'] != null, 'Required key "ChatShareCard[objectId]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "ChatShareCard[title]" has a null value in JSON.');
        return true;
      }());

      return ChatShareCard(
        objectType: mapValueOfType<String>(json, r'objectType')!,
        objectId: mapValueOfType<String>(json, r'objectId')!,
        title: mapValueOfType<String>(json, r'title')!,
        subtitle: mapValueOfType<String>(json, r'subtitle'),
      );
    }
    return null;
  }

  static List<ChatShareCard> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChatShareCard>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChatShareCard.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ChatShareCard> mapFromJson(dynamic json) {
    final map = <String, ChatShareCard>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ChatShareCard.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ChatShareCard-objects as value to a dart map
  static Map<String, List<ChatShareCard>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ChatShareCard>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ChatShareCard.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'objectType',
    'objectId',
    'title',
    'subtitle',
  };
}

