//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class AlertDraft {
  /// Returns a new [AlertDraft] instance.
  AlertDraft({
    required this.id,
    required this.examCode,
    required this.kind,
    required this.title,
    required this.summary,
    required this.officialUrl,
    required this.status,
    required this.createdBy,
    required this.createdAt,
    required this.decidedAt,
    required this.alertId,
    required this.mine,
  });

  String id;

  String examCode;

  String kind;

  String title;

  String summary;

  String officialUrl;

  String status;

  String createdBy;

  DateTime createdAt;

  DateTime? decidedAt;

  String? alertId;

  bool mine;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AlertDraft &&
    other.id == id &&
    other.examCode == examCode &&
    other.kind == kind &&
    other.title == title &&
    other.summary == summary &&
    other.officialUrl == officialUrl &&
    other.status == status &&
    other.createdBy == createdBy &&
    other.createdAt == createdAt &&
    other.decidedAt == decidedAt &&
    other.alertId == alertId &&
    other.mine == mine;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (examCode.hashCode) +
    (kind.hashCode) +
    (title.hashCode) +
    (summary.hashCode) +
    (officialUrl.hashCode) +
    (status.hashCode) +
    (createdBy.hashCode) +
    (createdAt.hashCode) +
    (decidedAt == null ? 0 : decidedAt!.hashCode) +
    (alertId == null ? 0 : alertId!.hashCode) +
    (mine.hashCode);

  @override
  String toString() => 'AlertDraft[id=$id, examCode=$examCode, kind=$kind, title=$title, summary=$summary, officialUrl=$officialUrl, status=$status, createdBy=$createdBy, createdAt=$createdAt, decidedAt=$decidedAt, alertId=$alertId, mine=$mine]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'examCode'] = this.examCode;
      json[r'kind'] = this.kind;
      json[r'title'] = this.title;
      json[r'summary'] = this.summary;
      json[r'officialUrl'] = this.officialUrl;
      json[r'status'] = this.status;
      json[r'createdBy'] = this.createdBy;
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
    if (this.decidedAt != null) {
      json[r'decidedAt'] = this.decidedAt!.toUtc().toIso8601String();
    } else {
      json[r'decidedAt'] = null;
    }
    if (this.alertId != null) {
      json[r'alertId'] = this.alertId;
    } else {
      json[r'alertId'] = null;
    }
      json[r'mine'] = this.mine;
    return json;
  }

  /// Returns a new [AlertDraft] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AlertDraft? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "AlertDraft[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "AlertDraft[id]" has a null value in JSON.');
        assert(json[r'examCode'] != null, 'Required key "AlertDraft[examCode]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "AlertDraft[kind]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "AlertDraft[title]" has a null value in JSON.');
        assert(json[r'summary'] != null, 'Required key "AlertDraft[summary]" has a null value in JSON.');
        assert(json[r'officialUrl'] != null, 'Required key "AlertDraft[officialUrl]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "AlertDraft[status]" has a null value in JSON.');
        assert(json[r'createdBy'] != null, 'Required key "AlertDraft[createdBy]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "AlertDraft[createdAt]" has a null value in JSON.');
        assert(json[r'mine'] != null, 'Required key "AlertDraft[mine]" has a null value in JSON.');
        return true;
      }());

      return AlertDraft(
        id: mapValueOfType<String>(json, r'id')!,
        examCode: mapValueOfType<String>(json, r'examCode')!,
        kind: mapValueOfType<String>(json, r'kind')!,
        title: mapValueOfType<String>(json, r'title')!,
        summary: mapValueOfType<String>(json, r'summary')!,
        officialUrl: mapValueOfType<String>(json, r'officialUrl')!,
        status: mapValueOfType<String>(json, r'status')!,
        createdBy: mapValueOfType<String>(json, r'createdBy')!,
        createdAt: mapDateTime(json, r'createdAt', r'')!,
        decidedAt: mapDateTime(json, r'decidedAt', r''),
        alertId: mapValueOfType<String>(json, r'alertId'),
        mine: mapValueOfType<bool>(json, r'mine')!,
      );
    }
    return null;
  }

  static List<AlertDraft> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AlertDraft>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AlertDraft.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AlertDraft> mapFromJson(dynamic json) {
    final map = <String, AlertDraft>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AlertDraft.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AlertDraft-objects as value to a dart map
  static Map<String, List<AlertDraft>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AlertDraft>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AlertDraft.listFromJson(entry.value, growable: growable,);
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
    'status',
    'createdBy',
    'createdAt',
    'decidedAt',
    'alertId',
    'mine',
  };
}

