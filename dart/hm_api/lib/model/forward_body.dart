//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ForwardBody {
  /// Returns a new [ForwardBody] instance.
  ForwardBody({
    this.messageIds = const [],
    this.targets = const [],
  });

  List<String> messageIds;

  List<ChatTarget> targets;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ForwardBody &&
    _deepEquality.equals(other.messageIds, messageIds) &&
    _deepEquality.equals(other.targets, targets);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (messageIds.hashCode) +
    (targets.hashCode);

  @override
  String toString() => 'ForwardBody[messageIds=$messageIds, targets=$targets]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'messageIds'] = this.messageIds;
      json[r'targets'] = this.targets;
    return json;
  }

  /// Returns a new [ForwardBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ForwardBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ForwardBody[$key]" is missing from JSON.');
        });
        assert(json[r'messageIds'] != null, 'Required key "ForwardBody[messageIds]" has a null value in JSON.');
        assert(json[r'targets'] != null, 'Required key "ForwardBody[targets]" has a null value in JSON.');
        return true;
      }());

      return ForwardBody(
        messageIds: json[r'messageIds'] is Iterable
            ? (json[r'messageIds'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        targets: ChatTarget.listFromJson(json[r'targets']),
      );
    }
    return null;
  }

  static List<ForwardBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ForwardBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ForwardBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ForwardBody> mapFromJson(dynamic json) {
    final map = <String, ForwardBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ForwardBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ForwardBody-objects as value to a dart map
  static Map<String, List<ForwardBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ForwardBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ForwardBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'messageIds',
    'targets',
  };
}

