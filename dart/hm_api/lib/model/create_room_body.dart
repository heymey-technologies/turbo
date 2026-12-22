//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CreateRoomBody {
  /// Returns a new [CreateRoomBody] instance.
  CreateRoomBody({
    required this.title,
    this.squadId,
    required this.minutes,
    this.maxPeople,
  });

  String title;

  String? squadId;

  /// Minimum value: 15
  /// Maximum value: 900
  int minutes;

  /// Minimum value: 2
  /// Maximum value: 6
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? maxPeople;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CreateRoomBody &&
    other.title == title &&
    other.squadId == squadId &&
    other.minutes == minutes &&
    other.maxPeople == maxPeople;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (title.hashCode) +
    (squadId == null ? 0 : squadId!.hashCode) +
    (minutes.hashCode) +
    (maxPeople == null ? 0 : maxPeople!.hashCode);

  @override
  String toString() => 'CreateRoomBody[title=$title, squadId=$squadId, minutes=$minutes, maxPeople=$maxPeople]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'title'] = this.title;
    if (this.squadId != null) {
      json[r'squadId'] = this.squadId;
    } else {
      json[r'squadId'] = null;
    }
      json[r'minutes'] = this.minutes;
    if (this.maxPeople != null) {
      json[r'maxPeople'] = this.maxPeople;
    } else {
      json[r'maxPeople'] = null;
    }
    return json;
  }

  /// Returns a new [CreateRoomBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CreateRoomBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "CreateRoomBody[$key]" is missing from JSON.');
        });
        assert(json[r'title'] != null, 'Required key "CreateRoomBody[title]" has a null value in JSON.');
        assert(json[r'minutes'] != null, 'Required key "CreateRoomBody[minutes]" has a null value in JSON.');
        return true;
      }());

      return CreateRoomBody(
        title: mapValueOfType<String>(json, r'title')!,
        squadId: mapValueOfType<String>(json, r'squadId'),
        minutes: mapValueOfType<int>(json, r'minutes')!,
        maxPeople: mapValueOfType<int>(json, r'maxPeople'),
      );
    }
    return null;
  }

  static List<CreateRoomBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CreateRoomBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CreateRoomBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CreateRoomBody> mapFromJson(dynamic json) {
    final map = <String, CreateRoomBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CreateRoomBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CreateRoomBody-objects as value to a dart map
  static Map<String, List<CreateRoomBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CreateRoomBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CreateRoomBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'title',
    'minutes',
  };
}

