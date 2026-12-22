//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class ChallengeStatus {
  /// Instantiate a new enum with the provided [value].
  const ChallengeStatus._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const draft = ChallengeStatus._(r'draft');
  static const live = ChallengeStatus._(r'live');
  static const archived = ChallengeStatus._(r'archived');

  /// List of all possible values in this [enum][ChallengeStatus].
  static const values = <ChallengeStatus>[
    draft,
    live,
    archived,
  ];

  static ChallengeStatus? fromJson(dynamic value) => ChallengeStatusTypeTransformer().decode(value);

  static List<ChallengeStatus> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChallengeStatus>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChallengeStatus.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ChallengeStatus] to String,
/// and [decode] dynamic data back to [ChallengeStatus].
class ChallengeStatusTypeTransformer {
  factory ChallengeStatusTypeTransformer() => _instance ??= const ChallengeStatusTypeTransformer._();

  const ChallengeStatusTypeTransformer._();

  String encode(ChallengeStatus data) => data.value;

  /// Decodes a [dynamic value][data] to a ChallengeStatus.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ChallengeStatus? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'draft': return ChallengeStatus.draft;
        case r'live': return ChallengeStatus.live;
        case r'archived': return ChallengeStatus.archived;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ChallengeStatusTypeTransformer] instance.
  static ChallengeStatusTypeTransformer? _instance;
}

