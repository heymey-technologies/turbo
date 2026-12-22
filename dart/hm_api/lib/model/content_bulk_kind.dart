//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class ContentBulkKind {
  /// Instantiate a new enum with the provided [value].
  const ContentBulkKind._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const topics = ContentBulkKind._(r'topics');
  static const lessons = ContentBulkKind._(r'lessons');
  static const questions = ContentBulkKind._(r'questions');

  /// List of all possible values in this [enum][ContentBulkKind].
  static const values = <ContentBulkKind>[
    topics,
    lessons,
    questions,
  ];

  static ContentBulkKind? fromJson(dynamic value) => ContentBulkKindTypeTransformer().decode(value);

  static List<ContentBulkKind> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ContentBulkKind>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ContentBulkKind.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ContentBulkKind] to String,
/// and [decode] dynamic data back to [ContentBulkKind].
class ContentBulkKindTypeTransformer {
  factory ContentBulkKindTypeTransformer() => _instance ??= const ContentBulkKindTypeTransformer._();

  const ContentBulkKindTypeTransformer._();

  String encode(ContentBulkKind data) => data.value;

  /// Decodes a [dynamic value][data] to a ContentBulkKind.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ContentBulkKind? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'topics': return ContentBulkKind.topics;
        case r'lessons': return ContentBulkKind.lessons;
        case r'questions': return ContentBulkKind.questions;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ContentBulkKindTypeTransformer] instance.
  static ContentBulkKindTypeTransformer? _instance;
}

