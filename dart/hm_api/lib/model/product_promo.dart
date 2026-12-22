//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ProductPromo {
  /// Returns a new [ProductPromo] instance.
  ProductPromo({
    required this.listPricePaise,
    required this.percentOff,
    required this.label,
    required this.endsAt,
    required this.listPerMonthPaise,
  });

  int listPricePaise;

  int percentOff;

  String? label;

  DateTime? endsAt;

  int? listPerMonthPaise;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ProductPromo &&
    other.listPricePaise == listPricePaise &&
    other.percentOff == percentOff &&
    other.label == label &&
    other.endsAt == endsAt &&
    other.listPerMonthPaise == listPerMonthPaise;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (listPricePaise.hashCode) +
    (percentOff.hashCode) +
    (label == null ? 0 : label!.hashCode) +
    (endsAt == null ? 0 : endsAt!.hashCode) +
    (listPerMonthPaise == null ? 0 : listPerMonthPaise!.hashCode);

  @override
  String toString() => 'ProductPromo[listPricePaise=$listPricePaise, percentOff=$percentOff, label=$label, endsAt=$endsAt, listPerMonthPaise=$listPerMonthPaise]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'listPricePaise'] = this.listPricePaise;
      json[r'percentOff'] = this.percentOff;
    if (this.label != null) {
      json[r'label'] = this.label;
    } else {
      json[r'label'] = null;
    }
    if (this.endsAt != null) {
      json[r'endsAt'] = this.endsAt!.toUtc().toIso8601String();
    } else {
      json[r'endsAt'] = null;
    }
    if (this.listPerMonthPaise != null) {
      json[r'listPerMonthPaise'] = this.listPerMonthPaise;
    } else {
      json[r'listPerMonthPaise'] = null;
    }
    return json;
  }

  /// Returns a new [ProductPromo] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ProductPromo? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ProductPromo[$key]" is missing from JSON.');
        });
        assert(json[r'listPricePaise'] != null, 'Required key "ProductPromo[listPricePaise]" has a null value in JSON.');
        assert(json[r'percentOff'] != null, 'Required key "ProductPromo[percentOff]" has a null value in JSON.');
        return true;
      }());

      return ProductPromo(
        listPricePaise: mapValueOfType<int>(json, r'listPricePaise')!,
        percentOff: mapValueOfType<int>(json, r'percentOff')!,
        label: mapValueOfType<String>(json, r'label'),
        endsAt: mapDateTime(json, r'endsAt', r''),
        listPerMonthPaise: mapValueOfType<int>(json, r'listPerMonthPaise'),
      );
    }
    return null;
  }

  static List<ProductPromo> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ProductPromo>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ProductPromo.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ProductPromo> mapFromJson(dynamic json) {
    final map = <String, ProductPromo>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ProductPromo.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ProductPromo-objects as value to a dart map
  static Map<String, List<ProductPromo>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ProductPromo>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ProductPromo.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'listPricePaise',
    'percentOff',
    'label',
    'endsAt',
    'listPerMonthPaise',
  };
}

