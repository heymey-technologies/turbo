//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ModCase {
  /// Returns a new [ModCase] instance.
  ModCase({
    required this.id,
    required this.targetKind,
    required this.snapshot,
    this.context,
    required this.squadName,
    required this.status,
    required this.autoFlagged,
    required this.reporterCount,
    this.reasons = const [],
    required this.action,
    required this.reasonShown,
    required this.internalNote,
    required this.decidedAt,
    required this.createdAt,
    required this.targetUserId,
  });

  String id;

  String targetKind;

  String snapshot;

  Object? context;

  String? squadName;

  String status;

  bool autoFlagged;

  int reporterCount;

  List<String> reasons;

  String? action;

  String? reasonShown;

  String? internalNote;

  DateTime? decidedAt;

  DateTime createdAt;

  String? targetUserId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ModCase &&
    other.id == id &&
    other.targetKind == targetKind &&
    other.snapshot == snapshot &&
    other.context == context &&
    other.squadName == squadName &&
    other.status == status &&
    other.autoFlagged == autoFlagged &&
    other.reporterCount == reporterCount &&
    _deepEquality.equals(other.reasons, reasons) &&
    other.action == action &&
    other.reasonShown == reasonShown &&
    other.internalNote == internalNote &&
    other.decidedAt == decidedAt &&
    other.createdAt == createdAt &&
    other.targetUserId == targetUserId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (targetKind.hashCode) +
    (snapshot.hashCode) +
    (context == null ? 0 : context!.hashCode) +
    (squadName == null ? 0 : squadName!.hashCode) +
    (status.hashCode) +
    (autoFlagged.hashCode) +
    (reporterCount.hashCode) +
    (reasons.hashCode) +
    (action == null ? 0 : action!.hashCode) +
    (reasonShown == null ? 0 : reasonShown!.hashCode) +
    (internalNote == null ? 0 : internalNote!.hashCode) +
    (decidedAt == null ? 0 : decidedAt!.hashCode) +
    (createdAt.hashCode) +
    (targetUserId == null ? 0 : targetUserId!.hashCode);

  @override
  String toString() => 'ModCase[id=$id, targetKind=$targetKind, snapshot=$snapshot, context=$context, squadName=$squadName, status=$status, autoFlagged=$autoFlagged, reporterCount=$reporterCount, reasons=$reasons, action=$action, reasonShown=$reasonShown, internalNote=$internalNote, decidedAt=$decidedAt, createdAt=$createdAt, targetUserId=$targetUserId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'targetKind'] = this.targetKind;
      json[r'snapshot'] = this.snapshot;
    if (this.context != null) {
      json[r'context'] = this.context;
    } else {
      json[r'context'] = null;
    }
    if (this.squadName != null) {
      json[r'squadName'] = this.squadName;
    } else {
      json[r'squadName'] = null;
    }
      json[r'status'] = this.status;
      json[r'autoFlagged'] = this.autoFlagged;
      json[r'reporterCount'] = this.reporterCount;
      json[r'reasons'] = this.reasons;
    if (this.action != null) {
      json[r'action'] = this.action;
    } else {
      json[r'action'] = null;
    }
    if (this.reasonShown != null) {
      json[r'reasonShown'] = this.reasonShown;
    } else {
      json[r'reasonShown'] = null;
    }
    if (this.internalNote != null) {
      json[r'internalNote'] = this.internalNote;
    } else {
      json[r'internalNote'] = null;
    }
    if (this.decidedAt != null) {
      json[r'decidedAt'] = this.decidedAt!.toUtc().toIso8601String();
    } else {
      json[r'decidedAt'] = null;
    }
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
    if (this.targetUserId != null) {
      json[r'targetUserId'] = this.targetUserId;
    } else {
      json[r'targetUserId'] = null;
    }
    return json;
  }

  /// Returns a new [ModCase] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ModCase? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ModCase[$key]" is missing from JSON.');
        });
        assert(json[r'id'] != null, 'Required key "ModCase[id]" has a null value in JSON.');
        assert(json[r'targetKind'] != null, 'Required key "ModCase[targetKind]" has a null value in JSON.');
        assert(json[r'snapshot'] != null, 'Required key "ModCase[snapshot]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "ModCase[status]" has a null value in JSON.');
        assert(json[r'autoFlagged'] != null, 'Required key "ModCase[autoFlagged]" has a null value in JSON.');
        assert(json[r'reporterCount'] != null, 'Required key "ModCase[reporterCount]" has a null value in JSON.');
        assert(json[r'reasons'] != null, 'Required key "ModCase[reasons]" has a null value in JSON.');
        assert(json[r'createdAt'] != null, 'Required key "ModCase[createdAt]" has a null value in JSON.');
        return true;
      }());

      return ModCase(
        id: mapValueOfType<String>(json, r'id')!,
        targetKind: mapValueOfType<String>(json, r'targetKind')!,
        snapshot: mapValueOfType<String>(json, r'snapshot')!,
        context: mapValueOfType<Object>(json, r'context'),
        squadName: mapValueOfType<String>(json, r'squadName'),
        status: mapValueOfType<String>(json, r'status')!,
        autoFlagged: mapValueOfType<bool>(json, r'autoFlagged')!,
        reporterCount: mapValueOfType<int>(json, r'reporterCount')!,
        reasons: json[r'reasons'] is Iterable
            ? (json[r'reasons'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        action: mapValueOfType<String>(json, r'action'),
        reasonShown: mapValueOfType<String>(json, r'reasonShown'),
        internalNote: mapValueOfType<String>(json, r'internalNote'),
        decidedAt: mapDateTime(json, r'decidedAt', r''),
        createdAt: mapDateTime(json, r'createdAt', r'')!,
        targetUserId: mapValueOfType<String>(json, r'targetUserId'),
      );
    }
    return null;
  }

  static List<ModCase> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ModCase>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ModCase.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ModCase> mapFromJson(dynamic json) {
    final map = <String, ModCase>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ModCase.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ModCase-objects as value to a dart map
  static Map<String, List<ModCase>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ModCase>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ModCase.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'targetKind',
    'snapshot',
    'squadName',
    'status',
    'autoFlagged',
    'reporterCount',
    'reasons',
    'action',
    'reasonShown',
    'internalNote',
    'decidedAt',
    'createdAt',
    'targetUserId',
  };
}

