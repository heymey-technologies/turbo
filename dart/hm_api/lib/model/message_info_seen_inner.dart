//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class MessageInfoSeenInner {
  /// Returns a new [MessageInfoSeenInner] instance.
  MessageInfoSeenInner({
    required this.userId,
    required this.displayName,
    required this.delivered,
    required this.seen,
  });

  String userId;

  String displayName;

  bool delivered;

  bool seen;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MessageInfoSeenInner &&
    other.userId == userId &&
    other.displayName == displayName &&
    other.delivered == delivered &&
    other.seen == seen;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (userId.hashCode) +
    (displayName.hashCode) +
    (delivered.hashCode) +
    (seen.hashCode);

  @override
  String toString() => 'MessageInfoSeenInner[userId=$userId, displayName=$displayName, delivered=$delivered, seen=$seen]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'userId'] = this.userId;
      json[r'displayName'] = this.displayName;
      json[r'delivered'] = this.delivered;
      json[r'seen'] = this.seen;
    return json;
  }

  /// Returns a new [MessageInfoSeenInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MessageInfoSeenInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "MessageInfoSeenInner[$key]" is missing from JSON.');
        });
        assert(json[r'userId'] != null, 'Required key "MessageInfoSeenInner[userId]" has a null value in JSON.');
        assert(json[r'displayName'] != null, 'Required key "MessageInfoSeenInner[displayName]" has a null value in JSON.');
        assert(json[r'delivered'] != null, 'Required key "MessageInfoSeenInner[delivered]" has a null value in JSON.');
        assert(json[r'seen'] != null, 'Required key "MessageInfoSeenInner[seen]" has a null value in JSON.');
        return true;
      }());

      return MessageInfoSeenInner(
        userId: mapValueOfType<String>(json, r'userId')!,
        displayName: mapValueOfType<String>(json, r'displayName')!,
        delivered: mapValueOfType<bool>(json, r'delivered')!,
        seen: mapValueOfType<bool>(json, r'seen')!,
      );
    }
    return null;
  }

  static List<MessageInfoSeenInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MessageInfoSeenInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MessageInfoSeenInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MessageInfoSeenInner> mapFromJson(dynamic json) {
    final map = <String, MessageInfoSeenInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MessageInfoSeenInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MessageInfoSeenInner-objects as value to a dart map
  static Map<String, List<MessageInfoSeenInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MessageInfoSeenInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MessageInfoSeenInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'userId',
    'displayName',
    'delivered',
    'seen',
  };
}

