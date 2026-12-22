//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskPaperListFacets {
  /// Returns a new [DeskPaperListFacets] instance.
  DeskPaperListFacets({
    this.examCodes = const [],
    this.years = const [],
  });

  List<DeskPaperListFacetsExamCodesInner> examCodes;

  List<int> years;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskPaperListFacets &&
    _deepEquality.equals(other.examCodes, examCodes) &&
    _deepEquality.equals(other.years, years);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (examCodes.hashCode) +
    (years.hashCode);

  @override
  String toString() => 'DeskPaperListFacets[examCodes=$examCodes, years=$years]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'examCodes'] = this.examCodes;
      json[r'years'] = this.years;
    return json;
  }

  /// Returns a new [DeskPaperListFacets] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskPaperListFacets? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskPaperListFacets[$key]" is missing from JSON.');
        });
        assert(json[r'examCodes'] != null, 'Required key "DeskPaperListFacets[examCodes]" has a null value in JSON.');
        assert(json[r'years'] != null, 'Required key "DeskPaperListFacets[years]" has a null value in JSON.');
        return true;
      }());

      return DeskPaperListFacets(
        examCodes: DeskPaperListFacetsExamCodesInner.listFromJson(json[r'examCodes']),
        years: json[r'years'] is Iterable
            ? (json[r'years'] as Iterable).cast<int>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<DeskPaperListFacets> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperListFacets>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperListFacets.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskPaperListFacets> mapFromJson(dynamic json) {
    final map = <String, DeskPaperListFacets>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskPaperListFacets.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskPaperListFacets-objects as value to a dart map
  static Map<String, List<DeskPaperListFacets>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskPaperListFacets>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskPaperListFacets.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'examCodes',
    'years',
  };
}

