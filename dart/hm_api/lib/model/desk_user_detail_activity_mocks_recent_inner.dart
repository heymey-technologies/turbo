//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskUserDetailActivityMocksRecentInner {
  /// Returns a new [DeskUserDetailActivityMocksRecentInner] instance.
  DeskUserDetailActivityMocksRecentInner({
    required this.id,
    required this.title,
    required this.submittedAt,
    required this.scorePct,
    required this.correct,
    required this.wrong,
  });

  String id;

  String title;

  DateTime submittedAt;

  int? scorePct;

  int? correct;

  int? wrong;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskUserDetailActivityMocksRecentInner &&
    other.id == id &&
    other.title == title &&
    other.submittedAt == submittedAt &&
    other.scorePct == scorePct &&
    other.correct == correct &&
    other.wrong == wrong;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (title.hashCode) +
    (submittedAt.hashCode) +
    (scorePct == null ? 0 : scorePct!.hashCode) +
    (correct == null ? 0 : correct!.hashCode) +
    (wrong == null ? 0 : wrong!.hashCode);

  @override
  String toString() => 'DeskUserDetailActivityMocksRecentInner[id=$id, title=$title, submittedAt=$submittedAt, scorePct=$scorePct, correct=$correct, wrong=$wrong]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'title'] = this.title;
      json[r'submittedAt'] = this.submittedAt.toUtc().toIso8601String();
    if (this.scorePct != null) {
      json[r'scorePct'] = this.scorePct;
    } else {
      json[r'scorePct'] = null;
    }
    if (this.correct != null) {
      json[r'correct'] = this.correct;
    } else {
      json[r'correct'] = null;
    }
    if (this.wrong != null) {
      json[r'wrong'] = this.wrong;
    } else {
      json[r'wrong'] = null;
    }
    return json;
  }

  /// Returns a new [DeskUserDetailActivityMocksRecentInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskUserDetailActivityMocksRecentInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskUserDetailActivityMocksRecentInner[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "DeskUserDetailActivityMocksRecentInner[id]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "DeskUserDetailActivityMocksRecentInner[title]" has a null value in JSON.');
        assert(json[r'submittedAt'] != null, 'Required key "DeskUserDetailActivityMocksRecentInner[submittedAt]" has a null value in JSON.');
        return true;
      }());

      return DeskUserDetailActivityMocksRecentInner(
        id: mapValueOfType<String>(json, r'id')!,
        title: mapValueOfType<String>(json, r'title')!,
        submittedAt: mapDateTime(json, r'submittedAt', r'')!,
        scorePct: mapValueOfType<int>(json, r'scorePct'),
        correct: mapValueOfType<int>(json, r'correct'),
        wrong: mapValueOfType<int>(json, r'wrong'),
      );
    }
    return null;
  }

  static List<DeskUserDetailActivityMocksRecentInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskUserDetailActivityMocksRecentInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskUserDetailActivityMocksRecentInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskUserDetailActivityMocksRecentInner> mapFromJson(dynamic json) {
    final map = <String, DeskUserDetailActivityMocksRecentInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskUserDetailActivityMocksRecentInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskUserDetailActivityMocksRecentInner-objects as value to a dart map
  static Map<String, List<DeskUserDetailActivityMocksRecentInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskUserDetailActivityMocksRecentInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskUserDetailActivityMocksRecentInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'title',
    'submittedAt',
    'scorePct',
    'correct',
    'wrong',
  };
}

