//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PaperAutoPublishBody {
  /// Returns a new [PaperAutoPublishBody] instance.
  PaperAutoPublishBody({
    this.limit = 200,
  });

  /// Minimum value: 1
  /// Maximum value: 500
  int limit;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PaperAutoPublishBody &&
    other.limit == limit;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (limit.hashCode);

  @override
  String toString() => 'PaperAutoPublishBody[limit=$limit]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'limit'] = this.limit;
    return json;
  }

  /// Returns a new [PaperAutoPublishBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PaperAutoPublishBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PaperAutoPublishBody[$key]" is missing from JSON.');
        });
        return true;
      }());

      return PaperAutoPublishBody(
        limit: mapValueOfType<int>(json, r'limit') ?? 200,
      );
    }
    return null;
  }

  static List<PaperAutoPublishBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PaperAutoPublishBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PaperAutoPublishBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PaperAutoPublishBody> mapFromJson(dynamic json) {
    final map = <String, PaperAutoPublishBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PaperAutoPublishBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PaperAutoPublishBody-objects as value to a dart map
  static Map<String, List<PaperAutoPublishBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PaperAutoPublishBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PaperAutoPublishBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

