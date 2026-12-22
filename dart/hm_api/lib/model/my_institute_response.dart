//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class MyInstituteResponse {
  /// Returns a new [MyInstituteResponse] instance.
  MyInstituteResponse({
    required this.institute,
  });

  MyInstitute institute;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MyInstituteResponse &&
    other.institute == institute;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (institute.hashCode);

  @override
  String toString() => 'MyInstituteResponse[institute=$institute]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'institute'] = this.institute;
    return json;
  }

  /// Returns a new [MyInstituteResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MyInstituteResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "MyInstituteResponse[$key]" is missing from JSON.');
        });
        assert(json[r'institute'] != null, 'Required key "MyInstituteResponse[institute]" has a null value in JSON.');
        return true;
      }());

      return MyInstituteResponse(
        institute: MyInstitute.fromJson(json[r'institute'])!,
      );
    }
    return null;
  }

  static List<MyInstituteResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MyInstituteResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MyInstituteResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MyInstituteResponse> mapFromJson(dynamic json) {
    final map = <String, MyInstituteResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MyInstituteResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MyInstituteResponse-objects as value to a dart map
  static Map<String, List<MyInstituteResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MyInstituteResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MyInstituteResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'institute',
  };
}

