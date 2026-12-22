//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskFeedBulkResult {
  /// Returns a new [DeskFeedBulkResult] instance.
  DeskFeedBulkResult({
    required this.action,
    required this.changed,
    this.skipped = const [],
  });

  String action;

  int changed;

  List<BulkResultSkippedInner> skipped;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskFeedBulkResult &&
    other.action == action &&
    other.changed == changed &&
    _deepEquality.equals(other.skipped, skipped);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (action.hashCode) +
    (changed.hashCode) +
    (skipped.hashCode);

  @override
  String toString() => 'DeskFeedBulkResult[action=$action, changed=$changed, skipped=$skipped]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'action'] = this.action;
      json[r'changed'] = this.changed;
      json[r'skipped'] = this.skipped;
    return json;
  }

  /// Returns a new [DeskFeedBulkResult] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskFeedBulkResult? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskFeedBulkResult[$key]" is missing from JSON.');
        });
        assert(json[r'action'] != null, 'Required key "DeskFeedBulkResult[action]" has a null value in JSON.');
        assert(json[r'changed'] != null, 'Required key "DeskFeedBulkResult[changed]" has a null value in JSON.');
        assert(json[r'skipped'] != null, 'Required key "DeskFeedBulkResult[skipped]" has a null value in JSON.');
        return true;
      }());

      return DeskFeedBulkResult(
        action: mapValueOfType<String>(json, r'action')!,
        changed: mapValueOfType<int>(json, r'changed')!,
        skipped: BulkResultSkippedInner.listFromJson(json[r'skipped']),
      );
    }
    return null;
  }

  static List<DeskFeedBulkResult> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskFeedBulkResult>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskFeedBulkResult.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskFeedBulkResult> mapFromJson(dynamic json) {
    final map = <String, DeskFeedBulkResult>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskFeedBulkResult.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskFeedBulkResult-objects as value to a dart map
  static Map<String, List<DeskFeedBulkResult>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskFeedBulkResult>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskFeedBulkResult.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'action',
    'changed',
    'skipped',
  };
}

