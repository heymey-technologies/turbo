//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DirectMessages {
  /// Returns a new [DirectMessages] instance.
  DirectMessages({
    this.items = const [],
    required this.pinned,
    required this.muted,
    required this.disappearSeconds,
    required this.person,
    required this.presence,
  });

  List<DirectMessageView> items;

  DirectMessagesPinned? pinned;

  bool muted;

  int disappearSeconds;

  DirectMessagesPerson? person;

  DirectPresence presence;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DirectMessages &&
    _deepEquality.equals(other.items, items) &&
    other.pinned == pinned &&
    other.muted == muted &&
    other.disappearSeconds == disappearSeconds &&
    other.person == person &&
    other.presence == presence;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (items.hashCode) +
    (pinned.hashCode) +
    (muted.hashCode) +
    (disappearSeconds.hashCode) +
    (person.hashCode) +
    (presence.hashCode);

  @override
  String toString() => 'DirectMessages[items=$items, pinned=$pinned, muted=$muted, disappearSeconds=$disappearSeconds, person=$person, presence=$presence]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'items'] = this.items;
      json[r'pinned'] = this.pinned;
      json[r'muted'] = this.muted;
      json[r'disappearSeconds'] = this.disappearSeconds;
      json[r'person'] = this.person;
      json[r'presence'] = this.presence;
    return json;
  }

  /// Returns a new [DirectMessages] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DirectMessages? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DirectMessages[$key]" is missing from JSON.');
        });
        assert(json[r'items'] != null, 'Required key "DirectMessages[items]" has a null value in JSON.');
        assert(json[r'muted'] != null, 'Required key "DirectMessages[muted]" has a null value in JSON.');
        assert(json[r'disappearSeconds'] != null, 'Required key "DirectMessages[disappearSeconds]" has a null value in JSON.');
        assert(json[r'presence'] != null, 'Required key "DirectMessages[presence]" has a null value in JSON.');
        return true;
      }());

      return DirectMessages(
        items: DirectMessageView.listFromJson(json[r'items']),
        pinned: DirectMessagesPinned.fromJson(json[r'pinned']),
        muted: mapValueOfType<bool>(json, r'muted')!,
        disappearSeconds: mapValueOfType<int>(json, r'disappearSeconds')!,
        person: DirectMessagesPerson.fromJson(json[r'person']),
        presence: DirectPresence.fromJson(json[r'presence'])!,
      );
    }
    return null;
  }

  static List<DirectMessages> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DirectMessages>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DirectMessages.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DirectMessages> mapFromJson(dynamic json) {
    final map = <String, DirectMessages>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DirectMessages.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DirectMessages-objects as value to a dart map
  static Map<String, List<DirectMessages>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DirectMessages>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DirectMessages.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'items',
    'pinned',
    'muted',
    'disappearSeconds',
    'person',
    'presence',
  };
}

