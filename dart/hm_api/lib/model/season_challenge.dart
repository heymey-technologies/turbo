//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SeasonChallenge {
  /// Returns a new [SeasonChallenge] instance.
  SeasonChallenge({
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
    required this.id,
    required this.slug,
    required this.setName,
    required this.status,
    required this.phase,
    required this.activeQuestions,
    required this.started,
    required this.submitted,
    required this.passed,
    required this.codesIssued,
    required this.codesRedeemed,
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

  String id;

  String slug;

  String setName;

  ChallengeStatus status;

  ChallengePhase phase;

  int activeQuestions;

  int started;

  int submitted;

  int passed;

  int codesIssued;

  int codesRedeemed;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SeasonChallenge &&
    other.name == name &&
    other.venueTag == venueTag &&
    other.startsAt == startsAt &&
    other.endsAt == endsAt &&
    other.passPercent == passPercent &&
    other.questionCount == questionCount &&
    other.timeLimitSeconds == timeLimitSeconds &&
    other.blockScreenshots == blockScreenshots &&
    other.maxLeaves == maxLeaves &&
    other.codePrefix == codePrefix &&
    other.id == id &&
    other.slug == slug &&
    other.setName == setName &&
    other.status == status &&
    other.phase == phase &&
    other.activeQuestions == activeQuestions &&
    other.started == started &&
    other.submitted == submitted &&
    other.passed == passed &&
    other.codesIssued == codesIssued &&
    other.codesRedeemed == codesRedeemed;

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
    (codePrefix.hashCode) +
    (id.hashCode) +
    (slug.hashCode) +
    (setName.hashCode) +
    (status.hashCode) +
    (phase.hashCode) +
    (activeQuestions.hashCode) +
    (started.hashCode) +
    (submitted.hashCode) +
    (passed.hashCode) +
    (codesIssued.hashCode) +
    (codesRedeemed.hashCode);

  @override
  String toString() => 'SeasonChallenge[name=$name, venueTag=$venueTag, startsAt=$startsAt, endsAt=$endsAt, passPercent=$passPercent, questionCount=$questionCount, timeLimitSeconds=$timeLimitSeconds, blockScreenshots=$blockScreenshots, maxLeaves=$maxLeaves, codePrefix=$codePrefix, id=$id, slug=$slug, setName=$setName, status=$status, phase=$phase, activeQuestions=$activeQuestions, started=$started, submitted=$submitted, passed=$passed, codesIssued=$codesIssued, codesRedeemed=$codesRedeemed]';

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
      json[r'id'] = this.id;
      json[r'slug'] = this.slug;
      json[r'setName'] = this.setName;
      json[r'status'] = this.status;
      json[r'phase'] = this.phase;
      json[r'activeQuestions'] = this.activeQuestions;
      json[r'started'] = this.started;
      json[r'submitted'] = this.submitted;
      json[r'passed'] = this.passed;
      json[r'codesIssued'] = this.codesIssued;
      json[r'codesRedeemed'] = this.codesRedeemed;
    return json;
  }

  /// Returns a new [SeasonChallenge] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SeasonChallenge? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SeasonChallenge[$key]" is missing from JSON.');
        });
        assert(json[r'name'] != null, 'Required key "SeasonChallenge[name]" has a null value in JSON.');
        assert(json[r'venueTag'] != null, 'Required key "SeasonChallenge[venueTag]" has a null value in JSON.');
        assert(json[r'startsAt'] != null, 'Required key "SeasonChallenge[startsAt]" has a null value in JSON.');
        assert(json[r'endsAt'] != null, 'Required key "SeasonChallenge[endsAt]" has a null value in JSON.');
        assert(json[r'passPercent'] != null, 'Required key "SeasonChallenge[passPercent]" has a null value in JSON.');
        assert(json[r'questionCount'] != null, 'Required key "SeasonChallenge[questionCount]" has a null value in JSON.');
        assert(json[r'timeLimitSeconds'] != null, 'Required key "SeasonChallenge[timeLimitSeconds]" has a null value in JSON.');
        assert(json[r'blockScreenshots'] != null, 'Required key "SeasonChallenge[blockScreenshots]" has a null value in JSON.');
        assert(json[r'maxLeaves'] != null, 'Required key "SeasonChallenge[maxLeaves]" has a null value in JSON.');
        assert(json[r'codePrefix'] != null, 'Required key "SeasonChallenge[codePrefix]" has a null value in JSON.');
        assert(json[r'id'] != null, 'Required key "SeasonChallenge[id]" has a null value in JSON.');
        assert(json[r'slug'] != null, 'Required key "SeasonChallenge[slug]" has a null value in JSON.');
        assert(json[r'setName'] != null, 'Required key "SeasonChallenge[setName]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "SeasonChallenge[status]" has a null value in JSON.');
        assert(json[r'phase'] != null, 'Required key "SeasonChallenge[phase]" has a null value in JSON.');
        assert(json[r'activeQuestions'] != null, 'Required key "SeasonChallenge[activeQuestions]" has a null value in JSON.');
        assert(json[r'started'] != null, 'Required key "SeasonChallenge[started]" has a null value in JSON.');
        assert(json[r'submitted'] != null, 'Required key "SeasonChallenge[submitted]" has a null value in JSON.');
        assert(json[r'passed'] != null, 'Required key "SeasonChallenge[passed]" has a null value in JSON.');
        assert(json[r'codesIssued'] != null, 'Required key "SeasonChallenge[codesIssued]" has a null value in JSON.');
        assert(json[r'codesRedeemed'] != null, 'Required key "SeasonChallenge[codesRedeemed]" has a null value in JSON.');
        return true;
      }());

      return SeasonChallenge(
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
        id: mapValueOfType<String>(json, r'id')!,
        slug: mapValueOfType<String>(json, r'slug')!,
        setName: mapValueOfType<String>(json, r'setName')!,
        status: ChallengeStatus.fromJson(json[r'status'])!,
        phase: ChallengePhase.fromJson(json[r'phase'])!,
        activeQuestions: mapValueOfType<int>(json, r'activeQuestions')!,
        started: mapValueOfType<int>(json, r'started')!,
        submitted: mapValueOfType<int>(json, r'submitted')!,
        passed: mapValueOfType<int>(json, r'passed')!,
        codesIssued: mapValueOfType<int>(json, r'codesIssued')!,
        codesRedeemed: mapValueOfType<int>(json, r'codesRedeemed')!,
      );
    }
    return null;
  }

  static List<SeasonChallenge> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SeasonChallenge>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SeasonChallenge.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SeasonChallenge> mapFromJson(dynamic json) {
    final map = <String, SeasonChallenge>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SeasonChallenge.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SeasonChallenge-objects as value to a dart map
  static Map<String, List<SeasonChallenge>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SeasonChallenge>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SeasonChallenge.listFromJson(entry.value, growable: growable,);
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
    'id',
    'slug',
    'setName',
    'status',
    'phase',
    'activeQuestions',
    'started',
    'submitted',
    'passed',
    'codesIssued',
    'codesRedeemed',
  };
}

