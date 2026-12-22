//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class RoomIceServer {
  /// Returns a new [RoomIceServer] instance.
  RoomIceServer({
    this.urls = const [],
    required this.username,
    required this.credential,
  });

  List<String> urls;

  String? username;

  String? credential;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RoomIceServer &&
    _deepEquality.equals(other.urls, urls) &&
    other.username == username &&
    other.credential == credential;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (urls.hashCode) +
    (username == null ? 0 : username!.hashCode) +
    (credential == null ? 0 : credential!.hashCode);

  @override
  String toString() => 'RoomIceServer[urls=$urls, username=$username, credential=$credential]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'urls'] = this.urls;
    if (this.username != null) {
      json[r'username'] = this.username;
    } else {
      json[r'username'] = null;
    }
    if (this.credential != null) {
      json[r'credential'] = this.credential;
    } else {
      json[r'credential'] = null;
    }
    return json;
  }

  /// Returns a new [RoomIceServer] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RoomIceServer? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "RoomIceServer[$key]" is missing from JSON.');
        });
        assert(json[r'urls'] != null, 'Required key "RoomIceServer[urls]" has a null value in JSON.');
        return true;
      }());

      return RoomIceServer(
        urls: json[r'urls'] is Iterable
            ? (json[r'urls'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        username: mapValueOfType<String>(json, r'username'),
        credential: mapValueOfType<String>(json, r'credential'),
      );
    }
    return null;
  }

  static List<RoomIceServer> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RoomIceServer>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RoomIceServer.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RoomIceServer> mapFromJson(dynamic json) {
    final map = <String, RoomIceServer>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RoomIceServer.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RoomIceServer-objects as value to a dart map
  static Map<String, List<RoomIceServer>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RoomIceServer>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RoomIceServer.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'urls',
    'username',
    'credential',
  };
}

