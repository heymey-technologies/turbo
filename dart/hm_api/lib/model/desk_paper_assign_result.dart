//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeskPaperAssignResult {
  /// Returns a new [DeskPaperAssignResult] instance.
  DeskPaperAssignResult({
    required this.assigned,
    this.skipped = const [],
    required this.queued,
  });

  int assigned;

  List<String> skipped;

  int queued;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeskPaperAssignResult &&
    other.assigned == assigned &&
    _deepEquality.equals(other.skipped, skipped) &&
    other.queued == queued;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (assigned.hashCode) +
    (skipped.hashCode) +
    (queued.hashCode);

  @override
  String toString() => 'DeskPaperAssignResult[assigned=$assigned, skipped=$skipped, queued=$queued]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'assigned'] = this.assigned;
      json[r'skipped'] = this.skipped;
      json[r'queued'] = this.queued;
    return json;
  }

  /// Returns a new [DeskPaperAssignResult] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeskPaperAssignResult? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DeskPaperAssignResult[$key]" is missing from JSON.');
        });
        assert(json[r'assigned'] != null, 'Required key "DeskPaperAssignResult[assigned]" has a null value in JSON.');
        assert(json[r'skipped'] != null, 'Required key "DeskPaperAssignResult[skipped]" has a null value in JSON.');
        assert(json[r'queued'] != null, 'Required key "DeskPaperAssignResult[queued]" has a null value in JSON.');
        return true;
      }());

      return DeskPaperAssignResult(
        assigned: mapValueOfType<int>(json, r'assigned')!,
        skipped: json[r'skipped'] is Iterable
            ? (json[r'skipped'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        queued: mapValueOfType<int>(json, r'queued')!,
      );
    }
    return null;
  }

  static List<DeskPaperAssignResult> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeskPaperAssignResult>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeskPaperAssignResult.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeskPaperAssignResult> mapFromJson(dynamic json) {
    final map = <String, DeskPaperAssignResult>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeskPaperAssignResult.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeskPaperAssignResult-objects as value to a dart map
  static Map<String, List<DeskPaperAssignResult>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeskPaperAssignResult>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeskPaperAssignResult.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'assigned',
    'skipped',
    'queued',
  };
}

