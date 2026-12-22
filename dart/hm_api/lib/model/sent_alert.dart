//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SentAlert {
  /// Returns a new [SentAlert] instance.
  SentAlert({
    required this.id,
    required this.examCode,
    required this.kind,
    required this.title,
    required this.summary,
    required this.officialUrl,
    required this.publishedAt,
    required this.fromWatcher,
  });

  String id;

  String examCode;

  String kind;

  String title;

  String summary;

  String officialUrl;

  DateTime publishedAt;

  bool fromWatcher;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SentAlert &&
    other.id == id &&
    other.examCode == examCode &&
    other.kind == kind &&
    other.title == title &&
    other.summary == summary &&
    other.officialUrl == officialUrl &&
    other.publishedAt == publishedAt &&
    other.fromWatcher == fromWatcher;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (examCode.hashCode) +
    (kind.hashCode) +
    (title.hashCode) +
    (summary.hashCode) +
    (officialUrl.hashCode) +
    (publishedAt.hashCode) +
    (fromWatcher.hashCode);

  @override
  String toString() => 'SentAlert[id=$id, examCode=$examCode, kind=$kind, title=$title, summary=$summary, officialUrl=$officialUrl, publishedAt=$publishedAt, fromWatcher=$fromWatcher]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'examCode'] = this.examCode;
      json[r'kind'] = this.kind;
      json[r'title'] = this.title;
      json[r'summary'] = this.summary;
      json[r'officialUrl'] = this.officialUrl;
      json[r'publishedAt'] = this.publishedAt.toUtc().toIso8601String();
      json[r'fromWatcher'] = this.fromWatcher;
    return json;
  }

  /// Returns a new [SentAlert] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SentAlert? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SentAlert[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "SentAlert[id]" has a null value in JSON.');
        assert(json[r'examCode'] != null, 'Required key "SentAlert[examCode]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "SentAlert[kind]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "SentAlert[title]" has a null value in JSON.');
        assert(json[r'summary'] != null, 'Required key "SentAlert[summary]" has a null value in JSON.');
        assert(json[r'officialUrl'] != null, 'Required key "SentAlert[officialUrl]" has a null value in JSON.');
        assert(json[r'publishedAt'] != null, 'Required key "SentAlert[publishedAt]" has a null value in JSON.');
        assert(json[r'fromWatcher'] != null, 'Required key "SentAlert[fromWatcher]" has a null value in JSON.');
        return true;
      }());

      return SentAlert(
        id: mapValueOfType<String>(json, r'id')!,
        examCode: mapValueOfType<String>(json, r'examCode')!,
        kind: mapValueOfType<String>(json, r'kind')!,
        title: mapValueOfType<String>(json, r'title')!,
        summary: mapValueOfType<String>(json, r'summary')!,
        officialUrl: mapValueOfType<String>(json, r'officialUrl')!,
        publishedAt: mapDateTime(json, r'publishedAt', r'')!,
        fromWatcher: mapValueOfType<bool>(json, r'fromWatcher')!,
      );
    }
    return null;
  }

  static List<SentAlert> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SentAlert>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SentAlert.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SentAlert> mapFromJson(dynamic json) {
    final map = <String, SentAlert>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SentAlert.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SentAlert-objects as value to a dart map
  static Map<String, List<SentAlert>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SentAlert>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SentAlert.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'examCode',
    'kind',
    'title',
    'summary',
    'officialUrl',
    'publishedAt',
    'fromWatcher',
  };
}

