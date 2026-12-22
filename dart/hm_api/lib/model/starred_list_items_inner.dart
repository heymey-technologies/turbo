//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class StarredListItemsInner {
  /// Returns a new [StarredListItemsInner] instance.
  StarredListItemsInner({
    required this.squadId,
    required this.squadName,
    required this.message,
  });

  String squadId;

  String squadName;

  ChatMessageView message;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StarredListItemsInner &&
    other.squadId == squadId &&
    other.squadName == squadName &&
    other.message == message;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (squadId.hashCode) +
    (squadName.hashCode) +
    (message.hashCode);

  @override
  String toString() => 'StarredListItemsInner[squadId=$squadId, squadName=$squadName, message=$message]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'squadId'] = this.squadId;
      json[r'squadName'] = this.squadName;
      json[r'message'] = this.message;
    return json;
  }

  /// Returns a new [StarredListItemsInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StarredListItemsInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "StarredListItemsInner[$key]" is missing from JSON.');
        });
        assert(json[r'squadId'] != null, 'Required key "StarredListItemsInner[squadId]" has a null value in JSON.');
        assert(json[r'squadName'] != null, 'Required key "StarredListItemsInner[squadName]" has a null value in JSON.');
        assert(json[r'message'] != null, 'Required key "StarredListItemsInner[message]" has a null value in JSON.');
        return true;
      }());

      return StarredListItemsInner(
        squadId: mapValueOfType<String>(json, r'squadId')!,
        squadName: mapValueOfType<String>(json, r'squadName')!,
        message: ChatMessageView.fromJson(json[r'message'])!,
      );
    }
    return null;
  }

  static List<StarredListItemsInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StarredListItemsInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StarredListItemsInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StarredListItemsInner> mapFromJson(dynamic json) {
    final map = <String, StarredListItemsInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StarredListItemsInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StarredListItemsInner-objects as value to a dart map
  static Map<String, List<StarredListItemsInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StarredListItemsInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StarredListItemsInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'squadId',
    'squadName',
    'message',
  };
}

