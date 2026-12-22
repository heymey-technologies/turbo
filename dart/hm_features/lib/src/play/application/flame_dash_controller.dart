import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_games/hm_games.dart';

/// Flame Dash (R31): a 60-second daily course, skill only. The server holds the right lanes, scores with server time
/// and pays Points only. These views just carry what the server sent.

@immutable
class DashBoardRowView {
  const DashBoardRowView({
    required this.displayName,
    required this.score,
    required this.isMe,
  });

  factory DashBoardRowView.fromJson(Map<String, dynamic> j) => DashBoardRowView(
    displayName: j['displayName'] as String,
    score: j['score'] as int,
    isMe: j['isMe'] as bool,
  );

  final String displayName;
  final int score;
  final bool isMe;
}

@immutable
class DashReviewView {
  const DashReviewView({
    required this.prompt,
    required this.chosenLane,
    required this.correct,
    required this.correctText,
    required this.explanation,
  });

  factory DashReviewView.fromJson(Map<String, dynamic> j) => DashReviewView(
    prompt: j['prompt'] as String,
    chosenLane: j['chosenLane'] as String?,
    correct: j['correct'] as bool,
    correctText: j['correctText'] as String,
    explanation: j['explanationMarkdown'] as String,
  );

  final String prompt;
  final String? chosenLane;
  final bool correct;
  final String correctText;
  final String explanation;
}

@immutable
class DashResultView {
  const DashResultView({
    required this.practice,
    required this.score,
    required this.correctCount,
    required this.totalGates,
    required this.accuracyPercent,
    required this.bestCombo,
    required this.pointsAwarded,
    required this.notCounted,
    required this.review,
    required this.board,
  });

  factory DashResultView.fromJson(Map<String, dynamic> j) => DashResultView(
    practice: j['practice'] as bool,
    score: j['score'] as int,
    correctCount: j['correctCount'] as int,
    totalGates: j['totalGates'] as int,
    accuracyPercent: j['accuracyPercent'] as int,
    bestCombo: j['bestCombo'] as int,
    pointsAwarded: j['pointsAwarded'] as int,
    notCounted: j['notCounted'] as bool,
    review: [
      for (final r in (j['review'] as List).cast<Map<String, dynamic>>())
        DashReviewView.fromJson(r),
    ],
    board: [
      for (final r in (j['board'] as List).cast<Map<String, dynamic>>())
        DashBoardRowView.fromJson(r),
    ],
  );

  final bool practice;
  final int score;
  final int correctCount;
  final int totalGates;
  final int accuracyPercent;
  final int bestCombo;
  final int pointsAwarded;
  final bool notCounted;
  final List<DashReviewView> review;
  final List<DashBoardRowView> board;
}

@immutable
class DashStateView {
  const DashStateView({
    required this.status,
    required this.asleep,
    required this.finishPoints,
    required this.result,
    required this.boardOptIn,
    required this.flameTrailToday,
    required this.board,
    required this.durationSeconds,
    required this.correctPoints,
    required this.comboBonusPerStep,
    required this.comboStepsMax,
    required this.speedBonusMax,
  });

  factory DashStateView.fromJson(Map<String, dynamic> j) {
    final rules = j['rules'] as Map<String, dynamic>;
    final result = j['result'] as Map<String, dynamic>?;
    return DashStateView(
      status: j['status'] as String,
      asleep: j['asleep'] as bool,
      finishPoints: j['finishPoints'] as int,
      result: result == null ? null : DashResultView.fromJson(result),
      boardOptIn: j['boardOptIn'] as bool,
      flameTrailToday: j['flameTrailToday'] as bool,
      board: [
        for (final r in (j['board'] as List).cast<Map<String, dynamic>>())
          DashBoardRowView.fromJson(r),
      ],
      durationSeconds: rules['durationSeconds'] as int,
      correctPoints: rules['correctPoints'] as int,
      comboBonusPerStep: rules['comboBonusPerStep'] as int,
      comboStepsMax: rules['comboStepsMax'] as int,
      speedBonusMax: rules['speedBonusMax'] as int,
    );
  }

  /// `ready`, `in_progress`, `played` or `not_enough_questions`.
  final String status;
  final bool asleep;
  final int finishPoints;
  final DashResultView? result;
  final bool boardOptIn;
  final bool flameTrailToday;
  final List<DashBoardRowView> board;
  final int durationSeconds;
  final int correctPoints;
  final int comboBonusPerStep;
  final int comboStepsMax;
  final int speedBonusMax;
}

/// Flame Dash over hm_api. Overridden with a fake in widget tests.
class FlameDashRepository {
  const FlameDashRepository(this._api);

  final HmApi _api;

  Future<DashStateView> state(String examCode) async =>
      DashStateView.fromJson(await _api.getFlameDash(examCode));

  Future<DashCourse> start(String examCode, {bool practice = false}) async =>
      DashCourse.fromJson(
        await _api.startFlameDash(examCode, practice: practice),
      );

  Future<DashResultView> submit(
    String examCode,
    DashCourse course,
    List<DashChoice> choices,
  ) async => DashResultView.fromJson(
    await _api.submitFlameDash(examCode, course.digest, [
      for (final c in choices) c.toJson(),
    ], practice: course.practice),
  );

  Future<bool> setBoard({required bool optIn}) async =>
      (await _api.putFlameDashBoard(optIn))['optIn'] as bool;
}

final flameDashRepositoryProvider = Provider<FlameDashRepository>(
  (ref) => FlameDashRepository(ref.watch(hmApiProvider)),
);

final flameDashStateProvider = FutureProvider.autoDispose
    .family<DashStateView, String>(
      (ref, examCode) => ref.watch(flameDashRepositoryProvider).state(examCode),
    );
