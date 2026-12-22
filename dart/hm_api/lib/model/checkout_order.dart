//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CheckoutOrder {
  /// Returns a new [CheckoutOrder] instance.
  CheckoutOrder({
    required this.orderId,
    required this.productId,
    required this.amountPaise,
    required this.currency,
    required this.keyId,
    required this.name,
    required this.description,
    required this.prefillEmail,
  });

  String orderId;

  String productId;

  int amountPaise;

  CheckoutOrderCurrencyEnum currency;

  String keyId;

  String name;

  String description;

  String? prefillEmail;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CheckoutOrder &&
    other.orderId == orderId &&
    other.productId == productId &&
    other.amountPaise == amountPaise &&
    other.currency == currency &&
    other.keyId == keyId &&
    other.name == name &&
    other.description == description &&
    other.prefillEmail == prefillEmail;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (orderId.hashCode) +
    (productId.hashCode) +
    (amountPaise.hashCode) +
    (currency.hashCode) +
    (keyId.hashCode) +
    (name.hashCode) +
    (description.hashCode) +
    (prefillEmail == null ? 0 : prefillEmail!.hashCode);

  @override
  String toString() => 'CheckoutOrder[orderId=$orderId, productId=$productId, amountPaise=$amountPaise, currency=$currency, keyId=$keyId, name=$name, description=$description, prefillEmail=$prefillEmail]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'orderId'] = this.orderId;
      json[r'productId'] = this.productId;
      json[r'amountPaise'] = this.amountPaise;
      json[r'currency'] = this.currency;
      json[r'keyId'] = this.keyId;
      json[r'name'] = this.name;
      json[r'description'] = this.description;
    if (this.prefillEmail != null) {
      json[r'prefillEmail'] = this.prefillEmail;
    } else {
      json[r'prefillEmail'] = null;
    }
    return json;
  }

  /// Returns a new [CheckoutOrder] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CheckoutOrder? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "CheckoutOrder[$key]" is missing from JSON.');
        });
        assert(json[r'orderId'] != null, 'Required key "CheckoutOrder[orderId]" has a null value in JSON.');
        assert(json[r'productId'] != null, 'Required key "CheckoutOrder[productId]" has a null value in JSON.');
        assert(json[r'amountPaise'] != null, 'Required key "CheckoutOrder[amountPaise]" has a null value in JSON.');
        assert(json[r'currency'] != null, 'Required key "CheckoutOrder[currency]" has a null value in JSON.');
        assert(json[r'keyId'] != null, 'Required key "CheckoutOrder[keyId]" has a null value in JSON.');
        assert(json[r'name'] != null, 'Required key "CheckoutOrder[name]" has a null value in JSON.');
        assert(json[r'description'] != null, 'Required key "CheckoutOrder[description]" has a null value in JSON.');
        return true;
      }());

      return CheckoutOrder(
        orderId: mapValueOfType<String>(json, r'orderId')!,
        productId: mapValueOfType<String>(json, r'productId')!,
        amountPaise: mapValueOfType<int>(json, r'amountPaise')!,
        currency: CheckoutOrderCurrencyEnum.fromJson(json[r'currency'])!,
        keyId: mapValueOfType<String>(json, r'keyId')!,
        name: mapValueOfType<String>(json, r'name')!,
        description: mapValueOfType<String>(json, r'description')!,
        prefillEmail: mapValueOfType<String>(json, r'prefillEmail'),
      );
    }
    return null;
  }

  static List<CheckoutOrder> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CheckoutOrder>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CheckoutOrder.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CheckoutOrder> mapFromJson(dynamic json) {
    final map = <String, CheckoutOrder>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CheckoutOrder.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CheckoutOrder-objects as value to a dart map
  static Map<String, List<CheckoutOrder>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CheckoutOrder>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CheckoutOrder.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'orderId',
    'productId',
    'amountPaise',
    'currency',
    'keyId',
    'name',
    'description',
    'prefillEmail',
  };
}


class CheckoutOrderCurrencyEnum {
  /// Instantiate a new enum with the provided [value].
  const CheckoutOrderCurrencyEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const INR = CheckoutOrderCurrencyEnum._(r'INR');

  /// List of all possible values in this [enum][CheckoutOrderCurrencyEnum].
  static const values = <CheckoutOrderCurrencyEnum>[
    INR,
  ];

  static CheckoutOrderCurrencyEnum? fromJson(dynamic value) => CheckoutOrderCurrencyEnumTypeTransformer().decode(value);

  static List<CheckoutOrderCurrencyEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CheckoutOrderCurrencyEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CheckoutOrderCurrencyEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [CheckoutOrderCurrencyEnum] to String,
/// and [decode] dynamic data back to [CheckoutOrderCurrencyEnum].
class CheckoutOrderCurrencyEnumTypeTransformer {
  factory CheckoutOrderCurrencyEnumTypeTransformer() => _instance ??= const CheckoutOrderCurrencyEnumTypeTransformer._();

  const CheckoutOrderCurrencyEnumTypeTransformer._();

  String encode(CheckoutOrderCurrencyEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a CheckoutOrderCurrencyEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  CheckoutOrderCurrencyEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'INR': return CheckoutOrderCurrencyEnum.INR;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [CheckoutOrderCurrencyEnumTypeTransformer] instance.
  static CheckoutOrderCurrencyEnumTypeTransformer? _instance;
}


