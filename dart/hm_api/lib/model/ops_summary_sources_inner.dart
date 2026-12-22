//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class OpsSummarySourcesInner {
  /// Returns a new [OpsSummarySourcesInner] instance.
  OpsSummarySourcesInner({
    required this.url,
    required this.lastChangeAt,
    required this.changes,
    required this.pending,
  });

  String url;

  DateTime lastChangeAt;

  int changes;

  int pending;

  @override
  bool operator ==(Object other) => identical(this, other) || other is OpsSummarySourcesInner &&
    other.url == url &&
    other.lastChangeAt == lastChangeAt &&
    other.changes == changes &&
    other.pending == pending;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (url.hashCode) +
    (lastChangeAt.hashCode) +
    (changes.hashCode) +
    (pending.hashCode);

  @override
  String toString() => 'OpsSummarySourcesInner[url=$url, lastChangeAt=$lastChangeAt, changes=$changes, pending=$pending]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'url'] = this.url;
      json[r'lastChangeAt'] = this.lastChangeAt.toUtc().toIso8601String();
      json[r'changes'] = this.changes;
      json[r'pending'] = this.pending;
    return json;
  }

  /// Returns a new [OpsSummarySourcesInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static OpsSummarySourcesInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "OpsSummarySourcesInner[$key]" is missing from JSON.');
        });
        assert(json[r'url'] != null, 'Required key "OpsSummarySourcesInner[url]" has a null value in JSON.');
        assert(json[r'lastChangeAt'] != null, 'Required key "OpsSummarySourcesInner[lastChangeAt]" has a null value in JSON.');
        assert(json[r'changes'] != null, 'Required key "OpsSummarySourcesInner[changes]" has a null value in JSON.');
        assert(json[r'pending'] != null, 'Required key "OpsSummarySourcesInner[pending]" has a null value in JSON.');
        return true;
      }());

      return OpsSummarySourcesInner(
        url: mapValueOfType<String>(json, r'url')!,
        lastChangeAt: mapDateTime(json, r'lastChangeAt', r'')!,
        changes: mapValueOfType<int>(json, r'changes')!,
        pending: mapValueOfType<int>(json, r'pending')!,
      );
    }
    return null;
  }

  static List<OpsSummarySourcesInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <OpsSummarySourcesInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = OpsSummarySourcesInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, OpsSummarySourcesInner> mapFromJson(dynamic json) {
    final map = <String, OpsSummarySourcesInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = OpsSummarySourcesInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of OpsSummarySourcesInner-objects as value to a dart map
  static Map<String, List<OpsSummarySourcesInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<OpsSummarySourcesInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = OpsSummarySourcesInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'url',
    'lastChangeAt',
    'changes',
    'pending',
  };
}

