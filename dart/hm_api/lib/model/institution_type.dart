//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class InstitutionType {
  /// Instantiate a new enum with the provided [value].
  const InstitutionType._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const school = InstitutionType._(r'school');
  static const college = InstitutionType._(r'college');
  static const coaching = InstitutionType._(r'coaching');

  /// List of all possible values in this [enum][InstitutionType].
  static const values = <InstitutionType>[
    school,
    college,
    coaching,
  ];

  static InstitutionType? fromJson(dynamic value) => InstitutionTypeTypeTransformer().decode(value);

  static List<InstitutionType> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InstitutionType>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InstitutionType.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [InstitutionType] to String,
/// and [decode] dynamic data back to [InstitutionType].
class InstitutionTypeTypeTransformer {
  factory InstitutionTypeTypeTransformer() => _instance ??= const InstitutionTypeTypeTransformer._();

  const InstitutionTypeTypeTransformer._();

  String encode(InstitutionType data) => data.value;

  /// Decodes a [dynamic value][data] to a InstitutionType.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  InstitutionType? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'school': return InstitutionType.school;
        case r'college': return InstitutionType.college;
        case r'coaching': return InstitutionType.coaching;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [InstitutionTypeTypeTransformer] instance.
  static InstitutionTypeTypeTransformer? _instance;
}

