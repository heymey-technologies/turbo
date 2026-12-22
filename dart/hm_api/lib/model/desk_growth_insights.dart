//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskGrowthInsights {
  /// Returns a new [DeskGrowthInsights] instance.
  DeskGrowthInsights({
    required this.range,
    this.days = const [],
    this.cards = const [],
    required this.generatedAt,
  });

  int range;

  List<String> days;

  List<GrowthCard> cards;

  DateTime generatedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskGrowthInsights &&
    other.range == range &&
    _deepEquality.equals(other.days, days) &&
    _deepEquality.equals(other.cards, cards) &&
    other.generatedAt == generatedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (range.hashCode) +
    (days.hashCode) +
    (cards.hashCode) +
    (generatedAt.hashCode);

  @override
  String toString() => 'DeskGrowthInsights[range=$range, days=$days, cards=$cards, generatedAt=$generatedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'range'] = this.range;
      json[r'days'] = this.days;
      json[r'cards'] = this.cards;
      json[r'generatedAt'] = this.generatedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [DeskGrowthInsights] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskGrowthInsights? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskGrowthInsights[$key]" is missing from JSON.');
        });
        assert(json[r'range'] != null, 'Required key "DeskGrowthInsights[range]" has a null value in JSON.');
        assert(json[r'days'] != null, 'Required key "DeskGrowthInsights[days]" has a null value in JSON.');
        assert(json[r'cards'] != null, 'Required key "DeskGrowthInsights[cards]" has a null value in JSON.');
        assert(json[r'generatedAt'] != null, 'Required key "DeskGrowthInsights[generatedAt]" has a null value in JSON.');
        return true;
      }());

      return DeskGrowthInsights(
        range: mapValueOfType<int>(json, r'range')!,
        days: json[r'days'] is Iterable
            ? (json[r'days'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        cards: GrowthCard.listFromJson(json[r'cards']),
        generatedAt: mapDateTime(json, r'generatedAt', r'')!,
      );
    }
    return null;
  }

  static List<DeskGrowthInsights> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskGrowthInsights>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskGrowthInsights.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskGrowthInsights> mapFromJson(dynamic json) {
    final map = <String, DeskGrowthInsights>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskGrowthInsights.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskGrowthInsights-objects as value to a dart map
  static Map<String, List<DeskGrowthInsights>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskGrowthInsights>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskGrowthInsights.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'range',
    'days',
    'cards',
    'generatedAt',
  };
}

