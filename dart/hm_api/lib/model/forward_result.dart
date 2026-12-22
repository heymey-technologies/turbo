//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ForwardResult {
  /// Returns a new [ForwardResult] instance.
  ForwardResult({
    required this.sent,
    required this.skipped,
  });

  int sent;

  int skipped;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ForwardResult &&
    other.sent == sent &&
    other.skipped == skipped;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (sent.hashCode) +
    (skipped.hashCode);

  @override
  String toString() => 'ForwardResult[sent=$sent, skipped=$skipped]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'sent'] = this.sent;
      json[r'skipped'] = this.skipped;
    return json;
  }

  /// Returns a new [ForwardResult] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ForwardResult? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ForwardResult[$key]" is missing from JSON.');
        });
        assert(json[r'sent'] != null, 'Required key "ForwardResult[sent]" has a null value in JSON.');
        assert(json[r'skipped'] != null, 'Required key "ForwardResult[skipped]" has a null value in JSON.');
        return true;
      }());

      return ForwardResult(
        sent: mapValueOfType<int>(json, r'sent')!,
        skipped: mapValueOfType<int>(json, r'skipped')!,
      );
    }
    return null;
  }

  static List<ForwardResult> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ForwardResult>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ForwardResult.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ForwardResult> mapFromJson(dynamic json) {
    final map = <String, ForwardResult>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ForwardResult.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ForwardResult-objects as value to a dart map
  static Map<String, List<ForwardResult>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ForwardResult>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ForwardResult.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'sent',
    'skipped',
  };
}

