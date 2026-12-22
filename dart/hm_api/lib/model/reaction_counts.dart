//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ReactionCounts {
  /// Returns a new [ReactionCounts] instance.
  ReactionCounts({
    required this.like,
    required this.support,
    required this.love,
    required this.insightful,
    required this.funny,
    required this.sad,
  });

  int like;

  int support;

  int love;

  int insightful;

  int funny;

  int sad;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ReactionCounts &&
    other.like == like &&
    other.support == support &&
    other.love == love &&
    other.insightful == insightful &&
    other.funny == funny &&
    other.sad == sad;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (like.hashCode) +
    (support.hashCode) +
    (love.hashCode) +
    (insightful.hashCode) +
    (funny.hashCode) +
    (sad.hashCode);

  @override
  String toString() => 'ReactionCounts[like=$like, support=$support, love=$love, insightful=$insightful, funny=$funny, sad=$sad]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'like'] = this.like;
      json[r'support'] = this.support;
      json[r'love'] = this.love;
      json[r'insightful'] = this.insightful;
      json[r'funny'] = this.funny;
      json[r'sad'] = this.sad;
    return json;
  }

  /// Returns a new [ReactionCounts] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ReactionCounts? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ReactionCounts[$key]" is missing from JSON.');
        });
        assert(json[r'like'] != null, 'Required key "ReactionCounts[like]" has a null value in JSON.');
        assert(json[r'support'] != null, 'Required key "ReactionCounts[support]" has a null value in JSON.');
        assert(json[r'love'] != null, 'Required key "ReactionCounts[love]" has a null value in JSON.');
        assert(json[r'insightful'] != null, 'Required key "ReactionCounts[insightful]" has a null value in JSON.');
        assert(json[r'funny'] != null, 'Required key "ReactionCounts[funny]" has a null value in JSON.');
        assert(json[r'sad'] != null, 'Required key "ReactionCounts[sad]" has a null value in JSON.');
        return true;
      }());

      return ReactionCounts(
        like: mapValueOfType<int>(json, r'like')!,
        support: mapValueOfType<int>(json, r'support')!,
        love: mapValueOfType<int>(json, r'love')!,
        insightful: mapValueOfType<int>(json, r'insightful')!,
        funny: mapValueOfType<int>(json, r'funny')!,
        sad: mapValueOfType<int>(json, r'sad')!,
      );
    }
    return null;
  }

  static List<ReactionCounts> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReactionCounts>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReactionCounts.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReactionCounts> mapFromJson(dynamic json) {
    final map = <String, ReactionCounts>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ReactionCounts.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReactionCounts-objects as value to a dart map
  static Map<String, List<ReactionCounts>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ReactionCounts>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReactionCounts.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'like',
    'support',
    'love',
    'insightful',
    'funny',
    'sad',
  };
}

