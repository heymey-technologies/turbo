//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class StaffRole {
  /// Instantiate a new enum with the provided [value].
  const StaffRole._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const CREATOR = StaffRole._(r'CREATOR');
  static const REVIEWER = StaffRole._(r'REVIEWER');
  static const PUBLISHER = StaffRole._(r'PUBLISHER');
  static const INSTITUTION_ADMIN = StaffRole._(r'INSTITUTION_ADMIN');
  static const SUPPORT_AGENT = StaffRole._(r'SUPPORT_AGENT');
  static const MODERATOR = StaffRole._(r'MODERATOR');
  static const OPS = StaffRole._(r'OPS');
  static const FINANCE = StaffRole._(r'FINANCE');
  static const ADMIN = StaffRole._(r'ADMIN');

  /// List of all possible values in this [enum][StaffRole].
  static const values = <StaffRole>[
    CREATOR,
    REVIEWER,
    PUBLISHER,
    INSTITUTION_ADMIN,
    SUPPORT_AGENT,
    MODERATOR,
    OPS,
    FINANCE,
    ADMIN,
  ];

  static StaffRole? fromJson(dynamic value) => StaffRoleTypeTransformer().decode(value);

  static List<StaffRole> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StaffRole>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StaffRole.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [StaffRole] to String,
/// and [decode] dynamic data back to [StaffRole].
class StaffRoleTypeTransformer {
  factory StaffRoleTypeTransformer() => _instance ??= const StaffRoleTypeTransformer._();

  const StaffRoleTypeTransformer._();

  String encode(StaffRole data) => data.value;

  /// Decodes a [dynamic value][data] to a StaffRole.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  StaffRole? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'CREATOR': return StaffRole.CREATOR;
        case r'REVIEWER': return StaffRole.REVIEWER;
        case r'PUBLISHER': return StaffRole.PUBLISHER;
        case r'INSTITUTION_ADMIN': return StaffRole.INSTITUTION_ADMIN;
        case r'SUPPORT_AGENT': return StaffRole.SUPPORT_AGENT;
        case r'MODERATOR': return StaffRole.MODERATOR;
        case r'OPS': return StaffRole.OPS;
        case r'FINANCE': return StaffRole.FINANCE;
        case r'ADMIN': return StaffRole.ADMIN;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [StaffRoleTypeTransformer] instance.
  static StaffRoleTypeTransformer? _instance;
}

