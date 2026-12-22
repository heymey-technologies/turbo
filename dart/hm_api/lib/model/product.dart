//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class Product {
  /// Returns a new [Product] instance.
  Product({
    required this.id,
    required this.kind,
    required this.title,
    required this.description,
    required this.pricePaise,
    required this.days,
    required this.sparks,
    required this.badge,
    required this.recurring,
    required this.perMonthPaise,
    required this.promo,
  });

  String id;

  ProductKindEnum kind;

  String title;

  String description;

  int pricePaise;

  int? days;

  int? sparks;

  String? badge;

  bool recurring;

  int? perMonthPaise;

  ProductPromo? promo;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Product &&
    other.id == id &&
    other.kind == kind &&
    other.title == title &&
    other.description == description &&
    other.pricePaise == pricePaise &&
    other.days == days &&
    other.sparks == sparks &&
    other.badge == badge &&
    other.recurring == recurring &&
    other.perMonthPaise == perMonthPaise &&
    other.promo == promo;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (kind.hashCode) +
    (title.hashCode) +
    (description.hashCode) +
    (pricePaise.hashCode) +
    (days == null ? 0 : days!.hashCode) +
    (sparks == null ? 0 : sparks!.hashCode) +
    (badge == null ? 0 : badge!.hashCode) +
    (recurring.hashCode) +
    (perMonthPaise == null ? 0 : perMonthPaise!.hashCode) +
    (promo.hashCode);

  @override
  String toString() => 'Product[id=$id, kind=$kind, title=$title, description=$description, pricePaise=$pricePaise, days=$days, sparks=$sparks, badge=$badge, recurring=$recurring, perMonthPaise=$perMonthPaise, promo=$promo]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'kind'] = this.kind;
      json[r'title'] = this.title;
      json[r'description'] = this.description;
      json[r'pricePaise'] = this.pricePaise;
    if (this.days != null) {
      json[r'days'] = this.days;
    } else {
      json[r'days'] = null;
    }
    if (this.sparks != null) {
      json[r'sparks'] = this.sparks;
    } else {
      json[r'sparks'] = null;
    }
    if (this.badge != null) {
      json[r'badge'] = this.badge;
    } else {
      json[r'badge'] = null;
    }
      json[r'recurring'] = this.recurring;
    if (this.perMonthPaise != null) {
      json[r'perMonthPaise'] = this.perMonthPaise;
    } else {
      json[r'perMonthPaise'] = null;
    }
      json[r'promo'] = this.promo;
    return json;
  }

  /// Returns a new [Product] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Product? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "Product[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "Product[id]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "Product[kind]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "Product[title]" has a null value in JSON.');
        assert(json[r'description'] != null, 'Required key "Product[description]" has a null value in JSON.');
        assert(json[r'pricePaise'] != null, 'Required key "Product[pricePaise]" has a null value in JSON.');
        assert(json[r'recurring'] != null, 'Required key "Product[recurring]" has a null value in JSON.');
        return true;
      }());

      return Product(
        id: mapValueOfType<String>(json, r'id')!,
        kind: ProductKindEnum.fromJson(json[r'kind'])!,
        title: mapValueOfType<String>(json, r'title')!,
        description: mapValueOfType<String>(json, r'description')!,
        pricePaise: mapValueOfType<int>(json, r'pricePaise')!,
        days: mapValueOfType<int>(json, r'days'),
        sparks: mapValueOfType<int>(json, r'sparks'),
        badge: mapValueOfType<String>(json, r'badge'),
        recurring: mapValueOfType<bool>(json, r'recurring')!,
        perMonthPaise: mapValueOfType<int>(json, r'perMonthPaise'),
        promo: ProductPromo.fromJson(json[r'promo']),
      );
    }
    return null;
  }

  static List<Product> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Product>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Product.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Product> mapFromJson(dynamic json) {
    final map = <String, Product>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Product.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Product-objects as value to a dart map
  static Map<String, List<Product>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Product>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Product.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'kind',
    'title',
    'description',
    'pricePaise',
    'days',
    'sparks',
    'badge',
    'recurring',
    'perMonthPaise',
    'promo',
  };
}


class ProductKindEnum {
  /// Instantiate a new enum with the provided [value].
  const ProductKindEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const pro = ProductKindEnum._(r'pro');
  static const examPass = ProductKindEnum._(r'exam_pass');
  static const sparks = ProductKindEnum._(r'sparks');
  static const proSub = ProductKindEnum._(r'pro_sub');
  static const trackAddon = ProductKindEnum._(r'track_addon');

  /// List of all possible values in this [enum][ProductKindEnum].
  static const values = <ProductKindEnum>[
    pro,
    examPass,
    sparks,
    proSub,
    trackAddon,
  ];

  static ProductKindEnum? fromJson(dynamic value) => ProductKindEnumTypeTransformer().decode(value);

  static List<ProductKindEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ProductKindEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ProductKindEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ProductKindEnum] to String,
/// and [decode] dynamic data back to [ProductKindEnum].
class ProductKindEnumTypeTransformer {
  factory ProductKindEnumTypeTransformer() => _instance ??= const ProductKindEnumTypeTransformer._();

  const ProductKindEnumTypeTransformer._();

  String encode(ProductKindEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a ProductKindEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ProductKindEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'pro': return ProductKindEnum.pro;
        case r'exam_pass': return ProductKindEnum.examPass;
        case r'sparks': return ProductKindEnum.sparks;
        case r'pro_sub': return ProductKindEnum.proSub;
        case r'track_addon': return ProductKindEnum.trackAddon;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ProductKindEnumTypeTransformer] instance.
  static ProductKindEnumTypeTransformer? _instance;
}


