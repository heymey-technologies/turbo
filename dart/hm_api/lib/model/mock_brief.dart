//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class MockBrief {
  /// Returns a new [MockBrief] instance.
  MockBrief({
    required this.mock,
    required this.mode,
    this.sections = const [],
    required this.liveWindowOpen,
    required this.serverNow,
  });

  MockSummary mock;

  MockMode mode;

  List<MockBriefSectionsInner> sections;

  bool liveWindowOpen;

  DateTime serverNow;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MockBrief &&
    other.mock == mock &&
    other.mode == mode &&
    _deepEquality.equals(other.sections, sections) &&
    other.liveWindowOpen == liveWindowOpen &&
    other.serverNow == serverNow;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (mock.hashCode) +
    (mode.hashCode) +
    (sections.hashCode) +
    (liveWindowOpen.hashCode) +
    (serverNow.hashCode);

  @override
  String toString() => 'MockBrief[mock=$mock, mode=$mode, sections=$sections, liveWindowOpen=$liveWindowOpen, serverNow=$serverNow]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'mock'] = this.mock;
      json[r'mode'] = this.mode;
      json[r'sections'] = this.sections;
      json[r'liveWindowOpen'] = this.liveWindowOpen;
      json[r'serverNow'] = this.serverNow.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [MockBrief] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MockBrief? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "MockBrief[$key]" is missing from JSON.');
        });
        assert(json[r'mock'] != null, 'Required key "MockBrief[mock]" has a null value in JSON.');
        assert(json[r'mode'] != null, 'Required key "MockBrief[mode]" has a null value in JSON.');
        assert(json[r'sections'] != null, 'Required key "MockBrief[sections]" has a null value in JSON.');
        assert(json[r'liveWindowOpen'] != null, 'Required key "MockBrief[liveWindowOpen]" has a null value in JSON.');
        assert(json[r'serverNow'] != null, 'Required key "MockBrief[serverNow]" has a null value in JSON.');
        return true;
      }());

      return MockBrief(
        mock: MockSummary.fromJson(json[r'mock'])!,
        mode: MockMode.fromJson(json[r'mode'])!,
        sections: MockBriefSectionsInner.listFromJson(json[r'sections']),
        liveWindowOpen: mapValueOfType<bool>(json, r'liveWindowOpen')!,
        serverNow: mapDateTime(json, r'serverNow', r'')!,
      );
    }
    return null;
  }

  static List<MockBrief> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MockBrief>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MockBrief.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MockBrief> mapFromJson(dynamic json) {
    final map = <String, MockBrief>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MockBrief.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MockBrief-objects as value to a dart map
  static Map<String, List<MockBrief>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MockBrief>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MockBrief.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'mock',
    'mode',
    'sections',
    'liveWindowOpen',
    'serverNow',
  };
}

