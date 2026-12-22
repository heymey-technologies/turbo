//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class InstitutionStatus {
  /// Instantiate a new enum with the provided [value].
  const InstitutionStatus._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const active = InstitutionStatus._(r'active');
  static const suspended = InstitutionStatus._(r'suspended');

  /// List of all possible values in this [enum][InstitutionStatus].
  static const values = <InstitutionStatus>[
    active,
    suspended,
  ];

  static InstitutionStatus? fromJson(dynamic value) => InstitutionStatusTypeTransformer().decode(value);

  static List<InstitutionStatus> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InstitutionStatus>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InstitutionStatus.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [InstitutionStatus] to String,
/// and [decode] dynamic data back to [InstitutionStatus].
class InstitutionStatusTypeTransformer {
  factory InstitutionStatusTypeTransformer() => _instance ??= const InstitutionStatusTypeTransformer._();

  const InstitutionStatusTypeTransformer._();

  String encode(InstitutionStatus data) => data.value;

  /// Decodes a [dynamic value][data] to a InstitutionStatus.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  InstitutionStatus? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'active': return InstitutionStatus.active;
        case r'suspended': return InstitutionStatus.suspended;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [InstitutionStatusTypeTransformer] instance.
  static InstitutionStatusTypeTransformer? _instance;
}

