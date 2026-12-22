//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class MyGuardian {
  /// Returns a new [MyGuardian] instance.
  MyGuardian({
    required this.linked,
    required this.status,
    required this.consentedAt,
    required this.adultOn,
  });

  bool linked;

  MyGuardianStatusEnum? status;

  DateTime? consentedAt;

  DateTime? adultOn;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MyGuardian &&
    other.linked == linked &&
    other.status == status &&
    other.consentedAt == consentedAt &&
    other.adultOn == adultOn;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (linked.hashCode) +
    (status == null ? 0 : status!.hashCode) +
    (consentedAt == null ? 0 : consentedAt!.hashCode) +
    (adultOn == null ? 0 : adultOn!.hashCode);

  @override
  String toString() => 'MyGuardian[linked=$linked, status=$status, consentedAt=$consentedAt, adultOn=$adultOn]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'linked'] = this.linked;
    if (this.status != null) {
      json[r'status'] = this.status;
    } else {
      json[r'status'] = null;
    }
    if (this.consentedAt != null) {
      json[r'consentedAt'] = this.consentedAt!.toUtc().toIso8601String();
    } else {
      json[r'consentedAt'] = null;
    }
    if (this.adultOn != null) {
      json[r'adultOn'] = _dateFormatter.format(this.adultOn!.toUtc());
    } else {
      json[r'adultOn'] = null;
    }
    return json;
  }

  /// Returns a new [MyGuardian] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MyGuardian? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "MyGuardian[$key]" is missing from JSON.');
        });
        assert(json[r'linked'] != null, 'Required key "MyGuardian[linked]" has a null value in JSON.');
        return true;
      }());

      return MyGuardian(
        linked: mapValueOfType<bool>(json, r'linked')!,
        status: MyGuardianStatusEnum.fromJson(json[r'status']),
        consentedAt: mapDateTime(json, r'consentedAt', r''),
        adultOn: mapDateTime(json, r'adultOn', r''),
      );
    }
    return null;
  }

  static List<MyGuardian> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MyGuardian>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MyGuardian.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MyGuardian> mapFromJson(dynamic json) {
    final map = <String, MyGuardian>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MyGuardian.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MyGuardian-objects as value to a dart map
  static Map<String, List<MyGuardian>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MyGuardian>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MyGuardian.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'linked',
    'status',
    'consentedAt',
    'adultOn',
  };
}


class MyGuardianStatusEnum {
  /// Instantiate a new enum with the provided [value].
  const MyGuardianStatusEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const active = MyGuardianStatusEnum._(r'active');
  static const paused = MyGuardianStatusEnum._(r'paused');
  static const adult = MyGuardianStatusEnum._(r'adult');

  /// List of all possible values in this [enum][MyGuardianStatusEnum].
  static const values = <MyGuardianStatusEnum>[
    active,
    paused,
    adult,
  ];

  static MyGuardianStatusEnum? fromJson(dynamic value) => MyGuardianStatusEnumTypeTransformer().decode(value);

  static List<MyGuardianStatusEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MyGuardianStatusEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MyGuardianStatusEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [MyGuardianStatusEnum] to String,
/// and [decode] dynamic data back to [MyGuardianStatusEnum].
class MyGuardianStatusEnumTypeTransformer {
  factory MyGuardianStatusEnumTypeTransformer() => _instance ??= const MyGuardianStatusEnumTypeTransformer._();

  const MyGuardianStatusEnumTypeTransformer._();

  String encode(MyGuardianStatusEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a MyGuardianStatusEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  MyGuardianStatusEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'active': return MyGuardianStatusEnum.active;
        case r'paused': return MyGuardianStatusEnum.paused;
        case r'adult': return MyGuardianStatusEnum.adult;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [MyGuardianStatusEnumTypeTransformer] instance.
  static MyGuardianStatusEnumTypeTransformer? _instance;
}


