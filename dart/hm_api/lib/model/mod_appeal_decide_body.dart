//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ModAppealDecideBody {
  /// Returns a new [ModAppealDecideBody] instance.
  ModAppealDecideBody({
    required this.decision,
    this.note,
  });

  ModAppealDecideBodyDecisionEnum decision;

  String? note;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ModAppealDecideBody &&
    other.decision == decision &&
    other.note == note;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (decision.hashCode) +
    (note == null ? 0 : note!.hashCode);

  @override
  String toString() => 'ModAppealDecideBody[decision=$decision, note=$note]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'decision'] = this.decision;
    if (this.note != null) {
      json[r'note'] = this.note;
    } else {
      json[r'note'] = null;
    }
    return json;
  }

  /// Returns a new [ModAppealDecideBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ModAppealDecideBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ModAppealDecideBody[$key]" is missing from JSON.');
        });
        assert(json[r'decision'] != null, 'Required key "ModAppealDecideBody[decision]" has a null value in JSON.');
        return true;
      }());

      return ModAppealDecideBody(
        decision: ModAppealDecideBodyDecisionEnum.fromJson(json[r'decision'])!,
        note: mapValueOfType<String>(json, r'note'),
      );
    }
    return null;
  }

  static List<ModAppealDecideBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ModAppealDecideBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ModAppealDecideBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ModAppealDecideBody> mapFromJson(dynamic json) {
    final map = <String, ModAppealDecideBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ModAppealDecideBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ModAppealDecideBody-objects as value to a dart map
  static Map<String, List<ModAppealDecideBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ModAppealDecideBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ModAppealDecideBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'decision',
  };
}


class ModAppealDecideBodyDecisionEnum {
  /// Instantiate a new enum with the provided [value].
  const ModAppealDecideBodyDecisionEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const uphold = ModAppealDecideBodyDecisionEnum._(r'uphold');
  static const overturn = ModAppealDecideBodyDecisionEnum._(r'overturn');

  /// List of all possible values in this [enum][ModAppealDecideBodyDecisionEnum].
  static const values = <ModAppealDecideBodyDecisionEnum>[
    uphold,
    overturn,
  ];

  static ModAppealDecideBodyDecisionEnum? fromJson(dynamic value) => ModAppealDecideBodyDecisionEnumTypeTransformer().decode(value);

  static List<ModAppealDecideBodyDecisionEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ModAppealDecideBodyDecisionEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ModAppealDecideBodyDecisionEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ModAppealDecideBodyDecisionEnum] to String,
/// and [decode] dynamic data back to [ModAppealDecideBodyDecisionEnum].
class ModAppealDecideBodyDecisionEnumTypeTransformer {
  factory ModAppealDecideBodyDecisionEnumTypeTransformer() => _instance ??= const ModAppealDecideBodyDecisionEnumTypeTransformer._();

  const ModAppealDecideBodyDecisionEnumTypeTransformer._();

  String encode(ModAppealDecideBodyDecisionEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a ModAppealDecideBodyDecisionEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ModAppealDecideBodyDecisionEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'uphold': return ModAppealDecideBodyDecisionEnum.uphold;
        case r'overturn': return ModAppealDecideBodyDecisionEnum.overturn;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ModAppealDecideBodyDecisionEnumTypeTransformer] instance.
  static ModAppealDecideBodyDecisionEnumTypeTransformer? _instance;
}


