//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskPaperCoverageTotals {
  /// Returns a new [DeskPaperCoverageTotals] instance.
  DeskPaperCoverageTotals({
    required this.found,
    required this.papersFound,
    required this.keysFound,
    required this.downloaded,
    required this.parsed,
    required this.drafted,
    required this.approved,
    required this.live,
  });

  int found;

  int papersFound;

  int keysFound;

  int downloaded;

  int parsed;

  int drafted;

  int approved;

  int live;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskPaperCoverageTotals &&
    other.found == found &&
    other.papersFound == papersFound &&
    other.keysFound == keysFound &&
    other.downloaded == downloaded &&
    other.parsed == parsed &&
    other.drafted == drafted &&
    other.approved == approved &&
    other.live == live;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (found.hashCode) +
    (papersFound.hashCode) +
    (keysFound.hashCode) +
    (downloaded.hashCode) +
    (parsed.hashCode) +
    (drafted.hashCode) +
    (approved.hashCode) +
    (live.hashCode);

  @override
  String toString() => 'DeskPaperCoverageTotals[found=$found, papersFound=$papersFound, keysFound=$keysFound, downloaded=$downloaded, parsed=$parsed, drafted=$drafted, approved=$approved, live=$live]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'found'] = this.found;
      json[r'papersFound'] = this.papersFound;
      json[r'keysFound'] = this.keysFound;
      json[r'downloaded'] = this.downloaded;
      json[r'parsed'] = this.parsed;
      json[r'drafted'] = this.drafted;
      json[r'approved'] = this.approved;
      json[r'live'] = this.live;
    return json;
  }

  /// Returns a new [DeskPaperCoverageTotals] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskPaperCoverageTotals? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskPaperCoverageTotals[$key]" is missing from JSON.');
        });
        assert(json[r'found'] != null, 'Required key "DeskPaperCoverageTotals[found]" has a null value in JSON.');
        assert(json[r'papersFound'] != null, 'Required key "DeskPaperCoverageTotals[papersFound]" has a null value in JSON.');
        assert(json[r'keysFound'] != null, 'Required key "DeskPaperCoverageTotals[keysFound]" has a null value in JSON.');
        assert(json[r'downloaded'] != null, 'Required key "DeskPaperCoverageTotals[downloaded]" has a null value in JSON.');
        assert(json[r'parsed'] != null, 'Required key "DeskPaperCoverageTotals[parsed]" has a null value in JSON.');
        assert(json[r'drafted'] != null, 'Required key "DeskPaperCoverageTotals[drafted]" has a null value in JSON.');
        assert(json[r'approved'] != null, 'Required key "DeskPaperCoverageTotals[approved]" has a null value in JSON.');
        assert(json[r'live'] != null, 'Required key "DeskPaperCoverageTotals[live]" has a null value in JSON.');
        return true;
      }());

      return DeskPaperCoverageTotals(
        found: mapValueOfType<int>(json, r'found')!,
        papersFound: mapValueOfType<int>(json, r'papersFound')!,
        keysFound: mapValueOfType<int>(json, r'keysFound')!,
        downloaded: mapValueOfType<int>(json, r'downloaded')!,
        parsed: mapValueOfType<int>(json, r'parsed')!,
        drafted: mapValueOfType<int>(json, r'drafted')!,
        approved: mapValueOfType<int>(json, r'approved')!,
        live: mapValueOfType<int>(json, r'live')!,
      );
    }
    return null;
  }

  static List<DeskPaperCoverageTotals> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperCoverageTotals>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperCoverageTotals.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskPaperCoverageTotals> mapFromJson(dynamic json) {
    final map = <String, DeskPaperCoverageTotals>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskPaperCoverageTotals.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskPaperCoverageTotals-objects as value to a dart map
  static Map<String, List<DeskPaperCoverageTotals>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskPaperCoverageTotals>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskPaperCoverageTotals.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'found',
    'papersFound',
    'keysFound',
    'downloaded',
    'parsed',
    'drafted',
    'approved',
    'live',
  };
}

