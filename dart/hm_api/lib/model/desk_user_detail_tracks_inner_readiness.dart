//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskUserDetailTracksInnerReadiness {
  /// Returns a new [DeskUserDetailTracksInnerReadiness] instance.
  DeskUserDetailTracksInnerReadiness({
    required this.day,
    required this.label,
    required this.coverage,
    required this.memory,
    required this.examPerformance,
    required this.speed,
    required this.litPct,
    required this.steadyPct,
    required this.goldPct,
  });

  String day;

  String label;

  int? coverage;

  int? memory;

  int? examPerformance;

  int? speed;

  int litPct;

  int steadyPct;

  int goldPct;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskUserDetailTracksInnerReadiness &&
    other.day == day &&
    other.label == label &&
    other.coverage == coverage &&
    other.memory == memory &&
    other.examPerformance == examPerformance &&
    other.speed == speed &&
    other.litPct == litPct &&
    other.steadyPct == steadyPct &&
    other.goldPct == goldPct;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (day.hashCode) +
    (label.hashCode) +
    (coverage == null ? 0 : coverage!.hashCode) +
    (memory == null ? 0 : memory!.hashCode) +
    (examPerformance == null ? 0 : examPerformance!.hashCode) +
    (speed == null ? 0 : speed!.hashCode) +
    (litPct.hashCode) +
    (steadyPct.hashCode) +
    (goldPct.hashCode);

  @override
  String toString() => 'DeskUserDetailTracksInnerReadiness[day=$day, label=$label, coverage=$coverage, memory=$memory, examPerformance=$examPerformance, speed=$speed, litPct=$litPct, steadyPct=$steadyPct, goldPct=$goldPct]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'day'] = this.day;
      json[r'label'] = this.label;
    if (this.coverage != null) {
      json[r'coverage'] = this.coverage;
    } else {
      json[r'coverage'] = null;
    }
    if (this.memory != null) {
      json[r'memory'] = this.memory;
    } else {
      json[r'memory'] = null;
    }
    if (this.examPerformance != null) {
      json[r'examPerformance'] = this.examPerformance;
    } else {
      json[r'examPerformance'] = null;
    }
    if (this.speed != null) {
      json[r'speed'] = this.speed;
    } else {
      json[r'speed'] = null;
    }
      json[r'litPct'] = this.litPct;
      json[r'steadyPct'] = this.steadyPct;
      json[r'goldPct'] = this.goldPct;
    return json;
  }

  /// Returns a new [DeskUserDetailTracksInnerReadiness] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskUserDetailTracksInnerReadiness? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskUserDetailTracksInnerReadiness[$key]" is missing from JSON.');
        });
        assert(json[r'day'] != null, 'Required key "DeskUserDetailTracksInnerReadiness[day]" has a null value in JSON.');
        assert(json[r'label'] != null, 'Required key "DeskUserDetailTracksInnerReadiness[label]" has a null value in JSON.');
        assert(json[r'litPct'] != null, 'Required key "DeskUserDetailTracksInnerReadiness[litPct]" has a null value in JSON.');
        assert(json[r'steadyPct'] != null, 'Required key "DeskUserDetailTracksInnerReadiness[steadyPct]" has a null value in JSON.');
        assert(json[r'goldPct'] != null, 'Required key "DeskUserDetailTracksInnerReadiness[goldPct]" has a null value in JSON.');
        return true;
      }());

      return DeskUserDetailTracksInnerReadiness(
        day: mapValueOfType<String>(json, r'day')!,
        label: mapValueOfType<String>(json, r'label')!,
        coverage: mapValueOfType<int>(json, r'coverage'),
        memory: mapValueOfType<int>(json, r'memory'),
        examPerformance: mapValueOfType<int>(json, r'examPerformance'),
        speed: mapValueOfType<int>(json, r'speed'),
        litPct: mapValueOfType<int>(json, r'litPct')!,
        steadyPct: mapValueOfType<int>(json, r'steadyPct')!,
        goldPct: mapValueOfType<int>(json, r'goldPct')!,
      );
    }
    return null;
  }

  static List<DeskUserDetailTracksInnerReadiness> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskUserDetailTracksInnerReadiness>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskUserDetailTracksInnerReadiness.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskUserDetailTracksInnerReadiness> mapFromJson(dynamic json) {
    final map = <String, DeskUserDetailTracksInnerReadiness>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskUserDetailTracksInnerReadiness.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskUserDetailTracksInnerReadiness-objects as value to a dart map
  static Map<String, List<DeskUserDetailTracksInnerReadiness>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskUserDetailTracksInnerReadiness>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskUserDetailTracksInnerReadiness.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'day',
    'label',
    'coverage',
    'memory',
    'examPerformance',
    'speed',
    'litPct',
    'steadyPct',
    'goldPct',
  };
}

