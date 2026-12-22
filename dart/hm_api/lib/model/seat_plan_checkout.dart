//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SeatPlanCheckout {
  /// Returns a new [SeatPlanCheckout] instance.
  SeatPlanCheckout({
    required this.planId,
    required this.checkout,
  });

  String planId;

  SeatPlanCheckoutCheckout checkout;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SeatPlanCheckout &&
    other.planId == planId &&
    other.checkout == checkout;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (planId.hashCode) +
    (checkout.hashCode);

  @override
  String toString() => 'SeatPlanCheckout[planId=$planId, checkout=$checkout]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'planId'] = this.planId;
      json[r'checkout'] = this.checkout;
    return json;
  }

  /// Returns a new [SeatPlanCheckout] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SeatPlanCheckout? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SeatPlanCheckout[$key]" is missing from JSON.');
        });
        assert(json[r'planId'] != null, 'Required key "SeatPlanCheckout[planId]" has a null value in JSON.');
        assert(json[r'checkout'] != null, 'Required key "SeatPlanCheckout[checkout]" has a null value in JSON.');
        return true;
      }());

      return SeatPlanCheckout(
        planId: mapValueOfType<String>(json, r'planId')!,
        checkout: SeatPlanCheckoutCheckout.fromJson(json[r'checkout'])!,
      );
    }
    return null;
  }

  static List<SeatPlanCheckout> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SeatPlanCheckout>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SeatPlanCheckout.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SeatPlanCheckout> mapFromJson(dynamic json) {
    final map = <String, SeatPlanCheckout>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SeatPlanCheckout.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SeatPlanCheckout-objects as value to a dart map
  static Map<String, List<SeatPlanCheckout>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SeatPlanCheckout>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SeatPlanCheckout.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'planId',
    'checkout',
  };
}

