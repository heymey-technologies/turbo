//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ReviewDecisionBody {
  /// Returns a new [ReviewDecisionBody] instance.
  ReviewDecisionBody({
    required this.kind,
    required this.id,
    required this.decision,
    this.note,
  });

  ReviewKind kind;

  String id;

  ReviewDecision decision;

  String? note;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ReviewDecisionBody &&
    other.kind == kind &&
    other.id == id &&
    other.decision == decision &&
    other.note == note;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (kind.hashCode) +
    (id.hashCode) +
    (decision.hashCode) +
    (note == null ? 0 : note!.hashCode);

  @override
  String toString() => 'ReviewDecisionBody[kind=$kind, id=$id, decision=$decision, note=$note]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'kind'] = this.kind;
      json[r'id'] = this.id;
      json[r'decision'] = this.decision;
    if (this.note != null) {
      json[r'note'] = this.note;
    } else {
      json[r'note'] = null;
    }
    return json;
  }

  /// Returns a new [ReviewDecisionBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ReviewDecisionBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ReviewDecisionBody[$key]" is missing from JSON.');
        });
        assert(json[r'kind'] != null, 'Required key "ReviewDecisionBody[kind]" has a null value in JSON.');
        assert(json[r'id'] != null, 'Required key "ReviewDecisionBody[id]" has a null value in JSON.');
        assert(json[r'decision'] != null, 'Required key "ReviewDecisionBody[decision]" has a null value in JSON.');
        return true;
      }());

      return ReviewDecisionBody(
        kind: ReviewKind.fromJson(json[r'kind'])!,
        id: mapValueOfType<String>(json, r'id')!,
        decision: ReviewDecision.fromJson(json[r'decision'])!,
        note: mapValueOfType<String>(json, r'note'),
      );
    }
    return null;
  }

  static List<ReviewDecisionBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReviewDecisionBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReviewDecisionBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReviewDecisionBody> mapFromJson(dynamic json) {
    final map = <String, ReviewDecisionBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ReviewDecisionBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReviewDecisionBody-objects as value to a dart map
  static Map<String, List<ReviewDecisionBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ReviewDecisionBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReviewDecisionBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'kind',
    'id',
    'decision',
  };
}

