//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DirectChatSettings {
  /// Returns a new [DirectChatSettings] instance.
  DirectChatSettings({
    required this.muted,
    required this.disappearSeconds,
  });

  bool muted;

  int disappearSeconds;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DirectChatSettings &&
    other.muted == muted &&
    other.disappearSeconds == disappearSeconds;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (muted.hashCode) +
    (disappearSeconds.hashCode);

  @override
  String toString() => 'DirectChatSettings[muted=$muted, disappearSeconds=$disappearSeconds]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'muted'] = this.muted;
      json[r'disappearSeconds'] = this.disappearSeconds;
    return json;
  }

  /// Returns a new [DirectChatSettings] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DirectChatSettings? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DirectChatSettings[$key]" is missing from JSON.');
        });
        assert(json[r'muted'] != null, 'Required key "DirectChatSettings[muted]" has a null value in JSON.');
        assert(json[r'disappearSeconds'] != null, 'Required key "DirectChatSettings[disappearSeconds]" has a null value in JSON.');
        return true;
      }());

      return DirectChatSettings(
        muted: mapValueOfType<bool>(json, r'muted')!,
        disappearSeconds: mapValueOfType<int>(json, r'disappearSeconds')!,
      );
    }
    return null;
  }

  static List<DirectChatSettings> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DirectChatSettings>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DirectChatSettings.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DirectChatSettings> mapFromJson(dynamic json) {
    final map = <String, DirectChatSettings>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DirectChatSettings.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DirectChatSettings-objects as value to a dart map
  static Map<String, List<DirectChatSettings>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DirectChatSettings>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DirectChatSettings.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'muted',
    'disappearSeconds',
  };
}

