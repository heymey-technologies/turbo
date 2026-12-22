//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class TicketImageUploadBody {
  /// Returns a new [TicketImageUploadBody] instance.
  TicketImageUploadBody({
    required this.contentType,
    required this.bytes,
  });

  TicketImageUploadBodyContentTypeEnum contentType;

  /// Minimum value: 1
  /// Maximum value: 5242880
  int bytes;

  @override
  bool operator ==(Object other) => identical(this, other) || other is TicketImageUploadBody &&
    other.contentType == contentType &&
    other.bytes == bytes;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (contentType.hashCode) +
    (bytes.hashCode);

  @override
  String toString() => 'TicketImageUploadBody[contentType=$contentType, bytes=$bytes]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'contentType'] = this.contentType;
      json[r'bytes'] = this.bytes;
    return json;
  }

  /// Returns a new [TicketImageUploadBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static TicketImageUploadBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "TicketImageUploadBody[$key]" is missing from JSON.');
        });
        assert(json[r'contentType'] != null, 'Required key "TicketImageUploadBody[contentType]" has a null value in JSON.');
        assert(json[r'bytes'] != null, 'Required key "TicketImageUploadBody[bytes]" has a null value in JSON.');
        return true;
      }());

      return TicketImageUploadBody(
        contentType: TicketImageUploadBodyContentTypeEnum.fromJson(json[r'contentType'])!,
        bytes: mapValueOfType<int>(json, r'bytes')!,
      );
    }
    return null;
  }

  static List<TicketImageUploadBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <TicketImageUploadBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = TicketImageUploadBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, TicketImageUploadBody> mapFromJson(dynamic json) {
    final map = <String, TicketImageUploadBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = TicketImageUploadBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of TicketImageUploadBody-objects as value to a dart map
  static Map<String, List<TicketImageUploadBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<TicketImageUploadBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = TicketImageUploadBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'contentType',
    'bytes',
  };
}


class TicketImageUploadBodyContentTypeEnum {
  /// Instantiate a new enum with the provided [value].
  const TicketImageUploadBodyContentTypeEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const imageSlashJpeg = TicketImageUploadBodyContentTypeEnum._(r'image/jpeg');
  static const imageSlashPng = TicketImageUploadBodyContentTypeEnum._(r'image/png');
  static const imageSlashWebp = TicketImageUploadBodyContentTypeEnum._(r'image/webp');

  /// List of all possible values in this [enum][TicketImageUploadBodyContentTypeEnum].
  static const values = <TicketImageUploadBodyContentTypeEnum>[
    imageSlashJpeg,
    imageSlashPng,
    imageSlashWebp,
  ];

  static TicketImageUploadBodyContentTypeEnum? fromJson(dynamic value) => TicketImageUploadBodyContentTypeEnumTypeTransformer().decode(value);

  static List<TicketImageUploadBodyContentTypeEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <TicketImageUploadBodyContentTypeEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = TicketImageUploadBodyContentTypeEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [TicketImageUploadBodyContentTypeEnum] to String,
/// and [decode] dynamic data back to [TicketImageUploadBodyContentTypeEnum].
class TicketImageUploadBodyContentTypeEnumTypeTransformer {
  factory TicketImageUploadBodyContentTypeEnumTypeTransformer() => _instance ??= const TicketImageUploadBodyContentTypeEnumTypeTransformer._();

  const TicketImageUploadBodyContentTypeEnumTypeTransformer._();

  String encode(TicketImageUploadBodyContentTypeEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a TicketImageUploadBodyContentTypeEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  TicketImageUploadBodyContentTypeEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'image/jpeg': return TicketImageUploadBodyContentTypeEnum.imageSlashJpeg;
        case r'image/png': return TicketImageUploadBodyContentTypeEnum.imageSlashPng;
        case r'image/webp': return TicketImageUploadBodyContentTypeEnum.imageSlashWebp;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [TicketImageUploadBodyContentTypeEnumTypeTransformer] instance.
  static TicketImageUploadBodyContentTypeEnumTypeTransformer? _instance;
}


