//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ContentPublishBody {
  /// Returns a new [ContentPublishBody] instance.
  ContentPublishBody({
    required this.kind,
    required this.examCode,
    this.limit = 200,
    this.dryRun = false,
    this.confirmReviewed = false,
  });

  ContentBulkKind kind;

  String examCode;

  /// Minimum value: 1
  /// Maximum value: 500
  int limit;

  bool dryRun;

  bool confirmReviewed;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ContentPublishBody &&
    other.kind == kind &&
    other.examCode == examCode &&
    other.limit == limit &&
    other.dryRun == dryRun &&
    other.confirmReviewed == confirmReviewed;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (kind.hashCode) +
    (examCode.hashCode) +
    (limit.hashCode) +
    (dryRun.hashCode) +
    (confirmReviewed.hashCode);

  @override
  String toString() => 'ContentPublishBody[kind=$kind, examCode=$examCode, limit=$limit, dryRun=$dryRun, confirmReviewed=$confirmReviewed]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'kind'] = this.kind;
      json[r'examCode'] = this.examCode;
      json[r'limit'] = this.limit;
      json[r'dryRun'] = this.dryRun;
      json[r'confirmReviewed'] = this.confirmReviewed;
    return json;
  }

  /// Returns a new [ContentPublishBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ContentPublishBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ContentPublishBody[$key]" is missing from JSON.');
        });
        assert(json[r'kind'] != null, 'Required key "ContentPublishBody[kind]" has a null value in JSON.');
        assert(json[r'examCode'] != null, 'Required key "ContentPublishBody[examCode]" has a null value in JSON.');
        return true;
      }());

      return ContentPublishBody(
        kind: ContentBulkKind.fromJson(json[r'kind'])!,
        examCode: mapValueOfType<String>(json, r'examCode')!,
        limit: mapValueOfType<int>(json, r'limit') ?? 200,
        dryRun: mapValueOfType<bool>(json, r'dryRun') ?? false,
        confirmReviewed: mapValueOfType<bool>(json, r'confirmReviewed') ?? false,
      );
    }
    return null;
  }

  static List<ContentPublishBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ContentPublishBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ContentPublishBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ContentPublishBody> mapFromJson(dynamic json) {
    final map = <String, ContentPublishBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ContentPublishBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ContentPublishBody-objects as value to a dart map
  static Map<String, List<ContentPublishBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ContentPublishBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ContentPublishBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'kind',
    'examCode',
  };
}

