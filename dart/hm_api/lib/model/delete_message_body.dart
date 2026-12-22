//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeleteMessageBody {
  /// Returns a new [DeleteMessageBody] instance.
  DeleteMessageBody({
    required this.scope,
  });

  DeleteMessageBodyScopeEnum scope;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeleteMessageBody &&
    other.scope == scope;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (scope.hashCode);

  @override
  String toString() => 'DeleteMessageBody[scope=$scope]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'scope'] = this.scope;
    return json;
  }

  /// Returns a new [DeleteMessageBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeleteMessageBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeleteMessageBody[$key]" is missing from JSON.');
        });
        assert(json[r'scope'] != null, 'Required key "DeleteMessageBody[scope]" has a null value in JSON.');
        return true;
      }());

      return DeleteMessageBody(
        scope: DeleteMessageBodyScopeEnum.fromJson(json[r'scope'])!,
      );
    }
    return null;
  }

  static List<DeleteMessageBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeleteMessageBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeleteMessageBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeleteMessageBody> mapFromJson(dynamic json) {
    final map = <String, DeleteMessageBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeleteMessageBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeleteMessageBody-objects as value to a dart map
  static Map<String, List<DeleteMessageBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeleteMessageBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeleteMessageBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'scope',
  };
}


class DeleteMessageBodyScopeEnum {
  /// Instantiate a new enum with the provided [value].
  const DeleteMessageBodyScopeEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const me = DeleteMessageBodyScopeEnum._(r'me');
  static const everyone = DeleteMessageBodyScopeEnum._(r'everyone');

  /// List of all possible values in this [enum][DeleteMessageBodyScopeEnum].
  static const values = <DeleteMessageBodyScopeEnum>[
    me,
    everyone,
  ];

  static DeleteMessageBodyScopeEnum? fromJson(dynamic value) => DeleteMessageBodyScopeEnumTypeTransformer().decode(value);

  static List<DeleteMessageBodyScopeEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeleteMessageBodyScopeEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeleteMessageBodyScopeEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeleteMessageBodyScopeEnum] to String,
/// and [decode] dynamic data back to [DeleteMessageBodyScopeEnum].
class DeleteMessageBodyScopeEnumTypeTransformer {
  factory DeleteMessageBodyScopeEnumTypeTransformer() => _instance ??= const DeleteMessageBodyScopeEnumTypeTransformer._();

  const DeleteMessageBodyScopeEnumTypeTransformer._();

  String encode(DeleteMessageBodyScopeEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a DeleteMessageBodyScopeEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeleteMessageBodyScopeEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'me': return DeleteMessageBodyScopeEnum.me;
        case r'everyone': return DeleteMessageBodyScopeEnum.everyone;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DeleteMessageBodyScopeEnumTypeTransformer] instance.
  static DeleteMessageBodyScopeEnumTypeTransformer? _instance;
}


