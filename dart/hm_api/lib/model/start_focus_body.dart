//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class StartFocusBody {
  /// Returns a new [StartFocusBody] instance.
  StartFocusBody({
    required this.subject,
    required this.mode,
    required this.plannedMinutes,
  });

  String subject;

  StartFocusBodyModeEnum mode;

  /// Minimum value: 5
  /// Maximum value: 900
  int plannedMinutes;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StartFocusBody &&
    other.subject == subject &&
    other.mode == mode &&
    other.plannedMinutes == plannedMinutes;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (subject.hashCode) +
    (mode.hashCode) +
    (plannedMinutes.hashCode);

  @override
  String toString() => 'StartFocusBody[subject=$subject, mode=$mode, plannedMinutes=$plannedMinutes]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'subject'] = this.subject;
      json[r'mode'] = this.mode;
      json[r'plannedMinutes'] = this.plannedMinutes;
    return json;
  }

  /// Returns a new [StartFocusBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StartFocusBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "StartFocusBody[$key]" is missing from JSON.');
        });
        assert(json[r'subject'] != null, 'Required key "StartFocusBody[subject]" has a null value in JSON.');
        assert(json[r'mode'] != null, 'Required key "StartFocusBody[mode]" has a null value in JSON.');
        assert(json[r'plannedMinutes'] != null, 'Required key "StartFocusBody[plannedMinutes]" has a null value in JSON.');
        return true;
      }());

      return StartFocusBody(
        subject: mapValueOfType<String>(json, r'subject')!,
        mode: StartFocusBodyModeEnum.fromJson(json[r'mode'])!,
        plannedMinutes: mapValueOfType<int>(json, r'plannedMinutes')!,
      );
    }
    return null;
  }

  static List<StartFocusBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StartFocusBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StartFocusBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StartFocusBody> mapFromJson(dynamic json) {
    final map = <String, StartFocusBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StartFocusBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StartFocusBody-objects as value to a dart map
  static Map<String, List<StartFocusBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StartFocusBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StartFocusBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'subject',
    'mode',
    'plannedMinutes',
  };
}


class StartFocusBodyModeEnum {
  /// Instantiate a new enum with the provided [value].
  const StartFocusBodyModeEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const pomodoro = StartFocusBodyModeEnum._(r'pomodoro');
  static const stopwatch = StartFocusBodyModeEnum._(r'stopwatch');

  /// List of all possible values in this [enum][StartFocusBodyModeEnum].
  static const values = <StartFocusBodyModeEnum>[
    pomodoro,
    stopwatch,
  ];

  static StartFocusBodyModeEnum? fromJson(dynamic value) => StartFocusBodyModeEnumTypeTransformer().decode(value);

  static List<StartFocusBodyModeEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StartFocusBodyModeEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StartFocusBodyModeEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [StartFocusBodyModeEnum] to String,
/// and [decode] dynamic data back to [StartFocusBodyModeEnum].
class StartFocusBodyModeEnumTypeTransformer {
  factory StartFocusBodyModeEnumTypeTransformer() => _instance ??= const StartFocusBodyModeEnumTypeTransformer._();

  const StartFocusBodyModeEnumTypeTransformer._();

  String encode(StartFocusBodyModeEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a StartFocusBodyModeEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  StartFocusBodyModeEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'pomodoro': return StartFocusBodyModeEnum.pomodoro;
        case r'stopwatch': return StartFocusBodyModeEnum.stopwatch;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [StartFocusBodyModeEnumTypeTransformer] instance.
  static StartFocusBodyModeEnumTypeTransformer? _instance;
}


