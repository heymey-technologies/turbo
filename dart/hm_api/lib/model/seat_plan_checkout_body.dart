//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SeatPlanCheckoutBody {
  /// Returns a new [SeatPlanCheckoutBody] instance.
  SeatPlanCheckoutBody({
    required this.seats,
    required this.months,
  });

  /// Minimum value: 1
  /// Maximum value: 100000
  int seats;

  /// Minimum value: 1
  /// Maximum value: 12
  int months;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SeatPlanCheckoutBody &&
    other.seats == seats &&
    other.months == months;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (seats.hashCode) +
    (months.hashCode);

  @override
  String toString() => 'SeatPlanCheckoutBody[seats=$seats, months=$months]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'seats'] = this.seats;
      json[r'months'] = this.months;
    return json;
  }

  /// Returns a new [SeatPlanCheckoutBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SeatPlanCheckoutBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SeatPlanCheckoutBody[$key]" is missing from JSON.');
        });
        assert(json[r'seats'] != null, 'Required key "SeatPlanCheckoutBody[seats]" has a null value in JSON.');
        assert(json[r'months'] != null, 'Required key "SeatPlanCheckoutBody[months]" has a null value in JSON.');
        return true;
      }());

      return SeatPlanCheckoutBody(
        seats: mapValueOfType<int>(json, r'seats')!,
        months: mapValueOfType<int>(json, r'months')!,
      );
    }
    return null;
  }

  static List<SeatPlanCheckoutBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SeatPlanCheckoutBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SeatPlanCheckoutBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SeatPlanCheckoutBody> mapFromJson(dynamic json) {
    final map = <String, SeatPlanCheckoutBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SeatPlanCheckoutBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SeatPlanCheckoutBody-objects as value to a dart map
  static Map<String, List<SeatPlanCheckoutBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SeatPlanCheckoutBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SeatPlanCheckoutBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'seats',
    'months',
  };
}

