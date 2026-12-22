//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class RoomState {
  /// Returns a new [RoomState] instance.
  RoomState({
    required this.room,
    this.peers = const [],
    required this.serverNow,
    this.iceServers = const [],
    required this.pollMs,
  });

  Room room;

  List<RoomPeer> peers;

  DateTime serverNow;

  List<RoomIceServer> iceServers;

  int pollMs;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RoomState &&
    other.room == room &&
    _deepEquality.equals(other.peers, peers) &&
    other.serverNow == serverNow &&
    _deepEquality.equals(other.iceServers, iceServers) &&
    other.pollMs == pollMs;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (room.hashCode) +
    (peers.hashCode) +
    (serverNow.hashCode) +
    (iceServers.hashCode) +
    (pollMs.hashCode);

  @override
  String toString() => 'RoomState[room=$room, peers=$peers, serverNow=$serverNow, iceServers=$iceServers, pollMs=$pollMs]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'room'] = this.room;
      json[r'peers'] = this.peers;
      json[r'serverNow'] = this.serverNow.toUtc().toIso8601String();
      json[r'iceServers'] = this.iceServers;
      json[r'pollMs'] = this.pollMs;
    return json;
  }

  /// Returns a new [RoomState] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RoomState? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "RoomState[$key]" is missing from JSON.');
        });
        assert(json[r'room'] != null, 'Required key "RoomState[room]" has a null value in JSON.');
        assert(json[r'peers'] != null, 'Required key "RoomState[peers]" has a null value in JSON.');
        assert(json[r'serverNow'] != null, 'Required key "RoomState[serverNow]" has a null value in JSON.');
        assert(json[r'iceServers'] != null, 'Required key "RoomState[iceServers]" has a null value in JSON.');
        assert(json[r'pollMs'] != null, 'Required key "RoomState[pollMs]" has a null value in JSON.');
        return true;
      }());

      return RoomState(
        room: Room.fromJson(json[r'room'])!,
        peers: RoomPeer.listFromJson(json[r'peers']),
        serverNow: mapDateTime(json, r'serverNow', r'')!,
        iceServers: RoomIceServer.listFromJson(json[r'iceServers']),
        pollMs: mapValueOfType<int>(json, r'pollMs')!,
      );
    }
    return null;
  }

  static List<RoomState> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RoomState>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RoomState.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RoomState> mapFromJson(dynamic json) {
    final map = <String, RoomState>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RoomState.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RoomState-objects as value to a dart map
  static Map<String, List<RoomState>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RoomState>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RoomState.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'room',
    'peers',
    'serverNow',
    'iceServers',
    'pollMs',
  };
}

