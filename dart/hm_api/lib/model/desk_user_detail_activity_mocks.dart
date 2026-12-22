//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskUserDetailActivityMocks {
  /// Returns a new [DeskUserDetailActivityMocks] instance.
  DeskUserDetailActivityMocks({
    required this.taken,
    this.recent = const [],
  });

  int taken;

  List<DeskUserDetailActivityMocksRecentInner> recent;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskUserDetailActivityMocks &&
    other.taken == taken &&
    _deepEquality.equals(other.recent, recent);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (taken.hashCode) +
    (recent.hashCode);

  @override
  String toString() => 'DeskUserDetailActivityMocks[taken=$taken, recent=$recent]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'taken'] = this.taken;
      json[r'recent'] = this.recent;
    return json;
  }

  /// Returns a new [DeskUserDetailActivityMocks] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskUserDetailActivityMocks? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskUserDetailActivityMocks[$key]" is missing from JSON.');
        });
        assert(json[r'taken'] != null, 'Required key "DeskUserDetailActivityMocks[taken]" has a null value in JSON.');
        assert(json[r'recent'] != null, 'Required key "DeskUserDetailActivityMocks[recent]" has a null value in JSON.');
        return true;
      }());

      return DeskUserDetailActivityMocks(
        taken: mapValueOfType<int>(json, r'taken')!,
        recent: DeskUserDetailActivityMocksRecentInner.listFromJson(json[r'recent']),
      );
    }
    return null;
  }

  static List<DeskUserDetailActivityMocks> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskUserDetailActivityMocks>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskUserDetailActivityMocks.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskUserDetailActivityMocks> mapFromJson(dynamic json) {
    final map = <String, DeskUserDetailActivityMocks>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskUserDetailActivityMocks.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskUserDetailActivityMocks-objects as value to a dart map
  static Map<String, List<DeskUserDetailActivityMocks>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskUserDetailActivityMocks>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskUserDetailActivityMocks.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'taken',
    'recent',
  };
}

