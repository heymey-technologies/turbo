//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskUserDetail {
  /// Returns a new [DeskUserDetail] instance.
  DeskUserDetail({
    required this.profile,
    this.tracks = const [],
    required this.activity,
    this.squads = const [],
    required this.tickets,
  });

  DeskUserDetailProfile profile;

  List<DeskUserDetailTracksInner> tracks;

  DeskUserDetailActivity? activity;

  List<DeskUserDetailSquadsInner> squads;

  DeskUserDetailTickets tickets;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskUserDetail &&
    other.profile == profile &&
    _deepEquality.equals(other.tracks, tracks) &&
    other.activity == activity &&
    _deepEquality.equals(other.squads, squads) &&
    other.tickets == tickets;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (profile.hashCode) +
    (tracks.hashCode) +
    (activity.hashCode) +
    (squads.hashCode) +
    (tickets.hashCode);

  @override
  String toString() => 'DeskUserDetail[profile=$profile, tracks=$tracks, activity=$activity, squads=$squads, tickets=$tickets]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'profile'] = this.profile;
      json[r'tracks'] = this.tracks;
      json[r'activity'] = this.activity;
      json[r'squads'] = this.squads;
      json[r'tickets'] = this.tickets;
    return json;
  }

  /// Returns a new [DeskUserDetail] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskUserDetail? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskUserDetail[$key]" is missing from JSON.');
        });
        assert(json[r'profile'] != null, 'Required key "DeskUserDetail[profile]" has a null value in JSON.');
        assert(json[r'tracks'] != null, 'Required key "DeskUserDetail[tracks]" has a null value in JSON.');
        assert(json[r'squads'] != null, 'Required key "DeskUserDetail[squads]" has a null value in JSON.');
        assert(json[r'tickets'] != null, 'Required key "DeskUserDetail[tickets]" has a null value in JSON.');
        return true;
      }());

      return DeskUserDetail(
        profile: DeskUserDetailProfile.fromJson(json[r'profile'])!,
        tracks: DeskUserDetailTracksInner.listFromJson(json[r'tracks']),
        activity: DeskUserDetailActivity.fromJson(json[r'activity']),
        squads: DeskUserDetailSquadsInner.listFromJson(json[r'squads']),
        tickets: DeskUserDetailTickets.fromJson(json[r'tickets'])!,
      );
    }
    return null;
  }

  static List<DeskUserDetail> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskUserDetail>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskUserDetail.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskUserDetail> mapFromJson(dynamic json) {
    final map = <String, DeskUserDetail>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskUserDetail.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskUserDetail-objects as value to a dart map
  static Map<String, List<DeskUserDetail>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskUserDetail>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskUserDetail.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'profile',
    'tracks',
    'activity',
    'squads',
    'tickets',
  };
}

