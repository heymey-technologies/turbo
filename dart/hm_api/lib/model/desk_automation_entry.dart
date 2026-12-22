//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskAutomationEntry {
  /// Returns a new [DeskAutomationEntry] instance.
  DeskAutomationEntry({
    required this.id,
    required this.kind,
    required this.ref,
    required this.examCode,
    required this.summary,
    this.payload = const {},
    required this.createdAt,
    required this.undoneAt,
  });

  int id;

  AutomationKind kind;

  String ref;

  String? examCode;

  String summary;

  Map<String, Object> payload;

  String createdAt;

  String? undoneAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskAutomationEntry &&
    other.id == id &&
    other.kind == kind &&
    other.ref == ref &&
    other.examCode == examCode &&
    other.summary == summary &&
    _deepEquality.equals(other.payload, payload) &&
    other.createdAt == createdAt &&
    other.undoneAt == undoneAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (kind.hashCode) +
    (ref.hashCode) +
    (examCode == null ? 0 : examCode!.hashCode) +
    (summary.hashCode) +
    (payload.hashCode) +
    (createdAt.hashCode) +
    (undoneAt == null ? 0 : undoneAt!.hashCode);

  @override
  String toString() => 'DeskAutomationEntry[id=$id, kind=$kind, ref=$ref, examCode=$examCode, summary=$summary, payload=$payload, createdAt=$createdAt, undoneAt=$undoneAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'kind'] = this.kind;
      json[r'ref'] = this.ref;
    if (this.examCode != null) {
      json[r'examCode'] = this.examCode;
    } else {
      json[r'examCode'] = null;
    }
      json[r'summary'] = this.summary;
      json[r'payload'] = this.payload;
      json[r'createdAt'] = this.createdAt;
    if (this.undoneAt != null) {
      json[r'undoneAt'] = this.undoneAt;
    } else {
      json[r'undoneAt'] = null;
    }
    return json;
  }

  /// Returns a new [DeskAutomationEntry] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskAutomationEntry? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskAutomationEntry[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "DeskAutomationEntry[id]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "DeskAutomationEntry[kind]" has a null value in JSON.');
        assert(json[r'ref'] != null, 'Required key "DeskAutomationEntry[ref]" has a null value in JSON.');
        assert(json[r'summary'] != null, 'Required key "DeskAutomationEntry[summary]" has a null value in JSON.');
        assert(json[r'payload'] != null, 'Required key "DeskAutomationEntry[payload]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "DeskAutomationEntry[createdAt]" has a null value in JSON.');
        return true;
      }());

      return DeskAutomationEntry(
        id: mapValueOfType<int>(json, r'id')!,
        kind: AutomationKind.fromJson(json[r'kind'])!,
        ref: mapValueOfType<String>(json, r'ref')!,
        examCode: mapValueOfType<String>(json, r'examCode'),
        summary: mapValueOfType<String>(json, r'summary')!,
        payload: mapCastOfType<String, Object>(json, r'payload')!,
        createdAt: mapValueOfType<String>(json, r'createdAt')!,
        undoneAt: mapValueOfType<String>(json, r'undoneAt'),
      );
    }
    return null;
  }

  static List<DeskAutomationEntry> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskAutomationEntry>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskAutomationEntry.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskAutomationEntry> mapFromJson(dynamic json) {
    final map = <String, DeskAutomationEntry>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskAutomationEntry.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskAutomationEntry-objects as value to a dart map
  static Map<String, List<DeskAutomationEntry>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskAutomationEntry>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskAutomationEntry.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'kind',
    'ref',
    'examCode',
    'summary',
    'payload',
    'createdAt',
    'undoneAt',
  };
}

