//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class OpenTicketBody {
  /// Returns a new [OpenTicketBody] instance.
  OpenTicketBody({
    required this.subject,
    required this.category,
    required this.body,
    this.imageIds = const [],
  });

  String subject;

  TicketCategory category;

  String body;

  List<String> imageIds;

  @override
  bool operator ==(Object other) => identical(this, other) || other is OpenTicketBody &&
    other.subject == subject &&
    other.category == category &&
    other.body == body &&
    _deepEquality.equals(other.imageIds, imageIds);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (subject.hashCode) +
    (category.hashCode) +
    (body.hashCode) +
    (imageIds.hashCode);

  @override
  String toString() => 'OpenTicketBody[subject=$subject, category=$category, body=$body, imageIds=$imageIds]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'subject'] = this.subject;
      json[r'category'] = this.category;
      json[r'body'] = this.body;
      json[r'imageIds'] = this.imageIds;
    return json;
  }

  /// Returns a new [OpenTicketBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static OpenTicketBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "OpenTicketBody[$key]" is missing from JSON.');
        });
        assert(json[r'subject'] != null, 'Required key "OpenTicketBody[subject]" has a null value in JSON.');
        assert(json[r'category'] != null, 'Required key "OpenTicketBody[category]" has a null value in JSON.');
        assert(json[r'body'] != null, 'Required key "OpenTicketBody[body]" has a null value in JSON.');
        return true;
      }());

      return OpenTicketBody(
        subject: mapValueOfType<String>(json, r'subject')!,
        category: TicketCategory.fromJson(json[r'category'])!,
        body: mapValueOfType<String>(json, r'body')!,
        imageIds: json[r'imageIds'] is Iterable
            ? (json[r'imageIds'] as Iterable).cast<String>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<OpenTicketBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <OpenTicketBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = OpenTicketBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, OpenTicketBody> mapFromJson(dynamic json) {
    final map = <String, OpenTicketBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = OpenTicketBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of OpenTicketBody-objects as value to a dart map
  static Map<String, List<OpenTicketBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<OpenTicketBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = OpenTicketBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'subject',
    'category',
    'body',
  };
}

