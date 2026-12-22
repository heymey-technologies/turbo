//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class GuardianNotice {
  /// Returns a new [GuardianNotice] instance.
  GuardianNotice({
    required this.version,
    required this.title,
    this.sections = const [],
    this.neverDoes = const [],
  });

  String version;

  String title;

  List<GuardianNoticeSectionsInner> sections;

  List<String> neverDoes;

  @override
  bool operator ==(Object other) => identical(this, other) || other is GuardianNotice &&
    other.version == version &&
    other.title == title &&
    _deepEquality.equals(other.sections, sections) &&
    _deepEquality.equals(other.neverDoes, neverDoes);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (version.hashCode) +
    (title.hashCode) +
    (sections.hashCode) +
    (neverDoes.hashCode);

  @override
  String toString() => 'GuardianNotice[version=$version, title=$title, sections=$sections, neverDoes=$neverDoes]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'version'] = this.version;
      json[r'title'] = this.title;
      json[r'sections'] = this.sections;
      json[r'neverDoes'] = this.neverDoes;
    return json;
  }

  /// Returns a new [GuardianNotice] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static GuardianNotice? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "GuardianNotice[$key]" is missing from JSON.');
        });
        assert(json[r'version'] != null, 'Required key "GuardianNotice[version]" has a null value in JSON.');
        assert(json[r'title'] != null, 'Required key "GuardianNotice[title]" has a null value in JSON.');
        assert(json[r'sections'] != null, 'Required key "GuardianNotice[sections]" has a null value in JSON.');
        assert(json[r'neverDoes'] != null, 'Required key "GuardianNotice[neverDoes]" has a null value in JSON.');
        return true;
      }());

      return GuardianNotice(
        version: mapValueOfType<String>(json, r'version')!,
        title: mapValueOfType<String>(json, r'title')!,
        sections: GuardianNoticeSectionsInner.listFromJson(json[r'sections']),
        neverDoes: json[r'neverDoes'] is Iterable
            ? (json[r'neverDoes'] as Iterable).cast<String>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<GuardianNotice> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <GuardianNotice>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = GuardianNotice.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, GuardianNotice> mapFromJson(dynamic json) {
    final map = <String, GuardianNotice>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = GuardianNotice.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of GuardianNotice-objects as value to a dart map
  static Map<String, List<GuardianNotice>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<GuardianNotice>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = GuardianNotice.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'version',
    'title',
    'sections',
    'neverDoes',
  };
}

