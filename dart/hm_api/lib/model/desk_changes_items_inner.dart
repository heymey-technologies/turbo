//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskChangesItemsInner {
  /// Returns a new [DeskChangesItemsInner] instance.
  DeskChangesItemsInner({
    required this.at,
    required this.by,
    required this.action,
    this.before,
    this.after,
  });

  DateTime at;

  String? by;

  String action;

  Object? before;

  Object? after;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskChangesItemsInner &&
    other.at == at &&
    other.by == by &&
    other.action == action &&
    other.before == before &&
    other.after == after;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (at.hashCode) +
    (by == null ? 0 : by!.hashCode) +
    (action.hashCode) +
    (before == null ? 0 : before!.hashCode) +
    (after == null ? 0 : after!.hashCode);

  @override
  String toString() => 'DeskChangesItemsInner[at=$at, by=$by, action=$action, before=$before, after=$after]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'at'] = this.at.toUtc().toIso8601String();
    if (this.by != null) {
      json[r'by'] = this.by;
    } else {
      json[r'by'] = null;
    }
      json[r'action'] = this.action;
    if (this.before != null) {
      json[r'before'] = this.before;
    } else {
      json[r'before'] = null;
    }
    if (this.after != null) {
      json[r'after'] = this.after;
    } else {
      json[r'after'] = null;
    }
    return json;
  }

  /// Returns a new [DeskChangesItemsInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskChangesItemsInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskChangesItemsInner[$key]" is missing from JSON.');
        });
        assert(json[r'at'] != null, 'Required key "DeskChangesItemsInner[at]" has a null value in JSON.');
        assert(json[r'action'] != null, 'Required key "DeskChangesItemsInner[action]" has a null value in JSON.');
        return true;
      }());

      return DeskChangesItemsInner(
        at: mapDateTime(json, r'at', r'')!,
        by: mapValueOfType<String>(json, r'by'),
        action: mapValueOfType<String>(json, r'action')!,
        before: mapValueOfType<Object>(json, r'before'),
        after: mapValueOfType<Object>(json, r'after'),
      );
    }
    return null;
  }

  static List<DeskChangesItemsInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskChangesItemsInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskChangesItemsInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskChangesItemsInner> mapFromJson(dynamic json) {
    final map = <String, DeskChangesItemsInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskChangesItemsInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskChangesItemsInner-objects as value to a dart map
  static Map<String, List<DeskChangesItemsInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskChangesItemsInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskChangesItemsInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'at',
    'by',
    'action',
  };
}

