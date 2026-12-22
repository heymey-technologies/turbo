//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FlameDashState {
  /// Returns a new [FlameDashState] instance.
  FlameDashState({
    required this.day,
    required this.examCode,
    required this.asleep,
    required this.status,
    required this.rules,
    required this.finishPoints,
    required this.result,
    required this.boardOptIn,
    required this.flameTrailToday,
    this.board = const [],
    required this.nextCourseAt,
  });

  String day;

  String examCode;

  bool asleep;

  FlameDashStateStatusEnum status;

  FlameDashRules rules;

  /// Minimum value: 0
  int finishPoints;

  FlameDashResult result;

  bool boardOptIn;

  bool flameTrailToday;

  List<FlameDashBoardRow> board;

  DateTime nextCourseAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FlameDashState &&
    other.day == day &&
    other.examCode == examCode &&
    other.asleep == asleep &&
    other.status == status &&
    other.rules == rules &&
    other.finishPoints == finishPoints &&
    other.result == result &&
    other.boardOptIn == boardOptIn &&
    other.flameTrailToday == flameTrailToday &&
    _deepEquality.equals(other.board, board) &&
    other.nextCourseAt == nextCourseAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (day.hashCode) +
    (examCode.hashCode) +
    (asleep.hashCode) +
    (status.hashCode) +
    (rules.hashCode) +
    (finishPoints.hashCode) +
    (result.hashCode) +
    (boardOptIn.hashCode) +
    (flameTrailToday.hashCode) +
    (board.hashCode) +
    (nextCourseAt.hashCode);

  @override
  String toString() => 'FlameDashState[day=$day, examCode=$examCode, asleep=$asleep, status=$status, rules=$rules, finishPoints=$finishPoints, result=$result, boardOptIn=$boardOptIn, flameTrailToday=$flameTrailToday, board=$board, nextCourseAt=$nextCourseAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'day'] = this.day;
      json[r'examCode'] = this.examCode;
      json[r'asleep'] = this.asleep;
      json[r'status'] = this.status;
      json[r'rules'] = this.rules;
      json[r'finishPoints'] = this.finishPoints;
      json[r'result'] = this.result;
      json[r'boardOptIn'] = this.boardOptIn;
      json[r'flameTrailToday'] = this.flameTrailToday;
      json[r'board'] = this.board;
      json[r'nextCourseAt'] = this.nextCourseAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [FlameDashState] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FlameDashState? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      // HeyMey override (tools/dart-api-codegen-templates): required-but-nullable keys must be present but may be null.
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "FlameDashState[$key]" is missing from JSON.');
        });
        assert(json[r'day'] != null, 'Required key "FlameDashState[day]" has a null value in JSON.');
        assert(json[r'examCode'] != null, 'Required key "FlameDashState[examCode]" has a null value in JSON.');
        assert(json[r'asleep'] != null, 'Required key "FlameDashState[asleep]" has a null value in JSON.');
        assert(json[r'status'] != null, 'Required key "FlameDashState[status]" has a null value in JSON.');
        assert(json[r'rules'] != null, 'Required key "FlameDashState[rules]" has a null value in JSON.');
        assert(json[r'finishPoints'] != null, 'Required key "FlameDashState[finishPoints]" has a null value in JSON.');
        assert(json[r'result'] != null, 'Required key "FlameDashState[result]" has a null value in JSON.');
        assert(json[r'boardOptIn'] != null, 'Required key "FlameDashState[boardOptIn]" has a null value in JSON.');
        assert(json[r'flameTrailToday'] != null, 'Required key "FlameDashState[flameTrailToday]" has a null value in JSON.');
        assert(json[r'board'] != null, 'Required key "FlameDashState[board]" has a null value in JSON.');
        assert(json[r'nextCourseAt'] != null, 'Required key "FlameDashState[nextCourseAt]" has a null value in JSON.');
        return true;
      }());

      return FlameDashState(
        day: mapValueOfType<String>(json, r'day')!,
        examCode: mapValueOfType<String>(json, r'examCode')!,
        asleep: mapValueOfType<bool>(json, r'asleep')!,
        status: FlameDashStateStatusEnum.fromJson(json[r'status'])!,
        rules: FlameDashRules.fromJson(json[r'rules'])!,
        finishPoints: mapValueOfType<int>(json, r'finishPoints')!,
        result: FlameDashResult.fromJson(json[r'result'])!,
        boardOptIn: mapValueOfType<bool>(json, r'boardOptIn')!,
        flameTrailToday: mapValueOfType<bool>(json, r'flameTrailToday')!,
        board: FlameDashBoardRow.listFromJson(json[r'board']),
        nextCourseAt: mapDateTime(json, r'nextCourseAt', r'')!,
      );
    }
    return null;
  }

  static List<FlameDashState> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FlameDashState>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FlameDashState.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FlameDashState> mapFromJson(dynamic json) {
    final map = <String, FlameDashState>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FlameDashState.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FlameDashState-objects as value to a dart map
  static Map<String, List<FlameDashState>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FlameDashState>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FlameDashState.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'day',
    'examCode',
    'asleep',
    'status',
    'rules',
    'finishPoints',
    'result',
    'boardOptIn',
    'flameTrailToday',
    'board',
    'nextCourseAt',
  };
}


class FlameDashStateStatusEnum {
  /// Instantiate a new enum with the provided [value].
  const FlameDashStateStatusEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const ready = FlameDashStateStatusEnum._(r'ready');
  static const inProgress = FlameDashStateStatusEnum._(r'in_progress');
  static const played = FlameDashStateStatusEnum._(r'played');
  static const notEnoughQuestions = FlameDashStateStatusEnum._(r'not_enough_questions');

  /// List of all possible values in this [enum][FlameDashStateStatusEnum].
  static const values = <FlameDashStateStatusEnum>[
    ready,
    inProgress,
    played,
    notEnoughQuestions,
  ];

  static FlameDashStateStatusEnum? fromJson(dynamic value) => FlameDashStateStatusEnumTypeTransformer().decode(value);

  static List<FlameDashStateStatusEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FlameDashStateStatusEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FlameDashStateStatusEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [FlameDashStateStatusEnum] to String,
/// and [decode] dynamic data back to [FlameDashStateStatusEnum].
class FlameDashStateStatusEnumTypeTransformer {
  factory FlameDashStateStatusEnumTypeTransformer() => _instance ??= const FlameDashStateStatusEnumTypeTransformer._();

  const FlameDashStateStatusEnumTypeTransformer._();

  String encode(FlameDashStateStatusEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a FlameDashStateStatusEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  FlameDashStateStatusEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'ready': return FlameDashStateStatusEnum.ready;
        case r'in_progress': return FlameDashStateStatusEnum.inProgress;
        case r'played': return FlameDashStateStatusEnum.played;
        case r'not_enough_questions': return FlameDashStateStatusEnum.notEnoughQuestions;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [FlameDashStateStatusEnumTypeTransformer] instance.
  static FlameDashStateStatusEnumTypeTransformer? _instance;
}


