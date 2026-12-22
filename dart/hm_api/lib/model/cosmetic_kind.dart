//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class CosmeticKind {
  /// Instantiate a new enum with the provided [value].
  const CosmeticKind._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const avatar = CosmeticKind._(r'avatar');
  static const frame = CosmeticKind._(r'frame');
  static const skin = CosmeticKind._(r'skin');
  static const theme = CosmeticKind._(r'theme');
  static const mapSkin = CosmeticKind._(r'map_skin');
  static const background = CosmeticKind._(r'background');

  /// List of all possible values in this [enum][CosmeticKind].
  static const values = <CosmeticKind>[
    avatar,
    frame,
    skin,
    theme,
    mapSkin,
    background,
  ];

  static CosmeticKind? fromJson(dynamic value) => CosmeticKindTypeTransformer().decode(value);

  static List<CosmeticKind> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CosmeticKind>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CosmeticKind.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [CosmeticKind] to String,
/// and [decode] dynamic data back to [CosmeticKind].
class CosmeticKindTypeTransformer {
  factory CosmeticKindTypeTransformer() => _instance ??= const CosmeticKindTypeTransformer._();

  const CosmeticKindTypeTransformer._();

  String encode(CosmeticKind data) => data.value;

  /// Decodes a [dynamic value][data] to a CosmeticKind.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  CosmeticKind? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'avatar': return CosmeticKind.avatar;
        case r'frame': return CosmeticKind.frame;
        case r'skin': return CosmeticKind.skin;
        case r'theme': return CosmeticKind.theme;
        case r'map_skin': return CosmeticKind.mapSkin;
        case r'background': return CosmeticKind.background;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [CosmeticKindTypeTransformer] instance.
  static CosmeticKindTypeTransformer? _instance;
}

