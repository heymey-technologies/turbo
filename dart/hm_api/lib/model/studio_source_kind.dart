//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class StudioSourceKind {
  /// Instantiate a new enum with the provided [value].
  const StudioSourceKind._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const pyq = StudioSourceKind._(r'pyq');
  static const textbook = StudioSourceKind._(r'textbook');
  static const official = StudioSourceKind._(r'official');
  static const original = StudioSourceKind._(r'original');

  /// List of all possible values in this [enum][StudioSourceKind].
  static const values = <StudioSourceKind>[
    pyq,
    textbook,
    official,
    original,
  ];

  static StudioSourceKind? fromJson(dynamic value) => StudioSourceKindTypeTransformer().decode(value);

  static List<StudioSourceKind> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StudioSourceKind>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StudioSourceKind.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [StudioSourceKind] to String,
/// and [decode] dynamic data back to [StudioSourceKind].
class StudioSourceKindTypeTransformer {
  factory StudioSourceKindTypeTransformer() => _instance ??= const StudioSourceKindTypeTransformer._();

  const StudioSourceKindTypeTransformer._();

  String encode(StudioSourceKind data) => data.value;

  /// Decodes a [dynamic value][data] to a StudioSourceKind.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  StudioSourceKind? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'pyq': return StudioSourceKind.pyq;
        case r'textbook': return StudioSourceKind.textbook;
        case r'official': return StudioSourceKind.official;
        case r'original': return StudioSourceKind.original;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [StudioSourceKindTypeTransformer] instance.
  static StudioSourceKindTypeTransformer? _instance;
}

