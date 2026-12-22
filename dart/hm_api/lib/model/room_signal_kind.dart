//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class RoomSignalKind {
  /// Instantiate a new enum with the provided [value].
  const RoomSignalKind._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const offer = RoomSignalKind._(r'offer');
  static const answer = RoomSignalKind._(r'answer');
  static const ice = RoomSignalKind._(r'ice');
  static const bye = RoomSignalKind._(r'bye');

  /// List of all possible values in this [enum][RoomSignalKind].
  static const values = <RoomSignalKind>[
    offer,
    answer,
    ice,
    bye,
  ];

  static RoomSignalKind? fromJson(dynamic value) => RoomSignalKindTypeTransformer().decode(value);

  static List<RoomSignalKind> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RoomSignalKind>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RoomSignalKind.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [RoomSignalKind] to String,
/// and [decode] dynamic data back to [RoomSignalKind].
class RoomSignalKindTypeTransformer {
  factory RoomSignalKindTypeTransformer() => _instance ??= const RoomSignalKindTypeTransformer._();

  const RoomSignalKindTypeTransformer._();

  String encode(RoomSignalKind data) => data.value;

  /// Decodes a [dynamic value][data] to a RoomSignalKind.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  RoomSignalKind? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'offer': return RoomSignalKind.offer;
        case r'answer': return RoomSignalKind.answer;
        case r'ice': return RoomSignalKind.ice;
        case r'bye': return RoomSignalKind.bye;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [RoomSignalKindTypeTransformer] instance.
  static RoomSignalKindTypeTransformer? _instance;
}

