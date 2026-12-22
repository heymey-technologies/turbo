//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ChallengeBody {
  /// Returns a new [ChallengeBody] instance.
  ChallengeBody({
    required this.name,
    required this.venueTag,
    required this.startsAt,
    required this.endsAt,
    required this.passPercent,
    required this.questionCount,
    required this.timeLimitSeconds,
    required this.blockScreenshots,
    required this.maxLeaves,
    required this.codePrefix,
  });

  String name;

  String venueTag;

  DateTime startsAt;

  DateTime endsAt;

  /// Minimum value: 1
  /// Maximum value: 100
  int passPercent;

  /// Minimum value: 3
  /// Maximum value: 50
  int questionCount;

  /// Minimum value: 15
  /// Maximum value: 3600
  int timeLimitSeconds;

  bool blockScreenshots;

  /// Minimum value: 0
  /// Maximum value: 10
  int maxLeaves;

  String codePrefix;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ChallengeBody &&
    other.name == name &&
    other.venueTag == venueTag &&
    other.startsAt == startsAt &&
    other.endsAt == endsAt &&
    other.passPercent == passPercent &&
    other.questionCount == questionCount &&
    other.timeLimitSeconds == timeLimitSeconds &&
    other.blockScreenshots == blockScreenshots &&
    other.maxLeaves == maxLeaves &&
    other.codePrefix == codePrefix;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (name.hashCode) +
    (venueTag.hashCode) +
    (startsAt.hashCode) +
    (endsAt.hashCode) +
    (passPercent.hashCode) +
    (questionCount.hashCode) +
    (timeLimitSeconds.hashCode) +
    (blockScreenshots.hashCode) +
    (maxLeaves.hashCode) +
    (codePrefix.hashCode);

  @override
  String toString() => 'ChallengeBody[name=$name, venueTag=$venueTag, startsAt=$startsAt, endsAt=$endsAt, passPercent=$passPercent, questionCount=$questionCount, timeLimitSeconds=$timeLimitSeconds, blockScreenshots=$blockScreenshots, maxLeaves=$maxLeaves, codePrefix=$codePrefix]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'name'] = this.name;
      json[r'venueTag'] = this.venueTag;
      json[r'startsAt'] = this.startsAt.toUtc().toIso8601String();
      json[r'endsAt'] = this.endsAt.toUtc().toIso8601String();
      json[r'passPercent'] = this.passPercent;
      json[r'questionCount'] = this.questionCount;
      json[r'timeLimitSeconds'] = this.timeLimitSeconds;
      json[r'blockScreenshots'] = this.blockScreenshots;
      json[r'maxLeaves'] = this.maxLeaves;
      json[r'codePrefix'] = this.codePrefix;
    return json;
  }

  /// Returns a new [ChallengeBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ChallengeBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ChallengeBody[$key]" is missing from JSON.');
        });
        assert(json[r'name'] != null, 'Required key "ChallengeBody[name]" has a null value in JSON.');
        assert(json[r'venueTag'] != null, 'Required key "ChallengeBody[venueTag]" has a null value in JSON.');
        assert(json[r'startsAt'] != null, 'Required key "ChallengeBody[startsAt]" has a null value in JSON.');
        assert(json[r'endsAt'] != null, 'Required key "ChallengeBody[endsAt]" has a null value in JSON.');
        assert(json[r'passPercent'] != null, 'Required key "ChallengeBody[passPercent]" has a null value in JSON.');
        assert(json[r'questionCount'] != null, 'Required key "ChallengeBody[questionCount]" has a null value in JSON.');
        assert(json[r'timeLimitSeconds'] != null, 'Required key "ChallengeBody[timeLimitSeconds]" has a null value in JSON.');
        assert(json[r'blockScreenshots'] != null, 'Required key "ChallengeBody[blockScreenshots]" has a null value in JSON.');
        assert(json[r'maxLeaves'] != null, 'Required key "ChallengeBody[maxLeaves]" has a null value in JSON.');
        assert(json[r'codePrefix'] != null, 'Required key "ChallengeBody[codePrefix]" has a null value in JSON.');
        return true;
      }());

      return ChallengeBody(
        name: mapValueOfType<String>(json, r'name')!,
        venueTag: mapValueOfType<String>(json, r'venueTag')!,
        startsAt: mapDateTime(json, r'startsAt', r'')!,
        endsAt: mapDateTime(json, r'endsAt', r'')!,
        passPercent: mapValueOfType<int>(json, r'passPercent')!,
        questionCount: mapValueOfType<int>(json, r'questionCount')!,
        timeLimitSeconds: mapValueOfType<int>(json, r'timeLimitSeconds')!,
        blockScreenshots: mapValueOfType<bool>(json, r'blockScreenshots')!,
        maxLeaves: mapValueOfType<int>(json, r'maxLeaves')!,
        codePrefix: mapValueOfType<String>(json, r'codePrefix')!,
      );
    }
    return null;
  }

  static List<ChallengeBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChallengeBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChallengeBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ChallengeBody> mapFromJson(dynamic json) {
    final map = <String, ChallengeBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ChallengeBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ChallengeBody-objects as value to a dart map
  static Map<String, List<ChallengeBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ChallengeBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ChallengeBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'name',
    'venueTag',
    'startsAt',
    'endsAt',
    'passPercent',
    'questionCount',
    'timeLimitSeconds',
    'blockScreenshots',
    'maxLeaves',
    'codePrefix',
  };
}

