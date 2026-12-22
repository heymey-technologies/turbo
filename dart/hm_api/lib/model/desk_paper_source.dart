//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskPaperSource {
  /// Returns a new [DeskPaperSource] instance.
  DeskPaperSource({
    required this.id,
    required this.body,
    this.hosts = const [],
    required this.enabled,
    required this.crawlEveryHours,
    required this.lastCrawlAt,
    required this.nextCrawlAt,
    required this.lastStatus,
    required this.lastError,
    this.robotsStatus = const {},
    required this.candidates,
    required this.files,
    required this.drafts,
  });

  String id;

  String body;

  List<String> hosts;

  bool enabled;

  int crawlEveryHours;

  String? lastCrawlAt;

  String? nextCrawlAt;

  String? lastStatus;

  String? lastError;

  Map<String, String> robotsStatus;

  int candidates;

  int files;

  int drafts;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskPaperSource &&
    other.id == id &&
    other.body == body &&
    _deepEquality.equals(other.hosts, hosts) &&
    other.enabled == enabled &&
    other.crawlEveryHours == crawlEveryHours &&
    other.lastCrawlAt == lastCrawlAt &&
    other.nextCrawlAt == nextCrawlAt &&
    other.lastStatus == lastStatus &&
    other.lastError == lastError &&
    _deepEquality.equals(other.robotsStatus, robotsStatus) &&
    other.candidates == candidates &&
    other.files == files &&
    other.drafts == drafts;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (body.hashCode) +
    (hosts.hashCode) +
    (enabled.hashCode) +
    (crawlEveryHours.hashCode) +
    (lastCrawlAt == null ? 0 : lastCrawlAt!.hashCode) +
    (nextCrawlAt == null ? 0 : nextCrawlAt!.hashCode) +
    (lastStatus == null ? 0 : lastStatus!.hashCode) +
    (lastError == null ? 0 : lastError!.hashCode) +
    (robotsStatus.hashCode) +
    (candidates.hashCode) +
    (files.hashCode) +
    (drafts.hashCode);

  @override
  String toString() => 'DeskPaperSource[id=$id, body=$body, hosts=$hosts, enabled=$enabled, crawlEveryHours=$crawlEveryHours, lastCrawlAt=$lastCrawlAt, nextCrawlAt=$nextCrawlAt, lastStatus=$lastStatus, lastError=$lastError, robotsStatus=$robotsStatus, candidates=$candidates, files=$files, drafts=$drafts]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'body'] = this.body;
      json[r'hosts'] = this.hosts;
      json[r'enabled'] = this.enabled;
      json[r'crawlEveryHours'] = this.crawlEveryHours;
    if (this.lastCrawlAt != null) {
      json[r'lastCrawlAt'] = this.lastCrawlAt;
    } else {
      json[r'lastCrawlAt'] = null;
    }
    if (this.nextCrawlAt != null) {
      json[r'nextCrawlAt'] = this.nextCrawlAt;
    } else {
      json[r'nextCrawlAt'] = null;
    }
    if (this.lastStatus != null) {
      json[r'lastStatus'] = this.lastStatus;
    } else {
      json[r'lastStatus'] = null;
    }
    if (this.lastError != null) {
      json[r'lastError'] = this.lastError;
    } else {
      json[r'lastError'] = null;
    }
      json[r'robotsStatus'] = this.robotsStatus;
      json[r'candidates'] = this.candidates;
      json[r'files'] = this.files;
      json[r'drafts'] = this.drafts;
    return json;
  }

  /// Returns a new [DeskPaperSource] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskPaperSource? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskPaperSource[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "DeskPaperSource[id]" has a null value in JSON.');
        assert(json[r'body'] != null, 'Required key "DeskPaperSource[body]" has a null value in JSON.');
        assert(json[r'hosts'] != null, 'Required key "DeskPaperSource[hosts]" has a null value in JSON.');
        assert(json[r'enabled'] != null, 'Required key "DeskPaperSource[enabled]" has a null value in JSON.');
        assert(json[r'crawlEveryHours'] != null, 'Required key "DeskPaperSource[crawlEveryHours]" has a null value in JSON.');
        assert(json[r'robotsStatus'] != null, 'Required key "DeskPaperSource[robotsStatus]" has a null value in JSON.');
        assert(json[r'candidates'] != null, 'Required key "DeskPaperSource[candidates]" has a null value in JSON.');
        assert(json[r'files'] != null, 'Required key "DeskPaperSource[files]" has a null value in JSON.');
        assert(json[r'drafts'] != null, 'Required key "DeskPaperSource[drafts]" has a null value in JSON.');
        return true;
      }());

      return DeskPaperSource(
        id: mapValueOfType<String>(json, r'id')!,
        body: mapValueOfType<String>(json, r'body')!,
        hosts: json[r'hosts'] is Iterable
            ? (json[r'hosts'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        enabled: mapValueOfType<bool>(json, r'enabled')!,
        crawlEveryHours: mapValueOfType<int>(json, r'crawlEveryHours')!,
        lastCrawlAt: mapValueOfType<String>(json, r'lastCrawlAt'),
        nextCrawlAt: mapValueOfType<String>(json, r'nextCrawlAt'),
        lastStatus: mapValueOfType<String>(json, r'lastStatus'),
        lastError: mapValueOfType<String>(json, r'lastError'),
        robotsStatus: mapCastOfType<String, String>(json, r'robotsStatus')!,
        candidates: mapValueOfType<int>(json, r'candidates')!,
        files: mapValueOfType<int>(json, r'files')!,
        drafts: mapValueOfType<int>(json, r'drafts')!,
      );
    }
    return null;
  }

  static List<DeskPaperSource> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperSource>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperSource.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskPaperSource> mapFromJson(dynamic json) {
    final map = <String, DeskPaperSource>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskPaperSource.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskPaperSource-objects as value to a dart map
  static Map<String, List<DeskPaperSource>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskPaperSource>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskPaperSource.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'body',
    'hosts',
    'enabled',
    'crawlEveryHours',
    'lastCrawlAt',
    'nextCrawlAt',
    'lastStatus',
    'lastError',
    'robotsStatus',
    'candidates',
    'files',
    'drafts',
  };
}

