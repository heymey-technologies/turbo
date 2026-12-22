//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskPaperCoverageRowSourcesInner {
  /// Returns a new [DeskPaperCoverageRowSourcesInner] instance.
  DeskPaperCoverageRowSourcesInner({
    required this.id,
    required this.enabled,
    required this.lastCrawlAt,
    required this.lastStatus,
  });

  String id;

  bool enabled;

  String? lastCrawlAt;

  String? lastStatus;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskPaperCoverageRowSourcesInner &&
    other.id == id &&
    other.enabled == enabled &&
    other.lastCrawlAt == lastCrawlAt &&
    other.lastStatus == lastStatus;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (enabled.hashCode) +
    (lastCrawlAt == null ? 0 : lastCrawlAt!.hashCode) +
    (lastStatus == null ? 0 : lastStatus!.hashCode);

  @override
  String toString() => 'DeskPaperCoverageRowSourcesInner[id=$id, enabled=$enabled, lastCrawlAt=$lastCrawlAt, lastStatus=$lastStatus]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'enabled'] = this.enabled;
    if (this.lastCrawlAt != null) {
      json[r'lastCrawlAt'] = this.lastCrawlAt;
    } else {
      json[r'lastCrawlAt'] = null;
    }
    if (this.lastStatus != null) {
      json[r'lastStatus'] = this.lastStatus;
    } else {
      json[r'lastStatus'] = null;
    }
    return json;
  }

  /// Returns a new [DeskPaperCoverageRowSourcesInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskPaperCoverageRowSourcesInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskPaperCoverageRowSourcesInner[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "DeskPaperCoverageRowSourcesInner[id]" has a null value in JSON.');
        assert(json[r'enabled'] != null, 'Required key "DeskPaperCoverageRowSourcesInner[enabled]" has a null value in JSON.');
        return true;
      }());

      return DeskPaperCoverageRowSourcesInner(
        id: mapValueOfType<String>(json, r'id')!,
        enabled: mapValueOfType<bool>(json, r'enabled')!,
        lastCrawlAt: mapValueOfType<String>(json, r'lastCrawlAt'),
        lastStatus: mapValueOfType<String>(json, r'lastStatus'),
      );
    }
    return null;
  }

  static List<DeskPaperCoverageRowSourcesInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperCoverageRowSourcesInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperCoverageRowSourcesInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskPaperCoverageRowSourcesInner> mapFromJson(dynamic json) {
    final map = <String, DeskPaperCoverageRowSourcesInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskPaperCoverageRowSourcesInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskPaperCoverageRowSourcesInner-objects as value to a dart map
  static Map<String, List<DeskPaperCoverageRowSourcesInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskPaperCoverageRowSourcesInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskPaperCoverageRowSourcesInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'enabled',
    'lastCrawlAt',
    'lastStatus',
  };
}

