//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class TicketImageUpload {
  /// Returns a new [TicketImageUpload] instance.
  TicketImageUpload({
    required this.uploadId,
    required this.uploadUrl,
    required this.expiresAt,
  });

  String uploadId;

  String uploadUrl;

  DateTime expiresAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is TicketImageUpload &&
    other.uploadId == uploadId &&
    other.uploadUrl == uploadUrl &&
    other.expiresAt == expiresAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (uploadId.hashCode) +
    (uploadUrl.hashCode) +
    (expiresAt.hashCode);

  @override
  String toString() => 'TicketImageUpload[uploadId=$uploadId, uploadUrl=$uploadUrl, expiresAt=$expiresAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'uploadId'] = this.uploadId;
      json[r'uploadUrl'] = this.uploadUrl;
      json[r'expiresAt'] = this.expiresAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [TicketImageUpload] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static TicketImageUpload? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "TicketImageUpload[$key]" is missing from JSON.');
        });
        assert(json[r'uploadId'] != null, 'Required key "TicketImageUpload[uploadId]" has a null value in JSON.');
        assert(json[r'uploadUrl'] != null, 'Required key "TicketImageUpload[uploadUrl]" has a null value in JSON.');
        assert(json[r'expiresAt'] != null, 'Required key "TicketImageUpload[expiresAt]" has a null value in JSON.');
        return true;
      }());

      return TicketImageUpload(
        uploadId: mapValueOfType<String>(json, r'uploadId')!,
        uploadUrl: mapValueOfType<String>(json, r'uploadUrl')!,
        expiresAt: mapDateTime(json, r'expiresAt', r'')!,
      );
    }
    return null;
  }

  static List<TicketImageUpload> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <TicketImageUpload>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = TicketImageUpload.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, TicketImageUpload> mapFromJson(dynamic json) {
    final map = <String, TicketImageUpload>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = TicketImageUpload.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of TicketImageUpload-objects as value to a dart map
  static Map<String, List<TicketImageUpload>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<TicketImageUpload>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = TicketImageUpload.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'uploadId',
    'uploadUrl',
    'expiresAt',
  };
}

