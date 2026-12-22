//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskNotice {
  /// Returns a new [DeskNotice] instance.
  DeskNotice({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.section,
    required this.count,
    required this.read,
    required this.createdAt,
    required this.updatedAt,
  });

  String id;

  String type;

  String title;

  String body;

  String section;

  int count;

  bool read;

  DateTime createdAt;

  DateTime updatedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskNotice &&
    other.id == id &&
    other.type == type &&
    other.title == title &&
    other.body == body &&
    other.section == section &&
    other.count == count &&
    other.read == read &&
    other.createdAt == createdAt &&
    other.updatedAt == updatedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (type.hashCode) +
    (title.hashCode) +
    (body.hashCode) +
    (section.hashCode) +
    (count.hashCode) +
    (read.hashCode) +
    (createdAt.hashCode) +
    (updatedAt.hashCode);

  @override
  String toString() => 'DeskNotice[id=$id, type=$type, title=$title, body=$body, section=$section, count=$count, read=$read, createdAt=$createdAt, updatedAt=$updatedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'type'] = this.type;
      json[r'title'] = this.title;
      json[r'body'] = this.body;
      json[r'section'] = this.section;
      json[r'count'] = this.count;
      json[r'read'] = this.read;
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
      json[r'updatedAt'] = this.updatedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [DeskNotice] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskNotice? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskNotice[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "DeskNotice[id]" has a null value in JSON.');
        assert(json[r'type'] != null, 'Required key "DeskNotice[type]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "DeskNotice[title]" has a null value in JSON.');
        assert(json[r'body'] != null, 'Required key "DeskNotice[body]" has a null value in JSON.');
        assert(json[r'section'] != null, 'Required key "DeskNotice[section]" has a null value in JSON.');
        assert(json[r'count'] != null, 'Required key "DeskNotice[count]" has a null value in JSON.');
        assert(json[r'read'] != null, 'Required key "DeskNotice[read]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "DeskNotice[createdAt]" has a null value in JSON.');
        assert(json[r'updatedAt'] != null, 'Required key "DeskNotice[updatedAt]" has a null value in JSON.');
        return true;
      }());

      return DeskNotice(
        id: mapValueOfType<String>(json, r'id')!,
        type: mapValueOfType<String>(json, r'type')!,
        title: mapValueOfType<String>(json, r'title')!,
        body: mapValueOfType<String>(json, r'body')!,
        section: mapValueOfType<String>(json, r'section')!,
        count: mapValueOfType<int>(json, r'count')!,
        read: mapValueOfType<bool>(json, r'read')!,
        createdAt: mapDateTime(json, r'createdAt', r'')!,
        updatedAt: mapDateTime(json, r'updatedAt', r'')!,
      );
    }
    return null;
  }

  static List<DeskNotice> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskNotice>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskNotice.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskNotice> mapFromJson(dynamic json) {
    final map = <String, DeskNotice>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskNotice.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskNotice-objects as value to a dart map
  static Map<String, List<DeskNotice>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskNotice>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskNotice.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'type',
    'title',
    'body',
    'section',
    'count',
    'read',
    'createdAt',
    'updatedAt',
  };
}

