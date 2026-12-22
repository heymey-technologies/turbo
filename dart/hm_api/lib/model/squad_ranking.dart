//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SquadRanking {
  /// Returns a new [SquadRanking] instance.
  SquadRanking({
    required this.examCode,
    this.items = const [],
  });

  String examCode;

  List<SquadRankingItemsInner> items;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SquadRanking &&
    other.examCode == examCode &&
    _deepEquality.equals(other.items, items);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (examCode.hashCode) +
    (items.hashCode);

  @override
  String toString() => 'SquadRanking[examCode=$examCode, items=$items]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'examCode'] = this.examCode;
      json[r'items'] = this.items;
    return json;
  }

  /// Returns a new [SquadRanking] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SquadRanking? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SquadRanking[$key]" is missing from JSON.');
        });
        assert(json[r'examCode'] != null, 'Required key "SquadRanking[examCode]" has a null value in JSON.');
        assert(json[r'items'] != null, 'Required key "SquadRanking[items]" has a null value in JSON.');
        return true;
      }());

      return SquadRanking(
        examCode: mapValueOfType<String>(json, r'examCode')!,
        items: SquadRankingItemsInner.listFromJson(json[r'items']),
      );
    }
    return null;
  }

  static List<SquadRanking> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SquadRanking>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SquadRanking.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SquadRanking> mapFromJson(dynamic json) {
    final map = <String, SquadRanking>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SquadRanking.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SquadRanking-objects as value to a dart map
  static Map<String, List<SquadRanking>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SquadRanking>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SquadRanking.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'examCode',
    'items',
  };
}

