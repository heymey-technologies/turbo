//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ShareExpoResultBody {
  /// Returns a new [ShareExpoResultBody] instance.
  ShareExpoResultBody({
    this.line,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? line;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ShareExpoResultBody &&
    other.line == line;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (line == null ? 0 : line!.hashCode);

  @override
  String toString() => 'ShareExpoResultBody[line=$line]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.line != null) {
      json[r'line'] = this.line;
    } else {
      json[r'line'] = null;
    }
    return json;
  }

  /// Returns a new [ShareExpoResultBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ShareExpoResultBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ShareExpoResultBody[$key]" is missing from JSON.');
        });
        return true;
      }());

      return ShareExpoResultBody(
        line: mapValueOfType<String>(json, r'line'),
      );
    }
    return null;
  }

  static List<ShareExpoResultBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ShareExpoResultBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ShareExpoResultBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ShareExpoResultBody> mapFromJson(dynamic json) {
    final map = <String, ShareExpoResultBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ShareExpoResultBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ShareExpoResultBody-objects as value to a dart map
  static Map<String, List<ShareExpoResultBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ShareExpoResultBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ShareExpoResultBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

