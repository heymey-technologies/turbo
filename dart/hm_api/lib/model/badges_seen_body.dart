//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class BadgesSeenBody {
  /// Returns a new [BadgesSeenBody] instance.
  BadgesSeenBody({
    required this.kind,
  });

  BadgesSeenBodyKindEnum kind;

  @override
  bool operator ==(Object other) => identical(this, other) || other is BadgesSeenBody &&
    other.kind == kind;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (kind.hashCode);

  @override
  String toString() => 'BadgesSeenBody[kind=$kind]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'kind'] = this.kind;
    return json;
  }

  /// Returns a new [BadgesSeenBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static BadgesSeenBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "BadgesSeenBody[$key]" is missing from JSON.');
        });
        assert(json[r'kind'] != null, 'Required key "BadgesSeenBody[kind]" has a null value in JSON.');
        return true;
      }());

      return BadgesSeenBody(
        kind: BadgesSeenBodyKindEnum.fromJson(json[r'kind'])!,
      );
    }
    return null;
  }

  static List<BadgesSeenBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <BadgesSeenBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = BadgesSeenBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, BadgesSeenBody> mapFromJson(dynamic json) {
    final map = <String, BadgesSeenBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = BadgesSeenBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of BadgesSeenBody-objects as value to a dart map
  static Map<String, List<BadgesSeenBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<BadgesSeenBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = BadgesSeenBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'kind',
  };
}


class BadgesSeenBodyKindEnum {
  /// Instantiate a new enum with the provided [value].
  const BadgesSeenBodyKindEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const alerts = BadgesSeenBodyKindEnum._(r'alerts');

  /// List of all possible values in this [enum][BadgesSeenBodyKindEnum].
  static const values = <BadgesSeenBodyKindEnum>[
    alerts,
  ];

  static BadgesSeenBodyKindEnum? fromJson(dynamic value) => BadgesSeenBodyKindEnumTypeTransformer().decode(value);

  static List<BadgesSeenBodyKindEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <BadgesSeenBodyKindEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = BadgesSeenBodyKindEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [BadgesSeenBodyKindEnum] to String,
/// and [decode] dynamic data back to [BadgesSeenBodyKindEnum].
class BadgesSeenBodyKindEnumTypeTransformer {
  factory BadgesSeenBodyKindEnumTypeTransformer() => _instance ??= const BadgesSeenBodyKindEnumTypeTransformer._();

  const BadgesSeenBodyKindEnumTypeTransformer._();

  String encode(BadgesSeenBodyKindEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a BadgesSeenBodyKindEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  BadgesSeenBodyKindEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'alerts': return BadgesSeenBodyKindEnum.alerts;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [BadgesSeenBodyKindEnumTypeTransformer] instance.
  static BadgesSeenBodyKindEnumTypeTransformer? _instance;
}


