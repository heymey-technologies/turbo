//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class MediaSignBody {
  /// Returns a new [MediaSignBody] instance.
  MediaSignBody({
    required this.purpose,
  });

  MediaSignBodyPurposeEnum purpose;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MediaSignBody &&
    other.purpose == purpose;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (purpose.hashCode);

  @override
  String toString() => 'MediaSignBody[purpose=$purpose]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'purpose'] = this.purpose;
    return json;
  }

  /// Returns a new [MediaSignBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MediaSignBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "MediaSignBody[$key]" is missing from JSON.');
        });
        assert(json[r'purpose'] != null, 'Required key "MediaSignBody[purpose]" has a null value in JSON.');
        return true;
      }());

      return MediaSignBody(
        purpose: MediaSignBodyPurposeEnum.fromJson(json[r'purpose'])!,
      );
    }
    return null;
  }

  static List<MediaSignBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MediaSignBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MediaSignBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MediaSignBody> mapFromJson(dynamic json) {
    final map = <String, MediaSignBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MediaSignBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MediaSignBody-objects as value to a dart map
  static Map<String, List<MediaSignBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MediaSignBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MediaSignBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'purpose',
  };
}


class MediaSignBodyPurposeEnum {
  /// Instantiate a new enum with the provided [value].
  const MediaSignBodyPurposeEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const question = MediaSignBodyPurposeEnum._(r'question');
  static const option = MediaSignBodyPurposeEnum._(r'option');

  /// List of all possible values in this [enum][MediaSignBodyPurposeEnum].
  static const values = <MediaSignBodyPurposeEnum>[
    question,
    option,
  ];

  static MediaSignBodyPurposeEnum? fromJson(dynamic value) => MediaSignBodyPurposeEnumTypeTransformer().decode(value);

  static List<MediaSignBodyPurposeEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MediaSignBodyPurposeEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MediaSignBodyPurposeEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [MediaSignBodyPurposeEnum] to String,
/// and [decode] dynamic data back to [MediaSignBodyPurposeEnum].
class MediaSignBodyPurposeEnumTypeTransformer {
  factory MediaSignBodyPurposeEnumTypeTransformer() => _instance ??= const MediaSignBodyPurposeEnumTypeTransformer._();

  const MediaSignBodyPurposeEnumTypeTransformer._();

  String encode(MediaSignBodyPurposeEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a MediaSignBodyPurposeEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  MediaSignBodyPurposeEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'question': return MediaSignBodyPurposeEnum.question;
        case r'option': return MediaSignBodyPurposeEnum.option;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [MediaSignBodyPurposeEnumTypeTransformer] instance.
  static MediaSignBodyPurposeEnumTypeTransformer? _instance;
}


