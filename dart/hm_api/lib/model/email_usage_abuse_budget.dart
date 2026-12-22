//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class EmailUsageAbuseBudget {
  /// Returns a new [EmailUsageAbuseBudget] instance.
  EmailUsageAbuseBudget({
    required this.used,
    required this.limit,
    required this.percentUsed,
    required this.signupStopAt,
    required this.signupStopped,
  });

  int used;

  int limit;

  int? percentUsed;

  int signupStopAt;

  bool signupStopped;

  @override
  bool operator ==(Object other) => identical(this, other) || other is EmailUsageAbuseBudget &&
    other.used == used &&
    other.limit == limit &&
    other.percentUsed == percentUsed &&
    other.signupStopAt == signupStopAt &&
    other.signupStopped == signupStopped;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (used.hashCode) +
    (limit.hashCode) +
    (percentUsed == null ? 0 : percentUsed!.hashCode) +
    (signupStopAt.hashCode) +
    (signupStopped.hashCode);

  @override
  String toString() => 'EmailUsageAbuseBudget[used=$used, limit=$limit, percentUsed=$percentUsed, signupStopAt=$signupStopAt, signupStopped=$signupStopped]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'used'] = this.used;
      json[r'limit'] = this.limit;
    if (this.percentUsed != null) {
      json[r'percentUsed'] = this.percentUsed;
    } else {
      json[r'percentUsed'] = null;
    }
      json[r'signupStopAt'] = this.signupStopAt;
      json[r'signupStopped'] = this.signupStopped;
    return json;
  }

  /// Returns a new [EmailUsageAbuseBudget] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static EmailUsageAbuseBudget? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "EmailUsageAbuseBudget[$key]" is missing from JSON.');
        });
        assert(json[r'used'] != null, 'Required key "EmailUsageAbuseBudget[used]" has a null value in JSON.');
        assert(json[r'limit'] != null, 'Required key "EmailUsageAbuseBudget[limit]" has a null value in JSON.');
        assert(json[r'signupStopAt'] != null, 'Required key "EmailUsageAbuseBudget[signupStopAt]" has a null value in JSON.');
        assert(json[r'signupStopped'] != null, 'Required key "EmailUsageAbuseBudget[signupStopped]" has a null value in JSON.');
        return true;
      }());

      return EmailUsageAbuseBudget(
        used: mapValueOfType<int>(json, r'used')!,
        limit: mapValueOfType<int>(json, r'limit')!,
        percentUsed: mapValueOfType<int>(json, r'percentUsed'),
        signupStopAt: mapValueOfType<int>(json, r'signupStopAt')!,
        signupStopped: mapValueOfType<bool>(json, r'signupStopped')!,
      );
    }
    return null;
  }

  static List<EmailUsageAbuseBudget> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <EmailUsageAbuseBudget>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = EmailUsageAbuseBudget.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, EmailUsageAbuseBudget> mapFromJson(dynamic json) {
    final map = <String, EmailUsageAbuseBudget>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = EmailUsageAbuseBudget.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of EmailUsageAbuseBudget-objects as value to a dart map
  static Map<String, List<EmailUsageAbuseBudget>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<EmailUsageAbuseBudget>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = EmailUsageAbuseBudget.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'used',
    'limit',
    'percentUsed',
    'signupStopAt',
    'signupStopped',
  };
}

