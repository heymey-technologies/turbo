//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FinanceAttentionItemsInner {
  /// Returns a new [FinanceAttentionItemsInner] instance.
  FinanceAttentionItemsInner({
    required this.kind,
    required this.purchaseId,
    required this.title,
    required this.amountPaise,
    required this.at,
  });

  FinanceAttentionItemsInnerKindEnum kind;

  String purchaseId;

  String title;

  int? amountPaise;

  DateTime at;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FinanceAttentionItemsInner &&
    other.kind == kind &&
    other.purchaseId == purchaseId &&
    other.title == title &&
    other.amountPaise == amountPaise &&
    other.at == at;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (kind.hashCode) +
    (purchaseId.hashCode) +
    (title.hashCode) +
    (amountPaise == null ? 0 : amountPaise!.hashCode) +
    (at.hashCode);

  @override
  String toString() => 'FinanceAttentionItemsInner[kind=$kind, purchaseId=$purchaseId, title=$title, amountPaise=$amountPaise, at=$at]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'kind'] = this.kind;
      json[r'purchaseId'] = this.purchaseId;
      json[r'title'] = this.title;
    if (this.amountPaise != null) {
      json[r'amountPaise'] = this.amountPaise;
    } else {
      json[r'amountPaise'] = null;
    }
      json[r'at'] = this.at.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [FinanceAttentionItemsInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FinanceAttentionItemsInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FinanceAttentionItemsInner[$key]" is missing from JSON.');
        });
        assert(json[r'kind'] != null, 'Required key "FinanceAttentionItemsInner[kind]" has a null value in JSON.');
        assert(json[r'purchaseId'] != null, 'Required key "FinanceAttentionItemsInner[purchaseId]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "FinanceAttentionItemsInner[title]" has a null value in JSON.');
        assert(json[r'at'] != null, 'Required key "FinanceAttentionItemsInner[at]" has a null value in JSON.');
        return true;
      }());

      return FinanceAttentionItemsInner(
        kind: FinanceAttentionItemsInnerKindEnum.fromJson(json[r'kind'])!,
        purchaseId: mapValueOfType<String>(json, r'purchaseId')!,
        title: mapValueOfType<String>(json, r'title')!,
        amountPaise: mapValueOfType<int>(json, r'amountPaise'),
        at: mapDateTime(json, r'at', r'')!,
      );
    }
    return null;
  }

  static List<FinanceAttentionItemsInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FinanceAttentionItemsInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FinanceAttentionItemsInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FinanceAttentionItemsInner> mapFromJson(dynamic json) {
    final map = <String, FinanceAttentionItemsInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FinanceAttentionItemsInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FinanceAttentionItemsInner-objects as value to a dart map
  static Map<String, List<FinanceAttentionItemsInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FinanceAttentionItemsInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FinanceAttentionItemsInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'kind',
    'purchaseId',
    'title',
    'amountPaise',
    'at',
  };
}


class FinanceAttentionItemsInnerKindEnum {
  /// Instantiate a new enum with the provided [value].
  const FinanceAttentionItemsInnerKindEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const pendingStuck = FinanceAttentionItemsInnerKindEnum._(r'pending_stuck');
  static const failedRecent = FinanceAttentionItemsInnerKindEnum._(r'failed_recent');
  static const refundFailed = FinanceAttentionItemsInnerKindEnum._(r'refund_failed');
  static const paidWithoutAccess = FinanceAttentionItemsInnerKindEnum._(r'paid_without_access');
  static const refundedStillActive = FinanceAttentionItemsInnerKindEnum._(r'refunded_still_active');

  /// List of all possible values in this [enum][FinanceAttentionItemsInnerKindEnum].
  static const values = <FinanceAttentionItemsInnerKindEnum>[
    pendingStuck,
    failedRecent,
    refundFailed,
    paidWithoutAccess,
    refundedStillActive,
  ];

  static FinanceAttentionItemsInnerKindEnum? fromJson(dynamic value) => FinanceAttentionItemsInnerKindEnumTypeTransformer().decode(value);

  static List<FinanceAttentionItemsInnerKindEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FinanceAttentionItemsInnerKindEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FinanceAttentionItemsInnerKindEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [FinanceAttentionItemsInnerKindEnum] to String,
/// and [decode] dynamic data back to [FinanceAttentionItemsInnerKindEnum].
class FinanceAttentionItemsInnerKindEnumTypeTransformer {
  factory FinanceAttentionItemsInnerKindEnumTypeTransformer() => _instance ??= const FinanceAttentionItemsInnerKindEnumTypeTransformer._();

  const FinanceAttentionItemsInnerKindEnumTypeTransformer._();

  String encode(FinanceAttentionItemsInnerKindEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a FinanceAttentionItemsInnerKindEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  FinanceAttentionItemsInnerKindEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'pending_stuck': return FinanceAttentionItemsInnerKindEnum.pendingStuck;
        case r'failed_recent': return FinanceAttentionItemsInnerKindEnum.failedRecent;
        case r'refund_failed': return FinanceAttentionItemsInnerKindEnum.refundFailed;
        case r'paid_without_access': return FinanceAttentionItemsInnerKindEnum.paidWithoutAccess;
        case r'refunded_still_active': return FinanceAttentionItemsInnerKindEnum.refundedStillActive;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [FinanceAttentionItemsInnerKindEnumTypeTransformer] instance.
  static FinanceAttentionItemsInnerKindEnumTypeTransformer? _instance;
}


