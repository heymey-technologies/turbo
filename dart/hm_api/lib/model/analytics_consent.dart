//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class AnalyticsConsent {
  /// Returns a new [AnalyticsConsent] instance.
  AnalyticsConsent({
    required this.granted,
    required this.at,
    required this.noticeVersion,
    required this.title,
    required this.description,
  });

  bool granted;

  DateTime? at;

  String noticeVersion;

  String title;

  String description;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AnalyticsConsent &&
    other.granted == granted &&
    other.at == at &&
    other.noticeVersion == noticeVersion &&
    other.title == title &&
    other.description == description;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (granted.hashCode) +
    (at == null ? 0 : at!.hashCode) +
    (noticeVersion.hashCode) +
    (title.hashCode) +
    (description.hashCode);

  @override
  String toString() => 'AnalyticsConsent[granted=$granted, at=$at, noticeVersion=$noticeVersion, title=$title, description=$description]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'granted'] = this.granted;
    if (this.at != null) {
      json[r'at'] = this.at!.toUtc().toIso8601String();
    } else {
      json[r'at'] = null;
    }
      json[r'noticeVersion'] = this.noticeVersion;
      json[r'title'] = this.title;
      json[r'description'] = this.description;
    return json;
  }

  /// Returns a new [AnalyticsConsent] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AnalyticsConsent? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "AnalyticsConsent[$key]" is missing from JSON.');
        });
        assert(json[r'granted'] != null, 'Required key "AnalyticsConsent[granted]" has a null value in JSON.');
        assert(json[r'noticeVersion'] != null, 'Required key "AnalyticsConsent[noticeVersion]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "AnalyticsConsent[title]" has a null value in JSON.');
        assert(json[r'description'] != null, 'Required key "AnalyticsConsent[description]" has a null value in JSON.');
        return true;
      }());

      return AnalyticsConsent(
        granted: mapValueOfType<bool>(json, r'granted')!,
        at: mapDateTime(json, r'at', r''),
        noticeVersion: mapValueOfType<String>(json, r'noticeVersion')!,
        title: mapValueOfType<String>(json, r'title')!,
        description: mapValueOfType<String>(json, r'description')!,
      );
    }
    return null;
  }

  static List<AnalyticsConsent> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AnalyticsConsent>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AnalyticsConsent.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AnalyticsConsent> mapFromJson(dynamic json) {
    final map = <String, AnalyticsConsent>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AnalyticsConsent.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AnalyticsConsent-objects as value to a dart map
  static Map<String, List<AnalyticsConsent>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AnalyticsConsent>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AnalyticsConsent.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'granted',
    'at',
    'noticeVersion',
    'title',
    'description',
  };
}

