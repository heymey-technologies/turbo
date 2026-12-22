//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SeatPlanRow {
  /// Returns a new [SeatPlanRow] instance.
  SeatPlanRow({
    required this.id,
    required this.seats,
    required this.seatsUsed,
    required this.startsAt,
    required this.endsAt,
    required this.pricePaise,
    required this.status,
    required this.paidVia,
    required this.paymentRef,
  });

  String id;

  int seats;

  int seatsUsed;

  DateTime startsAt;

  DateTime endsAt;

  int pricePaise;

  SeatPlanStatus status;

  String paidVia;

  String? paymentRef;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SeatPlanRow &&
    other.id == id &&
    other.seats == seats &&
    other.seatsUsed == seatsUsed &&
    other.startsAt == startsAt &&
    other.endsAt == endsAt &&
    other.pricePaise == pricePaise &&
    other.status == status &&
    other.paidVia == paidVia &&
    other.paymentRef == paymentRef;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (seats.hashCode) +
    (seatsUsed.hashCode) +
    (startsAt.hashCode) +
    (endsAt.hashCode) +
    (pricePaise.hashCode) +
    (status.hashCode) +
    (paidVia.hashCode) +
    (paymentRef == null ? 0 : paymentRef!.hashCode);

  @override
  String toString() => 'SeatPlanRow[id=$id, seats=$seats, seatsUsed=$seatsUsed, startsAt=$startsAt, endsAt=$endsAt, pricePaise=$pricePaise, status=$status, paidVia=$paidVia, paymentRef=$paymentRef]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'seats'] = this.seats;
      json[r'seatsUsed'] = this.seatsUsed;
      json[r'startsAt'] = this.startsAt.toUtc().toIso8601String();
      json[r'endsAt'] = this.endsAt.toUtc().toIso8601String();
      json[r'pricePaise'] = this.pricePaise;
      json[r'status'] = this.status;
      json[r'paidVia'] = this.paidVia;
    if (this.paymentRef != null) {
      json[r'paymentRef'] = this.paymentRef;
    } else {
      json[r'paymentRef'] = null;
    }
    return json;
  }

  /// Returns a new [SeatPlanRow] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SeatPlanRow? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SeatPlanRow[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "SeatPlanRow[id]" has a null value in JSON.');
        assert(json[r'seats'] != null, 'Required key "SeatPlanRow[seats]" has a null value in JSON.');
        assert(json[r'seatsUsed'] != null, 'Required key "SeatPlanRow[seatsUsed]" has a null value in JSON.');
        assert(json[r'startsAt'] != null, 'Required key "SeatPlanRow[startsAt]" has a null value in JSON.');
        assert(json[r'endsAt'] != null, 'Required key "SeatPlanRow[endsAt]" has a null value in JSON.');
        assert(json[r'pricePaise'] != null, 'Required key "SeatPlanRow[pricePaise]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "SeatPlanRow[status]" has a null value in JSON.');
        assert(json[r'paidVia'] != null, 'Required key "SeatPlanRow[paidVia]" has a null value in JSON.');
        return true;
      }());

      return SeatPlanRow(
        id: mapValueOfType<String>(json, r'id')!,
        seats: mapValueOfType<int>(json, r'seats')!,
        seatsUsed: mapValueOfType<int>(json, r'seatsUsed')!,
        startsAt: mapDateTime(json, r'startsAt', r'')!,
        endsAt: mapDateTime(json, r'endsAt', r'')!,
        pricePaise: mapValueOfType<int>(json, r'pricePaise')!,
        status: SeatPlanStatus.fromJson(json[r'status'])!,
        paidVia: mapValueOfType<String>(json, r'paidVia')!,
        paymentRef: mapValueOfType<String>(json, r'paymentRef'),
      );
    }
    return null;
  }

  static List<SeatPlanRow> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SeatPlanRow>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SeatPlanRow.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SeatPlanRow> mapFromJson(dynamic json) {
    final map = <String, SeatPlanRow>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SeatPlanRow.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SeatPlanRow-objects as value to a dart map
  static Map<String, List<SeatPlanRow>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SeatPlanRow>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SeatPlanRow.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'seats',
    'seatsUsed',
    'startsAt',
    'endsAt',
    'pricePaise',
    'status',
    'paidVia',
    'paymentRef',
  };
}

