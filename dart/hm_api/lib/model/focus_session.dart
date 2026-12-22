//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FocusSession {
  /// Returns a new [FocusSession] instance.
  FocusSession({
    required this.id,
    required this.subject,
    required this.mode,
    required this.plannedMinutes,
    required this.startedAt,
    required this.endedAt,
    required this.focusSeconds,
    required this.breakSeconds,
    required this.status,
  });

  String id;

  String subject;

  String mode;

  int plannedMinutes;

  DateTime startedAt;

  DateTime? endedAt;

  int focusSeconds;

  int breakSeconds;

  String status;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FocusSession &&
    other.id == id &&
    other.subject == subject &&
    other.mode == mode &&
    other.plannedMinutes == plannedMinutes &&
    other.startedAt == startedAt &&
    other.endedAt == endedAt &&
    other.focusSeconds == focusSeconds &&
    other.breakSeconds == breakSeconds &&
    other.status == status;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (subject.hashCode) +
    (mode.hashCode) +
    (plannedMinutes.hashCode) +
    (startedAt.hashCode) +
    (endedAt == null ? 0 : endedAt!.hashCode) +
    (focusSeconds.hashCode) +
    (breakSeconds.hashCode) +
    (status.hashCode);

  @override
  String toString() => 'FocusSession[id=$id, subject=$subject, mode=$mode, plannedMinutes=$plannedMinutes, startedAt=$startedAt, endedAt=$endedAt, focusSeconds=$focusSeconds, breakSeconds=$breakSeconds, status=$status]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'subject'] = this.subject;
      json[r'mode'] = this.mode;
      json[r'plannedMinutes'] = this.plannedMinutes;
      json[r'startedAt'] = this.startedAt.toUtc().toIso8601String();
    if (this.endedAt != null) {
      json[r'endedAt'] = this.endedAt!.toUtc().toIso8601String();
    } else {
      json[r'endedAt'] = null;
    }
      json[r'focusSeconds'] = this.focusSeconds;
      json[r'breakSeconds'] = this.breakSeconds;
      json[r'status'] = this.status;
    return json;
  }

  /// Returns a new [FocusSession] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FocusSession? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FocusSession[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "FocusSession[id]" has a null value in JSON.');
        assert(json[r'subject'] != null, 'Required key "FocusSession[subject]" has a null value in JSON.');
        assert(json[r'mode'] != null, 'Required key "FocusSession[mode]" has a null value in JSON.');
        assert(json[r'plannedMinutes'] != null, 'Required key "FocusSession[plannedMinutes]" has a null value in JSON.');
        assert(json[r'startedAt'] != null, 'Required key "FocusSession[startedAt]" has a null value in JSON.');
        assert(json[r'focusSeconds'] != null, 'Required key "FocusSession[focusSeconds]" has a null value in JSON.');
        assert(json[r'breakSeconds'] != null, 'Required key "FocusSession[breakSeconds]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "FocusSession[status]" has a null value in JSON.');
        return true;
      }());

      return FocusSession(
        id: mapValueOfType<String>(json, r'id')!,
        subject: mapValueOfType<String>(json, r'subject')!,
        mode: mapValueOfType<String>(json, r'mode')!,
        plannedMinutes: mapValueOfType<int>(json, r'plannedMinutes')!,
        startedAt: mapDateTime(json, r'startedAt', r'')!,
        endedAt: mapDateTime(json, r'endedAt', r''),
        focusSeconds: mapValueOfType<int>(json, r'focusSeconds')!,
        breakSeconds: mapValueOfType<int>(json, r'breakSeconds')!,
        status: mapValueOfType<String>(json, r'status')!,
      );
    }
    return null;
  }

  static List<FocusSession> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FocusSession>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FocusSession.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FocusSession> mapFromJson(dynamic json) {
    final map = <String, FocusSession>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FocusSession.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FocusSession-objects as value to a dart map
  static Map<String, List<FocusSession>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FocusSession>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FocusSession.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'subject',
    'mode',
    'plannedMinutes',
    'startedAt',
    'endedAt',
    'focusSeconds',
    'breakSeconds',
    'status',
  };
}

