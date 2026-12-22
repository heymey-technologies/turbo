//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CreatePostBody {
  /// Returns a new [CreatePostBody] instance.
  CreatePostBody({
    required this.kind,
    required this.body,
    this.imageIds = const [],
  });

  CreatePostBodyKindEnum kind;

  String body;

  List<String> imageIds;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CreatePostBody &&
    other.kind == kind &&
    other.body == body &&
    _deepEquality.equals(other.imageIds, imageIds);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (kind.hashCode) +
    (body.hashCode) +
    (imageIds.hashCode);

  @override
  String toString() => 'CreatePostBody[kind=$kind, body=$body, imageIds=$imageIds]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'kind'] = this.kind;
      json[r'body'] = this.body;
      json[r'imageIds'] = this.imageIds;
    return json;
  }

  /// Returns a new [CreatePostBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CreatePostBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "CreatePostBody[$key]" is missing from JSON.');
        });
        assert(json[r'kind'] != null, 'Required key "CreatePostBody[kind]" has a null value in JSON.');
        assert(json[r'body'] != null, 'Required key "CreatePostBody[body]" has a null value in JSON.');
        return true;
      }());

      return CreatePostBody(
        kind: CreatePostBodyKindEnum.fromJson(json[r'kind'])!,
        body: mapValueOfType<String>(json, r'body')!,
        imageIds: json[r'imageIds'] is Iterable
            ? (json[r'imageIds'] as Iterable).cast<String>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<CreatePostBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CreatePostBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CreatePostBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CreatePostBody> mapFromJson(dynamic json) {
    final map = <String, CreatePostBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CreatePostBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CreatePostBody-objects as value to a dart map
  static Map<String, List<CreatePostBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CreatePostBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CreatePostBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'kind',
    'body',
  };
}


class CreatePostBodyKindEnum {
  /// Instantiate a new enum with the provided [value].
  const CreatePostBodyKindEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const text = CreatePostBodyKindEnum._(r'text');
  static const doubt = CreatePostBodyKindEnum._(r'doubt');
  static const question = CreatePostBodyKindEnum._(r'question');

  /// List of all possible values in this [enum][CreatePostBodyKindEnum].
  static const values = <CreatePostBodyKindEnum>[
    text,
    doubt,
    question,
  ];

  static CreatePostBodyKindEnum? fromJson(dynamic value) => CreatePostBodyKindEnumTypeTransformer().decode(value);

  static List<CreatePostBodyKindEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CreatePostBodyKindEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CreatePostBodyKindEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [CreatePostBodyKindEnum] to String,
/// and [decode] dynamic data back to [CreatePostBodyKindEnum].
class CreatePostBodyKindEnumTypeTransformer {
  factory CreatePostBodyKindEnumTypeTransformer() => _instance ??= const CreatePostBodyKindEnumTypeTransformer._();

  const CreatePostBodyKindEnumTypeTransformer._();

  String encode(CreatePostBodyKindEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a CreatePostBodyKindEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  CreatePostBodyKindEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'text': return CreatePostBodyKindEnum.text;
        case r'doubt': return CreatePostBodyKindEnum.doubt;
        case r'question': return CreatePostBodyKindEnum.question;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [CreatePostBodyKindEnumTypeTransformer] instance.
  static CreatePostBodyKindEnumTypeTransformer? _instance;
}


