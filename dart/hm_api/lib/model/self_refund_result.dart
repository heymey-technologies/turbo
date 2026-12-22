//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SelfRefundResult {
  /// Returns a new [SelfRefundResult] instance.
  SelfRefundResult({
    required this.status,
    required this.amountPaise,
    required this.subscription,
  });

  SelfRefundResultStatusEnum status;

  int amountPaise;

  MySubscription subscription;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SelfRefundResult &&
    other.status == status &&
    other.amountPaise == amountPaise &&
    other.subscription == subscription;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (status.hashCode) +
    (amountPaise.hashCode) +
    (subscription.hashCode);

  @override
  String toString() => 'SelfRefundResult[status=$status, amountPaise=$amountPaise, subscription=$subscription]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'status'] = this.status;
      json[r'amountPaise'] = this.amountPaise;
      json[r'subscription'] = this.subscription;
    return json;
  }

  /// Returns a new [SelfRefundResult] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SelfRefundResult? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SelfRefundResult[$key]" is missing from JSON.');
        });
        assert(json[r'status'] != null, 'Required key "SelfRefundResult[status]" has a null value in JSON.');
        assert(json[r'amountPaise'] != null, 'Required key "SelfRefundResult[amountPaise]" has a null value in JSON.');
        assert(json[r'subscription'] != null, 'Required key "SelfRefundResult[subscription]" has a null value in JSON.');
        return true;
      }());

      return SelfRefundResult(
        status: SelfRefundResultStatusEnum.fromJson(json[r'status'])!,
        amountPaise: mapValueOfType<int>(json, r'amountPaise')!,
        subscription: MySubscription.fromJson(json[r'subscription'])!,
      );
    }
    return null;
  }

  static List<SelfRefundResult> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SelfRefundResult>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SelfRefundResult.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SelfRefundResult> mapFromJson(dynamic json) {
    final map = <String, SelfRefundResult>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SelfRefundResult.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SelfRefundResult-objects as value to a dart map
  static Map<String, List<SelfRefundResult>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SelfRefundResult>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SelfRefundResult.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'status',
    'amountPaise',
    'subscription',
  };
}


class SelfRefundResultStatusEnum {
  /// Instantiate a new enum with the provided [value].
  const SelfRefundResultStatusEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const refunded = SelfRefundResultStatusEnum._(r'refunded');

  /// List of all possible values in this [enum][SelfRefundResultStatusEnum].
  static const values = <SelfRefundResultStatusEnum>[
    refunded,
  ];

  static SelfRefundResultStatusEnum? fromJson(dynamic value) => SelfRefundResultStatusEnumTypeTransformer().decode(value);

  static List<SelfRefundResultStatusEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SelfRefundResultStatusEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SelfRefundResultStatusEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [SelfRefundResultStatusEnum] to String,
/// and [decode] dynamic data back to [SelfRefundResultStatusEnum].
class SelfRefundResultStatusEnumTypeTransformer {
  factory SelfRefundResultStatusEnumTypeTransformer() => _instance ??= const SelfRefundResultStatusEnumTypeTransformer._();

  const SelfRefundResultStatusEnumTypeTransformer._();

  String encode(SelfRefundResultStatusEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a SelfRefundResultStatusEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  SelfRefundResultStatusEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'refunded': return SelfRefundResultStatusEnum.refunded;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [SelfRefundResultStatusEnumTypeTransformer] instance.
  static SelfRefundResultStatusEnumTypeTransformer? _instance;
}


