//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ArtworkTicket {
  /// Returns a new [ArtworkTicket] instance.
  ArtworkTicket({
    required this.uploadUrl,
    this.fields = const {},
    required this.maxBytes,
  });

  String uploadUrl;

  /// Form fields to send with the file, in a multipart POST, field name `file`
  Map<String, String> fields;

  int maxBytes;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ArtworkTicket &&
    other.uploadUrl == uploadUrl &&
    _deepEquality.equals(other.fields, fields) &&
    other.maxBytes == maxBytes;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (uploadUrl.hashCode) +
    (fields.hashCode) +
    (maxBytes.hashCode);

  @override
  String toString() => 'ArtworkTicket[uploadUrl=$uploadUrl, fields=$fields, maxBytes=$maxBytes]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'uploadUrl'] = this.uploadUrl;
      json[r'fields'] = this.fields;
      json[r'maxBytes'] = this.maxBytes;
    return json;
  }

  /// Returns a new [ArtworkTicket] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ArtworkTicket? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ArtworkTicket[$key]" is missing from JSON.');
        });
        assert(json[r'uploadUrl'] != null, 'Required key "ArtworkTicket[uploadUrl]" has a null value in JSON.');
        assert(json[r'fields'] != null, 'Required key "ArtworkTicket[fields]" has a null value in JSON.');
        assert(json[r'maxBytes'] != null, 'Required key "ArtworkTicket[maxBytes]" has a null value in JSON.');
        return true;
      }());

      return ArtworkTicket(
        uploadUrl: mapValueOfType<String>(json, r'uploadUrl')!,
        fields: mapCastOfType<String, String>(json, r'fields')!,
        maxBytes: mapValueOfType<int>(json, r'maxBytes')!,
      );
    }
    return null;
  }

  static List<ArtworkTicket> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ArtworkTicket>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ArtworkTicket.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ArtworkTicket> mapFromJson(dynamic json) {
    final map = <String, ArtworkTicket>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ArtworkTicket.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ArtworkTicket-objects as value to a dart map
  static Map<String, List<ArtworkTicket>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ArtworkTicket>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ArtworkTicket.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'uploadUrl',
    'fields',
    'maxBytes',
  };
}

