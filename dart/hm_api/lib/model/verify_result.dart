//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class VerifyResult {
  /// Returns a new [VerifyResult] instance.
  VerifyResult({
    required this.status,
    required this.subscription,
  });

  VerifyResultStatusEnum status;

  MySubscription subscription;

  @override
  bool operator ==(Object other) => identical(this, other) || other is VerifyResult &&
    other.status == status &&
    other.subscription == subscription;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (status.hashCode) +
    (subscription.hashCode);

  @override
  String toString() => 'VerifyResult[status=$status, subscription=$subscription]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'status'] = this.status;
      json[r'subscription'] = this.subscription;
    return json;
  }

  /// Returns a new [VerifyResult] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static VerifyResult? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "VerifyResult[$key]" is missing from JSON.');
        });
        assert(json[r'status'] != null, 'Required key "VerifyResult[status]" has a null value in JSON.');
        assert(json[r'subscription'] != null, 'Required key "VerifyResult[subscription]" has a null value in JSON.');
        return true;
      }());

      return VerifyResult(
        status: VerifyResultStatusEnum.fromJson(json[r'status'])!,
        subscription: MySubscription.fromJson(json[r'subscription'])!,
      );
    }
    return null;
  }

  static List<VerifyResult> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <VerifyResult>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = VerifyResult.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, VerifyResult> mapFromJson(dynamic json) {
    final map = <String, VerifyResult>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = VerifyResult.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of VerifyResult-objects as value to a dart map
  static Map<String, List<VerifyResult>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<VerifyResult>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = VerifyResult.listFromJson(entry.value, growable: growable,);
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


class VerifyResultStatusEnum {
  /// Instantiate a new enum with the provided [value].
  const VerifyResultStatusEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const paid = VerifyResultStatusEnum._(r'paid');
  static const alreadyPaid = VerifyResultStatusEnum._(r'already_paid');

  /// List of all possible values in this [enum][VerifyResultStatusEnum].
  static const values = <VerifyResultStatusEnum>[
    paid,
    alreadyPaid,
  ];

  static VerifyResultStatusEnum? fromJson(dynamic value) => VerifyResultStatusEnumTypeTransformer().decode(value);

  static List<VerifyResultStatusEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <VerifyResultStatusEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = VerifyResultStatusEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [VerifyResultStatusEnum] to String,
/// and [decode] dynamic data back to [VerifyResultStatusEnum].
class VerifyResultStatusEnumTypeTransformer {
  factory VerifyResultStatusEnumTypeTransformer() => _instance ??= const VerifyResultStatusEnumTypeTransformer._();

  const VerifyResultStatusEnumTypeTransformer._();

  String encode(VerifyResultStatusEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a VerifyResultStatusEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  VerifyResultStatusEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'paid': return VerifyResultStatusEnum.paid;
        case r'already_paid': return VerifyResultStatusEnum.alreadyPaid;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [VerifyResultStatusEnumTypeTransformer] instance.
  static VerifyResultStatusEnumTypeTransformer? _instance;
}


