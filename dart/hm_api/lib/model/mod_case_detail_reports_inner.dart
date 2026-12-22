//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ModCaseDetailReportsInner {
  /// Returns a new [ModCaseDetailReportsInner] instance.
  ModCaseDetailReportsInner({
    required this.reason,
    required this.note,
    required this.createdAt,
    required this.automatic,
  });

  String reason;

  String? note;

  DateTime createdAt;

  bool automatic;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ModCaseDetailReportsInner &&
    other.reason == reason &&
    other.note == note &&
    other.createdAt == createdAt &&
    other.automatic == automatic;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (reason.hashCode) +
    (note == null ? 0 : note!.hashCode) +
    (createdAt.hashCode) +
    (automatic.hashCode);

  @override
  String toString() => 'ModCaseDetailReportsInner[reason=$reason, note=$note, createdAt=$createdAt, automatic=$automatic]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'reason'] = this.reason;
    if (this.note != null) {
      json[r'note'] = this.note;
    } else {
      json[r'note'] = null;
    }
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
      json[r'automatic'] = this.automatic;
    return json;
  }

  /// Returns a new [ModCaseDetailReportsInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ModCaseDetailReportsInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ModCaseDetailReportsInner[$key]" is missing from JSON.');
        });
        assert(json[r'reason'] != null, 'Required key "ModCaseDetailReportsInner[reason]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "ModCaseDetailReportsInner[createdAt]" has a null value in JSON.');
        assert(json[r'automatic'] != null, 'Required key "ModCaseDetailReportsInner[automatic]" has a null value in JSON.');
        return true;
      }());

      return ModCaseDetailReportsInner(
        reason: mapValueOfType<String>(json, r'reason')!,
        note: mapValueOfType<String>(json, r'note'),
        createdAt: mapDateTime(json, r'createdAt', r'')!,
        automatic: mapValueOfType<bool>(json, r'automatic')!,
      );
    }
    return null;
  }

  static List<ModCaseDetailReportsInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ModCaseDetailReportsInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ModCaseDetailReportsInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ModCaseDetailReportsInner> mapFromJson(dynamic json) {
    final map = <String, ModCaseDetailReportsInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ModCaseDetailReportsInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ModCaseDetailReportsInner-objects as value to a dart map
  static Map<String, List<ModCaseDetailReportsInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ModCaseDetailReportsInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ModCaseDetailReportsInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'reason',
    'note',
    'createdAt',
    'automatic',
  };
}

