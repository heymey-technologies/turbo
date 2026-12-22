//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class OnboardInstitutionBodySeatPlan {
  /// Returns a new [OnboardInstitutionBodySeatPlan] instance.
  OnboardInstitutionBodySeatPlan({
    required this.seats,
    required this.startsAt,
    required this.endsAt,
    this.pricePaise,
    required this.invoiceRef,
  });

  /// Minimum value: 1
  /// Maximum value: 100000
  int seats;

  DateTime startsAt;

  DateTime endsAt;

  /// Minimum value: 0
  /// Maximum value: 10000000000
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? pricePaise;

  String invoiceRef;

  @override
  bool operator ==(Object other) => identical(this, other) || other is OnboardInstitutionBodySeatPlan &&
    other.seats == seats &&
    other.startsAt == startsAt &&
    other.endsAt == endsAt &&
    other.pricePaise == pricePaise &&
    other.invoiceRef == invoiceRef;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (seats.hashCode) +
    (startsAt.hashCode) +
    (endsAt.hashCode) +
    (pricePaise == null ? 0 : pricePaise!.hashCode) +
    (invoiceRef.hashCode);

  @override
  String toString() => 'OnboardInstitutionBodySeatPlan[seats=$seats, startsAt=$startsAt, endsAt=$endsAt, pricePaise=$pricePaise, invoiceRef=$invoiceRef]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'seats'] = this.seats;
      json[r'startsAt'] = this.startsAt.toUtc().toIso8601String();
      json[r'endsAt'] = this.endsAt.toUtc().toIso8601String();
    if (this.pricePaise != null) {
      json[r'pricePaise'] = this.pricePaise;
    } else {
      json[r'pricePaise'] = null;
    }
      json[r'invoiceRef'] = this.invoiceRef;
    return json;
  }

  /// Returns a new [OnboardInstitutionBodySeatPlan] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static OnboardInstitutionBodySeatPlan? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "OnboardInstitutionBodySeatPlan[$key]" is missing from JSON.');
        });
        assert(json[r'seats'] != null, 'Required key "OnboardInstitutionBodySeatPlan[seats]" has a null value in JSON.');
        assert(json[r'startsAt'] != null, 'Required key "OnboardInstitutionBodySeatPlan[startsAt]" has a null value in JSON.');
        assert(json[r'endsAt'] != null, 'Required key "OnboardInstitutionBodySeatPlan[endsAt]" has a null value in JSON.');
        assert(json[r'invoiceRef'] != null, 'Required key "OnboardInstitutionBodySeatPlan[invoiceRef]" has a null value in JSON.');
        return true;
      }());

      return OnboardInstitutionBodySeatPlan(
        seats: mapValueOfType<int>(json, r'seats')!,
        startsAt: mapDateTime(json, r'startsAt', r'')!,
        endsAt: mapDateTime(json, r'endsAt', r'')!,
        pricePaise: mapValueOfType<int>(json, r'pricePaise'),
        invoiceRef: mapValueOfType<String>(json, r'invoiceRef')!,
      );
    }
    return null;
  }

  static List<OnboardInstitutionBodySeatPlan> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <OnboardInstitutionBodySeatPlan>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = OnboardInstitutionBodySeatPlan.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, OnboardInstitutionBodySeatPlan> mapFromJson(dynamic json) {
    final map = <String, OnboardInstitutionBodySeatPlan>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = OnboardInstitutionBodySeatPlan.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of OnboardInstitutionBodySeatPlan-objects as value to a dart map
  static Map<String, List<OnboardInstitutionBodySeatPlan>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<OnboardInstitutionBodySeatPlan>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = OnboardInstitutionBodySeatPlan.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'seats',
    'startsAt',
    'endsAt',
    'invoiceRef',
  };
}

