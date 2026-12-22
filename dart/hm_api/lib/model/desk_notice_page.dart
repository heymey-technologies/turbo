//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskNoticePage {
  /// Returns a new [DeskNoticePage] instance.
  DeskNoticePage({
    this.items = const [],
    required this.total,
    required this.unread,
  });

  List<DeskNotice> items;

  int total;

  int unread;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskNoticePage &&
    _deepEquality.equals(other.items, items) &&
    other.total == total &&
    other.unread == unread;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (items.hashCode) +
    (total.hashCode) +
    (unread.hashCode);

  @override
  String toString() => 'DeskNoticePage[items=$items, total=$total, unread=$unread]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'items'] = this.items;
      json[r'total'] = this.total;
      json[r'unread'] = this.unread;
    return json;
  }

  /// Returns a new [DeskNoticePage] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskNoticePage? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskNoticePage[$key]" is missing from JSON.');
        });
        assert(json[r'items'] != null, 'Required key "DeskNoticePage[items]" has a null value in JSON.');
        assert(json[r'total'] != null, 'Required key "DeskNoticePage[total]" has a null value in JSON.');
        assert(json[r'unread'] != null, 'Required key "DeskNoticePage[unread]" has a null value in JSON.');
        return true;
      }());

      return DeskNoticePage(
        items: DeskNotice.listFromJson(json[r'items']),
        total: mapValueOfType<int>(json, r'total')!,
        unread: mapValueOfType<int>(json, r'unread')!,
      );
    }
    return null;
  }

  static List<DeskNoticePage> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskNoticePage>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskNoticePage.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskNoticePage> mapFromJson(dynamic json) {
    final map = <String, DeskNoticePage>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskNoticePage.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskNoticePage-objects as value to a dart map
  static Map<String, List<DeskNoticePage>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskNoticePage>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskNoticePage.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'items',
    'total',
    'unread',
  };
}

