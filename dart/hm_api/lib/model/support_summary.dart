//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SupportSummary {
  /// Returns a new [SupportSummary] instance.
  SupportSummary({
    required this.open,
    required this.waitingOnUs,
    required this.waitingOnUser,
    required this.solvedThisWeek,
    required this.mine,
    required this.unassigned,
    this.byCategory = const {},
    required this.medianFirstReplyMinutes,
  });

  int open;

  int waitingOnUs;

  int waitingOnUser;

  int solvedThisWeek;

  int mine;

  int unassigned;

  Map<String, int> byCategory;

  int? medianFirstReplyMinutes;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SupportSummary &&
    other.open == open &&
    other.waitingOnUs == waitingOnUs &&
    other.waitingOnUser == waitingOnUser &&
    other.solvedThisWeek == solvedThisWeek &&
    other.mine == mine &&
    other.unassigned == unassigned &&
    _deepEquality.equals(other.byCategory, byCategory) &&
    other.medianFirstReplyMinutes == medianFirstReplyMinutes;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (open.hashCode) +
    (waitingOnUs.hashCode) +
    (waitingOnUser.hashCode) +
    (solvedThisWeek.hashCode) +
    (mine.hashCode) +
    (unassigned.hashCode) +
    (byCategory.hashCode) +
    (medianFirstReplyMinutes == null ? 0 : medianFirstReplyMinutes!.hashCode);

  @override
  String toString() => 'SupportSummary[open=$open, waitingOnUs=$waitingOnUs, waitingOnUser=$waitingOnUser, solvedThisWeek=$solvedThisWeek, mine=$mine, unassigned=$unassigned, byCategory=$byCategory, medianFirstReplyMinutes=$medianFirstReplyMinutes]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'open'] = this.open;
      json[r'waitingOnUs'] = this.waitingOnUs;
      json[r'waitingOnUser'] = this.waitingOnUser;
      json[r'solvedThisWeek'] = this.solvedThisWeek;
      json[r'mine'] = this.mine;
      json[r'unassigned'] = this.unassigned;
      json[r'byCategory'] = this.byCategory;
    if (this.medianFirstReplyMinutes != null) {
      json[r'medianFirstReplyMinutes'] = this.medianFirstReplyMinutes;
    } else {
      json[r'medianFirstReplyMinutes'] = null;
    }
    return json;
  }

  /// Returns a new [SupportSummary] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SupportSummary? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SupportSummary[$key]" is missing from JSON.');
        });
        assert(json[r'open'] != null, 'Required key "SupportSummary[open]" has a null value in JSON.');
        assert(json[r'waitingOnUs'] != null, 'Required key "SupportSummary[waitingOnUs]" has a null value in JSON.');
        assert(json[r'waitingOnUser'] != null, 'Required key "SupportSummary[waitingOnUser]" has a null value in JSON.');
        assert(json[r'solvedThisWeek'] != null, 'Required key "SupportSummary[solvedThisWeek]" has a null value in JSON.');
        assert(json[r'mine'] != null, 'Required key "SupportSummary[mine]" has a null value in JSON.');
        assert(json[r'unassigned'] != null, 'Required key "SupportSummary[unassigned]" has a null value in JSON.');
        assert(json[r'byCategory'] != null, 'Required key "SupportSummary[byCategory]" has a null value in JSON.');
        return true;
      }());

      return SupportSummary(
        open: mapValueOfType<int>(json, r'open')!,
        waitingOnUs: mapValueOfType<int>(json, r'waitingOnUs')!,
        waitingOnUser: mapValueOfType<int>(json, r'waitingOnUser')!,
        solvedThisWeek: mapValueOfType<int>(json, r'solvedThisWeek')!,
        mine: mapValueOfType<int>(json, r'mine')!,
        unassigned: mapValueOfType<int>(json, r'unassigned')!,
        byCategory: mapCastOfType<String, int>(json, r'byCategory')!,
        medianFirstReplyMinutes: mapValueOfType<int>(json, r'medianFirstReplyMinutes'),
      );
    }
    return null;
  }

  static List<SupportSummary> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SupportSummary>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SupportSummary.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SupportSummary> mapFromJson(dynamic json) {
    final map = <String, SupportSummary>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SupportSummary.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SupportSummary-objects as value to a dart map
  static Map<String, List<SupportSummary>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SupportSummary>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SupportSummary.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'open',
    'waitingOnUs',
    'waitingOnUser',
    'solvedThisWeek',
    'mine',
    'unassigned',
    'byCategory',
    'medianFirstReplyMinutes',
  };
}

