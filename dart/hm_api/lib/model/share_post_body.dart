//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SharePostBody {
  /// Returns a new [SharePostBody] instance.
  SharePostBody({
    required this.kind,
    required this.body,
  });

  SharePostBodyKindEnum kind;

  String body;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SharePostBody &&
    other.kind == kind &&
    other.body == body;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (kind.hashCode) +
    (body.hashCode);

  @override
  String toString() => 'SharePostBody[kind=$kind, body=$body]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'kind'] = this.kind;
      json[r'body'] = this.body;
    return json;
  }

  /// Returns a new [SharePostBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SharePostBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SharePostBody[$key]" is missing from JSON.');
        });
        assert(json[r'kind'] != null, 'Required key "SharePostBody[kind]" has a null value in JSON.');
        assert(json[r'body'] != null, 'Required key "SharePostBody[body]" has a null value in JSON.');
        return true;
      }());

      return SharePostBody(
        kind: SharePostBodyKindEnum.fromJson(json[r'kind'])!,
        body: mapValueOfType<String>(json, r'body')!,
      );
    }
    return null;
  }

  static List<SharePostBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SharePostBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SharePostBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SharePostBody> mapFromJson(dynamic json) {
    final map = <String, SharePostBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SharePostBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SharePostBody-objects as value to a dart map
  static Map<String, List<SharePostBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SharePostBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SharePostBody.listFromJson(entry.value, growable: growable,);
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


class SharePostBodyKindEnum {
  /// Instantiate a new enum with the provided [value].
  const SharePostBodyKindEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const studyLog = SharePostBodyKindEnum._(r'study_log');
  static const milestone = SharePostBodyKindEnum._(r'milestone');
  static const mockScore = SharePostBodyKindEnum._(r'mock_score');

  /// List of all possible values in this [enum][SharePostBodyKindEnum].
  static const values = <SharePostBodyKindEnum>[
    studyLog,
    milestone,
    mockScore,
  ];

  static SharePostBodyKindEnum? fromJson(dynamic value) => SharePostBodyKindEnumTypeTransformer().decode(value);

  static List<SharePostBodyKindEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SharePostBodyKindEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SharePostBodyKindEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [SharePostBodyKindEnum] to String,
/// and [decode] dynamic data back to [SharePostBodyKindEnum].
class SharePostBodyKindEnumTypeTransformer {
  factory SharePostBodyKindEnumTypeTransformer() => _instance ??= const SharePostBodyKindEnumTypeTransformer._();

  const SharePostBodyKindEnumTypeTransformer._();

  String encode(SharePostBodyKindEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a SharePostBodyKindEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  SharePostBodyKindEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'study_log': return SharePostBodyKindEnum.studyLog;
        case r'milestone': return SharePostBodyKindEnum.milestone;
        case r'mock_score': return SharePostBodyKindEnum.mockScore;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [SharePostBodyKindEnumTypeTransformer] instance.
  static SharePostBodyKindEnumTypeTransformer? _instance;
}


