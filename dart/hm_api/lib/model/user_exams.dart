//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class UserExams {
  /// Returns a new [UserExams] instance.
  UserExams({
    required this.main,
    this.others = const [],
    this.paused = const [],
  });

  UserExamsMain? main;

  List<ExamSummary> others;

  List<ExamSummary> paused;

  @override
  bool operator ==(Object other) => identical(this, other) || other is UserExams &&
    other.main == main &&
    _deepEquality.equals(other.others, others) &&
    _deepEquality.equals(other.paused, paused);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (main.hashCode) +
    (others.hashCode) +
    (paused.hashCode);

  @override
  String toString() => 'UserExams[main=$main, others=$others, paused=$paused]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'main'] = this.main;
      json[r'others'] = this.others;
      json[r'paused'] = this.paused;
    return json;
  }

  /// Returns a new [UserExams] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static UserExams? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "UserExams[$key]" is missing from JSON.');
        });
        assert(json[r'others'] != null, 'Required key "UserExams[others]" has a null value in JSON.');
        assert(json[r'paused'] != null, 'Required key "UserExams[paused]" has a null value in JSON.');
        return true;
      }());

      return UserExams(
        main: UserExamsMain.fromJson(json[r'main']),
        others: ExamSummary.listFromJson(json[r'others']),
        paused: ExamSummary.listFromJson(json[r'paused']),
      );
    }
    return null;
  }

  static List<UserExams> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <UserExams>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = UserExams.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, UserExams> mapFromJson(dynamic json) {
    final map = <String, UserExams>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = UserExams.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of UserExams-objects as value to a dart map
  static Map<String, List<UserExams>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<UserExams>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = UserExams.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'main',
    'others',
    'paused',
  };
}

