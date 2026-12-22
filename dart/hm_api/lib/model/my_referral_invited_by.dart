//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class MyReferralInvitedBy {
  /// Returns a new [MyReferralInvitedBy] instance.
  MyReferralInvitedBy({
    required this.status,
    required this.studyDays,
  });

  InviteStatus status;

  int studyDays;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MyReferralInvitedBy &&
    other.status == status &&
    other.studyDays == studyDays;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (status.hashCode) +
    (studyDays.hashCode);

  @override
  String toString() => 'MyReferralInvitedBy[status=$status, studyDays=$studyDays]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'status'] = this.status;
      json[r'studyDays'] = this.studyDays;
    return json;
  }

  /// Returns a new [MyReferralInvitedBy] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MyReferralInvitedBy? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "MyReferralInvitedBy[$key]" is missing from JSON.');
        });
        assert(json[r'status'] != null, 'Required key "MyReferralInvitedBy[status]" has a null value in JSON.');
        assert(json[r'studyDays'] != null, 'Required key "MyReferralInvitedBy[studyDays]" has a null value in JSON.');
        return true;
      }());

      return MyReferralInvitedBy(
        status: InviteStatus.fromJson(json[r'status'])!,
        studyDays: mapValueOfType<int>(json, r'studyDays')!,
      );
    }
    return null;
  }

  static List<MyReferralInvitedBy> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MyReferralInvitedBy>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MyReferralInvitedBy.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MyReferralInvitedBy> mapFromJson(dynamic json) {
    final map = <String, MyReferralInvitedBy>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MyReferralInvitedBy.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MyReferralInvitedBy-objects as value to a dart map
  static Map<String, List<MyReferralInvitedBy>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MyReferralInvitedBy>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MyReferralInvitedBy.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'status',
    'studyDays',
  };
}

