//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CosmeticEquipBody {
  /// Returns a new [CosmeticEquipBody] instance.
  CosmeticEquipBody({
    required this.kind,
    required this.key,
  });

  CosmeticEquipBodyKindEnum kind;

  String? key;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CosmeticEquipBody &&
    other.kind == kind &&
    other.key == key;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (kind.hashCode) +
    (key.hashCode);

  @override
  String toString() => 'CosmeticEquipBody[kind=$kind, key=$key]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'kind'] = this.kind;
      json[r'key'] = this.key;
    return json;
  }

  /// Returns a new [CosmeticEquipBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CosmeticEquipBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "CosmeticEquipBody[$key]" is missing from JSON.');
        });
        assert(json[r'kind'] != null, 'Required key "CosmeticEquipBody[kind]" has a null value in JSON.');
        return true;
      }());

      return CosmeticEquipBody(
        kind: CosmeticEquipBodyKindEnum.fromJson(json[r'kind'])!,
        key: mapValueOfType<String>(json, r'key'),
      );
    }
    return null;
  }

  static List<CosmeticEquipBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CosmeticEquipBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CosmeticEquipBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CosmeticEquipBody> mapFromJson(dynamic json) {
    final map = <String, CosmeticEquipBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CosmeticEquipBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CosmeticEquipBody-objects as value to a dart map
  static Map<String, List<CosmeticEquipBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CosmeticEquipBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CosmeticEquipBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'kind',
    'key',
  };
}


class CosmeticEquipBodyKindEnum {
  /// Instantiate a new enum with the provided [value].
  const CosmeticEquipBodyKindEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const frame = CosmeticEquipBodyKindEnum._(r'frame');
  static const skin = CosmeticEquipBodyKindEnum._(r'skin');
  static const theme = CosmeticEquipBodyKindEnum._(r'theme');
  static const mapSkin = CosmeticEquipBodyKindEnum._(r'map_skin');
  static const background = CosmeticEquipBodyKindEnum._(r'background');

  /// List of all possible values in this [enum][CosmeticEquipBodyKindEnum].
  static const values = <CosmeticEquipBodyKindEnum>[
    frame,
    skin,
    theme,
    mapSkin,
    background,
  ];

  static CosmeticEquipBodyKindEnum? fromJson(dynamic value) => CosmeticEquipBodyKindEnumTypeTransformer().decode(value);

  static List<CosmeticEquipBodyKindEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CosmeticEquipBodyKindEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CosmeticEquipBodyKindEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [CosmeticEquipBodyKindEnum] to String,
/// and [decode] dynamic data back to [CosmeticEquipBodyKindEnum].
class CosmeticEquipBodyKindEnumTypeTransformer {
  factory CosmeticEquipBodyKindEnumTypeTransformer() => _instance ??= const CosmeticEquipBodyKindEnumTypeTransformer._();

  const CosmeticEquipBodyKindEnumTypeTransformer._();

  String encode(CosmeticEquipBodyKindEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a CosmeticEquipBodyKindEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  CosmeticEquipBodyKindEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'frame': return CosmeticEquipBodyKindEnum.frame;
        case r'skin': return CosmeticEquipBodyKindEnum.skin;
        case r'theme': return CosmeticEquipBodyKindEnum.theme;
        case r'map_skin': return CosmeticEquipBodyKindEnum.mapSkin;
        case r'background': return CosmeticEquipBodyKindEnum.background;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [CosmeticEquipBodyKindEnumTypeTransformer] instance.
  static CosmeticEquipBodyKindEnumTypeTransformer? _instance;
}


