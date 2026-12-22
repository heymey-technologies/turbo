//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class FollowState {
  /// Instantiate a new enum with the provided [value].
  const FollowState._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const none = FollowState._(r'none');
  static const following = FollowState._(r'following');
  static const requested = FollowState._(r'requested');

  /// List of all possible values in this [enum][FollowState].
  static const values = <FollowState>[
    none,
    following,
    requested,
  ];

  static FollowState? fromJson(dynamic value) => FollowStateTypeTransformer().decode(value);

  static List<FollowState> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FollowState>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FollowState.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [FollowState] to String,
/// and [decode] dynamic data back to [FollowState].
class FollowStateTypeTransformer {
  factory FollowStateTypeTransformer() => _instance ??= const FollowStateTypeTransformer._();

  const FollowStateTypeTransformer._();

  String encode(FollowState data) => data.value;

  /// Decodes a [dynamic value][data] to a FollowState.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  FollowState? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'none': return FollowState.none;
        case r'following': return FollowState.following;
        case r'requested': return FollowState.requested;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [FollowStateTypeTransformer] instance.
  static FollowStateTypeTransformer? _instance;
}

