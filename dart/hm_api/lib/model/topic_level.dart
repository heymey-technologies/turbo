//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class TopicLevel {
  /// Instantiate a new enum with the provided [value].
  const TopicLevel._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const basics = TopicLevel._(r'basics');
  static const core = TopicLevel._(r'core');
  static const advanced = TopicLevel._(r'advanced');
  static const practice = TopicLevel._(r'practice');

  /// List of all possible values in this [enum][TopicLevel].
  static const values = <TopicLevel>[
    basics,
    core,
    advanced,
    practice,
  ];

  static TopicLevel? fromJson(dynamic value) => TopicLevelTypeTransformer().decode(value);

  static List<TopicLevel> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <TopicLevel>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = TopicLevel.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [TopicLevel] to String,
/// and [decode] dynamic data back to [TopicLevel].
class TopicLevelTypeTransformer {
  factory TopicLevelTypeTransformer() => _instance ??= const TopicLevelTypeTransformer._();

  const TopicLevelTypeTransformer._();

  String encode(TopicLevel data) => data.value;

  /// Decodes a [dynamic value][data] to a TopicLevel.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  TopicLevel? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'basics': return TopicLevel.basics;
        case r'core': return TopicLevel.core;
        case r'advanced': return TopicLevel.advanced;
        case r'practice': return TopicLevel.practice;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [TopicLevelTypeTransformer] instance.
  static TopicLevelTypeTransformer? _instance;
}

