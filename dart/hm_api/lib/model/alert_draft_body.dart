//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class AlertDraftBody {
  /// Returns a new [AlertDraftBody] instance.
  AlertDraftBody({
    required this.examCode,
    required this.kind,
    required this.title,
    required this.summary,
    required this.officialUrl,
  });

  String examCode;

  AlertKind kind;

  String title;

  String summary;

  String officialUrl;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AlertDraftBody &&
    other.examCode == examCode &&
    other.kind == kind &&
    other.title == title &&
    other.summary == summary &&
    other.officialUrl == officialUrl;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (examCode.hashCode) +
    (kind.hashCode) +
    (title.hashCode) +
    (summary.hashCode) +
    (officialUrl.hashCode);

  @override
  String toString() => 'AlertDraftBody[examCode=$examCode, kind=$kind, title=$title, summary=$summary, officialUrl=$officialUrl]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'examCode'] = this.examCode;
      json[r'kind'] = this.kind;
      json[r'title'] = this.title;
      json[r'summary'] = this.summary;
      json[r'officialUrl'] = this.officialUrl;
    return json;
  }

  /// Returns a new [AlertDraftBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AlertDraftBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "AlertDraftBody[$key]" is missing from JSON.');
        });
        assert(json[r'examCode'] != null, 'Required key "AlertDraftBody[examCode]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "AlertDraftBody[kind]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "AlertDraftBody[title]" has a null value in JSON.');
        assert(json[r'summary'] != null, 'Required key "AlertDraftBody[summary]" has a null value in JSON.');
        assert(json[r'officialUrl'] != null, 'Required key "AlertDraftBody[officialUrl]" has a null value in JSON.');
        return true;
      }());

      return AlertDraftBody(
        examCode: mapValueOfType<String>(json, r'examCode')!,
        kind: AlertKind.fromJson(json[r'kind'])!,
        title: mapValueOfType<String>(json, r'title')!,
        summary: mapValueOfType<String>(json, r'summary')!,
        officialUrl: mapValueOfType<String>(json, r'officialUrl')!,
      );
    }
    return null;
  }

  static List<AlertDraftBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AlertDraftBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AlertDraftBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AlertDraftBody> mapFromJson(dynamic json) {
    final map = <String, AlertDraftBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AlertDraftBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AlertDraftBody-objects as value to a dart map
  static Map<String, List<AlertDraftBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AlertDraftBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AlertDraftBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'examCode',
    'kind',
    'title',
    'summary',
    'officialUrl',
  };
}

