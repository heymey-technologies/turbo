//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskGuardianLink {
  /// Returns a new [DeskGuardianLink] instance.
  DeskGuardianLink({
    required this.childId,
    required this.guardianId,
    required this.status,
    required this.consentVersion,
    required this.consentedAt,
    required this.pausedAt,
    required this.revokedAt,
    required this.revokedBy,
  });

  String childId;

  String? guardianId;

  DeskGuardianLinkStatusEnum status;

  String? consentVersion;

  DateTime? consentedAt;

  DateTime? pausedAt;

  DateTime? revokedAt;

  String? revokedBy;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskGuardianLink &&
    other.childId == childId &&
    other.guardianId == guardianId &&
    other.status == status &&
    other.consentVersion == consentVersion &&
    other.consentedAt == consentedAt &&
    other.pausedAt == pausedAt &&
    other.revokedAt == revokedAt &&
    other.revokedBy == revokedBy;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (childId.hashCode) +
    (guardianId == null ? 0 : guardianId!.hashCode) +
    (status.hashCode) +
    (consentVersion == null ? 0 : consentVersion!.hashCode) +
    (consentedAt == null ? 0 : consentedAt!.hashCode) +
    (pausedAt == null ? 0 : pausedAt!.hashCode) +
    (revokedAt == null ? 0 : revokedAt!.hashCode) +
    (revokedBy == null ? 0 : revokedBy!.hashCode);

  @override
  String toString() => 'DeskGuardianLink[childId=$childId, guardianId=$guardianId, status=$status, consentVersion=$consentVersion, consentedAt=$consentedAt, pausedAt=$pausedAt, revokedAt=$revokedAt, revokedBy=$revokedBy]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'childId'] = this.childId;
    if (this.guardianId != null) {
      json[r'guardianId'] = this.guardianId;
    } else {
      json[r'guardianId'] = null;
    }
      json[r'status'] = this.status;
    if (this.consentVersion != null) {
      json[r'consentVersion'] = this.consentVersion;
    } else {
      json[r'consentVersion'] = null;
    }
    if (this.consentedAt != null) {
      json[r'consentedAt'] = this.consentedAt!.toUtc().toIso8601String();
    } else {
      json[r'consentedAt'] = null;
    }
    if (this.pausedAt != null) {
      json[r'pausedAt'] = this.pausedAt!.toUtc().toIso8601String();
    } else {
      json[r'pausedAt'] = null;
    }
    if (this.revokedAt != null) {
      json[r'revokedAt'] = this.revokedAt!.toUtc().toIso8601String();
    } else {
      json[r'revokedAt'] = null;
    }
    if (this.revokedBy != null) {
      json[r'revokedBy'] = this.revokedBy;
    } else {
      json[r'revokedBy'] = null;
    }
    return json;
  }

  /// Returns a new [DeskGuardianLink] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskGuardianLink? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskGuardianLink[$key]" is missing from JSON.');
        });
        assert(json[r'childId'] != null, 'Required key "DeskGuardianLink[childId]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "DeskGuardianLink[status]" has a null value in JSON.');
        return true;
      }());

      return DeskGuardianLink(
        childId: mapValueOfType<String>(json, r'childId')!,
        guardianId: mapValueOfType<String>(json, r'guardianId'),
        status: DeskGuardianLinkStatusEnum.fromJson(json[r'status'])!,
        consentVersion: mapValueOfType<String>(json, r'consentVersion'),
        consentedAt: mapDateTime(json, r'consentedAt', r''),
        pausedAt: mapDateTime(json, r'pausedAt', r''),
        revokedAt: mapDateTime(json, r'revokedAt', r''),
        revokedBy: mapValueOfType<String>(json, r'revokedBy'),
      );
    }
    return null;
  }

  static List<DeskGuardianLink> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskGuardianLink>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskGuardianLink.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskGuardianLink> mapFromJson(dynamic json) {
    final map = <String, DeskGuardianLink>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskGuardianLink.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskGuardianLink-objects as value to a dart map
  static Map<String, List<DeskGuardianLink>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskGuardianLink>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskGuardianLink.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'childId',
    'guardianId',
    'status',
    'consentVersion',
    'consentedAt',
    'pausedAt',
    'revokedAt',
    'revokedBy',
  };
}


class DeskGuardianLinkStatusEnum {
  /// Instantiate a new enum with the provided [value].
  const DeskGuardianLinkStatusEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const approved = DeskGuardianLinkStatusEnum._(r'approved');
  static const revoked = DeskGuardianLinkStatusEnum._(r'revoked');
  static const none = DeskGuardianLinkStatusEnum._(r'none');

  /// List of all possible values in this [enum][DeskGuardianLinkStatusEnum].
  static const values = <DeskGuardianLinkStatusEnum>[
    approved,
    revoked,
    none,
  ];

  static DeskGuardianLinkStatusEnum? fromJson(dynamic value) => DeskGuardianLinkStatusEnumTypeTransformer().decode(value);

  static List<DeskGuardianLinkStatusEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskGuardianLinkStatusEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskGuardianLinkStatusEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeskGuardianLinkStatusEnum] to String,
/// and [decode] dynamic data back to [DeskGuardianLinkStatusEnum].
class DeskGuardianLinkStatusEnumTypeTransformer {
  factory DeskGuardianLinkStatusEnumTypeTransformer() => _instance ??= const DeskGuardianLinkStatusEnumTypeTransformer._();

  const DeskGuardianLinkStatusEnumTypeTransformer._();

  String encode(DeskGuardianLinkStatusEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DeskGuardianLinkStatusEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeskGuardianLinkStatusEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'approved': return DeskGuardianLinkStatusEnum.approved;
        case r'revoked': return DeskGuardianLinkStatusEnum.revoked;
        case r'none': return DeskGuardianLinkStatusEnum.none;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DeskGuardianLinkStatusEnumTypeTransformer] instance.
  static DeskGuardianLinkStatusEnumTypeTransformer? _instance;
}


