//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class InstituteNotice {
  /// Returns a new [InstituteNotice] instance.
  InstituteNotice({
    required this.version,
    this.shared = const [],
    this.notShared = const [],
    required this.summary,
  });

  String version;

  List<InstituteSharedItem> shared;

  List<String> notShared;

  String summary;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InstituteNotice &&
    other.version == version &&
    _deepEquality.equals(other.shared, shared) &&
    _deepEquality.equals(other.notShared, notShared) &&
    other.summary == summary;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (version.hashCode) +
    (shared.hashCode) +
    (notShared.hashCode) +
    (summary.hashCode);

  @override
  String toString() => 'InstituteNotice[version=$version, shared=$shared, notShared=$notShared, summary=$summary]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'version'] = this.version;
      json[r'shared'] = this.shared;
      json[r'notShared'] = this.notShared;
      json[r'summary'] = this.summary;
    return json;
  }

  /// Returns a new [InstituteNotice] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InstituteNotice? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "InstituteNotice[$key]" is missing from JSON.');
        });
        assert(json[r'version'] != null, 'Required key "InstituteNotice[version]" has a null value in JSON.');
        assert(json[r'shared'] != null, 'Required key "InstituteNotice[shared]" has a null value in JSON.');
        assert(json[r'notShared'] != null, 'Required key "InstituteNotice[notShared]" has a null value in JSON.');
        assert(json[r'summary'] != null, 'Required key "InstituteNotice[summary]" has a null value in JSON.');
        return true;
      }());

      return InstituteNotice(
        version: mapValueOfType<String>(json, r'version')!,
        shared: InstituteSharedItem.listFromJson(json[r'shared']),
        notShared: json[r'notShared'] is Iterable
            ? (json[r'notShared'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        summary: mapValueOfType<String>(json, r'summary')!,
      );
    }
    return null;
  }

  static List<InstituteNotice> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InstituteNotice>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InstituteNotice.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InstituteNotice> mapFromJson(dynamic json) {
    final map = <String, InstituteNotice>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InstituteNotice.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InstituteNotice-objects as value to a dart map
  static Map<String, List<InstituteNotice>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InstituteNotice>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InstituteNotice.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'version',
    'shared',
    'notShared',
    'summary',
  };
}

