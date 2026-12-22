//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class InstitutionOnboardingStatus {
  /// Instantiate a new enum with the provided [value].
  const InstitutionOnboardingStatus._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const notInvited = InstitutionOnboardingStatus._(r'not_invited');
  static const invited = InstitutionOnboardingStatus._(r'invited');
  static const accepted = InstitutionOnboardingStatus._(r'accepted');
  static const active = InstitutionOnboardingStatus._(r'active');

  /// List of all possible values in this [enum][InstitutionOnboardingStatus].
  static const values = <InstitutionOnboardingStatus>[
    notInvited,
    invited,
    accepted,
    active,
  ];

  static InstitutionOnboardingStatus? fromJson(dynamic value) => InstitutionOnboardingStatusTypeTransformer().decode(value);

  static List<InstitutionOnboardingStatus> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InstitutionOnboardingStatus>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InstitutionOnboardingStatus.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [InstitutionOnboardingStatus] to String,
/// and [decode] dynamic data back to [InstitutionOnboardingStatus].
class InstitutionOnboardingStatusTypeTransformer {
  factory InstitutionOnboardingStatusTypeTransformer() => _instance ??= const InstitutionOnboardingStatusTypeTransformer._();

  const InstitutionOnboardingStatusTypeTransformer._();

  String encode(InstitutionOnboardingStatus data) => data.value;

  /// Decodes a [dynamic value][data] to a InstitutionOnboardingStatus.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  InstitutionOnboardingStatus? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'not_invited': return InstitutionOnboardingStatus.notInvited;
        case r'invited': return InstitutionOnboardingStatus.invited;
        case r'accepted': return InstitutionOnboardingStatus.accepted;
        case r'active': return InstitutionOnboardingStatus.active;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [InstitutionOnboardingStatusTypeTransformer] instance.
  static InstitutionOnboardingStatusTypeTransformer? _instance;
}

