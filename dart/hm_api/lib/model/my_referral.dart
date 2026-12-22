//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class MyReferral {
  /// Returns a new [MyReferral] instance.
  MyReferral({
    required this.code,
    required this.link,
    required this.rewardPoints,
    required this.daysToQualify,
    required this.monthlyCap,
    required this.claimWindowDays,
    required this.joined,
    required this.qualified,
    required this.pointsEarned,
    this.invites = const [],
    required this.invitedBy,
  });

  String code;

  String link;

  int rewardPoints;

  int daysToQualify;

  int monthlyCap;

  int claimWindowDays;

  int joined;

  int qualified;

  int pointsEarned;

  List<MyReferralInvitesInner> invites;

  MyReferralInvitedBy? invitedBy;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MyReferral &&
    other.code == code &&
    other.link == link &&
    other.rewardPoints == rewardPoints &&
    other.daysToQualify == daysToQualify &&
    other.monthlyCap == monthlyCap &&
    other.claimWindowDays == claimWindowDays &&
    other.joined == joined &&
    other.qualified == qualified &&
    other.pointsEarned == pointsEarned &&
    _deepEquality.equals(other.invites, invites) &&
    other.invitedBy == invitedBy;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (code.hashCode) +
    (link.hashCode) +
    (rewardPoints.hashCode) +
    (daysToQualify.hashCode) +
    (monthlyCap.hashCode) +
    (claimWindowDays.hashCode) +
    (joined.hashCode) +
    (qualified.hashCode) +
    (pointsEarned.hashCode) +
    (invites.hashCode) +
    (invitedBy.hashCode);

  @override
  String toString() => 'MyReferral[code=$code, link=$link, rewardPoints=$rewardPoints, daysToQualify=$daysToQualify, monthlyCap=$monthlyCap, claimWindowDays=$claimWindowDays, joined=$joined, qualified=$qualified, pointsEarned=$pointsEarned, invites=$invites, invitedBy=$invitedBy]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'code'] = this.code;
      json[r'link'] = this.link;
      json[r'rewardPoints'] = this.rewardPoints;
      json[r'daysToQualify'] = this.daysToQualify;
      json[r'monthlyCap'] = this.monthlyCap;
      json[r'claimWindowDays'] = this.claimWindowDays;
      json[r'joined'] = this.joined;
      json[r'qualified'] = this.qualified;
      json[r'pointsEarned'] = this.pointsEarned;
      json[r'invites'] = this.invites;
      json[r'invitedBy'] = this.invitedBy;
    return json;
  }

  /// Returns a new [MyReferral] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MyReferral? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "MyReferral[$key]" is missing from JSON.');
        });
        assert(json[r'code'] != null, 'Required key "MyReferral[code]" has a null value in JSON.');
        assert(json[r'link'] != null, 'Required key "MyReferral[link]" has a null value in JSON.');
        assert(json[r'rewardPoints'] != null, 'Required key "MyReferral[rewardPoints]" has a null value in JSON.');
        assert(json[r'daysToQualify'] != null, 'Required key "MyReferral[daysToQualify]" has a null value in JSON.');
        assert(json[r'monthlyCap'] != null, 'Required key "MyReferral[monthlyCap]" has a null value in JSON.');
        assert(json[r'claimWindowDays'] != null, 'Required key "MyReferral[claimWindowDays]" has a null value in JSON.');
        assert(json[r'joined'] != null, 'Required key "MyReferral[joined]" has a null value in JSON.');
        assert(json[r'qualified'] != null, 'Required key "MyReferral[qualified]" has a null value in JSON.');
        assert(json[r'pointsEarned'] != null, 'Required key "MyReferral[pointsEarned]" has a null value in JSON.');
        assert(json[r'invites'] != null, 'Required key "MyReferral[invites]" has a null value in JSON.');
        return true;
      }());

      return MyReferral(
        code: mapValueOfType<String>(json, r'code')!,
        link: mapValueOfType<String>(json, r'link')!,
        rewardPoints: mapValueOfType<int>(json, r'rewardPoints')!,
        daysToQualify: mapValueOfType<int>(json, r'daysToQualify')!,
        monthlyCap: mapValueOfType<int>(json, r'monthlyCap')!,
        claimWindowDays: mapValueOfType<int>(json, r'claimWindowDays')!,
        joined: mapValueOfType<int>(json, r'joined')!,
        qualified: mapValueOfType<int>(json, r'qualified')!,
        pointsEarned: mapValueOfType<int>(json, r'pointsEarned')!,
        invites: MyReferralInvitesInner.listFromJson(json[r'invites']),
        invitedBy: MyReferralInvitedBy.fromJson(json[r'invitedBy']),
      );
    }
    return null;
  }

  static List<MyReferral> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MyReferral>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MyReferral.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MyReferral> mapFromJson(dynamic json) {
    final map = <String, MyReferral>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MyReferral.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MyReferral-objects as value to a dart map
  static Map<String, List<MyReferral>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MyReferral>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MyReferral.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'code',
    'link',
    'rewardPoints',
    'daysToQualify',
    'monthlyCap',
    'claimWindowDays',
    'joined',
    'qualified',
    'pointsEarned',
    'invites',
    'invitedBy',
  };
}

