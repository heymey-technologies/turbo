//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class JoinRequestResult {
  /// Returns a new [JoinRequestResult] instance.
  JoinRequestResult({
    required this.status,
  });

  JoinRequestResultStatusEnum status;

  @override
  bool operator ==(Object other) => identical(this, other) || other is JoinRequestResult &&
    other.status == status;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (status.hashCode);

  @override
  String toString() => 'JoinRequestResult[status=$status]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'status'] = this.status;
    return json;
  }

  /// Returns a new [JoinRequestResult] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static JoinRequestResult? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "JoinRequestResult[$key]" is missing from JSON.');
        });
        assert(json[r'status'] != null, 'Required key "JoinRequestResult[status]" has a null value in JSON.');
        return true;
      }());

      return JoinRequestResult(
        status: JoinRequestResultStatusEnum.fromJson(json[r'status'])!,
      );
    }
    return null;
  }

  static List<JoinRequestResult> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <JoinRequestResult>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = JoinRequestResult.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, JoinRequestResult> mapFromJson(dynamic json) {
    final map = <String, JoinRequestResult>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = JoinRequestResult.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of JoinRequestResult-objects as value to a dart map
  static Map<String, List<JoinRequestResult>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<JoinRequestResult>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = JoinRequestResult.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'status',
  };
}


class JoinRequestResultStatusEnum {
  /// Instantiate a new enum with the provided [value].
  const JoinRequestResultStatusEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const pending = JoinRequestResultStatusEnum._(r'pending');

  /// List of all possible values in this [enum][JoinRequestResultStatusEnum].
  static const values = <JoinRequestResultStatusEnum>[
    pending,
  ];

  static JoinRequestResultStatusEnum? fromJson(dynamic value) => JoinRequestResultStatusEnumTypeTransformer().decode(value);

  static List<JoinRequestResultStatusEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <JoinRequestResultStatusEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = JoinRequestResultStatusEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [JoinRequestResultStatusEnum] to String,
/// and [decode] dynamic data back to [JoinRequestResultStatusEnum].
class JoinRequestResultStatusEnumTypeTransformer {
  factory JoinRequestResultStatusEnumTypeTransformer() => _instance ??= const JoinRequestResultStatusEnumTypeTransformer._();

  const JoinRequestResultStatusEnumTypeTransformer._();

  String encode(JoinRequestResultStatusEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a JoinRequestResultStatusEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  JoinRequestResultStatusEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'pending': return JoinRequestResultStatusEnum.pending;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [JoinRequestResultStatusEnumTypeTransformer] instance.
  static JoinRequestResultStatusEnumTypeTransformer? _instance;
}


