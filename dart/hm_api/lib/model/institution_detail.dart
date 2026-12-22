//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class InstitutionDetail {
  /// Returns a new [InstitutionDetail] instance.
  InstitutionDetail({
    required this.institution,
    this.batches = const [],
    this.seatPlans = const [],
    this.admins = const [],
  });

  InstitutionDetailInstitution institution;

  List<InstituteBatch> batches;

  List<SeatPlanRow> seatPlans;

  List<InstitutionAdminRow> admins;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InstitutionDetail &&
    other.institution == institution &&
    _deepEquality.equals(other.batches, batches) &&
    _deepEquality.equals(other.seatPlans, seatPlans) &&
    _deepEquality.equals(other.admins, admins);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (institution.hashCode) +
    (batches.hashCode) +
    (seatPlans.hashCode) +
    (admins.hashCode);

  @override
  String toString() => 'InstitutionDetail[institution=$institution, batches=$batches, seatPlans=$seatPlans, admins=$admins]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'institution'] = this.institution;
      json[r'batches'] = this.batches;
      json[r'seatPlans'] = this.seatPlans;
      json[r'admins'] = this.admins;
    return json;
  }

  /// Returns a new [InstitutionDetail] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InstitutionDetail? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "InstitutionDetail[$key]" is missing from JSON.');
        });
        assert(json[r'institution'] != null, 'Required key "InstitutionDetail[institution]" has a null value in JSON.');
        assert(json[r'batches'] != null, 'Required key "InstitutionDetail[batches]" has a null value in JSON.');
        assert(json[r'seatPlans'] != null, 'Required key "InstitutionDetail[seatPlans]" has a null value in JSON.');
        assert(json[r'admins'] != null, 'Required key "InstitutionDetail[admins]" has a null value in JSON.');
        return true;
      }());

      return InstitutionDetail(
        institution: InstitutionDetailInstitution.fromJson(json[r'institution'])!,
        batches: InstituteBatch.listFromJson(json[r'batches']),
        seatPlans: SeatPlanRow.listFromJson(json[r'seatPlans']),
        admins: InstitutionAdminRow.listFromJson(json[r'admins']),
      );
    }
    return null;
  }

  static List<InstitutionDetail> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InstitutionDetail>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InstitutionDetail.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InstitutionDetail> mapFromJson(dynamic json) {
    final map = <String, InstitutionDetail>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InstitutionDetail.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InstitutionDetail-objects as value to a dart map
  static Map<String, List<InstitutionDetail>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InstitutionDetail>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InstitutionDetail.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'institution',
    'batches',
    'seatPlans',
    'admins',
  };
}

