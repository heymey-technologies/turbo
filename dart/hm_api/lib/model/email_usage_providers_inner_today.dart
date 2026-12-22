//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class EmailUsageProvidersInnerToday {
  /// Returns a new [EmailUsageProvidersInnerToday] instance.
  EmailUsageProvidersInnerToday({
    required this.sent,
    required this.failed,
    required this.quotaExhausted,
    required this.skipped,
  });

  int sent;

  int failed;

  int quotaExhausted;

  int skipped;

  @override
  bool operator ==(Object other) => identical(this, other) || other is EmailUsageProvidersInnerToday &&
    other.sent == sent &&
    other.failed == failed &&
    other.quotaExhausted == quotaExhausted &&
    other.skipped == skipped;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (sent.hashCode) +
    (failed.hashCode) +
    (quotaExhausted.hashCode) +
    (skipped.hashCode);

  @override
  String toString() => 'EmailUsageProvidersInnerToday[sent=$sent, failed=$failed, quotaExhausted=$quotaExhausted, skipped=$skipped]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'sent'] = this.sent;
      json[r'failed'] = this.failed;
      json[r'quotaExhausted'] = this.quotaExhausted;
      json[r'skipped'] = this.skipped;
    return json;
  }

  /// Returns a new [EmailUsageProvidersInnerToday] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static EmailUsageProvidersInnerToday? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "EmailUsageProvidersInnerToday[$key]" is missing from JSON.');
        });
        assert(json[r'sent'] != null, 'Required key "EmailUsageProvidersInnerToday[sent]" has a null value in JSON.');
        assert(json[r'failed'] != null, 'Required key "EmailUsageProvidersInnerToday[failed]" has a null value in JSON.');
        assert(json[r'quotaExhausted'] != null, 'Required key "EmailUsageProvidersInnerToday[quotaExhausted]" has a null value in JSON.');
        assert(json[r'skipped'] != null, 'Required key "EmailUsageProvidersInnerToday[skipped]" has a null value in JSON.');
        return true;
      }());

      return EmailUsageProvidersInnerToday(
        sent: mapValueOfType<int>(json, r'sent')!,
        failed: mapValueOfType<int>(json, r'failed')!,
        quotaExhausted: mapValueOfType<int>(json, r'quotaExhausted')!,
        skipped: mapValueOfType<int>(json, r'skipped')!,
      );
    }
    return null;
  }

  static List<EmailUsageProvidersInnerToday> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <EmailUsageProvidersInnerToday>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = EmailUsageProvidersInnerToday.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, EmailUsageProvidersInnerToday> mapFromJson(dynamic json) {
    final map = <String, EmailUsageProvidersInnerToday>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = EmailUsageProvidersInnerToday.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of EmailUsageProvidersInnerToday-objects as value to a dart map
  static Map<String, List<EmailUsageProvidersInnerToday>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<EmailUsageProvidersInnerToday>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = EmailUsageProvidersInnerToday.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'sent',
    'failed',
    'quotaExhausted',
    'skipped',
  };
}

