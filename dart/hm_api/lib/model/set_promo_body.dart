//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SetPromoBody {
  /// Returns a new [SetPromoBody] instance.
  SetPromoBody({
    required this.listPricePaise,
    required this.pricePaise,
    this.label,
    this.endsAt,
    required this.confirm,
  });

  /// Minimum value: 100
  /// Maximum value: 10000000
  int listPricePaise;

  /// Minimum value: 100
  /// Maximum value: 10000000
  int pricePaise;

  String? label;

  DateTime? endsAt;

  String confirm;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SetPromoBody &&
    other.listPricePaise == listPricePaise &&
    other.pricePaise == pricePaise &&
    other.label == label &&
    other.endsAt == endsAt &&
    other.confirm == confirm;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (listPricePaise.hashCode) +
    (pricePaise.hashCode) +
    (label == null ? 0 : label!.hashCode) +
    (endsAt == null ? 0 : endsAt!.hashCode) +
    (confirm.hashCode);

  @override
  String toString() => 'SetPromoBody[listPricePaise=$listPricePaise, pricePaise=$pricePaise, label=$label, endsAt=$endsAt, confirm=$confirm]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'listPricePaise'] = this.listPricePaise;
      json[r'pricePaise'] = this.pricePaise;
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
      json[r'confirm'] = this.confirm;
    return json;
  }

  /// Returns a new [SetPromoBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SetPromoBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SetPromoBody[$key]" is missing from JSON.');
        });
        assert(json[r'listPricePaise'] != null, 'Required key "SetPromoBody[listPricePaise]" has a null value in JSON.');
        assert(json[r'pricePaise'] != null, 'Required key "SetPromoBody[pricePaise]" has a null value in JSON.');
        assert(json[r'confirm'] != null, 'Required key "SetPromoBody[confirm]" has a null value in JSON.');
        return true;
      }());

      return SetPromoBody(
        listPricePaise: mapValueOfType<int>(json, r'listPricePaise')!,
        pricePaise: mapValueOfType<int>(json, r'pricePaise')!,
        label: mapValueOfType<String>(json, r'label'),
        endsAt: mapDateTime(json, r'endsAt', r''),
        confirm: mapValueOfType<String>(json, r'confirm')!,
      );
    }
    return null;
  }

  static List<SetPromoBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SetPromoBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SetPromoBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SetPromoBody> mapFromJson(dynamic json) {
    final map = <String, SetPromoBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SetPromoBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SetPromoBody-objects as value to a dart map
  static Map<String, List<SetPromoBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SetPromoBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SetPromoBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'listPricePaise',
    'pricePaise',
    'confirm',
  };
}

