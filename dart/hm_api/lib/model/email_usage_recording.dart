//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class EmailUsageRecording {
  /// Returns a new [EmailUsageRecording] instance.
  EmailUsageRecording({
    required this.tableReady,
    required this.hasData,
  });

  bool tableReady;

  bool hasData;

  @override
  bool operator ==(Object other) => identical(this, other) || other is EmailUsageRecording &&
    other.tableReady == tableReady &&
    other.hasData == hasData;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (tableReady.hashCode) +
    (hasData.hashCode);

  @override
  String toString() => 'EmailUsageRecording[tableReady=$tableReady, hasData=$hasData]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'tableReady'] = this.tableReady;
      json[r'hasData'] = this.hasData;
    return json;
  }

  /// Returns a new [EmailUsageRecording] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static EmailUsageRecording? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "EmailUsageRecording[$key]" is missing from JSON.');
        });
        assert(json[r'tableReady'] != null, 'Required key "EmailUsageRecording[tableReady]" has a null value in JSON.');
        assert(json[r'hasData'] != null, 'Required key "EmailUsageRecording[hasData]" has a null value in JSON.');
        return true;
      }());

      return EmailUsageRecording(
        tableReady: mapValueOfType<bool>(json, r'tableReady')!,
        hasData: mapValueOfType<bool>(json, r'hasData')!,
      );
    }
    return null;
  }

  static List<EmailUsageRecording> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <EmailUsageRecording>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = EmailUsageRecording.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, EmailUsageRecording> mapFromJson(dynamic json) {
    final map = <String, EmailUsageRecording>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = EmailUsageRecording.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of EmailUsageRecording-objects as value to a dart map
  static Map<String, List<EmailUsageRecording>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<EmailUsageRecording>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = EmailUsageRecording.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'tableReady',
    'hasData',
  };
}

