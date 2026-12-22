//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class BulkResult {
  /// Returns a new [BulkResult] instance.
  BulkResult({
    required this.action,
    required this.dryRun,
    required this.matched,
    required this.changed,
    this.skipped = const [],
    required this.nextAfterId,
    required this.done,
  });

  String action;

  bool dryRun;

  int matched;

  int changed;

  List<BulkResultSkippedInner> skipped;

  String? nextAfterId;

  bool done;

  @override
  bool operator ==(Object other) => identical(this, other) || other is BulkResult &&
    other.action == action &&
    other.dryRun == dryRun &&
    other.matched == matched &&
    other.changed == changed &&
    _deepEquality.equals(other.skipped, skipped) &&
    other.nextAfterId == nextAfterId &&
    other.done == done;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (action.hashCode) +
    (dryRun.hashCode) +
    (matched.hashCode) +
    (changed.hashCode) +
    (skipped.hashCode) +
    (nextAfterId == null ? 0 : nextAfterId!.hashCode) +
    (done.hashCode);

  @override
  String toString() => 'BulkResult[action=$action, dryRun=$dryRun, matched=$matched, changed=$changed, skipped=$skipped, nextAfterId=$nextAfterId, done=$done]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'action'] = this.action;
      json[r'dryRun'] = this.dryRun;
      json[r'matched'] = this.matched;
      json[r'changed'] = this.changed;
      json[r'skipped'] = this.skipped;
    if (this.nextAfterId != null) {
      json[r'nextAfterId'] = this.nextAfterId;
    } else {
      json[r'nextAfterId'] = null;
    }
      json[r'done'] = this.done;
    return json;
  }

  /// Returns a new [BulkResult] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static BulkResult? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "BulkResult[$key]" is missing from JSON.');
        });
        assert(json[r'action'] != null, 'Required key "BulkResult[action]" has a null value in JSON.');
        assert(json[r'dryRun'] != null, 'Required key "BulkResult[dryRun]" has a null value in JSON.');
        assert(json[r'matched'] != null, 'Required key "BulkResult[matched]" has a null value in JSON.');
        assert(json[r'changed'] != null, 'Required key "BulkResult[changed]" has a null value in JSON.');
        assert(json[r'skipped'] != null, 'Required key "BulkResult[skipped]" has a null value in JSON.');
        assert(json[r'done'] != null, 'Required key "BulkResult[done]" has a null value in JSON.');
        return true;
      }());

      return BulkResult(
        action: mapValueOfType<String>(json, r'action')!,
        dryRun: mapValueOfType<bool>(json, r'dryRun')!,
        matched: mapValueOfType<int>(json, r'matched')!,
        changed: mapValueOfType<int>(json, r'changed')!,
        skipped: BulkResultSkippedInner.listFromJson(json[r'skipped']),
        nextAfterId: mapValueOfType<String>(json, r'nextAfterId'),
        done: mapValueOfType<bool>(json, r'done')!,
      );
    }
    return null;
  }

  static List<BulkResult> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <BulkResult>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = BulkResult.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, BulkResult> mapFromJson(dynamic json) {
    final map = <String, BulkResult>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = BulkResult.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of BulkResult-objects as value to a dart map
  static Map<String, List<BulkResult>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<BulkResult>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = BulkResult.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'action',
    'dryRun',
    'matched',
    'changed',
    'skipped',
    'nextAfterId',
    'done',
  };
}

