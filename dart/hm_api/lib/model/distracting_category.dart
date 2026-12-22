//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class DistractingCategory {
  /// Instantiate a new enum with the provided [value].
  const DistractingCategory._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const social = DistractingCategory._(r'social');
  static const games = DistractingCategory._(r'games');
  static const video = DistractingCategory._(r'video');
  static const shopping = DistractingCategory._(r'shopping');
  static const chat = DistractingCategory._(r'chat');

  /// List of all possible values in this [enum][DistractingCategory].
  static const values = <DistractingCategory>[
    social,
    games,
    video,
    shopping,
    chat,
  ];

  static DistractingCategory? fromJson(dynamic value) => DistractingCategoryTypeTransformer().decode(value);

  static List<DistractingCategory> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DistractingCategory>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DistractingCategory.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DistractingCategory] to String,
/// and [decode] dynamic data back to [DistractingCategory].
class DistractingCategoryTypeTransformer {
  factory DistractingCategoryTypeTransformer() => _instance ??= const DistractingCategoryTypeTransformer._();

  const DistractingCategoryTypeTransformer._();

  String encode(DistractingCategory data) => data.value;

  /// Decodes a [dynamic value][data] to a DistractingCategory.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DistractingCategory? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'social': return DistractingCategory.social;
        case r'games': return DistractingCategory.games;
        case r'video': return DistractingCategory.video;
        case r'shopping': return DistractingCategory.shopping;
        case r'chat': return DistractingCategory.chat;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DistractingCategoryTypeTransformer] instance.
  static DistractingCategoryTypeTransformer? _instance;
}

