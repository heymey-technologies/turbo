//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SendSignalBody {
  /// Returns a new [SendSignalBody] instance.
  SendSignalBody({
    required this.toUserId,
    required this.kind,
    required this.payload,
  });

  String toUserId;

  RoomSignalKind kind;

  String payload;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SendSignalBody &&
    other.toUserId == toUserId &&
    other.kind == kind &&
    other.payload == payload;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (toUserId.hashCode) +
    (kind.hashCode) +
    (payload.hashCode);

  @override
  String toString() => 'SendSignalBody[toUserId=$toUserId, kind=$kind, payload=$payload]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'toUserId'] = this.toUserId;
      json[r'kind'] = this.kind;
      json[r'payload'] = this.payload;
    return json;
  }

  /// Returns a new [SendSignalBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SendSignalBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SendSignalBody[$key]" is missing from JSON.');
        });
        assert(json[r'toUserId'] != null, 'Required key "SendSignalBody[toUserId]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "SendSignalBody[kind]" has a null value in JSON.');
        assert(json[r'payload'] != null, 'Required key "SendSignalBody[payload]" has a null value in JSON.');
        return true;
      }());

      return SendSignalBody(
        toUserId: mapValueOfType<String>(json, r'toUserId')!,
        kind: RoomSignalKind.fromJson(json[r'kind'])!,
        payload: mapValueOfType<String>(json, r'payload')!,
      );
    }
    return null;
  }

  static List<SendSignalBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SendSignalBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SendSignalBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SendSignalBody> mapFromJson(dynamic json) {
    final map = <String, SendSignalBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SendSignalBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SendSignalBody-objects as value to a dart map
  static Map<String, List<SendSignalBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SendSignalBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SendSignalBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'toUserId',
    'kind',
    'payload',
  };
}

