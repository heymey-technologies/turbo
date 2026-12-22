//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class MilestoneCheck {
  /// Returns a new [MilestoneCheck] instance.
  MilestoneCheck({
    this.earned = const [],
    required this.surprisePoints,
  });

  List<EarnedMilestone> earned;

  /// Minimum value: 1
  int? surprisePoints;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MilestoneCheck &&
    _deepEquality.equals(other.earned, earned) &&
    other.surprisePoints == surprisePoints;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (earned.hashCode) +
    (surprisePoints == null ? 0 : surprisePoints!.hashCode);

  @override
  String toString() => 'MilestoneCheck[earned=$earned, surprisePoints=$surprisePoints]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'earned'] = this.earned;
    if (this.surprisePoints != null) {
      json[r'surprisePoints'] = this.surprisePoints;
    } else {
      json[r'surprisePoints'] = null;
    }
    return json;
  }

  /// Returns a new [MilestoneCheck] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MilestoneCheck? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "MilestoneCheck[$key]" is missing from JSON.');
        });
        assert(json[r'earned'] != null, 'Required key "MilestoneCheck[earned]" has a null value in JSON.');
        return true;
      }());

      return MilestoneCheck(
        earned: EarnedMilestone.listFromJson(json[r'earned']),
        surprisePoints: mapValueOfType<int>(json, r'surprisePoints'),
      );
    }
    return null;
  }

  static List<MilestoneCheck> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MilestoneCheck>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MilestoneCheck.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MilestoneCheck> mapFromJson(dynamic json) {
    final map = <String, MilestoneCheck>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MilestoneCheck.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MilestoneCheck-objects as value to a dart map
  static Map<String, List<MilestoneCheck>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MilestoneCheck>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MilestoneCheck.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'earned',
    'surprisePoints',
  };
}

