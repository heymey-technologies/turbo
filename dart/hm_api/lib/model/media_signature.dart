//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class MediaSignature {
  /// Returns a new [MediaSignature] instance.
  MediaSignature({
    required this.uploadUrl,
    required this.cloudName,
    required this.apiKey,
    required this.timestamp,
    required this.signature,
    required this.folder,
    required this.transformation,
    required this.format,
    required this.allowedFormats,
    required this.maxBytes,
  });

  String uploadUrl;

  String cloudName;

  String apiKey;

  int timestamp;

  String signature;

  String folder;

  String transformation;

  String format;

  String allowedFormats;

  int maxBytes;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MediaSignature &&
    other.uploadUrl == uploadUrl &&
    other.cloudName == cloudName &&
    other.apiKey == apiKey &&
    other.timestamp == timestamp &&
    other.signature == signature &&
    other.folder == folder &&
    other.transformation == transformation &&
    other.format == format &&
    other.allowedFormats == allowedFormats &&
    other.maxBytes == maxBytes;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (uploadUrl.hashCode) +
    (cloudName.hashCode) +
    (apiKey.hashCode) +
    (timestamp.hashCode) +
    (signature.hashCode) +
    (folder.hashCode) +
    (transformation.hashCode) +
    (format.hashCode) +
    (allowedFormats.hashCode) +
    (maxBytes.hashCode);

  @override
  String toString() => 'MediaSignature[uploadUrl=$uploadUrl, cloudName=$cloudName, apiKey=$apiKey, timestamp=$timestamp, signature=$signature, folder=$folder, transformation=$transformation, format=$format, allowedFormats=$allowedFormats, maxBytes=$maxBytes]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'uploadUrl'] = this.uploadUrl;
      json[r'cloudName'] = this.cloudName;
      json[r'apiKey'] = this.apiKey;
      json[r'timestamp'] = this.timestamp;
      json[r'signature'] = this.signature;
      json[r'folder'] = this.folder;
      json[r'transformation'] = this.transformation;
      json[r'format'] = this.format;
      json[r'allowedFormats'] = this.allowedFormats;
      json[r'maxBytes'] = this.maxBytes;
    return json;
  }

  /// Returns a new [MediaSignature] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MediaSignature? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "MediaSignature[$key]" is missing from JSON.');
        });
        assert(json[r'uploadUrl'] != null, 'Required key "MediaSignature[uploadUrl]" has a null value in JSON.');
        assert(json[r'cloudName'] != null, 'Required key "MediaSignature[cloudName]" has a null value in JSON.');
        assert(json[r'apiKey'] != null, 'Required key "MediaSignature[apiKey]" has a null value in JSON.');
        assert(json[r'timestamp'] != null, 'Required key "MediaSignature[timestamp]" has a null value in JSON.');
        assert(json[r'signature'] != null, 'Required key "MediaSignature[signature]" has a null value in JSON.');
        assert(json[r'folder'] != null, 'Required key "MediaSignature[folder]" has a null value in JSON.');
        assert(json[r'transformation'] != null, 'Required key "MediaSignature[transformation]" has a null value in JSON.');
        assert(json[r'format'] != null, 'Required key "MediaSignature[format]" has a null value in JSON.');
        assert(json[r'allowedFormats'] != null, 'Required key "MediaSignature[allowedFormats]" has a null value in JSON.');
        assert(json[r'maxBytes'] != null, 'Required key "MediaSignature[maxBytes]" has a null value in JSON.');
        return true;
      }());

      return MediaSignature(
        uploadUrl: mapValueOfType<String>(json, r'uploadUrl')!,
        cloudName: mapValueOfType<String>(json, r'cloudName')!,
        apiKey: mapValueOfType<String>(json, r'apiKey')!,
        timestamp: mapValueOfType<int>(json, r'timestamp')!,
        signature: mapValueOfType<String>(json, r'signature')!,
        folder: mapValueOfType<String>(json, r'folder')!,
        transformation: mapValueOfType<String>(json, r'transformation')!,
        format: mapValueOfType<String>(json, r'format')!,
        allowedFormats: mapValueOfType<String>(json, r'allowedFormats')!,
        maxBytes: mapValueOfType<int>(json, r'maxBytes')!,
      );
    }
    return null;
  }

  static List<MediaSignature> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MediaSignature>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MediaSignature.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MediaSignature> mapFromJson(dynamic json) {
    final map = <String, MediaSignature>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MediaSignature.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MediaSignature-objects as value to a dart map
  static Map<String, List<MediaSignature>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MediaSignature>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MediaSignature.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'uploadUrl',
    'cloudName',
    'apiKey',
    'timestamp',
    'signature',
    'folder',
    'transformation',
    'format',
    'allowedFormats',
    'maxBytes',
  };
}

