//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class AlertSettings {
  /// Returns a new [AlertSettings] instance.
  AlertSettings({
    required this.studyReminders,
    required this.examAlerts,
    required this.offers,
    this.socialAlerts = true,
    required this.quietHours,
    required this.morningAlertMinute,
    required this.dailyLimit,
    this.nudgeFrequency,
  });

  bool studyReminders;

  bool examAlerts;

  bool offers;

  bool socialAlerts;

  AlertSettingsQuietHours quietHours;

  /// Minimum value: 0
  /// Maximum value: 1439
  int morningAlertMinute;

  /// Minimum value: 0
  /// Maximum value: 3
  int dailyLimit;

  AlertSettingsNudgeFrequencyEnum? nudgeFrequency;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AlertSettings &&
    other.studyReminders == studyReminders &&
    other.examAlerts == examAlerts &&
    other.offers == offers &&
    other.socialAlerts == socialAlerts &&
    other.quietHours == quietHours &&
    other.morningAlertMinute == morningAlertMinute &&
    other.dailyLimit == dailyLimit &&
    other.nudgeFrequency == nudgeFrequency;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (studyReminders.hashCode) +
    (examAlerts.hashCode) +
    (offers.hashCode) +
    (socialAlerts.hashCode) +
    (quietHours.hashCode) +
    (morningAlertMinute.hashCode) +
    (dailyLimit.hashCode) +
    (nudgeFrequency == null ? 0 : nudgeFrequency!.hashCode);

  @override
  String toString() => 'AlertSettings[studyReminders=$studyReminders, examAlerts=$examAlerts, offers=$offers, socialAlerts=$socialAlerts, quietHours=$quietHours, morningAlertMinute=$morningAlertMinute, dailyLimit=$dailyLimit, nudgeFrequency=$nudgeFrequency]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'studyReminders'] = this.studyReminders;
      json[r'examAlerts'] = this.examAlerts;
      json[r'offers'] = this.offers;
      json[r'socialAlerts'] = this.socialAlerts;
      json[r'quietHours'] = this.quietHours;
      json[r'morningAlertMinute'] = this.morningAlertMinute;
      json[r'dailyLimit'] = this.dailyLimit;
    if (this.nudgeFrequency != null) {
      json[r'nudgeFrequency'] = this.nudgeFrequency;
    } else {
      json[r'nudgeFrequency'] = null;
    }
    return json;
  }

  /// Returns a new [AlertSettings] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AlertSettings? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "AlertSettings[$key]" is missing from JSON.');
        });
        assert(json[r'studyReminders'] != null, 'Required key "AlertSettings[studyReminders]" has a null value in JSON.');
        assert(json[r'examAlerts'] != null, 'Required key "AlertSettings[examAlerts]" has a null value in JSON.');
        assert(json[r'offers'] != null, 'Required key "AlertSettings[offers]" has a null value in JSON.');
        assert(json[r'quietHours'] != null, 'Required key "AlertSettings[quietHours]" has a null value in JSON.');
        assert(json[r'morningAlertMinute'] != null, 'Required key "AlertSettings[morningAlertMinute]" has a null value in JSON.');
        assert(json[r'dailyLimit'] != null, 'Required key "AlertSettings[dailyLimit]" has a null value in JSON.');
        return true;
      }());

      return AlertSettings(
        studyReminders: mapValueOfType<bool>(json, r'studyReminders')!,
        examAlerts: mapValueOfType<bool>(json, r'examAlerts')!,
        offers: mapValueOfType<bool>(json, r'offers')!,
        socialAlerts: mapValueOfType<bool>(json, r'socialAlerts') ?? true,
        quietHours: AlertSettingsQuietHours.fromJson(json[r'quietHours'])!,
        morningAlertMinute: mapValueOfType<int>(json, r'morningAlertMinute')!,
        dailyLimit: mapValueOfType<int>(json, r'dailyLimit')!,
        nudgeFrequency: AlertSettingsNudgeFrequencyEnum.fromJson(json[r'nudgeFrequency']),
      );
    }
    return null;
  }

  static List<AlertSettings> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AlertSettings>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AlertSettings.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AlertSettings> mapFromJson(dynamic json) {
    final map = <String, AlertSettings>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AlertSettings.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AlertSettings-objects as value to a dart map
  static Map<String, List<AlertSettings>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AlertSettings>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AlertSettings.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'studyReminders',
    'examAlerts',
    'offers',
    'quietHours',
    'morningAlertMinute',
    'dailyLimit',
  };
}


class AlertSettingsNudgeFrequencyEnum {
  /// Instantiate a new enum with the provided [value].
  const AlertSettingsNudgeFrequencyEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const daily = AlertSettingsNudgeFrequencyEnum._(r'daily');
  static const fewWeek = AlertSettingsNudgeFrequencyEnum._(r'few_week');
  static const off = AlertSettingsNudgeFrequencyEnum._(r'off');

  /// List of all possible values in this [enum][AlertSettingsNudgeFrequencyEnum].
  static const values = <AlertSettingsNudgeFrequencyEnum>[
    daily,
    fewWeek,
    off,
  ];

  static AlertSettingsNudgeFrequencyEnum? fromJson(dynamic value) => AlertSettingsNudgeFrequencyEnumTypeTransformer().decode(value);

  static List<AlertSettingsNudgeFrequencyEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AlertSettingsNudgeFrequencyEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AlertSettingsNudgeFrequencyEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [AlertSettingsNudgeFrequencyEnum] to String,
/// and [decode] dynamic data back to [AlertSettingsNudgeFrequencyEnum].
class AlertSettingsNudgeFrequencyEnumTypeTransformer {
  factory AlertSettingsNudgeFrequencyEnumTypeTransformer() => _instance ??= const AlertSettingsNudgeFrequencyEnumTypeTransformer._();

  const AlertSettingsNudgeFrequencyEnumTypeTransformer._();

  String encode(AlertSettingsNudgeFrequencyEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a AlertSettingsNudgeFrequencyEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  AlertSettingsNudgeFrequencyEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'daily': return AlertSettingsNudgeFrequencyEnum.daily;
        case r'few_week': return AlertSettingsNudgeFrequencyEnum.fewWeek;
        case r'off': return AlertSettingsNudgeFrequencyEnum.off;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [AlertSettingsNudgeFrequencyEnumTypeTransformer] instance.
  static AlertSettingsNudgeFrequencyEnumTypeTransformer? _instance;
}


