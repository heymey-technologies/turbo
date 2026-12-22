//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ModDecideBody {
  /// Returns a new [ModDecideBody] instance.
  ModDecideBody({
    required this.action,
    this.reasonShown,
    this.internalNote,
  });

  ModAction action;

  String? reasonShown;

  String? internalNote;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ModDecideBody &&
    other.action == action &&
    other.reasonShown == reasonShown &&
    other.internalNote == internalNote;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (action.hashCode) +
    (reasonShown == null ? 0 : reasonShown!.hashCode) +
    (internalNote == null ? 0 : internalNote!.hashCode);

  @override
  String toString() => 'ModDecideBody[action=$action, reasonShown=$reasonShown, internalNote=$internalNote]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'action'] = this.action;
    if (this.reasonShown != null) {
      json[r'reasonShown'] = this.reasonShown;
    } else {
      json[r'reasonShown'] = null;
    }
    if (this.internalNote != null) {
      json[r'internalNote'] = this.internalNote;
    } else {
      json[r'internalNote'] = null;
    }
    return json;
  }

  /// Returns a new [ModDecideBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ModDecideBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ModDecideBody[$key]" is missing from JSON.');
        });
        assert(json[r'action'] != null, 'Required key "ModDecideBody[action]" has a null value in JSON.');
        return true;
      }());

      return ModDecideBody(
        action: ModAction.fromJson(json[r'action'])!,
        reasonShown: mapValueOfType<String>(json, r'reasonShown'),
        internalNote: mapValueOfType<String>(json, r'internalNote'),
      );
    }
    return null;
  }

  static List<ModDecideBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ModDecideBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ModDecideBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ModDecideBody> mapFromJson(dynamic json) {
    final map = <String, ModDecideBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ModDecideBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ModDecideBody-objects as value to a dart map
  static Map<String, List<ModDecideBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ModDecideBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ModDecideBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'action',
  };
}

