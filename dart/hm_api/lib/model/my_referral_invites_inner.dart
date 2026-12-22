//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class MyReferralInvitesInner {
  /// Returns a new [MyReferralInvitesInner] instance.
  MyReferralInvitesInner({
    required this.status,
    required this.studyDays,
    required this.joinedAt,
  });

  InviteStatus status;

  int studyDays;

  DateTime joinedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MyReferralInvitesInner &&
    other.status == status &&
    other.studyDays == studyDays &&
    other.joinedAt == joinedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (status.hashCode) +
    (studyDays.hashCode) +
    (joinedAt.hashCode);

  @override
  String toString() => 'MyReferralInvitesInner[status=$status, studyDays=$studyDays, joinedAt=$joinedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'status'] = this.status;
      json[r'studyDays'] = this.studyDays;
      json[r'joinedAt'] = this.joinedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [MyReferralInvitesInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MyReferralInvitesInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "MyReferralInvitesInner[$key]" is missing from JSON.');
        });
        assert(json[r'status'] != null, 'Required key "MyReferralInvitesInner[status]" has a null value in JSON.');
        assert(json[r'studyDays'] != null, 'Required key "MyReferralInvitesInner[studyDays]" has a null value in JSON.');
        assert(json[r'joinedAt'] != null, 'Required key "MyReferralInvitesInner[joinedAt]" has a null value in JSON.');
        return true;
      }());

      return MyReferralInvitesInner(
        status: InviteStatus.fromJson(json[r'status'])!,
        studyDays: mapValueOfType<int>(json, r'studyDays')!,
        joinedAt: mapDateTime(json, r'joinedAt', r'')!,
      );
    }
    return null;
  }

  static List<MyReferralInvitesInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MyReferralInvitesInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MyReferralInvitesInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MyReferralInvitesInner> mapFromJson(dynamic json) {
    final map = <String, MyReferralInvitesInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MyReferralInvitesInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MyReferralInvitesInner-objects as value to a dart map
  static Map<String, List<MyReferralInvitesInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MyReferralInvitesInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MyReferralInvitesInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'status',
    'studyDays',
    'joinedAt',
  };
}

