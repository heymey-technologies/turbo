//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskPaperQuestionDecision {
  /// Returns a new [DeskPaperQuestionDecision] instance.
  DeskPaperQuestionDecision({
    required this.decision,
    this.note,
  });

  DeskPaperQuestionDecisionDecisionEnum decision;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? note;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskPaperQuestionDecision &&
    other.decision == decision &&
    other.note == note;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (decision.hashCode) +
    (note == null ? 0 : note!.hashCode);

  @override
  String toString() => 'DeskPaperQuestionDecision[decision=$decision, note=$note]';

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

  /// Returns a new [DeskPaperQuestionDecision] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskPaperQuestionDecision? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskPaperQuestionDecision[$key]" is missing from JSON.');
        });
        assert(json[r'decision'] != null, 'Required key "DeskPaperQuestionDecision[decision]" has a null value in JSON.');
        return true;
      }());

      return DeskPaperQuestionDecision(
        decision: DeskPaperQuestionDecisionDecisionEnum.fromJson(json[r'decision'])!,
        note: mapValueOfType<String>(json, r'note'),
      );
    }
    return null;
  }

  static List<DeskPaperQuestionDecision> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperQuestionDecision>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperQuestionDecision.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskPaperQuestionDecision> mapFromJson(dynamic json) {
    final map = <String, DeskPaperQuestionDecision>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskPaperQuestionDecision.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskPaperQuestionDecision-objects as value to a dart map
  static Map<String, List<DeskPaperQuestionDecision>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskPaperQuestionDecision>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskPaperQuestionDecision.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'decision',
  };
}


class DeskPaperQuestionDecisionDecisionEnum {
  /// Instantiate a new enum with the provided [value].
  const DeskPaperQuestionDecisionDecisionEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const approve = DeskPaperQuestionDecisionDecisionEnum._(r'approve');
  static const reject = DeskPaperQuestionDecisionDecisionEnum._(r'reject');

  /// List of all possible values in this [enum][DeskPaperQuestionDecisionDecisionEnum].
  static const values = <DeskPaperQuestionDecisionDecisionEnum>[
    approve,
    reject,
  ];

  static DeskPaperQuestionDecisionDecisionEnum? fromJson(dynamic value) => DeskPaperQuestionDecisionDecisionEnumTypeTransformer().decode(value);

  static List<DeskPaperQuestionDecisionDecisionEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperQuestionDecisionDecisionEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperQuestionDecisionDecisionEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeskPaperQuestionDecisionDecisionEnum] to String,
/// and [decode] dynamic data back to [DeskPaperQuestionDecisionDecisionEnum].
class DeskPaperQuestionDecisionDecisionEnumTypeTransformer {
  factory DeskPaperQuestionDecisionDecisionEnumTypeTransformer() => _instance ??= const DeskPaperQuestionDecisionDecisionEnumTypeTransformer._();

  const DeskPaperQuestionDecisionDecisionEnumTypeTransformer._();

  String encode(DeskPaperQuestionDecisionDecisionEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DeskPaperQuestionDecisionDecisionEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeskPaperQuestionDecisionDecisionEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'approve': return DeskPaperQuestionDecisionDecisionEnum.approve;
        case r'reject': return DeskPaperQuestionDecisionDecisionEnum.reject;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DeskPaperQuestionDecisionDecisionEnumTypeTransformer] instance.
  static DeskPaperQuestionDecisionDecisionEnumTypeTransformer? _instance;
}


