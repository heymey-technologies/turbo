//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ExpoChecklistStep {
  /// Returns a new [ExpoChecklistStep] instance.
  ExpoChecklistStep({
    required this.key,
    required this.done,
    required this.detail,
  });

  ExpoChecklistStepKeyEnum key;

  bool done;

  String detail;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ExpoChecklistStep &&
    other.key == key &&
    other.done == done &&
    other.detail == detail;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (key.hashCode) +
    (done.hashCode) +
    (detail.hashCode);

  @override
  String toString() => 'ExpoChecklistStep[key=$key, done=$done, detail=$detail]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'key'] = this.key;
      json[r'done'] = this.done;
      json[r'detail'] = this.detail;
    return json;
  }

  /// Returns a new [ExpoChecklistStep] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ExpoChecklistStep? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ExpoChecklistStep[$key]" is missing from JSON.');
        });
        assert(json[r'key'] != null, 'Required key "ExpoChecklistStep[key]" has a null value in JSON.');
        assert(json[r'done'] != null, 'Required key "ExpoChecklistStep[done]" has a null value in JSON.');
        assert(json[r'detail'] != null, 'Required key "ExpoChecklistStep[detail]" has a null value in JSON.');
        return true;
      }());

      return ExpoChecklistStep(
        key: ExpoChecklistStepKeyEnum.fromJson(json[r'key'])!,
        done: mapValueOfType<bool>(json, r'done')!,
        detail: mapValueOfType<String>(json, r'detail')!,
      );
    }
    return null;
  }

  static List<ExpoChecklistStep> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ExpoChecklistStep>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ExpoChecklistStep.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ExpoChecklistStep> mapFromJson(dynamic json) {
    final map = <String, ExpoChecklistStep>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ExpoChecklistStep.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ExpoChecklistStep-objects as value to a dart map
  static Map<String, List<ExpoChecklistStep>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ExpoChecklistStep>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ExpoChecklistStep.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'key',
    'done',
    'detail',
  };
}


class ExpoChecklistStepKeyEnum {
  /// Instantiate a new enum with the provided [value].
  const ExpoChecklistStepKeyEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const challenge = ExpoChecklistStepKeyEnum._(r'challenge');
  static const post = ExpoChecklistStepKeyEnum._(r'post');

  /// List of all possible values in this [enum][ExpoChecklistStepKeyEnum].
  static const values = <ExpoChecklistStepKeyEnum>[
    challenge,
    post,
  ];

  static ExpoChecklistStepKeyEnum? fromJson(dynamic value) => ExpoChecklistStepKeyEnumTypeTransformer().decode(value);

  static List<ExpoChecklistStepKeyEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ExpoChecklistStepKeyEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ExpoChecklistStepKeyEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ExpoChecklistStepKeyEnum] to String,
/// and [decode] dynamic data back to [ExpoChecklistStepKeyEnum].
class ExpoChecklistStepKeyEnumTypeTransformer {
  factory ExpoChecklistStepKeyEnumTypeTransformer() => _instance ??= const ExpoChecklistStepKeyEnumTypeTransformer._();

  const ExpoChecklistStepKeyEnumTypeTransformer._();

  String encode(ExpoChecklistStepKeyEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a ExpoChecklistStepKeyEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ExpoChecklistStepKeyEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'challenge': return ExpoChecklistStepKeyEnum.challenge;
        case r'post': return ExpoChecklistStepKeyEnum.post;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ExpoChecklistStepKeyEnumTypeTransformer] instance.
  static ExpoChecklistStepKeyEnumTypeTransformer? _instance;
}


