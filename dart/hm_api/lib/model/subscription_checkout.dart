//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SubscriptionCheckout {
  /// Returns a new [SubscriptionCheckout] instance.
  SubscriptionCheckout({
    required this.id,
    required this.subscriptionId,
    required this.productId,
    required this.amountPaise,
    required this.currency,
    required this.keyId,
    required this.name,
    required this.description,
    required this.prefillEmail,
    required this.mandateTerms,
  });

  String id;

  String subscriptionId;

  String productId;

  int amountPaise;

  SubscriptionCheckoutCurrencyEnum currency;

  String keyId;

  String name;

  String description;

  String? prefillEmail;

  String mandateTerms;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SubscriptionCheckout &&
    other.id == id &&
    other.subscriptionId == subscriptionId &&
    other.productId == productId &&
    other.amountPaise == amountPaise &&
    other.currency == currency &&
    other.keyId == keyId &&
    other.name == name &&
    other.description == description &&
    other.prefillEmail == prefillEmail &&
    other.mandateTerms == mandateTerms;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (subscriptionId.hashCode) +
    (productId.hashCode) +
    (amountPaise.hashCode) +
    (currency.hashCode) +
    (keyId.hashCode) +
    (name.hashCode) +
    (description.hashCode) +
    (prefillEmail == null ? 0 : prefillEmail!.hashCode) +
    (mandateTerms.hashCode);

  @override
  String toString() => 'SubscriptionCheckout[id=$id, subscriptionId=$subscriptionId, productId=$productId, amountPaise=$amountPaise, currency=$currency, keyId=$keyId, name=$name, description=$description, prefillEmail=$prefillEmail, mandateTerms=$mandateTerms]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'subscriptionId'] = this.subscriptionId;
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
      json[r'mandateTerms'] = this.mandateTerms;
    return json;
  }

  /// Returns a new [SubscriptionCheckout] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SubscriptionCheckout? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SubscriptionCheckout[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "SubscriptionCheckout[id]" has a null value in JSON.');
        assert(json[r'subscriptionId'] != null, 'Required key "SubscriptionCheckout[subscriptionId]" has a null value in JSON.');
        assert(json[r'productId'] != null, 'Required key "SubscriptionCheckout[productId]" has a null value in JSON.');
        assert(json[r'amountPaise'] != null, 'Required key "SubscriptionCheckout[amountPaise]" has a null value in JSON.');
        assert(json[r'currency'] != null, 'Required key "SubscriptionCheckout[currency]" has a null value in JSON.');
        assert(json[r'keyId'] != null, 'Required key "SubscriptionCheckout[keyId]" has a null value in JSON.');
        assert(json[r'name'] != null, 'Required key "SubscriptionCheckout[name]" has a null value in JSON.');
        assert(json[r'description'] != null, 'Required key "SubscriptionCheckout[description]" has a null value in JSON.');
        assert(json[r'mandateTerms'] != null, 'Required key "SubscriptionCheckout[mandateTerms]" has a null value in JSON.');
        return true;
      }());

      return SubscriptionCheckout(
        id: mapValueOfType<String>(json, r'id')!,
        subscriptionId: mapValueOfType<String>(json, r'subscriptionId')!,
        productId: mapValueOfType<String>(json, r'productId')!,
        amountPaise: mapValueOfType<int>(json, r'amountPaise')!,
        currency: SubscriptionCheckoutCurrencyEnum.fromJson(json[r'currency'])!,
        keyId: mapValueOfType<String>(json, r'keyId')!,
        name: mapValueOfType<String>(json, r'name')!,
        description: mapValueOfType<String>(json, r'description')!,
        prefillEmail: mapValueOfType<String>(json, r'prefillEmail'),
        mandateTerms: mapValueOfType<String>(json, r'mandateTerms')!,
      );
    }
    return null;
  }

  static List<SubscriptionCheckout> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SubscriptionCheckout>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SubscriptionCheckout.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SubscriptionCheckout> mapFromJson(dynamic json) {
    final map = <String, SubscriptionCheckout>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SubscriptionCheckout.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SubscriptionCheckout-objects as value to a dart map
  static Map<String, List<SubscriptionCheckout>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SubscriptionCheckout>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SubscriptionCheckout.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'subscriptionId',
    'productId',
    'amountPaise',
    'currency',
    'keyId',
    'name',
    'description',
    'prefillEmail',
    'mandateTerms',
  };
}


class SubscriptionCheckoutCurrencyEnum {
  /// Instantiate a new enum with the provided [value].
  const SubscriptionCheckoutCurrencyEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const INR = SubscriptionCheckoutCurrencyEnum._(r'INR');

  /// List of all possible values in this [enum][SubscriptionCheckoutCurrencyEnum].
  static const values = <SubscriptionCheckoutCurrencyEnum>[
    INR,
  ];

  static SubscriptionCheckoutCurrencyEnum? fromJson(dynamic value) => SubscriptionCheckoutCurrencyEnumTypeTransformer().decode(value);

  static List<SubscriptionCheckoutCurrencyEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SubscriptionCheckoutCurrencyEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SubscriptionCheckoutCurrencyEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [SubscriptionCheckoutCurrencyEnum] to String,
/// and [decode] dynamic data back to [SubscriptionCheckoutCurrencyEnum].
class SubscriptionCheckoutCurrencyEnumTypeTransformer {
  factory SubscriptionCheckoutCurrencyEnumTypeTransformer() => _instance ??= const SubscriptionCheckoutCurrencyEnumTypeTransformer._();

  const SubscriptionCheckoutCurrencyEnumTypeTransformer._();

  String encode(SubscriptionCheckoutCurrencyEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a SubscriptionCheckoutCurrencyEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  SubscriptionCheckoutCurrencyEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'INR': return SubscriptionCheckoutCurrencyEnum.INR;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [SubscriptionCheckoutCurrencyEnumTypeTransformer] instance.
  static SubscriptionCheckoutCurrencyEnumTypeTransformer? _instance;
}


