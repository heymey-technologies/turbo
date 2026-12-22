//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class StallStats {
  /// Returns a new [StallStats] instance.
  StallStats({
    required this.challengesStarted,
    required this.challengesSubmitted,
    required this.challengesPassed,
    required this.codesIssued,
    required this.checklistChallengeDone,
    required this.checklistPostDone,
    required this.codesRedeemed,
    this.recentRedemptions = const [],
    this.leaderboard = const [],
  });

  /// Minimum value: 0
  int challengesStarted;

  /// Minimum value: 0
  int challengesSubmitted;

  /// Minimum value: 0
  int challengesPassed;

  /// Minimum value: 0
  int codesIssued;

  /// Minimum value: 0
  int checklistChallengeDone;

  /// Minimum value: 0
  int checklistPostDone;

  /// Minimum value: 0
  int codesRedeemed;

  List<StallStatsRecentRedemptionsInner> recentRedemptions;

  List<StallStatsLeaderboardInner> leaderboard;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StallStats &&
    other.challengesStarted == challengesStarted &&
    other.challengesSubmitted == challengesSubmitted &&
    other.challengesPassed == challengesPassed &&
    other.codesIssued == codesIssued &&
    other.checklistChallengeDone == checklistChallengeDone &&
    other.checklistPostDone == checklistPostDone &&
    other.codesRedeemed == codesRedeemed &&
    _deepEquality.equals(other.recentRedemptions, recentRedemptions) &&
    _deepEquality.equals(other.leaderboard, leaderboard);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (challengesStarted.hashCode) +
    (challengesSubmitted.hashCode) +
    (challengesPassed.hashCode) +
    (codesIssued.hashCode) +
    (checklistChallengeDone.hashCode) +
    (checklistPostDone.hashCode) +
    (codesRedeemed.hashCode) +
    (recentRedemptions.hashCode) +
    (leaderboard.hashCode);

  @override
  String toString() => 'StallStats[challengesStarted=$challengesStarted, challengesSubmitted=$challengesSubmitted, challengesPassed=$challengesPassed, codesIssued=$codesIssued, checklistChallengeDone=$checklistChallengeDone, checklistPostDone=$checklistPostDone, codesRedeemed=$codesRedeemed, recentRedemptions=$recentRedemptions, leaderboard=$leaderboard]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'challengesStarted'] = this.challengesStarted;
      json[r'challengesSubmitted'] = this.challengesSubmitted;
      json[r'challengesPassed'] = this.challengesPassed;
      json[r'codesIssued'] = this.codesIssued;
      json[r'checklistChallengeDone'] = this.checklistChallengeDone;
      json[r'checklistPostDone'] = this.checklistPostDone;
      json[r'codesRedeemed'] = this.codesRedeemed;
      json[r'recentRedemptions'] = this.recentRedemptions;
      json[r'leaderboard'] = this.leaderboard;
    return json;
  }

  /// Returns a new [StallStats] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StallStats? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "StallStats[$key]" is missing from JSON.');
        });
        assert(json[r'challengesStarted'] != null, 'Required key "StallStats[challengesStarted]" has a null value in JSON.');
        assert(json[r'challengesSubmitted'] != null, 'Required key "StallStats[challengesSubmitted]" has a null value in JSON.');
        assert(json[r'challengesPassed'] != null, 'Required key "StallStats[challengesPassed]" has a null value in JSON.');
        assert(json[r'codesIssued'] != null, 'Required key "StallStats[codesIssued]" has a null value in JSON.');
        assert(json[r'checklistChallengeDone'] != null, 'Required key "StallStats[checklistChallengeDone]" has a null value in JSON.');
        assert(json[r'checklistPostDone'] != null, 'Required key "StallStats[checklistPostDone]" has a null value in JSON.');
        assert(json[r'codesRedeemed'] != null, 'Required key "StallStats[codesRedeemed]" has a null value in JSON.');
        assert(json[r'recentRedemptions'] != null, 'Required key "StallStats[recentRedemptions]" has a null value in JSON.');
        assert(json[r'leaderboard'] != null, 'Required key "StallStats[leaderboard]" has a null value in JSON.');
        return true;
      }());

      return StallStats(
        challengesStarted: mapValueOfType<int>(json, r'challengesStarted')!,
        challengesSubmitted: mapValueOfType<int>(json, r'challengesSubmitted')!,
        challengesPassed: mapValueOfType<int>(json, r'challengesPassed')!,
        codesIssued: mapValueOfType<int>(json, r'codesIssued')!,
        checklistChallengeDone: mapValueOfType<int>(json, r'checklistChallengeDone')!,
        checklistPostDone: mapValueOfType<int>(json, r'checklistPostDone')!,
        codesRedeemed: mapValueOfType<int>(json, r'codesRedeemed')!,
        recentRedemptions: StallStatsRecentRedemptionsInner.listFromJson(json[r'recentRedemptions']),
        leaderboard: StallStatsLeaderboardInner.listFromJson(json[r'leaderboard']),
      );
    }
    return null;
  }

  static List<StallStats> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StallStats>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StallStats.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StallStats> mapFromJson(dynamic json) {
    final map = <String, StallStats>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StallStats.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StallStats-objects as value to a dart map
  static Map<String, List<StallStats>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StallStats>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StallStats.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'challengesStarted',
    'challengesSubmitted',
    'challengesPassed',
    'codesIssued',
    'checklistChallengeDone',
    'checklistPostDone',
    'codesRedeemed',
    'recentRedemptions',
    'leaderboard',
  };
}

