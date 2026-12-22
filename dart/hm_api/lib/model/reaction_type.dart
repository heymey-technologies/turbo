//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class ReactionType {
  /// Instantiate a new enum with the provided [value].
  const ReactionType._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const like = ReactionType._(r'like');
  static const support = ReactionType._(r'support');
  static const love = ReactionType._(r'love');
  static const insightful = ReactionType._(r'insightful');
  static const funny = ReactionType._(r'funny');
  static const sad = ReactionType._(r'sad');

  /// List of all possible values in this [enum][ReactionType].
  static const values = <ReactionType>[
    like,
    support,
    love,
    insightful,
    funny,
    sad,
  ];

  static ReactionType? fromJson(dynamic value) => ReactionTypeTypeTransformer().decode(value);

  static List<ReactionType> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReactionType>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReactionType.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ReactionType] to String,
/// and [decode] dynamic data back to [ReactionType].
class ReactionTypeTypeTransformer {
  factory ReactionTypeTypeTransformer() => _instance ??= const ReactionTypeTypeTransformer._();

  const ReactionTypeTypeTransformer._();

  String encode(ReactionType data) => data.value;

  /// Decodes a [dynamic value][data] to a ReactionType.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ReactionType? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'like': return ReactionType.like;
        case r'support': return ReactionType.support;
        case r'love': return ReactionType.love;
        case r'insightful': return ReactionType.insightful;
        case r'funny': return ReactionType.funny;
        case r'sad': return ReactionType.sad;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ReactionTypeTypeTransformer] instance.
  static ReactionTypeTypeTransformer? _instance;
}

