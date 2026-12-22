//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ModCaseDetail {
  /// Returns a new [ModCaseDetail] instance.
  ModCaseDetail({
    required this.case_,
    required this.authorName,
    this.reports = const [],
    this.previous = const [],
    this.guidelines = const [],
  });

  ModCase case_;

  String authorName;

  List<ModCaseDetailReportsInner> reports;

  List<ModCase> previous;

  List<String> guidelines;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ModCaseDetail &&
    other.case_ == case_ &&
    other.authorName == authorName &&
    _deepEquality.equals(other.reports, reports) &&
    _deepEquality.equals(other.previous, previous) &&
    _deepEquality.equals(other.guidelines, guidelines);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (case_.hashCode) +
    (authorName.hashCode) +
    (reports.hashCode) +
    (previous.hashCode) +
    (guidelines.hashCode);

  @override
  String toString() => 'ModCaseDetail[case_=$case_, authorName=$authorName, reports=$reports, previous=$previous, guidelines=$guidelines]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'case'] = this.case_;
      json[r'authorName'] = this.authorName;
      json[r'reports'] = this.reports;
      json[r'previous'] = this.previous;
      json[r'guidelines'] = this.guidelines;
    return json;
  }

  /// Returns a new [ModCaseDetail] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ModCaseDetail? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ModCaseDetail[$key]" is missing from JSON.');
        });
        assert(json[r'case'] != null, 'Required key "ModCaseDetail[case]" has a null value in JSON.');
        assert(json[r'authorName'] != null, 'Required key "ModCaseDetail[authorName]" has a null value in JSON.');
        assert(json[r'reports'] != null, 'Required key "ModCaseDetail[reports]" has a null value in JSON.');
        assert(json[r'previous'] != null, 'Required key "ModCaseDetail[previous]" has a null value in JSON.');
        assert(json[r'guidelines'] != null, 'Required key "ModCaseDetail[guidelines]" has a null value in JSON.');
        return true;
      }());

      return ModCaseDetail(
        case_: ModCase.fromJson(json[r'case'])!,
        authorName: mapValueOfType<String>(json, r'authorName')!,
        reports: ModCaseDetailReportsInner.listFromJson(json[r'reports']),
        previous: ModCase.listFromJson(json[r'previous']),
        guidelines: json[r'guidelines'] is Iterable
            ? (json[r'guidelines'] as Iterable).cast<String>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<ModCaseDetail> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ModCaseDetail>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ModCaseDetail.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ModCaseDetail> mapFromJson(dynamic json) {
    final map = <String, ModCaseDetail>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ModCaseDetail.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ModCaseDetail-objects as value to a dart map
  static Map<String, List<ModCaseDetail>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ModCaseDetail>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ModCaseDetail.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'case',
    'authorName',
    'reports',
    'previous',
    'guidelines',
  };
}

