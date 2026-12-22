//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class MySanctionsItemsInner {
  /// Returns a new [MySanctionsItemsInner] instance.
  MySanctionsItemsInner({
    required this.id,
    required this.kind,
    required this.reason,
    required this.until,
    required this.createdAt,
    required this.liftedAt,
    this.active,
    required this.appeal,
  });

  String id;

  String kind;

  String reason;

  DateTime until;

  DateTime createdAt;

  DateTime liftedAt;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? active;

  ModAppeal appeal;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MySanctionsItemsInner &&
    other.id == id &&
    other.kind == kind &&
    other.reason == reason &&
    other.until == until &&
    other.createdAt == createdAt &&
    other.liftedAt == liftedAt &&
    other.active == active &&
    other.appeal == appeal;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (kind.hashCode) +
    (reason.hashCode) +
    (until.hashCode) +
    (createdAt.hashCode) +
    (liftedAt.hashCode) +
    (active == null ? 0 : active!.hashCode) +
    (appeal.hashCode);

  @override
  String toString() => 'MySanctionsItemsInner[id=$id, kind=$kind, reason=$reason, until=$until, createdAt=$createdAt, liftedAt=$liftedAt, active=$active, appeal=$appeal]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'kind'] = this.kind;
      json[r'reason'] = this.reason;
      json[r'until'] = this.until.toUtc().toIso8601String();
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
      json[r'liftedAt'] = this.liftedAt.toUtc().toIso8601String();
    if (this.active != null) {
      json[r'active'] = this.active;
    } else {
      json[r'active'] = null;
    }
      json[r'appeal'] = this.appeal;
    return json;
  }

  /// Returns a new [MySanctionsItemsInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MySanctionsItemsInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "MySanctionsItemsInner[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "MySanctionsItemsInner[id]" has a null value in JSON.');
        assert(json[r'kind'] != null, 'Required key "MySanctionsItemsInner[kind]" has a null value in JSON.');
        assert(json[r'reason'] != null, 'Required key "MySanctionsItemsInner[reason]" has a null value in JSON.');
        assert(json[r'until'] != null, 'Required key "MySanctionsItemsInner[until]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "MySanctionsItemsInner[createdAt]" has a null value in JSON.');
        assert(json[r'liftedAt'] != null, 'Required key "MySanctionsItemsInner[liftedAt]" has a null value in JSON.');
        assert(json[r'appeal'] != null, 'Required key "MySanctionsItemsInner[appeal]" has a null value in JSON.');
        return true;
      }());

      return MySanctionsItemsInner(
        id: mapValueOfType<String>(json, r'id')!,
        kind: mapValueOfType<String>(json, r'kind')!,
        reason: mapValueOfType<String>(json, r'reason')!,
        until: mapDateTime(json, r'until', r'')!,
        createdAt: mapDateTime(json, r'createdAt', r'')!,
        liftedAt: mapDateTime(json, r'liftedAt', r'')!,
        active: mapValueOfType<bool>(json, r'active'),
        appeal: ModAppeal.fromJson(json[r'appeal'])!,
      );
    }
    return null;
  }

  static List<MySanctionsItemsInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MySanctionsItemsInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MySanctionsItemsInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MySanctionsItemsInner> mapFromJson(dynamic json) {
    final map = <String, MySanctionsItemsInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MySanctionsItemsInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MySanctionsItemsInner-objects as value to a dart map
  static Map<String, List<MySanctionsItemsInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MySanctionsItemsInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MySanctionsItemsInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'kind',
    'reason',
    'until',
    'createdAt',
    'liftedAt',
    'appeal',
  };
}

