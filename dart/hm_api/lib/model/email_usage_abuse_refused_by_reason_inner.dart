//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class EmailUsageAbuseRefusedByReasonInner {
  /// Returns a new [EmailUsageAbuseRefusedByReasonInner] instance.
  EmailUsageAbuseRefusedByReasonInner({
    required this.reason,
    required this.today,
    required this.last7Days,
  });

  String reason;

  int today;

  int last7Days;

  @override
  bool operator ==(Object other) => identical(this, other) || other is EmailUsageAbuseRefusedByReasonInner &&
    other.reason == reason &&
    other.today == today &&
    other.last7Days == last7Days;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (reason.hashCode) +
    (today.hashCode) +
    (last7Days.hashCode);

  @override
  String toString() => 'EmailUsageAbuseRefusedByReasonInner[reason=$reason, today=$today, last7Days=$last7Days]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'reason'] = this.reason;
      json[r'today'] = this.today;
      json[r'last7Days'] = this.last7Days;
    return json;
  }

  /// Returns a new [EmailUsageAbuseRefusedByReasonInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static EmailUsageAbuseRefusedByReasonInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "EmailUsageAbuseRefusedByReasonInner[$key]" is missing from JSON.');
        });
        assert(json[r'reason'] != null, 'Required key "EmailUsageAbuseRefusedByReasonInner[reason]" has a null value in JSON.');
        assert(json[r'today'] != null, 'Required key "EmailUsageAbuseRefusedByReasonInner[today]" has a null value in JSON.');
        assert(json[r'last7Days'] != null, 'Required key "EmailUsageAbuseRefusedByReasonInner[last7Days]" has a null value in JSON.');
        return true;
      }());

      return EmailUsageAbuseRefusedByReasonInner(
        reason: mapValueOfType<String>(json, r'reason')!,
        today: mapValueOfType<int>(json, r'today')!,
        last7Days: mapValueOfType<int>(json, r'last7Days')!,
      );
    }
    return null;
  }

  static List<EmailUsageAbuseRefusedByReasonInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <EmailUsageAbuseRefusedByReasonInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = EmailUsageAbuseRefusedByReasonInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, EmailUsageAbuseRefusedByReasonInner> mapFromJson(dynamic json) {
    final map = <String, EmailUsageAbuseRefusedByReasonInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = EmailUsageAbuseRefusedByReasonInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of EmailUsageAbuseRefusedByReasonInner-objects as value to a dart map
  static Map<String, List<EmailUsageAbuseRefusedByReasonInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<EmailUsageAbuseRefusedByReasonInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = EmailUsageAbuseRefusedByReasonInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'reason',
    'today',
    'last7Days',
  };
}

