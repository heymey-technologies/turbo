//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class InstitutionInvite {
  /// Returns a new [InstitutionInvite] instance.
  InstitutionInvite({
    required this.id,
    required this.email,
    required this.contactName,
    required this.role,
    required this.status,
    required this.createdAt,
    required this.expiresAt,
    required this.lastSentAt,
    required this.sendCount,
    required this.acceptedAt,
  });

  String id;

  String email;

  String? contactName;

  InstitutionInviteRole role;

  InstitutionInviteStatus status;

  DateTime createdAt;

  DateTime expiresAt;

  DateTime? lastSentAt;

  int sendCount;

  DateTime? acceptedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InstitutionInvite &&
    other.id == id &&
    other.email == email &&
    other.contactName == contactName &&
    other.role == role &&
    other.status == status &&
    other.createdAt == createdAt &&
    other.expiresAt == expiresAt &&
    other.lastSentAt == lastSentAt &&
    other.sendCount == sendCount &&
    other.acceptedAt == acceptedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (email.hashCode) +
    (contactName == null ? 0 : contactName!.hashCode) +
    (role.hashCode) +
    (status.hashCode) +
    (createdAt.hashCode) +
    (expiresAt.hashCode) +
    (lastSentAt == null ? 0 : lastSentAt!.hashCode) +
    (sendCount.hashCode) +
    (acceptedAt == null ? 0 : acceptedAt!.hashCode);

  @override
  String toString() => 'InstitutionInvite[id=$id, email=$email, contactName=$contactName, role=$role, status=$status, createdAt=$createdAt, expiresAt=$expiresAt, lastSentAt=$lastSentAt, sendCount=$sendCount, acceptedAt=$acceptedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'email'] = this.email;
    if (this.contactName != null) {
      json[r'contactName'] = this.contactName;
    } else {
      json[r'contactName'] = null;
    }
      json[r'role'] = this.role;
      json[r'status'] = this.status;
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
      json[r'expiresAt'] = this.expiresAt.toUtc().toIso8601String();
    if (this.lastSentAt != null) {
      json[r'lastSentAt'] = this.lastSentAt!.toUtc().toIso8601String();
    } else {
      json[r'lastSentAt'] = null;
    }
      json[r'sendCount'] = this.sendCount;
    if (this.acceptedAt != null) {
      json[r'acceptedAt'] = this.acceptedAt!.toUtc().toIso8601String();
    } else {
      json[r'acceptedAt'] = null;
    }
    return json;
  }

  /// Returns a new [InstitutionInvite] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InstitutionInvite? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "InstitutionInvite[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "InstitutionInvite[id]" has a null value in JSON.');
        assert(json[r'email'] != null, 'Required key "InstitutionInvite[email]" has a null value in JSON.');
        assert(json[r'role'] != null, 'Required key "InstitutionInvite[role]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "InstitutionInvite[status]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "InstitutionInvite[createdAt]" has a null value in JSON.');
        assert(json[r'expiresAt'] != null, 'Required key "InstitutionInvite[expiresAt]" has a null value in JSON.');
        assert(json[r'sendCount'] != null, 'Required key "InstitutionInvite[sendCount]" has a null value in JSON.');
        return true;
      }());

      return InstitutionInvite(
        id: mapValueOfType<String>(json, r'id')!,
        email: mapValueOfType<String>(json, r'email')!,
        contactName: mapValueOfType<String>(json, r'contactName'),
        role: InstitutionInviteRole.fromJson(json[r'role'])!,
        status: InstitutionInviteStatus.fromJson(json[r'status'])!,
        createdAt: mapDateTime(json, r'createdAt', r'')!,
        expiresAt: mapDateTime(json, r'expiresAt', r'')!,
        lastSentAt: mapDateTime(json, r'lastSentAt', r''),
        sendCount: mapValueOfType<int>(json, r'sendCount')!,
        acceptedAt: mapDateTime(json, r'acceptedAt', r''),
      );
    }
    return null;
  }

  static List<InstitutionInvite> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InstitutionInvite>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InstitutionInvite.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InstitutionInvite> mapFromJson(dynamic json) {
    final map = <String, InstitutionInvite>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InstitutionInvite.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InstitutionInvite-objects as value to a dart map
  static Map<String, List<InstitutionInvite>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InstitutionInvite>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InstitutionInvite.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'email',
    'contactName',
    'role',
    'status',
    'createdAt',
    'expiresAt',
    'lastSentAt',
    'sendCount',
    'acceptedAt',
  };
}

