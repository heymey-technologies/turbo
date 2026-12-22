//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ContentCoverage {
  /// Returns a new [ContentCoverage] instance.
  ContentCoverage({
    this.items = const [],
    required this.generatedAt,
  });

  List<ContentCoverageRow> items;

  String generatedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ContentCoverage &&
    _deepEquality.equals(other.items, items) &&
    other.generatedAt == generatedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (items.hashCode) +
    (generatedAt.hashCode);

  @override
  String toString() => 'ContentCoverage[items=$items, generatedAt=$generatedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'items'] = this.items;
      json[r'generatedAt'] = this.generatedAt;
    return json;
  }

  /// Returns a new [ContentCoverage] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ContentCoverage? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ContentCoverage[$key]" is missing from JSON.');
        });
        assert(json[r'items'] != null, 'Required key "ContentCoverage[items]" has a null value in JSON.');
        assert(json[r'generatedAt'] != null, 'Required key "ContentCoverage[generatedAt]" has a null value in JSON.');
        return true;
      }());

      return ContentCoverage(
        items: ContentCoverageRow.listFromJson(json[r'items']),
        generatedAt: mapValueOfType<String>(json, r'generatedAt')!,
      );
    }
    return null;
  }

  static List<ContentCoverage> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ContentCoverage>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ContentCoverage.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ContentCoverage> mapFromJson(dynamic json) {
    final map = <String, ContentCoverage>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ContentCoverage.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ContentCoverage-objects as value to a dart map
  static Map<String, List<ContentCoverage>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ContentCoverage>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ContentCoverage.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'items',
    'generatedAt',
  };
}

