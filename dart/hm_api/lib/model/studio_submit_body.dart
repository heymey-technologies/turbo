//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class StudioSubmitBody {
  /// Returns a new [StudioSubmitBody] instance.
  StudioSubmitBody({
    required this.kind,
    required this.id,
  });

  ReviewKind kind;

  String id;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StudioSubmitBody &&
    other.kind == kind &&
    other.id == id;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (kind.hashCode) +
    (id.hashCode);

  @override
  String toString() => 'StudioSubmitBody[kind=$kind, id=$id]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'kind'] = this.kind;
      json[r'id'] = this.id;
    return json;
  }

  /// Returns a new [StudioSubmitBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StudioSubmitBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "StudioSubmitBody[$key]" is missing from JSON.');
        });
        assert(json[r'kind'] != null, 'Required key "StudioSubmitBody[kind]" has a null value in JSON.');
        assert(json[r'id'] != null, 'Required key "StudioSubmitBody[id]" has a null value in JSON.');
        return true;
      }());

      return StudioSubmitBody(
        kind: ReviewKind.fromJson(json[r'kind'])!,
        id: mapValueOfType<String>(json, r'id')!,
      );
    }
    return null;
  }

  static List<StudioSubmitBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StudioSubmitBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StudioSubmitBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StudioSubmitBody> mapFromJson(dynamic json) {
    final map = <String, StudioSubmitBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StudioSubmitBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StudioSubmitBody-objects as value to a dart map
  static Map<String, List<StudioSubmitBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StudioSubmitBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StudioSubmitBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'kind',
    'id',
  };
}

