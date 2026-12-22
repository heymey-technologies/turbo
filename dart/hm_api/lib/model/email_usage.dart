//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class EmailUsage {
  /// Returns a new [EmailUsage] instance.
  EmailUsage({
    required this.generatedAt,
    required this.dayKey,
    required this.recording,
    this.providers = const [],
    this.purposesToday = const [],
    required this.abuse,
    this.failures = const [],
  });

  DateTime generatedAt;

  /// Today in India, YYYY-MM-DD.
  String dayKey;

  EmailUsageRecording recording;

  List<EmailUsageProvidersInner> providers;

  List<EmailUsageProvidersInnerByPurposeInner> purposesToday;

  EmailUsageAbuse abuse;

  List<EmailUsageFailuresInner> failures;

  @override
  bool operator ==(Object other) => identical(this, other) || other is EmailUsage &&
    other.generatedAt == generatedAt &&
    other.dayKey == dayKey &&
    other.recording == recording &&
    _deepEquality.equals(other.providers, providers) &&
    _deepEquality.equals(other.purposesToday, purposesToday) &&
    other.abuse == abuse &&
    _deepEquality.equals(other.failures, failures);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (generatedAt.hashCode) +
    (dayKey.hashCode) +
    (recording.hashCode) +
    (providers.hashCode) +
    (purposesToday.hashCode) +
    (abuse.hashCode) +
    (failures.hashCode);

  @override
  String toString() => 'EmailUsage[generatedAt=$generatedAt, dayKey=$dayKey, recording=$recording, providers=$providers, purposesToday=$purposesToday, abuse=$abuse, failures=$failures]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'generatedAt'] = this.generatedAt.toUtc().toIso8601String();
      json[r'dayKey'] = this.dayKey;
      json[r'recording'] = this.recording;
      json[r'providers'] = this.providers;
      json[r'purposesToday'] = this.purposesToday;
      json[r'abuse'] = this.abuse;
      json[r'failures'] = this.failures;
    return json;
  }

  /// Returns a new [EmailUsage] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static EmailUsage? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "EmailUsage[$key]" is missing from JSON.');
        });
        assert(json[r'generatedAt'] != null, 'Required key "EmailUsage[generatedAt]" has a null value in JSON.');
        assert(json[r'dayKey'] != null, 'Required key "EmailUsage[dayKey]" has a null value in JSON.');
        assert(json[r'recording'] != null, 'Required key "EmailUsage[recording]" has a null value in JSON.');
        assert(json[r'providers'] != null, 'Required key "EmailUsage[providers]" has a null value in JSON.');
        assert(json[r'purposesToday'] != null, 'Required key "EmailUsage[purposesToday]" has a null value in JSON.');
        assert(json[r'abuse'] != null, 'Required key "EmailUsage[abuse]" has a null value in JSON.');
        assert(json[r'failures'] != null, 'Required key "EmailUsage[failures]" has a null value in JSON.');
        return true;
      }());

      return EmailUsage(
        generatedAt: mapDateTime(json, r'generatedAt', r'')!,
        dayKey: mapValueOfType<String>(json, r'dayKey')!,
        recording: EmailUsageRecording.fromJson(json[r'recording'])!,
        providers: EmailUsageProvidersInner.listFromJson(json[r'providers']),
        purposesToday: EmailUsageProvidersInnerByPurposeInner.listFromJson(json[r'purposesToday']),
        abuse: EmailUsageAbuse.fromJson(json[r'abuse'])!,
        failures: EmailUsageFailuresInner.listFromJson(json[r'failures']),
      );
    }
    return null;
  }

  static List<EmailUsage> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <EmailUsage>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = EmailUsage.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, EmailUsage> mapFromJson(dynamic json) {
    final map = <String, EmailUsage>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = EmailUsage.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of EmailUsage-objects as value to a dart map
  static Map<String, List<EmailUsage>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<EmailUsage>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = EmailUsage.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'generatedAt',
    'dayKey',
    'recording',
    'providers',
    'purposesToday',
    'abuse',
    'failures',
  };
}

