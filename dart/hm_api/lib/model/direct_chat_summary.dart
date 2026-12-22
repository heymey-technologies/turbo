//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DirectChatSummary {
  /// Returns a new [DirectChatSummary] instance.
  DirectChatSummary({
    required this.chatId,
    required this.person,
    required this.muted,
    required this.disappearSeconds,
  });

  String chatId;

  PostAuthor person;

  bool muted;

  int disappearSeconds;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DirectChatSummary &&
    other.chatId == chatId &&
    other.person == person &&
    other.muted == muted &&
    other.disappearSeconds == disappearSeconds;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (chatId.hashCode) +
    (person.hashCode) +
    (muted.hashCode) +
    (disappearSeconds.hashCode);

  @override
  String toString() => 'DirectChatSummary[chatId=$chatId, person=$person, muted=$muted, disappearSeconds=$disappearSeconds]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'chatId'] = this.chatId;
      json[r'person'] = this.person;
      json[r'muted'] = this.muted;
      json[r'disappearSeconds'] = this.disappearSeconds;
    return json;
  }

  /// Returns a new [DirectChatSummary] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DirectChatSummary? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DirectChatSummary[$key]" is missing from JSON.');
        });
        assert(json[r'chatId'] != null, 'Required key "DirectChatSummary[chatId]" has a null value in JSON.');
        assert(json[r'person'] != null, 'Required key "DirectChatSummary[person]" has a null value in JSON.');
        assert(json[r'muted'] != null, 'Required key "DirectChatSummary[muted]" has a null value in JSON.');
        assert(json[r'disappearSeconds'] != null, 'Required key "DirectChatSummary[disappearSeconds]" has a null value in JSON.');
        return true;
      }());

      return DirectChatSummary(
        chatId: mapValueOfType<String>(json, r'chatId')!,
        person: PostAuthor.fromJson(json[r'person'])!,
        muted: mapValueOfType<bool>(json, r'muted')!,
        disappearSeconds: mapValueOfType<int>(json, r'disappearSeconds')!,
      );
    }
    return null;
  }

  static List<DirectChatSummary> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DirectChatSummary>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DirectChatSummary.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DirectChatSummary> mapFromJson(dynamic json) {
    final map = <String, DirectChatSummary>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DirectChatSummary.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DirectChatSummary-objects as value to a dart map
  static Map<String, List<DirectChatSummary>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DirectChatSummary>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DirectChatSummary.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'chatId',
    'person',
    'muted',
    'disappearSeconds',
  };
}

