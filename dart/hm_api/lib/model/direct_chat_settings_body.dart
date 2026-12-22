//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DirectChatSettingsBody {
  /// Returns a new [DirectChatSettingsBody] instance.
  DirectChatSettingsBody({
    this.muted,
    this.disappearSeconds,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? muted;

  /// Minimum value: 0
  /// Maximum value: 604800
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? disappearSeconds;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DirectChatSettingsBody &&
    other.muted == muted &&
    other.disappearSeconds == disappearSeconds;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (muted == null ? 0 : muted!.hashCode) +
    (disappearSeconds == null ? 0 : disappearSeconds!.hashCode);

  @override
  String toString() => 'DirectChatSettingsBody[muted=$muted, disappearSeconds=$disappearSeconds]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.muted != null) {
      json[r'muted'] = this.muted;
    } else {
      json[r'muted'] = null;
    }
    if (this.disappearSeconds != null) {
      json[r'disappearSeconds'] = this.disappearSeconds;
    } else {
      json[r'disappearSeconds'] = null;
    }
    return json;
  }

  /// Returns a new [DirectChatSettingsBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DirectChatSettingsBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DirectChatSettingsBody[$key]" is missing from JSON.');
        });
        return true;
      }());

      return DirectChatSettingsBody(
        muted: mapValueOfType<bool>(json, r'muted'),
        disappearSeconds: mapValueOfType<int>(json, r'disappearSeconds'),
      );
    }
    return null;
  }

  static List<DirectChatSettingsBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DirectChatSettingsBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DirectChatSettingsBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DirectChatSettingsBody> mapFromJson(dynamic json) {
    final map = <String, DirectChatSettingsBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DirectChatSettingsBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DirectChatSettingsBody-objects as value to a dart map
  static Map<String, List<DirectChatSettingsBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DirectChatSettingsBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DirectChatSettingsBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

