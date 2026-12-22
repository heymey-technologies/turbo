//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class NextAction {
  /// Returns a new [NextAction] instance.
  NextAction({
    required this.kind,
    required this.title,
    required this.reason,
    required this.minutes,
    required this.route,
    required this.topicId,
  });

  NextActionKind kind;

  String title;

  String reason;

  /// Minimum value: 0
  int minutes;

  String route;

  String? topicId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is NextAction &&
    other.kind == kind &&
    other.title == title &&
    other.reason == reason &&
    other.minutes == minutes &&
    other.route == route &&
    other.topicId == topicId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (kind.hashCode) +
    (title.hashCode) +
    (reason.hashCode) +
    (minutes.hashCode) +
    (route.hashCode) +
    (topicId == null ? 0 : topicId!.hashCode);

  @override
  String toString() => 'NextAction[kind=$kind, title=$title, reason=$reason, minutes=$minutes, route=$route, topicId=$topicId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'kind'] = this.kind;
      json[r'title'] = this.title;
      json[r'reason'] = this.reason;
      json[r'minutes'] = this.minutes;
      json[r'route'] = this.route;
    if (this.topicId != null) {
      json[r'topicId'] = this.topicId;
    } else {
      json[r'topicId'] = null;
    }
    return json;
  }

  /// Returns a new [NextAction] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static NextAction? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "NextAction[$key]" is missing from JSON.');
        });
        assert(json[r'kind'] != null, 'Required key "NextAction[kind]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "NextAction[title]" has a null value in JSON.');
        assert(json[r'reason'] != null, 'Required key "NextAction[reason]" has a null value in JSON.');
        assert(json[r'minutes'] != null, 'Required key "NextAction[minutes]" has a null value in JSON.');
        assert(json[r'route'] != null, 'Required key "NextAction[route]" has a null value in JSON.');
        return true;
      }());

      return NextAction(
        kind: NextActionKind.fromJson(json[r'kind'])!,
        title: mapValueOfType<String>(json, r'title')!,
        reason: mapValueOfType<String>(json, r'reason')!,
        minutes: mapValueOfType<int>(json, r'minutes')!,
        route: mapValueOfType<String>(json, r'route')!,
        topicId: mapValueOfType<String>(json, r'topicId'),
      );
    }
    return null;
  }

  static List<NextAction> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <NextAction>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = NextAction.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, NextAction> mapFromJson(dynamic json) {
    final map = <String, NextAction>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = NextAction.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of NextAction-objects as value to a dart map
  static Map<String, List<NextAction>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<NextAction>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = NextAction.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'kind',
    'title',
    'reason',
    'minutes',
    'route',
    'topicId',
  };
}

