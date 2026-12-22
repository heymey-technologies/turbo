//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class ChallengePhase {
  /// Instantiate a new enum with the provided [value].
  const ChallengePhase._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const draft = ChallengePhase._(r'draft');
  static const scheduled = ChallengePhase._(r'scheduled');
  static const running = ChallengePhase._(r'running');
  static const ended = ChallengePhase._(r'ended');
  static const archived = ChallengePhase._(r'archived');

  /// List of all possible values in this [enum][ChallengePhase].
  static const values = <ChallengePhase>[
    draft,
    scheduled,
    running,
    ended,
    archived,
  ];

  static ChallengePhase? fromJson(dynamic value) => ChallengePhaseTypeTransformer().decode(value);

  static List<ChallengePhase> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChallengePhase>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChallengePhase.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ChallengePhase] to String,
/// and [decode] dynamic data back to [ChallengePhase].
class ChallengePhaseTypeTransformer {
  factory ChallengePhaseTypeTransformer() => _instance ??= const ChallengePhaseTypeTransformer._();

  const ChallengePhaseTypeTransformer._();

  String encode(ChallengePhase data) => data.value;

  /// Decodes a [dynamic value][data] to a ChallengePhase.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ChallengePhase? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'draft': return ChallengePhase.draft;
        case r'scheduled': return ChallengePhase.scheduled;
        case r'running': return ChallengePhase.running;
        case r'ended': return ChallengePhase.ended;
        case r'archived': return ChallengePhase.archived;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ChallengePhaseTypeTransformer] instance.
  static ChallengePhaseTypeTransformer? _instance;
}

