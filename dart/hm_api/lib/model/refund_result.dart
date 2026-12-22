//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class RefundResult {
  /// Returns a new [RefundResult] instance.
  RefundResult({
    required this.refundId,
    required this.status,
    required this.amountPaise,
  });

  String refundId;

  RefundResultStatusEnum status;

  int amountPaise;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RefundResult &&
    other.refundId == refundId &&
    other.status == status &&
    other.amountPaise == amountPaise;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (refundId.hashCode) +
    (status.hashCode) +
    (amountPaise.hashCode);

  @override
  String toString() => 'RefundResult[refundId=$refundId, status=$status, amountPaise=$amountPaise]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'refundId'] = this.refundId;
      json[r'status'] = this.status;
      json[r'amountPaise'] = this.amountPaise;
    return json;
  }

  /// Returns a new [RefundResult] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RefundResult? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "RefundResult[$key]" is missing from JSON.');
        });
        assert(json[r'refundId'] != null, 'Required key "RefundResult[refundId]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "RefundResult[status]" has a null value in JSON.');
        assert(json[r'amountPaise'] != null, 'Required key "RefundResult[amountPaise]" has a null value in JSON.');
        return true;
      }());

      return RefundResult(
        refundId: mapValueOfType<String>(json, r'refundId')!,
        status: RefundResultStatusEnum.fromJson(json[r'status'])!,
        amountPaise: mapValueOfType<int>(json, r'amountPaise')!,
      );
    }
    return null;
  }

  static List<RefundResult> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RefundResult>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RefundResult.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RefundResult> mapFromJson(dynamic json) {
    final map = <String, RefundResult>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RefundResult.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RefundResult-objects as value to a dart map
  static Map<String, List<RefundResult>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RefundResult>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RefundResult.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'refundId',
    'status',
    'amountPaise',
  };
}


class RefundResultStatusEnum {
  /// Instantiate a new enum with the provided [value].
  const RefundResultStatusEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const processed = RefundResultStatusEnum._(r'processed');

  /// List of all possible values in this [enum][RefundResultStatusEnum].
  static const values = <RefundResultStatusEnum>[
    processed,
  ];

  static RefundResultStatusEnum? fromJson(dynamic value) => RefundResultStatusEnumTypeTransformer().decode(value);

  static List<RefundResultStatusEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RefundResultStatusEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RefundResultStatusEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [RefundResultStatusEnum] to String,
/// and [decode] dynamic data back to [RefundResultStatusEnum].
class RefundResultStatusEnumTypeTransformer {
  factory RefundResultStatusEnumTypeTransformer() => _instance ??= const RefundResultStatusEnumTypeTransformer._();

  const RefundResultStatusEnumTypeTransformer._();

  String encode(RefundResultStatusEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a RefundResultStatusEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  RefundResultStatusEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'processed': return RefundResultStatusEnum.processed;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [RefundResultStatusEnumTypeTransformer] instance.
  static RefundResultStatusEnumTypeTransformer? _instance;
}


