//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PlayVerifyResult {
  /// Returns a new [PlayVerifyResult] instance.
  PlayVerifyResult({
    required this.status,
    required this.subscription,
  });

  PlayVerifyResultStatusEnum status;

  MySubscription subscription;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PlayVerifyResult &&
    other.status == status &&
    other.subscription == subscription;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (status.hashCode) +
    (subscription.hashCode);

  @override
  String toString() => 'PlayVerifyResult[status=$status, subscription=$subscription]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'status'] = this.status;
      json[r'subscription'] = this.subscription;
    return json;
  }

  /// Returns a new [PlayVerifyResult] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PlayVerifyResult? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PlayVerifyResult[$key]" is missing from JSON.');
        });
        assert(json[r'status'] != null, 'Required key "PlayVerifyResult[status]" has a null value in JSON.');
        assert(json[r'subscription'] != null, 'Required key "PlayVerifyResult[subscription]" has a null value in JSON.');
        return true;
      }());

      return PlayVerifyResult(
        status: PlayVerifyResultStatusEnum.fromJson(json[r'status'])!,
        subscription: MySubscription.fromJson(json[r'subscription'])!,
      );
    }
    return null;
  }

  static List<PlayVerifyResult> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PlayVerifyResult>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PlayVerifyResult.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PlayVerifyResult> mapFromJson(dynamic json) {
    final map = <String, PlayVerifyResult>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PlayVerifyResult.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PlayVerifyResult-objects as value to a dart map
  static Map<String, List<PlayVerifyResult>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PlayVerifyResult>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PlayVerifyResult.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'status',
    'subscription',
  };
}


class PlayVerifyResultStatusEnum {
  /// Instantiate a new enum with the provided [value].
  const PlayVerifyResultStatusEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const paid = PlayVerifyResultStatusEnum._(r'paid');
  static const alreadyPaid = PlayVerifyResultStatusEnum._(r'already_paid');
  static const pending = PlayVerifyResultStatusEnum._(r'pending');

  /// List of all possible values in this [enum][PlayVerifyResultStatusEnum].
  static const values = <PlayVerifyResultStatusEnum>[
    paid,
    alreadyPaid,
    pending,
  ];

  static PlayVerifyResultStatusEnum? fromJson(dynamic value) => PlayVerifyResultStatusEnumTypeTransformer().decode(value);

  static List<PlayVerifyResultStatusEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PlayVerifyResultStatusEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PlayVerifyResultStatusEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [PlayVerifyResultStatusEnum] to String,
/// and [decode] dynamic data back to [PlayVerifyResultStatusEnum].
class PlayVerifyResultStatusEnumTypeTransformer {
  factory PlayVerifyResultStatusEnumTypeTransformer() => _instance ??= const PlayVerifyResultStatusEnumTypeTransformer._();

  const PlayVerifyResultStatusEnumTypeTransformer._();

  String encode(PlayVerifyResultStatusEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a PlayVerifyResultStatusEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  PlayVerifyResultStatusEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'paid': return PlayVerifyResultStatusEnum.paid;
        case r'already_paid': return PlayVerifyResultStatusEnum.alreadyPaid;
        case r'pending': return PlayVerifyResultStatusEnum.pending;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [PlayVerifyResultStatusEnumTypeTransformer] instance.
  static PlayVerifyResultStatusEnumTypeTransformer? _instance;
}


