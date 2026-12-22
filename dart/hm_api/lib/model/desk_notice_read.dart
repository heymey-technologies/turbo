//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskNoticeRead {
  /// Returns a new [DeskNoticeRead] instance.
  DeskNoticeRead({
    required this.updated,
    required this.unread,
  });

  int updated;

  int unread;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskNoticeRead &&
    other.updated == updated &&
    other.unread == unread;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (updated.hashCode) +
    (unread.hashCode);

  @override
  String toString() => 'DeskNoticeRead[updated=$updated, unread=$unread]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'updated'] = this.updated;
      json[r'unread'] = this.unread;
    return json;
  }

  /// Returns a new [DeskNoticeRead] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskNoticeRead? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskNoticeRead[$key]" is missing from JSON.');
        });
        assert(json[r'updated'] != null, 'Required key "DeskNoticeRead[updated]" has a null value in JSON.');
        assert(json[r'unread'] != null, 'Required key "DeskNoticeRead[unread]" has a null value in JSON.');
        return true;
      }());

      return DeskNoticeRead(
        updated: mapValueOfType<int>(json, r'updated')!,
        unread: mapValueOfType<int>(json, r'unread')!,
      );
    }
    return null;
  }

  static List<DeskNoticeRead> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskNoticeRead>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskNoticeRead.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskNoticeRead> mapFromJson(dynamic json) {
    final map = <String, DeskNoticeRead>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskNoticeRead.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskNoticeRead-objects as value to a dart map
  static Map<String, List<DeskNoticeRead>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskNoticeRead>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskNoticeRead.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'updated',
    'unread',
  };
}

