//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskTrack {
  /// Returns a new [DeskTrack] instance.
  DeskTrack({
    required this.code,
    required this.name,
    required this.category,
    required this.audience,
    required this.conductingBody,
    required this.officialUrl,
    required this.notificationUrl,
    required this.status,
    required this.fullPrep,
    required this.patternMode,
    required this.patternQuestions,
    required this.patternMinutes,
    required this.negativeMarking,
    required this.verifiedAt,
    required this.sortOrder,
  });

  String code;

  String name;

  String category;

  String audience;

  String conductingBody;

  String officialUrl;

  String? notificationUrl;

  String status;

  bool fullPrep;

  String patternMode;

  int? patternQuestions;

  int? patternMinutes;

  bool negativeMarking;

  DateTime? verifiedAt;

  int sortOrder;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskTrack &&
    other.code == code &&
    other.name == name &&
    other.category == category &&
    other.audience == audience &&
    other.conductingBody == conductingBody &&
    other.officialUrl == officialUrl &&
    other.notificationUrl == notificationUrl &&
    other.status == status &&
    other.fullPrep == fullPrep &&
    other.patternMode == patternMode &&
    other.patternQuestions == patternQuestions &&
    other.patternMinutes == patternMinutes &&
    other.negativeMarking == negativeMarking &&
    other.verifiedAt == verifiedAt &&
    other.sortOrder == sortOrder;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (code.hashCode) +
    (name.hashCode) +
    (category.hashCode) +
    (audience.hashCode) +
    (conductingBody.hashCode) +
    (officialUrl.hashCode) +
    (notificationUrl == null ? 0 : notificationUrl!.hashCode) +
    (status.hashCode) +
    (fullPrep.hashCode) +
    (patternMode.hashCode) +
    (patternQuestions == null ? 0 : patternQuestions!.hashCode) +
    (patternMinutes == null ? 0 : patternMinutes!.hashCode) +
    (negativeMarking.hashCode) +
    (verifiedAt == null ? 0 : verifiedAt!.hashCode) +
    (sortOrder.hashCode);

  @override
  String toString() => 'DeskTrack[code=$code, name=$name, category=$category, audience=$audience, conductingBody=$conductingBody, officialUrl=$officialUrl, notificationUrl=$notificationUrl, status=$status, fullPrep=$fullPrep, patternMode=$patternMode, patternQuestions=$patternQuestions, patternMinutes=$patternMinutes, negativeMarking=$negativeMarking, verifiedAt=$verifiedAt, sortOrder=$sortOrder]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'code'] = this.code;
      json[r'name'] = this.name;
      json[r'category'] = this.category;
      json[r'audience'] = this.audience;
      json[r'conductingBody'] = this.conductingBody;
      json[r'officialUrl'] = this.officialUrl;
    if (this.notificationUrl != null) {
      json[r'notificationUrl'] = this.notificationUrl;
    } else {
      json[r'notificationUrl'] = null;
    }
      json[r'status'] = this.status;
      json[r'fullPrep'] = this.fullPrep;
      json[r'patternMode'] = this.patternMode;
    if (this.patternQuestions != null) {
      json[r'patternQuestions'] = this.patternQuestions;
    } else {
      json[r'patternQuestions'] = null;
    }
    if (this.patternMinutes != null) {
      json[r'patternMinutes'] = this.patternMinutes;
    } else {
      json[r'patternMinutes'] = null;
    }
      json[r'negativeMarking'] = this.negativeMarking;
    if (this.verifiedAt != null) {
      json[r'verifiedAt'] = this.verifiedAt!.toUtc().toIso8601String();
    } else {
      json[r'verifiedAt'] = null;
    }
      json[r'sortOrder'] = this.sortOrder;
    return json;
  }

  /// Returns a new [DeskTrack] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskTrack? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskTrack[$key]" is missing from JSON.');
        });
        assert(json[r'code'] != null, 'Required key "DeskTrack[code]" has a null value in JSON.');
        assert(json[r'name'] != null, 'Required key "DeskTrack[name]" has a null value in JSON.');
        assert(json[r'category'] != null, 'Required key "DeskTrack[category]" has a null value in JSON.');
        assert(json[r'audience'] != null, 'Required key "DeskTrack[audience]" has a null value in JSON.');
        assert(json[r'conductingBody'] != null, 'Required key "DeskTrack[conductingBody]" has a null value in JSON.');
        assert(json[r'officialUrl'] != null, 'Required key "DeskTrack[officialUrl]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "DeskTrack[status]" has a null value in JSON.');
        assert(json[r'fullPrep'] != null, 'Required key "DeskTrack[fullPrep]" has a null value in JSON.');
        assert(json[r'patternMode'] != null, 'Required key "DeskTrack[patternMode]" has a null value in JSON.');
        assert(json[r'negativeMarking'] != null, 'Required key "DeskTrack[negativeMarking]" has a null value in JSON.');
        assert(json[r'sortOrder'] != null, 'Required key "DeskTrack[sortOrder]" has a null value in JSON.');
        return true;
      }());

      return DeskTrack(
        code: mapValueOfType<String>(json, r'code')!,
        name: mapValueOfType<String>(json, r'name')!,
        category: mapValueOfType<String>(json, r'category')!,
        audience: mapValueOfType<String>(json, r'audience')!,
        conductingBody: mapValueOfType<String>(json, r'conductingBody')!,
        officialUrl: mapValueOfType<String>(json, r'officialUrl')!,
        notificationUrl: mapValueOfType<String>(json, r'notificationUrl'),
        status: mapValueOfType<String>(json, r'status')!,
        fullPrep: mapValueOfType<bool>(json, r'fullPrep')!,
        patternMode: mapValueOfType<String>(json, r'patternMode')!,
        patternQuestions: mapValueOfType<int>(json, r'patternQuestions'),
        patternMinutes: mapValueOfType<int>(json, r'patternMinutes'),
        negativeMarking: mapValueOfType<bool>(json, r'negativeMarking')!,
        verifiedAt: mapDateTime(json, r'verifiedAt', r''),
        sortOrder: mapValueOfType<int>(json, r'sortOrder')!,
      );
    }
    return null;
  }

  static List<DeskTrack> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskTrack>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskTrack.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskTrack> mapFromJson(dynamic json) {
    final map = <String, DeskTrack>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskTrack.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskTrack-objects as value to a dart map
  static Map<String, List<DeskTrack>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskTrack>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskTrack.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'code',
    'name',
    'category',
    'audience',
    'conductingBody',
    'officialUrl',
    'notificationUrl',
    'status',
    'fullPrep',
    'patternMode',
    'patternQuestions',
    'patternMinutes',
    'negativeMarking',
    'verifiedAt',
    'sortOrder',
  };
}

