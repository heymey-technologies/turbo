//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PaperAutoPublishResult {
  /// Returns a new [PaperAutoPublishResult] instance.
  PaperAutoPublishResult({
    required this.enabled,
    required this.published,
  });

  bool enabled;

  int published;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PaperAutoPublishResult &&
    other.enabled == enabled &&
    other.published == published;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (enabled.hashCode) +
    (published.hashCode);

  @override
  String toString() => 'PaperAutoPublishResult[enabled=$enabled, published=$published]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'enabled'] = this.enabled;
      json[r'published'] = this.published;
    return json;
  }

  /// Returns a new [PaperAutoPublishResult] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PaperAutoPublishResult? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PaperAutoPublishResult[$key]" is missing from JSON.');
        });
        assert(json[r'enabled'] != null, 'Required key "PaperAutoPublishResult[enabled]" has a null value in JSON.');
        assert(json[r'published'] != null, 'Required key "PaperAutoPublishResult[published]" has a null value in JSON.');
        return true;
      }());

      return PaperAutoPublishResult(
        enabled: mapValueOfType<bool>(json, r'enabled')!,
        published: mapValueOfType<int>(json, r'published')!,
      );
    }
    return null;
  }

  static List<PaperAutoPublishResult> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PaperAutoPublishResult>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PaperAutoPublishResult.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PaperAutoPublishResult> mapFromJson(dynamic json) {
    final map = <String, PaperAutoPublishResult>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PaperAutoPublishResult.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PaperAutoPublishResult-objects as value to a dart map
  static Map<String, List<PaperAutoPublishResult>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PaperAutoPublishResult>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PaperAutoPublishResult.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'enabled',
    'published',
  };
}

