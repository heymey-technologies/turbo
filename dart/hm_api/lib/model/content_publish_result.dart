//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ContentPublishResult {
  /// Returns a new [ContentPublishResult] instance.
  ContentPublishResult({
    required this.kind,
    required this.examCode,
    required this.dryRun,
    required this.matched,
    required this.changed,
    required this.remaining,
    required this.logId,
    required this.note,
  });

  ContentBulkKind kind;

  String examCode;

  bool dryRun;

  int matched;

  int changed;

  int remaining;

  int? logId;

  String note;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ContentPublishResult &&
    other.kind == kind &&
    other.examCode == examCode &&
    other.dryRun == dryRun &&
    other.matched == matched &&
    other.changed == changed &&
    other.remaining == remaining &&
    other.logId == logId &&
    other.note == note;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (kind.hashCode) +
    (examCode.hashCode) +
    (dryRun.hashCode) +
    (matched.hashCode) +
    (changed.hashCode) +
    (remaining.hashCode) +
    (logId == null ? 0 : logId!.hashCode) +
    (note.hashCode);

  @override
  String toString() => 'ContentPublishResult[kind=$kind, examCode=$examCode, dryRun=$dryRun, matched=$matched, changed=$changed, remaining=$remaining, logId=$logId, note=$note]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'kind'] = this.kind;
      json[r'examCode'] = this.examCode;
      json[r'dryRun'] = this.dryRun;
      json[r'matched'] = this.matched;
      json[r'changed'] = this.changed;
      json[r'remaining'] = this.remaining;
    if (this.logId != null) {
      json[r'logId'] = this.logId;
    } else {
      json[r'logId'] = null;
    }
      json[r'note'] = this.note;
    return json;
  }

  /// Returns a new [ContentPublishResult] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ContentPublishResult? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ContentPublishResult[$key]" is missing from JSON.');
        });
        assert(json[r'kind'] != null, 'Required key "ContentPublishResult[kind]" has a null value in JSON.');
        assert(json[r'examCode'] != null, 'Required key "ContentPublishResult[examCode]" has a null value in JSON.');
        assert(json[r'dryRun'] != null, 'Required key "ContentPublishResult[dryRun]" has a null value in JSON.');
        assert(json[r'matched'] != null, 'Required key "ContentPublishResult[matched]" has a null value in JSON.');
        assert(json[r'changed'] != null, 'Required key "ContentPublishResult[changed]" has a null value in JSON.');
        assert(json[r'remaining'] != null, 'Required key "ContentPublishResult[remaining]" has a null value in JSON.');
        assert(json[r'note'] != null, 'Required key "ContentPublishResult[note]" has a null value in JSON.');
        return true;
      }());

      return ContentPublishResult(
        kind: ContentBulkKind.fromJson(json[r'kind'])!,
        examCode: mapValueOfType<String>(json, r'examCode')!,
        dryRun: mapValueOfType<bool>(json, r'dryRun')!,
        matched: mapValueOfType<int>(json, r'matched')!,
        changed: mapValueOfType<int>(json, r'changed')!,
        remaining: mapValueOfType<int>(json, r'remaining')!,
        logId: mapValueOfType<int>(json, r'logId'),
        note: mapValueOfType<String>(json, r'note')!,
      );
    }
    return null;
  }

  static List<ContentPublishResult> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ContentPublishResult>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ContentPublishResult.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ContentPublishResult> mapFromJson(dynamic json) {
    final map = <String, ContentPublishResult>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ContentPublishResult.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ContentPublishResult-objects as value to a dart map
  static Map<String, List<ContentPublishResult>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ContentPublishResult>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ContentPublishResult.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'kind',
    'examCode',
    'dryRun',
    'matched',
    'changed',
    'remaining',
    'logId',
    'note',
  };
}

