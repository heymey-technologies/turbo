//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class TrophyItem {
  /// Returns a new [TrophyItem] instance.
  TrophyItem({
    required this.code,
    required this.title,
    required this.description,
    required this.hint,
    required this.tier,
    required this.rewardPoints,
    required this.progress,
    required this.unlockedAt,
    required this.celebrated,
  });

  String code;

  String title;

  String description;

  String hint;

  TrophyTier tier;

  /// Minimum value: 0
  int rewardPoints;

  TrophyItemProgress? progress;

  DateTime? unlockedAt;

  bool celebrated;

  @override
  bool operator ==(Object other) => identical(this, other) || other is TrophyItem &&
    other.code == code &&
    other.title == title &&
    other.description == description &&
    other.hint == hint &&
    other.tier == tier &&
    other.rewardPoints == rewardPoints &&
    other.progress == progress &&
    other.unlockedAt == unlockedAt &&
    other.celebrated == celebrated;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (code.hashCode) +
    (title.hashCode) +
    (description.hashCode) +
    (hint.hashCode) +
    (tier.hashCode) +
    (rewardPoints.hashCode) +
    (progress.hashCode) +
    (unlockedAt == null ? 0 : unlockedAt!.hashCode) +
    (celebrated.hashCode);

  @override
  String toString() => 'TrophyItem[code=$code, title=$title, description=$description, hint=$hint, tier=$tier, rewardPoints=$rewardPoints, progress=$progress, unlockedAt=$unlockedAt, celebrated=$celebrated]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'code'] = this.code;
      json[r'title'] = this.title;
      json[r'description'] = this.description;
      json[r'hint'] = this.hint;
      json[r'tier'] = this.tier;
      json[r'rewardPoints'] = this.rewardPoints;
      json[r'progress'] = this.progress;
    if (this.unlockedAt != null) {
      json[r'unlockedAt'] = this.unlockedAt!.toUtc().toIso8601String();
    } else {
      json[r'unlockedAt'] = null;
    }
      json[r'celebrated'] = this.celebrated;
    return json;
  }

  /// Returns a new [TrophyItem] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static TrophyItem? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "TrophyItem[$key]" is missing from JSON.');
        });
        assert(json[r'code'] != null, 'Required key "TrophyItem[code]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "TrophyItem[title]" has a null value in JSON.');
        assert(json[r'description'] != null, 'Required key "TrophyItem[description]" has a null value in JSON.');
        assert(json[r'hint'] != null, 'Required key "TrophyItem[hint]" has a null value in JSON.');
        assert(json[r'tier'] != null, 'Required key "TrophyItem[tier]" has a null value in JSON.');
        assert(json[r'rewardPoints'] != null, 'Required key "TrophyItem[rewardPoints]" has a null value in JSON.');
        assert(json[r'celebrated'] != null, 'Required key "TrophyItem[celebrated]" has a null value in JSON.');
        return true;
      }());

      return TrophyItem(
        code: mapValueOfType<String>(json, r'code')!,
        title: mapValueOfType<String>(json, r'title')!,
        description: mapValueOfType<String>(json, r'description')!,
        hint: mapValueOfType<String>(json, r'hint')!,
        tier: TrophyTier.fromJson(json[r'tier'])!,
        rewardPoints: mapValueOfType<int>(json, r'rewardPoints')!,
        progress: TrophyItemProgress.fromJson(json[r'progress']),
        unlockedAt: mapDateTime(json, r'unlockedAt', r''),
        celebrated: mapValueOfType<bool>(json, r'celebrated')!,
      );
    }
    return null;
  }

  static List<TrophyItem> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <TrophyItem>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = TrophyItem.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, TrophyItem> mapFromJson(dynamic json) {
    final map = <String, TrophyItem>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = TrophyItem.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of TrophyItem-objects as value to a dart map
  static Map<String, List<TrophyItem>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<TrophyItem>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = TrophyItem.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'code',
    'title',
    'description',
    'hint',
    'tier',
    'rewardPoints',
    'progress',
    'unlockedAt',
    'celebrated',
  };
}

