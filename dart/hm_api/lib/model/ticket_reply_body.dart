//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class TicketReplyBody {
  /// Returns a new [TicketReplyBody] instance.
  TicketReplyBody({
    required this.body,
    this.imageIds = const [],
  });

  String body;

  List<String> imageIds;

  @override
  bool operator ==(Object other) => identical(this, other) || other is TicketReplyBody &&
    other.body == body &&
    _deepEquality.equals(other.imageIds, imageIds);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (body.hashCode) +
    (imageIds.hashCode);

  @override
  String toString() => 'TicketReplyBody[body=$body, imageIds=$imageIds]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'body'] = this.body;
      json[r'imageIds'] = this.imageIds;
    return json;
  }

  /// Returns a new [TicketReplyBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static TicketReplyBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "TicketReplyBody[$key]" is missing from JSON.');
        });
        assert(json[r'body'] != null, 'Required key "TicketReplyBody[body]" has a null value in JSON.');
        return true;
      }());

      return TicketReplyBody(
        body: mapValueOfType<String>(json, r'body')!,
        imageIds: json[r'imageIds'] is Iterable
            ? (json[r'imageIds'] as Iterable).cast<String>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<TicketReplyBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <TicketReplyBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = TicketReplyBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, TicketReplyBody> mapFromJson(dynamic json) {
    final map = <String, TicketReplyBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = TicketReplyBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of TicketReplyBody-objects as value to a dart map
  static Map<String, List<TicketReplyBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<TicketReplyBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = TicketReplyBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'body',
  };
}

