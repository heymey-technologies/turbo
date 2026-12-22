//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PapersRekeyResult {
  /// Returns a new [PapersRekeyResult] instance.
  PapersRekeyResult({
    this.queued = const {},
    required this.message,
  });

  Map<String, int> queued;

  String message;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PapersRekeyResult &&
    _deepEquality.equals(other.queued, queued) &&
    other.message == message;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (queued.hashCode) +
    (message.hashCode);

  @override
  String toString() => 'PapersRekeyResult[queued=$queued, message=$message]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'queued'] = this.queued;
      json[r'message'] = this.message;
    return json;
  }

  /// Returns a new [PapersRekeyResult] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PapersRekeyResult? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PapersRekeyResult[$key]" is missing from JSON.');
        });
        assert(json[r'queued'] != null, 'Required key "PapersRekeyResult[queued]" has a null value in JSON.');
        assert(json[r'message'] != null, 'Required key "PapersRekeyResult[message]" has a null value in JSON.');
        return true;
      }());

      return PapersRekeyResult(
        queued: mapCastOfType<String, int>(json, r'queued')!,
        message: mapValueOfType<String>(json, r'message')!,
      );
    }
    return null;
  }

  static List<PapersRekeyResult> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PapersRekeyResult>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PapersRekeyResult.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PapersRekeyResult> mapFromJson(dynamic json) {
    final map = <String, PapersRekeyResult>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PapersRekeyResult.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PapersRekeyResult-objects as value to a dart map
  static Map<String, List<PapersRekeyResult>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PapersRekeyResult>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PapersRekeyResult.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'queued',
    'message',
  };
}

