//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskTicketUser {
  /// Returns a new [DeskTicketUser] instance.
  DeskTicketUser({
    required this.displayName,
    required this.maskedEmail,
    required this.joinedAt,
  });

  String displayName;

  String? maskedEmail;

  DateTime? joinedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskTicketUser &&
    other.displayName == displayName &&
    other.maskedEmail == maskedEmail &&
    other.joinedAt == joinedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (displayName.hashCode) +
    (maskedEmail == null ? 0 : maskedEmail!.hashCode) +
    (joinedAt == null ? 0 : joinedAt!.hashCode);

  @override
  String toString() => 'DeskTicketUser[displayName=$displayName, maskedEmail=$maskedEmail, joinedAt=$joinedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'displayName'] = this.displayName;
    if (this.maskedEmail != null) {
      json[r'maskedEmail'] = this.maskedEmail;
    } else {
      json[r'maskedEmail'] = null;
    }
    if (this.joinedAt != null) {
      json[r'joinedAt'] = this.joinedAt!.toUtc().toIso8601String();
    } else {
      json[r'joinedAt'] = null;
    }
    return json;
  }

  /// Returns a new [DeskTicketUser] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskTicketUser? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskTicketUser[$key]" is missing from JSON.');
        });
        assert(json[r'displayName'] != null, 'Required key "DeskTicketUser[displayName]" has a null value in JSON.');
        return true;
      }());

      return DeskTicketUser(
        displayName: mapValueOfType<String>(json, r'displayName')!,
        maskedEmail: mapValueOfType<String>(json, r'maskedEmail'),
        joinedAt: mapDateTime(json, r'joinedAt', r''),
      );
    }
    return null;
  }

  static List<DeskTicketUser> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskTicketUser>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskTicketUser.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskTicketUser> mapFromJson(dynamic json) {
    final map = <String, DeskTicketUser>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskTicketUser.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskTicketUser-objects as value to a dart map
  static Map<String, List<DeskTicketUser>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskTicketUser>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskTicketUser.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'displayName',
    'maskedEmail',
    'joinedAt',
  };
}

