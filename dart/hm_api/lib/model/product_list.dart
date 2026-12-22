//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ProductList {
  /// Returns a new [ProductList] instance.
  ProductList({
    this.items = const [],
    required this.currency,
    required this.priceNote,
    this.proFeatures = const [],
    required this.serverNow,
    required this.live,
  });

  List<Product> items;

  ProductListCurrencyEnum currency;

  String priceNote;

  List<String> proFeatures;

  DateTime serverNow;

  bool live;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ProductList &&
    _deepEquality.equals(other.items, items) &&
    other.currency == currency &&
    other.priceNote == priceNote &&
    _deepEquality.equals(other.proFeatures, proFeatures) &&
    other.serverNow == serverNow &&
    other.live == live;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (items.hashCode) +
    (currency.hashCode) +
    (priceNote.hashCode) +
    (proFeatures.hashCode) +
    (serverNow.hashCode) +
    (live.hashCode);

  @override
  String toString() => 'ProductList[items=$items, currency=$currency, priceNote=$priceNote, proFeatures=$proFeatures, serverNow=$serverNow, live=$live]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'items'] = this.items;
      json[r'currency'] = this.currency;
      json[r'priceNote'] = this.priceNote;
      json[r'proFeatures'] = this.proFeatures;
      json[r'serverNow'] = this.serverNow.toUtc().toIso8601String();
      json[r'live'] = this.live;
    return json;
  }

  /// Returns a new [ProductList] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ProductList? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ProductList[$key]" is missing from JSON.');
        });
        assert(json[r'items'] != null, 'Required key "ProductList[items]" has a null value in JSON.');
        assert(json[r'currency'] != null, 'Required key "ProductList[currency]" has a null value in JSON.');
        assert(json[r'priceNote'] != null, 'Required key "ProductList[priceNote]" has a null value in JSON.');
        assert(json[r'proFeatures'] != null, 'Required key "ProductList[proFeatures]" has a null value in JSON.');
        assert(json[r'serverNow'] != null, 'Required key "ProductList[serverNow]" has a null value in JSON.');
        assert(json[r'live'] != null, 'Required key "ProductList[live]" has a null value in JSON.');
        return true;
      }());

      return ProductList(
        items: Product.listFromJson(json[r'items']),
        currency: ProductListCurrencyEnum.fromJson(json[r'currency'])!,
        priceNote: mapValueOfType<String>(json, r'priceNote')!,
        proFeatures: json[r'proFeatures'] is Iterable
            ? (json[r'proFeatures'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        serverNow: mapDateTime(json, r'serverNow', r'')!,
        live: mapValueOfType<bool>(json, r'live')!,
      );
    }
    return null;
  }

  static List<ProductList> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ProductList>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ProductList.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ProductList> mapFromJson(dynamic json) {
    final map = <String, ProductList>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ProductList.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ProductList-objects as value to a dart map
  static Map<String, List<ProductList>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ProductList>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ProductList.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'items',
    'currency',
    'priceNote',
    'proFeatures',
    'serverNow',
    'live',
  };
}


class ProductListCurrencyEnum {
  /// Instantiate a new enum with the provided [value].
  const ProductListCurrencyEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const INR = ProductListCurrencyEnum._(r'INR');

  /// List of all possible values in this [enum][ProductListCurrencyEnum].
  static const values = <ProductListCurrencyEnum>[
    INR,
  ];

  static ProductListCurrencyEnum? fromJson(dynamic value) => ProductListCurrencyEnumTypeTransformer().decode(value);

  static List<ProductListCurrencyEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ProductListCurrencyEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ProductListCurrencyEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ProductListCurrencyEnum] to String,
/// and [decode] dynamic data back to [ProductListCurrencyEnum].
class ProductListCurrencyEnumTypeTransformer {
  factory ProductListCurrencyEnumTypeTransformer() => _instance ??= const ProductListCurrencyEnumTypeTransformer._();

  const ProductListCurrencyEnumTypeTransformer._();

  String encode(ProductListCurrencyEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a ProductListCurrencyEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ProductListCurrencyEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'INR': return ProductListCurrencyEnum.INR;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ProductListCurrencyEnumTypeTransformer] instance.
  static ProductListCurrencyEnumTypeTransformer? _instance;
}


