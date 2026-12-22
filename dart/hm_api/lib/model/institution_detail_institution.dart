//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class InstitutionDetailInstitution {
  /// Returns a new [InstitutionDetailInstitution] instance.
  InstitutionDetailInstitution({
    required this.id,
    required this.name,
    required this.type,
    required this.status,
    required this.contactName,
    required this.contactEmail,
    required this.batches,
    required this.seatsTotal,
    required this.seatsUsed,
    required this.contactPhone,
  });

  String id;

  String name;

  InstitutionType type;

  InstitutionStatus status;

  String contactName;

  String contactEmail;

  int batches;

  int seatsTotal;

  int seatsUsed;

  String? contactPhone;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InstitutionDetailInstitution &&
    other.id == id &&
    other.name == name &&
    other.type == type &&
    other.status == status &&
    other.contactName == contactName &&
    other.contactEmail == contactEmail &&
    other.batches == batches &&
    other.seatsTotal == seatsTotal &&
    other.seatsUsed == seatsUsed &&
    other.contactPhone == contactPhone;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (name.hashCode) +
    (type.hashCode) +
    (status.hashCode) +
    (contactName.hashCode) +
    (contactEmail.hashCode) +
    (batches.hashCode) +
    (seatsTotal.hashCode) +
    (seatsUsed.hashCode) +
    (contactPhone == null ? 0 : contactPhone!.hashCode);

  @override
  String toString() => 'InstitutionDetailInstitution[id=$id, name=$name, type=$type, status=$status, contactName=$contactName, contactEmail=$contactEmail, batches=$batches, seatsTotal=$seatsTotal, seatsUsed=$seatsUsed, contactPhone=$contactPhone]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'name'] = this.name;
      json[r'type'] = this.type;
      json[r'status'] = this.status;
      json[r'contactName'] = this.contactName;
      json[r'contactEmail'] = this.contactEmail;
      json[r'batches'] = this.batches;
      json[r'seatsTotal'] = this.seatsTotal;
      json[r'seatsUsed'] = this.seatsUsed;
    if (this.contactPhone != null) {
      json[r'contactPhone'] = this.contactPhone;
    } else {
      json[r'contactPhone'] = null;
    }
    return json;
  }

  /// Returns a new [InstitutionDetailInstitution] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InstitutionDetailInstitution? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "InstitutionDetailInstitution[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "InstitutionDetailInstitution[id]" has a null value in JSON.');
        assert(json[r'name'] != null, 'Required key "InstitutionDetailInstitution[name]" has a null value in JSON.');
        assert(json[r'type'] != null, 'Required key "InstitutionDetailInstitution[type]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "InstitutionDetailInstitution[status]" has a null value in JSON.');
        assert(json[r'contactName'] != null, 'Required key "InstitutionDetailInstitution[contactName]" has a null value in JSON.');
        assert(json[r'contactEmail'] != null, 'Required key "InstitutionDetailInstitution[contactEmail]" has a null value in JSON.');
        assert(json[r'batches'] != null, 'Required key "InstitutionDetailInstitution[batches]" has a null value in JSON.');
        assert(json[r'seatsTotal'] != null, 'Required key "InstitutionDetailInstitution[seatsTotal]" has a null value in JSON.');
        assert(json[r'seatsUsed'] != null, 'Required key "InstitutionDetailInstitution[seatsUsed]" has a null value in JSON.');
        return true;
      }());

      return InstitutionDetailInstitution(
        id: mapValueOfType<String>(json, r'id')!,
        name: mapValueOfType<String>(json, r'name')!,
        type: InstitutionType.fromJson(json[r'type'])!,
        status: InstitutionStatus.fromJson(json[r'status'])!,
        contactName: mapValueOfType<String>(json, r'contactName')!,
        contactEmail: mapValueOfType<String>(json, r'contactEmail')!,
        batches: mapValueOfType<int>(json, r'batches')!,
        seatsTotal: mapValueOfType<int>(json, r'seatsTotal')!,
        seatsUsed: mapValueOfType<int>(json, r'seatsUsed')!,
        contactPhone: mapValueOfType<String>(json, r'contactPhone'),
      );
    }
    return null;
  }

  static List<InstitutionDetailInstitution> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InstitutionDetailInstitution>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InstitutionDetailInstitution.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InstitutionDetailInstitution> mapFromJson(dynamic json) {
    final map = <String, InstitutionDetailInstitution>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InstitutionDetailInstitution.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InstitutionDetailInstitution-objects as value to a dart map
  static Map<String, List<InstitutionDetailInstitution>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InstitutionDetailInstitution>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InstitutionDetailInstitution.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'name',
    'type',
    'status',
    'contactName',
    'contactEmail',
    'batches',
    'seatsTotal',
    'seatsUsed',
    'contactPhone',
  };
}

