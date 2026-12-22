//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class JobResult {
  /// Returns a new [JobResult] instance.
  JobResult({
    required this.job,
    required this.done,
    this.counts = const {},
    required this.tookMs,
  });

  JobResultJobEnum job;

  bool done;

  Map<String, int> counts;

  int tookMs;

  @override
  bool operator ==(Object other) => identical(this, other) || other is JobResult &&
    other.job == job &&
    other.done == done &&
    _deepEquality.equals(other.counts, counts) &&
    other.tookMs == tookMs;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (job.hashCode) +
    (done.hashCode) +
    (counts.hashCode) +
    (tookMs.hashCode);

  @override
  String toString() => 'JobResult[job=$job, done=$done, counts=$counts, tookMs=$tookMs]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'job'] = this.job;
      json[r'done'] = this.done;
      json[r'counts'] = this.counts;
      json[r'tookMs'] = this.tookMs;
    return json;
  }

  /// Returns a new [JobResult] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static JobResult? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "JobResult[$key]" is missing from JSON.');
        });
        assert(json[r'job'] != null, 'Required key "JobResult[job]" has a null value in JSON.');
        assert(json[r'done'] != null, 'Required key "JobResult[done]" has a null value in JSON.');
        assert(json[r'counts'] != null, 'Required key "JobResult[counts]" has a null value in JSON.');
        assert(json[r'tookMs'] != null, 'Required key "JobResult[tookMs]" has a null value in JSON.');
        return true;
      }());

      return JobResult(
        job: JobResultJobEnum.fromJson(json[r'job'])!,
        done: mapValueOfType<bool>(json, r'done')!,
        counts: mapCastOfType<String, int>(json, r'counts')!,
        tookMs: mapValueOfType<int>(json, r'tookMs')!,
      );
    }
    return null;
  }

  static List<JobResult> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <JobResult>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = JobResult.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, JobResult> mapFromJson(dynamic json) {
    final map = <String, JobResult>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = JobResult.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of JobResult-objects as value to a dart map
  static Map<String, List<JobResult>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<JobResult>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = JobResult.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'job',
    'done',
    'counts',
    'tookMs',
  };
}


class JobResultJobEnum {
  /// Instantiate a new enum with the provided [value].
  const JobResultJobEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const sundayReports = JobResultJobEnum._(r'sunday-reports');
  static const cleanup = JobResultJobEnum._(r'cleanup');
  static const referralQualify = JobResultJobEnum._(r'referral-qualify');
  static const readinessSnapshot = JobResultJobEnum._(r'readiness-snapshot');
  static const examAlertFanout = JobResultJobEnum._(r'exam-alert-fanout');
  static const studyReminders = JobResultJobEnum._(r'study-reminders');
  static const paymentsReconcile = JobResultJobEnum._(r'payments-reconcile');
  static const deletionSweep = JobResultJobEnum._(r'deletion-sweep');
  static const institutionsSweep = JobResultJobEnum._(r'institutions-sweep');
  static const notifyPlan = JobResultJobEnum._(r'notify-plan');
  static const analyticsRollup = JobResultJobEnum._(r'analytics-rollup');
  static const engagementRefresh = JobResultJobEnum._(r'engagement-refresh');
  static const buildMocks = JobResultJobEnum._(r'build-mocks');
  static const purgeDirectMessages = JobResultJobEnum._(r'purge-direct-messages');

  /// List of all possible values in this [enum][JobResultJobEnum].
  static const values = <JobResultJobEnum>[
    sundayReports,
    cleanup,
    referralQualify,
    readinessSnapshot,
    examAlertFanout,
    studyReminders,
    paymentsReconcile,
    deletionSweep,
    institutionsSweep,
    notifyPlan,
    analyticsRollup,
    engagementRefresh,
    buildMocks,
    purgeDirectMessages,
  ];

  static JobResultJobEnum? fromJson(dynamic value) => JobResultJobEnumTypeTransformer().decode(value);

  static List<JobResultJobEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <JobResultJobEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = JobResultJobEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [JobResultJobEnum] to String,
/// and [decode] dynamic data back to [JobResultJobEnum].
class JobResultJobEnumTypeTransformer {
  factory JobResultJobEnumTypeTransformer() => _instance ??= const JobResultJobEnumTypeTransformer._();

  const JobResultJobEnumTypeTransformer._();

  String encode(JobResultJobEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a JobResultJobEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  JobResultJobEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'sunday-reports': return JobResultJobEnum.sundayReports;
        case r'cleanup': return JobResultJobEnum.cleanup;
        case r'referral-qualify': return JobResultJobEnum.referralQualify;
        case r'readiness-snapshot': return JobResultJobEnum.readinessSnapshot;
        case r'exam-alert-fanout': return JobResultJobEnum.examAlertFanout;
        case r'study-reminders': return JobResultJobEnum.studyReminders;
        case r'payments-reconcile': return JobResultJobEnum.paymentsReconcile;
        case r'deletion-sweep': return JobResultJobEnum.deletionSweep;
        case r'institutions-sweep': return JobResultJobEnum.institutionsSweep;
        case r'notify-plan': return JobResultJobEnum.notifyPlan;
        case r'analytics-rollup': return JobResultJobEnum.analyticsRollup;
        case r'engagement-refresh': return JobResultJobEnum.engagementRefresh;
        case r'build-mocks': return JobResultJobEnum.buildMocks;
        case r'purge-direct-messages': return JobResultJobEnum.purgeDirectMessages;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [JobResultJobEnumTypeTransformer] instance.
  static JobResultJobEnumTypeTransformer? _instance;
}


