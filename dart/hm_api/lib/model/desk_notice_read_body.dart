//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskNoticeReadBody {
  /// Returns a new [DeskNoticeReadBody] instance.
  DeskNoticeReadBody({
    this.ids = const [],
    this.all,
  });

  List<String> ids;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? all;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskNoticeReadBody &&
    _deepEquality.equals(other.ids, ids) &&
    other.all == all;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (ids.hashCode) +
    (all == null ? 0 : all!.hashCode);

  @override
  String toString() => 'DeskNoticeReadBody[ids=$ids, all=$all]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'ids'] = this.ids;
    if (this.all != null) {
      json[r'all'] = this.all;
    } else {
      json[r'all'] = null;
    }
    return json;
  }

  /// Returns a new [DeskNoticeReadBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskNoticeReadBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskNoticeReadBody[$key]" is missing from JSON.');
        });
        return true;
      }());

      return DeskNoticeReadBody(
        ids: json[r'ids'] is Iterable
            ? (json[r'ids'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        all: mapValueOfType<bool>(json, r'all'),
      );
    }
    return null;
  }

  static List<DeskNoticeReadBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskNoticeReadBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskNoticeReadBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskNoticeReadBody> mapFromJson(dynamic json) {
    final map = <String, DeskNoticeReadBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskNoticeReadBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskNoticeReadBody-objects as value to a dart map
  static Map<String, List<DeskNoticeReadBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskNoticeReadBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskNoticeReadBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

