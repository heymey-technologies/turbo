//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PutAlertSettingsBody {
  /// Returns a new [PutAlertSettingsBody] instance.
  PutAlertSettingsBody({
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

  PutAlertSettingsBodyNudgeFrequencyEnum? nudgeFrequency;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PutAlertSettingsBody &&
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
  String toString() => 'PutAlertSettingsBody[studyReminders=$studyReminders, examAlerts=$examAlerts, offers=$offers, socialAlerts=$socialAlerts, quietHours=$quietHours, morningAlertMinute=$morningAlertMinute, dailyLimit=$dailyLimit, nudgeFrequency=$nudgeFrequency]';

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

  /// Returns a new [PutAlertSettingsBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PutAlertSettingsBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PutAlertSettingsBody[$key]" is missing from JSON.');
        });
        assert(json[r'studyReminders'] != null, 'Required key "PutAlertSettingsBody[studyReminders]" has a null value in JSON.');
        assert(json[r'examAlerts'] != null, 'Required key "PutAlertSettingsBody[examAlerts]" has a null value in JSON.');
        assert(json[r'offers'] != null, 'Required key "PutAlertSettingsBody[offers]" has a null value in JSON.');
        assert(json[r'quietHours'] != null, 'Required key "PutAlertSettingsBody[quietHours]" has a null value in JSON.');
        assert(json[r'morningAlertMinute'] != null, 'Required key "PutAlertSettingsBody[morningAlertMinute]" has a null value in JSON.');
        assert(json[r'dailyLimit'] != null, 'Required key "PutAlertSettingsBody[dailyLimit]" has a null value in JSON.');
        return true;
      }());

      return PutAlertSettingsBody(
        studyReminders: mapValueOfType<bool>(json, r'studyReminders')!,
        examAlerts: mapValueOfType<bool>(json, r'examAlerts')!,
        offers: mapValueOfType<bool>(json, r'offers')!,
        socialAlerts: mapValueOfType<bool>(json, r'socialAlerts') ?? true,
        quietHours: AlertSettingsQuietHours.fromJson(json[r'quietHours'])!,
        morningAlertMinute: mapValueOfType<int>(json, r'morningAlertMinute')!,
        dailyLimit: mapValueOfType<int>(json, r'dailyLimit')!,
        nudgeFrequency: PutAlertSettingsBodyNudgeFrequencyEnum.fromJson(json[r'nudgeFrequency']),
      );
    }
    return null;
  }

  static List<PutAlertSettingsBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PutAlertSettingsBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PutAlertSettingsBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PutAlertSettingsBody> mapFromJson(dynamic json) {
    final map = <String, PutAlertSettingsBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PutAlertSettingsBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PutAlertSettingsBody-objects as value to a dart map
  static Map<String, List<PutAlertSettingsBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PutAlertSettingsBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PutAlertSettingsBody.listFromJson(entry.value, growable: growable,);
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


class PutAlertSettingsBodyNudgeFrequencyEnum {
  /// Instantiate a new enum with the provided [value].
  const PutAlertSettingsBodyNudgeFrequencyEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const daily = PutAlertSettingsBodyNudgeFrequencyEnum._(r'daily');
  static const fewWeek = PutAlertSettingsBodyNudgeFrequencyEnum._(r'few_week');
  static const off = PutAlertSettingsBodyNudgeFrequencyEnum._(r'off');

  /// List of all possible values in this [enum][PutAlertSettingsBodyNudgeFrequencyEnum].
  static const values = <PutAlertSettingsBodyNudgeFrequencyEnum>[
    daily,
    fewWeek,
    off,
  ];

  static PutAlertSettingsBodyNudgeFrequencyEnum? fromJson(dynamic value) => PutAlertSettingsBodyNudgeFrequencyEnumTypeTransformer().decode(value);

  static List<PutAlertSettingsBodyNudgeFrequencyEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PutAlertSettingsBodyNudgeFrequencyEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PutAlertSettingsBodyNudgeFrequencyEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [PutAlertSettingsBodyNudgeFrequencyEnum] to String,
/// and [decode] dynamic data back to [PutAlertSettingsBodyNudgeFrequencyEnum].
class PutAlertSettingsBodyNudgeFrequencyEnumTypeTransformer {
  factory PutAlertSettingsBodyNudgeFrequencyEnumTypeTransformer() => _instance ??= const PutAlertSettingsBodyNudgeFrequencyEnumTypeTransformer._();

  const PutAlertSettingsBodyNudgeFrequencyEnumTypeTransformer._();

  String encode(PutAlertSettingsBodyNudgeFrequencyEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a PutAlertSettingsBodyNudgeFrequencyEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  PutAlertSettingsBodyNudgeFrequencyEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'daily': return PutAlertSettingsBodyNudgeFrequencyEnum.daily;
        case r'few_week': return PutAlertSettingsBodyNudgeFrequencyEnum.fewWeek;
        case r'off': return PutAlertSettingsBodyNudgeFrequencyEnum.off;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [PutAlertSettingsBodyNudgeFrequencyEnumTypeTransformer] instance.
  static PutAlertSettingsBodyNudgeFrequencyEnumTypeTransformer? _instance;
}


