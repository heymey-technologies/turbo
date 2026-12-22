//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ChallengePatchBody {
  /// Returns a new [ChallengePatchBody] instance.
  ChallengePatchBody({
    this.name,
    this.venueTag,
    this.startsAt,
    this.endsAt,
    this.passPercent,
    this.questionCount,
    this.timeLimitSeconds,
    this.blockScreenshots,
    this.maxLeaves,
    this.codePrefix,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? name;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? venueTag;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DateTime? startsAt;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DateTime? endsAt;

  /// Minimum value: 1
  /// Maximum value: 100
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? passPercent;

  /// Minimum value: 3
  /// Maximum value: 50
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? questionCount;

  /// Minimum value: 15
  /// Maximum value: 3600
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? timeLimitSeconds;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? blockScreenshots;

  /// Minimum value: 0
  /// Maximum value: 10
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? maxLeaves;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? codePrefix;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ChallengePatchBody &&
    other.name == name &&
    other.venueTag == venueTag &&
    other.startsAt == startsAt &&
    other.endsAt == endsAt &&
    other.passPercent == passPercent &&
    other.questionCount == questionCount &&
    other.timeLimitSeconds == timeLimitSeconds &&
    other.blockScreenshots == blockScreenshots &&
    other.maxLeaves == maxLeaves &&
    other.codePrefix == codePrefix;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (name == null ? 0 : name!.hashCode) +
    (venueTag == null ? 0 : venueTag!.hashCode) +
    (startsAt == null ? 0 : startsAt!.hashCode) +
    (endsAt == null ? 0 : endsAt!.hashCode) +
    (passPercent == null ? 0 : passPercent!.hashCode) +
    (questionCount == null ? 0 : questionCount!.hashCode) +
    (timeLimitSeconds == null ? 0 : timeLimitSeconds!.hashCode) +
    (blockScreenshots == null ? 0 : blockScreenshots!.hashCode) +
    (maxLeaves == null ? 0 : maxLeaves!.hashCode) +
    (codePrefix == null ? 0 : codePrefix!.hashCode);

  @override
  String toString() => 'ChallengePatchBody[name=$name, venueTag=$venueTag, startsAt=$startsAt, endsAt=$endsAt, passPercent=$passPercent, questionCount=$questionCount, timeLimitSeconds=$timeLimitSeconds, blockScreenshots=$blockScreenshots, maxLeaves=$maxLeaves, codePrefix=$codePrefix]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.name != null) {
      json[r'name'] = this.name;
    } else {
      json[r'name'] = null;
    }
    if (this.venueTag != null) {
      json[r'venueTag'] = this.venueTag;
    } else {
      json[r'venueTag'] = null;
    }
    if (this.startsAt != null) {
      json[r'startsAt'] = this.startsAt!.toUtc().toIso8601String();
    } else {
      json[r'startsAt'] = null;
    }
    if (this.endsAt != null) {
      json[r'endsAt'] = this.endsAt!.toUtc().toIso8601String();
    } else {
      json[r'endsAt'] = null;
    }
    if (this.passPercent != null) {
      json[r'passPercent'] = this.passPercent;
    } else {
      json[r'passPercent'] = null;
    }
    if (this.questionCount != null) {
      json[r'questionCount'] = this.questionCount;
    } else {
      json[r'questionCount'] = null;
    }
    if (this.timeLimitSeconds != null) {
      json[r'timeLimitSeconds'] = this.timeLimitSeconds;
    } else {
      json[r'timeLimitSeconds'] = null;
    }
    if (this.blockScreenshots != null) {
      json[r'blockScreenshots'] = this.blockScreenshots;
    } else {
      json[r'blockScreenshots'] = null;
    }
    if (this.maxLeaves != null) {
      json[r'maxLeaves'] = this.maxLeaves;
    } else {
      json[r'maxLeaves'] = null;
    }
    if (this.codePrefix != null) {
      json[r'codePrefix'] = this.codePrefix;
    } else {
      json[r'codePrefix'] = null;
    }
    return json;
  }

  /// Returns a new [ChallengePatchBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ChallengePatchBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ChallengePatchBody[$key]" is missing from JSON.');
        });
        return true;
      }());

      return ChallengePatchBody(
        name: mapValueOfType<String>(json, r'name'),
        venueTag: mapValueOfType<String>(json, r'venueTag'),
        startsAt: mapDateTime(json, r'startsAt', r''),
        endsAt: mapDateTime(json, r'endsAt', r''),
        passPercent: mapValueOfType<int>(json, r'passPercent'),
        questionCount: mapValueOfType<int>(json, r'questionCount'),
        timeLimitSeconds: mapValueOfType<int>(json, r'timeLimitSeconds'),
        blockScreenshots: mapValueOfType<bool>(json, r'blockScreenshots'),
        maxLeaves: mapValueOfType<int>(json, r'maxLeaves'),
        codePrefix: mapValueOfType<String>(json, r'codePrefix'),
      );
    }
    return null;
  }

  static List<ChallengePatchBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChallengePatchBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChallengePatchBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ChallengePatchBody> mapFromJson(dynamic json) {
    final map = <String, ChallengePatchBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ChallengePatchBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ChallengePatchBody-objects as value to a dart map
  static Map<String, List<ChallengePatchBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ChallengePatchBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ChallengePatchBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

