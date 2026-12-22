//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class OpsSummary {
  /// Returns a new [OpsSummary] instance.
  OpsSummary({
    required this.pendingChanges,
    required this.draftsWaiting,
    required this.sentThisWeek,
    required this.flagsOn,
    required this.switchesOn,
    this.sources = const [],
  });

  int pendingChanges;

  int draftsWaiting;

  int sentThisWeek;

  int flagsOn;

  int switchesOn;

  List<OpsSummarySourcesInner> sources;

  @override
  bool operator ==(Object other) => identical(this, other) || other is OpsSummary &&
    other.pendingChanges == pendingChanges &&
    other.draftsWaiting == draftsWaiting &&
    other.sentThisWeek == sentThisWeek &&
    other.flagsOn == flagsOn &&
    other.switchesOn == switchesOn &&
    _deepEquality.equals(other.sources, sources);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (pendingChanges.hashCode) +
    (draftsWaiting.hashCode) +
    (sentThisWeek.hashCode) +
    (flagsOn.hashCode) +
    (switchesOn.hashCode) +
    (sources.hashCode);

  @override
  String toString() => 'OpsSummary[pendingChanges=$pendingChanges, draftsWaiting=$draftsWaiting, sentThisWeek=$sentThisWeek, flagsOn=$flagsOn, switchesOn=$switchesOn, sources=$sources]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'pendingChanges'] = this.pendingChanges;
      json[r'draftsWaiting'] = this.draftsWaiting;
      json[r'sentThisWeek'] = this.sentThisWeek;
      json[r'flagsOn'] = this.flagsOn;
      json[r'switchesOn'] = this.switchesOn;
      json[r'sources'] = this.sources;
    return json;
  }

  /// Returns a new [OpsSummary] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static OpsSummary? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "OpsSummary[$key]" is missing from JSON.');
        });
        assert(json[r'pendingChanges'] != null, 'Required key "OpsSummary[pendingChanges]" has a null value in JSON.');
        assert(json[r'draftsWaiting'] != null, 'Required key "OpsSummary[draftsWaiting]" has a null value in JSON.');
        assert(json[r'sentThisWeek'] != null, 'Required key "OpsSummary[sentThisWeek]" has a null value in JSON.');
        assert(json[r'flagsOn'] != null, 'Required key "OpsSummary[flagsOn]" has a null value in JSON.');
        assert(json[r'switchesOn'] != null, 'Required key "OpsSummary[switchesOn]" has a null value in JSON.');
        assert(json[r'sources'] != null, 'Required key "OpsSummary[sources]" has a null value in JSON.');
        return true;
      }());

      return OpsSummary(
        pendingChanges: mapValueOfType<int>(json, r'pendingChanges')!,
        draftsWaiting: mapValueOfType<int>(json, r'draftsWaiting')!,
        sentThisWeek: mapValueOfType<int>(json, r'sentThisWeek')!,
        flagsOn: mapValueOfType<int>(json, r'flagsOn')!,
        switchesOn: mapValueOfType<int>(json, r'switchesOn')!,
        sources: OpsSummarySourcesInner.listFromJson(json[r'sources']),
      );
    }
    return null;
  }

  static List<OpsSummary> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <OpsSummary>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = OpsSummary.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, OpsSummary> mapFromJson(dynamic json) {
    final map = <String, OpsSummary>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = OpsSummary.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of OpsSummary-objects as value to a dart map
  static Map<String, List<OpsSummary>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<OpsSummary>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = OpsSummary.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'pendingChanges',
    'draftsWaiting',
    'sentThisWeek',
    'flagsOn',
    'switchesOn',
    'sources',
  };
}

