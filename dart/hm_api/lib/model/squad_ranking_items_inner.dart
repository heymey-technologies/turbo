//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SquadRankingItemsInner {
  /// Returns a new [SquadRankingItemsInner] instance.
  SquadRankingItemsInner({
    required this.squadId,
    required this.name,
    required this.district,
    required this.weekFocusMinutes,
    required this.members,
    required this.mine,
  });

  String squadId;

  String name;

  String? district;

  int weekFocusMinutes;

  int members;

  bool mine;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SquadRankingItemsInner &&
    other.squadId == squadId &&
    other.name == name &&
    other.district == district &&
    other.weekFocusMinutes == weekFocusMinutes &&
    other.members == members &&
    other.mine == mine;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (squadId.hashCode) +
    (name.hashCode) +
    (district == null ? 0 : district!.hashCode) +
    (weekFocusMinutes.hashCode) +
    (members.hashCode) +
    (mine.hashCode);

  @override
  String toString() => 'SquadRankingItemsInner[squadId=$squadId, name=$name, district=$district, weekFocusMinutes=$weekFocusMinutes, members=$members, mine=$mine]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'squadId'] = this.squadId;
      json[r'name'] = this.name;
    if (this.district != null) {
      json[r'district'] = this.district;
    } else {
      json[r'district'] = null;
    }
      json[r'weekFocusMinutes'] = this.weekFocusMinutes;
      json[r'members'] = this.members;
      json[r'mine'] = this.mine;
    return json;
  }

  /// Returns a new [SquadRankingItemsInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SquadRankingItemsInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SquadRankingItemsInner[$key]" is missing from JSON.');
        });
        assert(json[r'squadId'] != null, 'Required key "SquadRankingItemsInner[squadId]" has a null value in JSON.');
        assert(json[r'name'] != null, 'Required key "SquadRankingItemsInner[name]" has a null value in JSON.');
        assert(json[r'weekFocusMinutes'] != null, 'Required key "SquadRankingItemsInner[weekFocusMinutes]" has a null value in JSON.');
        assert(json[r'members'] != null, 'Required key "SquadRankingItemsInner[members]" has a null value in JSON.');
        assert(json[r'mine'] != null, 'Required key "SquadRankingItemsInner[mine]" has a null value in JSON.');
        return true;
      }());

      return SquadRankingItemsInner(
        squadId: mapValueOfType<String>(json, r'squadId')!,
        name: mapValueOfType<String>(json, r'name')!,
        district: mapValueOfType<String>(json, r'district'),
        weekFocusMinutes: mapValueOfType<int>(json, r'weekFocusMinutes')!,
        members: mapValueOfType<int>(json, r'members')!,
        mine: mapValueOfType<bool>(json, r'mine')!,
      );
    }
    return null;
  }

  static List<SquadRankingItemsInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SquadRankingItemsInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SquadRankingItemsInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SquadRankingItemsInner> mapFromJson(dynamic json) {
    final map = <String, SquadRankingItemsInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SquadRankingItemsInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SquadRankingItemsInner-objects as value to a dart map
  static Map<String, List<SquadRankingItemsInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SquadRankingItemsInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SquadRankingItemsInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'squadId',
    'name',
    'district',
    'weekFocusMinutes',
    'members',
    'mine',
  };
}

