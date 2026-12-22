//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class GuardianRequestStatus {
  /// Returns a new [GuardianRequestStatus] instance.
  GuardianRequestStatus({
    required this.status,
    required this.expiresAt,
  });

  GuardianRequestStatusStatusEnum status;

  DateTime? expiresAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is GuardianRequestStatus &&
    other.status == status &&
    other.expiresAt == expiresAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (status.hashCode) +
    (expiresAt == null ? 0 : expiresAt!.hashCode);

  @override
  String toString() => 'GuardianRequestStatus[status=$status, expiresAt=$expiresAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'status'] = this.status;
    if (this.expiresAt != null) {
      json[r'expiresAt'] = this.expiresAt!.toUtc().toIso8601String();
    } else {
      json[r'expiresAt'] = null;
    }
    return json;
  }

  /// Returns a new [GuardianRequestStatus] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static GuardianRequestStatus? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "GuardianRequestStatus[$key]" is missing from JSON.');
        });
        assert(json[r'status'] != null, 'Required key "GuardianRequestStatus[status]" has a null value in JSON.');
        return true;
      }());

      return GuardianRequestStatus(
        status: GuardianRequestStatusStatusEnum.fromJson(json[r'status'])!,
        expiresAt: mapDateTime(json, r'expiresAt', r''),
      );
    }
    return null;
  }

  static List<GuardianRequestStatus> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <GuardianRequestStatus>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = GuardianRequestStatus.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, GuardianRequestStatus> mapFromJson(dynamic json) {
    final map = <String, GuardianRequestStatus>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = GuardianRequestStatus.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of GuardianRequestStatus-objects as value to a dart map
  static Map<String, List<GuardianRequestStatus>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<GuardianRequestStatus>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = GuardianRequestStatus.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'status',
    'expiresAt',
  };
}


class GuardianRequestStatusStatusEnum {
  /// Instantiate a new enum with the provided [value].
  const GuardianRequestStatusStatusEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const pending = GuardianRequestStatusStatusEnum._(r'pending');
  static const approved = GuardianRequestStatusStatusEnum._(r'approved');
  static const expired = GuardianRequestStatusStatusEnum._(r'expired');

  /// List of all possible values in this [enum][GuardianRequestStatusStatusEnum].
  static const values = <GuardianRequestStatusStatusEnum>[
    pending,
    approved,
    expired,
  ];

  static GuardianRequestStatusStatusEnum? fromJson(dynamic value) => GuardianRequestStatusStatusEnumTypeTransformer().decode(value);

  static List<GuardianRequestStatusStatusEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <GuardianRequestStatusStatusEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = GuardianRequestStatusStatusEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [GuardianRequestStatusStatusEnum] to String,
/// and [decode] dynamic data back to [GuardianRequestStatusStatusEnum].
class GuardianRequestStatusStatusEnumTypeTransformer {
  factory GuardianRequestStatusStatusEnumTypeTransformer() => _instance ??= const GuardianRequestStatusStatusEnumTypeTransformer._();

  const GuardianRequestStatusStatusEnumTypeTransformer._();

  String encode(GuardianRequestStatusStatusEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a GuardianRequestStatusStatusEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  GuardianRequestStatusStatusEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'pending': return GuardianRequestStatusStatusEnum.pending;
        case r'approved': return GuardianRequestStatusStatusEnum.approved;
        case r'expired': return GuardianRequestStatusStatusEnum.expired;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [GuardianRequestStatusStatusEnumTypeTransformer] instance.
  static GuardianRequestStatusStatusEnumTypeTransformer? _instance;
}


