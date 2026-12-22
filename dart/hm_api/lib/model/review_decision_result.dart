//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ReviewDecisionResult {
  /// Returns a new [ReviewDecisionResult] instance.
  ReviewDecisionResult({
    required this.id,
    required this.kind,
    required this.status,
  });

  String id;

  ReviewKind kind;

  String status;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ReviewDecisionResult &&
    other.id == id &&
    other.kind == kind &&
    other.status == status;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (kind.hashCode) +
    (status.hashCode);

  @override
  String toString() => 'ReviewDecisionResult[id=$id, kind=$kind, status=$status]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'kind'] = this.kind;
      json[r'status'] = this.status;
    return json;
  }

  /// Returns a new [ReviewDecisionResult] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ReviewDecisionResult? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ReviewDecisionResult[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "ReviewDecisionResult[id]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "ReviewDecisionResult[kind]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "ReviewDecisionResult[status]" has a null value in JSON.');
        return true;
      }());

      return ReviewDecisionResult(
        id: mapValueOfType<String>(json, r'id')!,
        kind: ReviewKind.fromJson(json[r'kind'])!,
        status: mapValueOfType<String>(json, r'status')!,
      );
    }
    return null;
  }

  static List<ReviewDecisionResult> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReviewDecisionResult>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReviewDecisionResult.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReviewDecisionResult> mapFromJson(dynamic json) {
    final map = <String, ReviewDecisionResult>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ReviewDecisionResult.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReviewDecisionResult-objects as value to a dart map
  static Map<String, List<ReviewDecisionResult>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ReviewDecisionResult>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReviewDecisionResult.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'kind',
    'status',
  };
}

