//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class TicketCategory {
  /// Instantiate a new enum with the provided [value].
  const TicketCategory._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const billing = TicketCategory._(r'billing');
  static const account = TicketCategory._(r'account');
  static const contentMistake = TicketCategory._(r'content_mistake');
  static const technical = TicketCategory._(r'technical');
  static const other = TicketCategory._(r'other');

  /// List of all possible values in this [enum][TicketCategory].
  static const values = <TicketCategory>[
    billing,
    account,
    contentMistake,
    technical,
    other,
  ];

  static TicketCategory? fromJson(dynamic value) => TicketCategoryTypeTransformer().decode(value);

  static List<TicketCategory> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <TicketCategory>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = TicketCategory.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [TicketCategory] to String,
/// and [decode] dynamic data back to [TicketCategory].
class TicketCategoryTypeTransformer {
  factory TicketCategoryTypeTransformer() => _instance ??= const TicketCategoryTypeTransformer._();

  const TicketCategoryTypeTransformer._();

  String encode(TicketCategory data) => data.value;

  /// Decodes a [dynamic value][data] to a TicketCategory.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  TicketCategory? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'billing': return TicketCategory.billing;
        case r'account': return TicketCategory.account;
        case r'content_mistake': return TicketCategory.contentMistake;
        case r'technical': return TicketCategory.technical;
        case r'other': return TicketCategory.other;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [TicketCategoryTypeTransformer] instance.
  static TicketCategoryTypeTransformer? _instance;
}

