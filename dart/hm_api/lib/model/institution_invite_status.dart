//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class InstitutionInviteStatus {
  /// Instantiate a new enum with the provided [value].
  const InstitutionInviteStatus._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const invited = InstitutionInviteStatus._(r'invited');
  static const accepted = InstitutionInviteStatus._(r'accepted');
  static const revoked = InstitutionInviteStatus._(r'revoked');
  static const expired = InstitutionInviteStatus._(r'expired');

  /// List of all possible values in this [enum][InstitutionInviteStatus].
  static const values = <InstitutionInviteStatus>[
    invited,
    accepted,
    revoked,
    expired,
  ];

  static InstitutionInviteStatus? fromJson(dynamic value) => InstitutionInviteStatusTypeTransformer().decode(value);

  static List<InstitutionInviteStatus> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InstitutionInviteStatus>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InstitutionInviteStatus.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [InstitutionInviteStatus] to String,
/// and [decode] dynamic data back to [InstitutionInviteStatus].
class InstitutionInviteStatusTypeTransformer {
  factory InstitutionInviteStatusTypeTransformer() => _instance ??= const InstitutionInviteStatusTypeTransformer._();

  const InstitutionInviteStatusTypeTransformer._();

  String encode(InstitutionInviteStatus data) => data.value;

  /// Decodes a [dynamic value][data] to a InstitutionInviteStatus.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  InstitutionInviteStatus? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'invited': return InstitutionInviteStatus.invited;
        case r'accepted': return InstitutionInviteStatus.accepted;
        case r'revoked': return InstitutionInviteStatus.revoked;
        case r'expired': return InstitutionInviteStatus.expired;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [InstitutionInviteStatusTypeTransformer] instance.
  static InstitutionInviteStatusTypeTransformer? _instance;
}

