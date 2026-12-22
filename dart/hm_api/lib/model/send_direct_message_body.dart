//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SendDirectMessageBody {
  /// Returns a new [SendDirectMessageBody] instance.
  SendDirectMessageBody({
    required this.body,
    this.replyToId,
    this.imageId,
    this.forwarded,
  });

  String body;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? replyToId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? imageId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? forwarded;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SendDirectMessageBody &&
    other.body == body &&
    other.replyToId == replyToId &&
    other.imageId == imageId &&
    other.forwarded == forwarded;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (body.hashCode) +
    (replyToId == null ? 0 : replyToId!.hashCode) +
    (imageId == null ? 0 : imageId!.hashCode) +
    (forwarded == null ? 0 : forwarded!.hashCode);

  @override
  String toString() => 'SendDirectMessageBody[body=$body, replyToId=$replyToId, imageId=$imageId, forwarded=$forwarded]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'body'] = this.body;
    if (this.replyToId != null) {
      json[r'replyToId'] = this.replyToId;
    } else {
      json[r'replyToId'] = null;
    }
    if (this.imageId != null) {
      json[r'imageId'] = this.imageId;
    } else {
      json[r'imageId'] = null;
    }
    if (this.forwarded != null) {
      json[r'forwarded'] = this.forwarded;
    } else {
      json[r'forwarded'] = null;
    }
    return json;
  }

  /// Returns a new [SendDirectMessageBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SendDirectMessageBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SendDirectMessageBody[$key]" is missing from JSON.');
        });
        assert(json[r'body'] != null, 'Required key "SendDirectMessageBody[body]" has a null value in JSON.');
        return true;
      }());

      return SendDirectMessageBody(
        body: mapValueOfType<String>(json, r'body')!,
        replyToId: mapValueOfType<String>(json, r'replyToId'),
        imageId: mapValueOfType<String>(json, r'imageId'),
        forwarded: mapValueOfType<bool>(json, r'forwarded'),
      );
    }
    return null;
  }

  static List<SendDirectMessageBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SendDirectMessageBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SendDirectMessageBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SendDirectMessageBody> mapFromJson(dynamic json) {
    final map = <String, SendDirectMessageBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SendDirectMessageBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SendDirectMessageBody-objects as value to a dart map
  static Map<String, List<SendDirectMessageBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SendDirectMessageBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SendDirectMessageBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'body',
  };
}

