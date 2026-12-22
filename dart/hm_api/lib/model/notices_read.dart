//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class NoticesRead {
  /// Returns a new [NoticesRead] instance.
  NoticesRead({
    required this.marked,
  });

  /// Minimum value: 0
  int marked;

  @override
  bool operator ==(Object other) => identical(this, other) || other is NoticesRead &&
    other.marked == marked;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (marked.hashCode);

  @override
  String toString() => 'NoticesRead[marked=$marked]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'marked'] = this.marked;
    return json;
  }

  /// Returns a new [NoticesRead] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static NoticesRead? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "NoticesRead[$key]" is missing from JSON.');
        });
        assert(json[r'marked'] != null, 'Required key "NoticesRead[marked]" has a null value in JSON.');
        return true;
      }());

      return NoticesRead(
        marked: mapValueOfType<int>(json, r'marked')!,
      );
    }
    return null;
  }

  static List<NoticesRead> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <NoticesRead>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = NoticesRead.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, NoticesRead> mapFromJson(dynamic json) {
    final map = <String, NoticesRead>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = NoticesRead.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of NoticesRead-objects as value to a dart map
  static Map<String, List<NoticesRead>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<NoticesRead>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = NoticesRead.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'marked',
  };
}

