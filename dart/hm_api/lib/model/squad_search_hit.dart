//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SquadSearchHit {
  /// Returns a new [SquadSearchHit] instance.
  SquadSearchHit({
    required this.squad,
    required this.joinState,
  });

  SquadSearchHitSquad squad;

  SquadSearchHitJoinStateEnum joinState;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SquadSearchHit &&
    other.squad == squad &&
    other.joinState == joinState;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (squad.hashCode) +
    (joinState.hashCode);

  @override
  String toString() => 'SquadSearchHit[squad=$squad, joinState=$joinState]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'squad'] = this.squad;
      json[r'joinState'] = this.joinState;
    return json;
  }

  /// Returns a new [SquadSearchHit] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SquadSearchHit? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SquadSearchHit[$key]" is missing from JSON.');
        });
        assert(json[r'squad'] != null, 'Required key "SquadSearchHit[squad]" has a null value in JSON.');
        assert(json[r'joinState'] != null, 'Required key "SquadSearchHit[joinState]" has a null value in JSON.');
        return true;
      }());

      return SquadSearchHit(
        squad: SquadSearchHitSquad.fromJson(json[r'squad'])!,
        joinState: SquadSearchHitJoinStateEnum.fromJson(json[r'joinState'])!,
      );
    }
    return null;
  }

  static List<SquadSearchHit> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SquadSearchHit>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SquadSearchHit.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SquadSearchHit> mapFromJson(dynamic json) {
    final map = <String, SquadSearchHit>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SquadSearchHit.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SquadSearchHit-objects as value to a dart map
  static Map<String, List<SquadSearchHit>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SquadSearchHit>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SquadSearchHit.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'squad',
    'joinState',
  };
}


class SquadSearchHitJoinStateEnum {
  /// Instantiate a new enum with the provided [value].
  const SquadSearchHitJoinStateEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const none = SquadSearchHitJoinStateEnum._(r'none');
  static const pending = SquadSearchHitJoinStateEnum._(r'pending');
  static const declined = SquadSearchHitJoinStateEnum._(r'declined');

  /// List of all possible values in this [enum][SquadSearchHitJoinStateEnum].
  static const values = <SquadSearchHitJoinStateEnum>[
    none,
    pending,
    declined,
  ];

  static SquadSearchHitJoinStateEnum? fromJson(dynamic value) => SquadSearchHitJoinStateEnumTypeTransformer().decode(value);

  static List<SquadSearchHitJoinStateEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SquadSearchHitJoinStateEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SquadSearchHitJoinStateEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [SquadSearchHitJoinStateEnum] to String,
/// and [decode] dynamic data back to [SquadSearchHitJoinStateEnum].
class SquadSearchHitJoinStateEnumTypeTransformer {
  factory SquadSearchHitJoinStateEnumTypeTransformer() => _instance ??= const SquadSearchHitJoinStateEnumTypeTransformer._();

  const SquadSearchHitJoinStateEnumTypeTransformer._();

  String encode(SquadSearchHitJoinStateEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a SquadSearchHitJoinStateEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  SquadSearchHitJoinStateEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'none': return SquadSearchHitJoinStateEnum.none;
        case r'pending': return SquadSearchHitJoinStateEnum.pending;
        case r'declined': return SquadSearchHitJoinStateEnum.declined;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [SquadSearchHitJoinStateEnumTypeTransformer] instance.
  static SquadSearchHitJoinStateEnumTypeTransformer? _instance;
}


