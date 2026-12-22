//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskReplyBody {
  /// Returns a new [DeskReplyBody] instance.
  DeskReplyBody({
    required this.body,
    this.note = false,
    this.solve = false,
    this.savedReplyId,
  });

  String body;

  bool note;

  bool solve;

  String? savedReplyId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskReplyBody &&
    other.body == body &&
    other.note == note &&
    other.solve == solve &&
    other.savedReplyId == savedReplyId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (body.hashCode) +
    (note.hashCode) +
    (solve.hashCode) +
    (savedReplyId == null ? 0 : savedReplyId!.hashCode);

  @override
  String toString() => 'DeskReplyBody[body=$body, note=$note, solve=$solve, savedReplyId=$savedReplyId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'body'] = this.body;
      json[r'note'] = this.note;
      json[r'solve'] = this.solve;
    if (this.savedReplyId != null) {
      json[r'savedReplyId'] = this.savedReplyId;
    } else {
      json[r'savedReplyId'] = null;
    }
    return json;
  }

  /// Returns a new [DeskReplyBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskReplyBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskReplyBody[$key]" is missing from JSON.');
        });
        assert(json[r'body'] != null, 'Required key "DeskReplyBody[body]" has a null value in JSON.');
        return true;
      }());

      return DeskReplyBody(
        body: mapValueOfType<String>(json, r'body')!,
        note: mapValueOfType<bool>(json, r'note') ?? false,
        solve: mapValueOfType<bool>(json, r'solve') ?? false,
        savedReplyId: mapValueOfType<String>(json, r'savedReplyId'),
      );
    }
    return null;
  }

  static List<DeskReplyBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskReplyBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskReplyBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskReplyBody> mapFromJson(dynamic json) {
    final map = <String, DeskReplyBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskReplyBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskReplyBody-objects as value to a dart map
  static Map<String, List<DeskReplyBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskReplyBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskReplyBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'body',
  };
}

