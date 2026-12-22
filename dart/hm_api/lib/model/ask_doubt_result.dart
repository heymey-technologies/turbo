//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class AskDoubtResult {
  /// Returns a new [AskDoubtResult] instance.
  AskDoubtResult({
    required this.state,
    required this.answer,
    required this.allowance,
  });

  AskDoubtResultStateEnum state;

  String answer;

  DoubtAllowance allowance;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AskDoubtResult &&
    other.state == state &&
    other.answer == answer &&
    other.allowance == allowance;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (state.hashCode) +
    (answer.hashCode) +
    (allowance.hashCode);

  @override
  String toString() => 'AskDoubtResult[state=$state, answer=$answer, allowance=$allowance]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'state'] = this.state;
      json[r'answer'] = this.answer;
      json[r'allowance'] = this.allowance;
    return json;
  }

  /// Returns a new [AskDoubtResult] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AskDoubtResult? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "AskDoubtResult[$key]" is missing from JSON.');
        });
        assert(json[r'state'] != null, 'Required key "AskDoubtResult[state]" has a null value in JSON.');
        assert(json[r'answer'] != null, 'Required key "AskDoubtResult[answer]" has a null value in JSON.');
        assert(json[r'allowance'] != null, 'Required key "AskDoubtResult[allowance]" has a null value in JSON.');
        return true;
      }());

      return AskDoubtResult(
        state: AskDoubtResultStateEnum.fromJson(json[r'state'])!,
        answer: mapValueOfType<String>(json, r'answer')!,
        allowance: DoubtAllowance.fromJson(json[r'allowance'])!,
      );
    }
    return null;
  }

  static List<AskDoubtResult> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AskDoubtResult>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AskDoubtResult.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AskDoubtResult> mapFromJson(dynamic json) {
    final map = <String, AskDoubtResult>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AskDoubtResult.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AskDoubtResult-objects as value to a dart map
  static Map<String, List<AskDoubtResult>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AskDoubtResult>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AskDoubtResult.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'state',
    'answer',
    'allowance',
  };
}


class AskDoubtResultStateEnum {
  /// Instantiate a new enum with the provided [value].
  const AskDoubtResultStateEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const answered = AskDoubtResultStateEnum._(r'answered');
  static const fallback = AskDoubtResultStateEnum._(r'fallback');

  /// List of all possible values in this [enum][AskDoubtResultStateEnum].
  static const values = <AskDoubtResultStateEnum>[
    answered,
    fallback,
  ];

  static AskDoubtResultStateEnum? fromJson(dynamic value) => AskDoubtResultStateEnumTypeTransformer().decode(value);

  static List<AskDoubtResultStateEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AskDoubtResultStateEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AskDoubtResultStateEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [AskDoubtResultStateEnum] to String,
/// and [decode] dynamic data back to [AskDoubtResultStateEnum].
class AskDoubtResultStateEnumTypeTransformer {
  factory AskDoubtResultStateEnumTypeTransformer() => _instance ??= const AskDoubtResultStateEnumTypeTransformer._();

  const AskDoubtResultStateEnumTypeTransformer._();

  String encode(AskDoubtResultStateEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a AskDoubtResultStateEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  AskDoubtResultStateEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'answered': return AskDoubtResultStateEnum.answered;
        case r'fallback': return AskDoubtResultStateEnum.fallback;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [AskDoubtResultStateEnumTypeTransformer] instance.
  static AskDoubtResultStateEnumTypeTransformer? _instance;
}


