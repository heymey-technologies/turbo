//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class StudioCounts {
  /// Returns a new [StudioCounts] instance.
  StudioCounts({
    required this.drafts,
    required this.inReview,
    required this.needsChanges,
    required this.verified,
  });

  int drafts;

  int inReview;

  int needsChanges;

  int verified;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StudioCounts &&
    other.drafts == drafts &&
    other.inReview == inReview &&
    other.needsChanges == needsChanges &&
    other.verified == verified;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (drafts.hashCode) +
    (inReview.hashCode) +
    (needsChanges.hashCode) +
    (verified.hashCode);

  @override
  String toString() => 'StudioCounts[drafts=$drafts, inReview=$inReview, needsChanges=$needsChanges, verified=$verified]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'drafts'] = this.drafts;
      json[r'inReview'] = this.inReview;
      json[r'needsChanges'] = this.needsChanges;
      json[r'verified'] = this.verified;
    return json;
  }

  /// Returns a new [StudioCounts] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StudioCounts? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "StudioCounts[$key]" is missing from JSON.');
        });
        assert(json[r'drafts'] != null, 'Required key "StudioCounts[drafts]" has a null value in JSON.');
        assert(json[r'inReview'] != null, 'Required key "StudioCounts[inReview]" has a null value in JSON.');
        assert(json[r'needsChanges'] != null, 'Required key "StudioCounts[needsChanges]" has a null value in JSON.');
        assert(json[r'verified'] != null, 'Required key "StudioCounts[verified]" has a null value in JSON.');
        return true;
      }());

      return StudioCounts(
        drafts: mapValueOfType<int>(json, r'drafts')!,
        inReview: mapValueOfType<int>(json, r'inReview')!,
        needsChanges: mapValueOfType<int>(json, r'needsChanges')!,
        verified: mapValueOfType<int>(json, r'verified')!,
      );
    }
    return null;
  }

  static List<StudioCounts> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StudioCounts>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StudioCounts.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StudioCounts> mapFromJson(dynamic json) {
    final map = <String, StudioCounts>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StudioCounts.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StudioCounts-objects as value to a dart map
  static Map<String, List<StudioCounts>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StudioCounts>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StudioCounts.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'drafts',
    'inReview',
    'needsChanges',
    'verified',
  };
}

