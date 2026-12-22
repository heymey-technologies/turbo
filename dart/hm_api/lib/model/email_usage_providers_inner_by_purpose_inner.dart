//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class EmailUsageProvidersInnerByPurposeInner {
  /// Returns a new [EmailUsageProvidersInnerByPurposeInner] instance.
  EmailUsageProvidersInnerByPurposeInner({
    required this.sent,
    required this.failed,
    required this.quotaExhausted,
    required this.skipped,
    required this.purpose,
  });

  int sent;

  int failed;

  int quotaExhausted;

  int skipped;

  String purpose;

  @override
  bool operator ==(Object other) => identical(this, other) || other is EmailUsageProvidersInnerByPurposeInner &&
    other.sent == sent &&
    other.failed == failed &&
    other.quotaExhausted == quotaExhausted &&
    other.skipped == skipped &&
    other.purpose == purpose;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (sent.hashCode) +
    (failed.hashCode) +
    (quotaExhausted.hashCode) +
    (skipped.hashCode) +
    (purpose.hashCode);

  @override
  String toString() => 'EmailUsageProvidersInnerByPurposeInner[sent=$sent, failed=$failed, quotaExhausted=$quotaExhausted, skipped=$skipped, purpose=$purpose]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'sent'] = this.sent;
      json[r'failed'] = this.failed;
      json[r'quotaExhausted'] = this.quotaExhausted;
      json[r'skipped'] = this.skipped;
      json[r'purpose'] = this.purpose;
    return json;
  }

  /// Returns a new [EmailUsageProvidersInnerByPurposeInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static EmailUsageProvidersInnerByPurposeInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "EmailUsageProvidersInnerByPurposeInner[$key]" is missing from JSON.');
        });
        assert(json[r'sent'] != null, 'Required key "EmailUsageProvidersInnerByPurposeInner[sent]" has a null value in JSON.');
        assert(json[r'failed'] != null, 'Required key "EmailUsageProvidersInnerByPurposeInner[failed]" has a null value in JSON.');
        assert(json[r'quotaExhausted'] != null, 'Required key "EmailUsageProvidersInnerByPurposeInner[quotaExhausted]" has a null value in JSON.');
        assert(json[r'skipped'] != null, 'Required key "EmailUsageProvidersInnerByPurposeInner[skipped]" has a null value in JSON.');
        assert(json[r'purpose'] != null, 'Required key "EmailUsageProvidersInnerByPurposeInner[purpose]" has a null value in JSON.');
        return true;
      }());

      return EmailUsageProvidersInnerByPurposeInner(
        sent: mapValueOfType<int>(json, r'sent')!,
        failed: mapValueOfType<int>(json, r'failed')!,
        quotaExhausted: mapValueOfType<int>(json, r'quotaExhausted')!,
        skipped: mapValueOfType<int>(json, r'skipped')!,
        purpose: mapValueOfType<String>(json, r'purpose')!,
      );
    }
    return null;
  }

  static List<EmailUsageProvidersInnerByPurposeInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <EmailUsageProvidersInnerByPurposeInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = EmailUsageProvidersInnerByPurposeInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, EmailUsageProvidersInnerByPurposeInner> mapFromJson(dynamic json) {
    final map = <String, EmailUsageProvidersInnerByPurposeInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = EmailUsageProvidersInnerByPurposeInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of EmailUsageProvidersInnerByPurposeInner-objects as value to a dart map
  static Map<String, List<EmailUsageProvidersInnerByPurposeInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<EmailUsageProvidersInnerByPurposeInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = EmailUsageProvidersInnerByPurposeInner.listFromJson(entry.value, growable: growable,);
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
    'purpose',
  };
}

