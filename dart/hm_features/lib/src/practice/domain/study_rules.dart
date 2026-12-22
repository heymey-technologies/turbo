import 'package:flutter/foundation.dart';
import 'package:hm_design/hm_design.dart';

import 'practice_models.dart';

/// Pure display rules for the study screens. No widget decides any of these (AGENTS.md §8).

/// A lamp's state in words, so nothing depends on colour (§10.9).
String lampWords(HmLampState s) {
  final dim = switch (s.dim) {
    HmLampDim.dimming => ' · Dimming',
    HmLampDim.dim => ' · Dim, relight it',
    HmLampDim.bright => '',
  };
  if (s.gold) return 'Gold$dim';
  if (s.steadyLevel > 0) {
    return 'Steady ${s.steadyLevel} of ${HmLampState.maxSteady}$dim';
  }
  if (s.lit) return 'Lit$dim';
  return 'Not lit yet';
}

/// The lamp as it was before a passed check of [kind] gave [after], so the result can show it moving up a level.
/// A failed check changes nothing, so [after] comes back.
HmLampState lampBefore(
  CheckKind kind,
  HmLampState after, {
  required bool passed,
}) {
  if (!passed) return after;
  return switch (kind) {
    CheckKind.lit => HmLampState.unlit,
    CheckKind.gold => HmLampState(
      lit: true,
      steadyLevel: after.steadyLevel,
      dim: after.dim,
    ),
    CheckKind.recall => HmLampState(
      lit: after.lit,
      steadyLevel: after.steadyLevel > 0 ? after.steadyLevel - 1 : 0,
      gold: after.gold,
    ),
    CheckKind.relight => HmLampState(
      lit: after.lit,
      steadyLevel: after.steadyLevel,
      gold: after.gold,
      dim: HmLampDim.dim,
    ),
  };
}

/// The limit sheet appears at most once per IST day (§13, invariant 12): the server flag from the last usage it
/// sent, plus a guard on this phone for the same IST day.
bool shouldShowLimitSheet({
  required UsageView? lastUsage,
  required String? shownOnIstDay,
}) {
  if (lastUsage == null) return shownOnIstDay == null;
  if (lastUsage.limitSheetShownToday) return false;
  return shownOnIstDay != lastUsage.istDay;
}

/// Simple-English copy (§10.2). Limit text is T2: compliance + founder approval (D-2026-10-22-19).
abstract final class StudyCopy {
  static const checkNotOpenYet =
      'This check opens after the step before it. Read the lesson first, then try again.';
  static const lessonNeededTitle = 'Read the lesson first';
  static const lessonNeededBody =
      'The Lit check opens once the lesson is marked as done. Open the lesson, then come back.';
  static const alreadyLitTitle = 'This lamp is already lit';
  static const alreadyLitBody =
      'There is no Lit check to take again. Practice the topic to keep it bright; Gold opens from the map.';
  static const preparingTitle =
      'We are still preparing questions for this topic';
  static const preparingBody =
      'Your lesson is ready. The questions will follow soon.';
  static const goldPreparingTitle = 'Gold uses checked questions only';
  static const goldPreparingBody =
      'This topic does not have enough checked questions yet. Practice it now. Gold opens as more are checked.';
  static const practiceThisTopic = 'Practice this topic';
  static const backToMap = 'Back to the map';
  static const readLesson = 'Read the lesson';
  static const tryAnotherTopic = 'Try another topic';
  static String limitTitle(int? limit) => limit == null
      ? "You've used today's free questions."
      : "You've used today's $limit free questions.";
  static const limitBody =
      'More open tomorrow at 12 AM. Lessons, relights and mocks are still open.';
  static const notNow = 'Not now';
  static const willSync = 'Will sync when online';
  static const couldNotSave = "Couldn't save";
  static const savedOffline =
      'Saved on this phone. You will see the answer when you are online.';
  static const goldNeedsConnection =
      'Gold needs a connection because it is timed by the server.';
  static const checkNeedsConnection =
      'This check needs a connection to load its questions. Your progress is saved.';
  static const drillLocked = 'Concept drills are part of Pro.';
  static const pyqLocked = 'Older years are part of Pro.';
  static const pro = 'Pro';
  static const free = 'Free';

  static String checkTitle(CheckKind k) => switch (k) {
    CheckKind.lit => 'Lit check',
    CheckKind.recall => 'Recall check',
    CheckKind.relight => 'Relight',
    CheckKind.gold => 'Gold check',
  };

  static String checkIntro(CheckKind k, int count, int passMark) => switch (k) {
    CheckKind.lit =>
      'Answer $count questions. Get $passMark right to light this lamp.',
    CheckKind.recall =>
      'Answer $count questions. Get $passMark right to keep it Steady.',
    CheckKind.relight =>
      'Answer $count questions. Get $passMark right to relight this lamp.',
    CheckKind.gold =>
      'Answer $count exam-level questions in time. Get $passMark right for Gold.',
  };

  static String checkPassed(CheckKind k) => switch (k) {
    CheckKind.lit => 'Lamp lit.',
    CheckKind.recall => 'Remembered. Your Steady ring grew.',
    CheckKind.relight => 'Lamp relit.',
    CheckKind.gold => 'Gold earned.',
  };

  static const checkFailed = 'Not this time. Read the lesson again and retry.';
}

/// What happened to one answer or check result after it was written to the phone (§39).
@immutable
sealed class SaveOutcome<T> {
  const SaveOutcome();
}

/// The server graded it.
class Graded<T> extends SaveOutcome<T> {
  const Graded(this.value);
  final T value;
}

/// Saved on the phone; the outbox will send it ("Will sync when online").
class SavedOffline<T> extends SaveOutcome<T> {
  const SavedOffline();
}

/// The free daily limit was reached (§11). Nothing was stored.
class LimitReached<T> extends SaveOutcome<T> {
  const LimitReached({required this.showSheet, this.usage});
  final bool showSheet;
  final UsageView? usage;
}

/// The server refused it ("Couldn't save").
class NotSaved<T> extends SaveOutcome<T> {
  const NotSaved(this.message);
  final String message;
}

/// The linear path (R22): which topics wait for an earlier one, and where "Continue where you left off" goes.
class LearningPathView {
  const LearningPathView({this.blockedBy = const {}, this.continueTopicId});

  static const empty = LearningPathView();

  /// Locked topic id → the earlier topic to finish first (id, name).
  final Map<String, ({String id, String name})> blockedBy;
  final String? continueTopicId;
}

/// Which check a lamp offers now (contract `TopicState.nextCheck`, §5.1).
enum NextCheck { lesson, lit, recall, relight, gold, none }

NextCheck nextCheckOf(Object? v) => NextCheck.values.firstWhere(
  (n) => n.name == v,
  orElse: () => NextCheck.none,
);

/// One action in the lamp sheet. [kind] null = open the lesson.
@immutable
class TopicAction {
  const TopicAction(this.label, this.kind, {this.needsConnection = false});
  final String label;
  final CheckKind? kind;
  final bool needsConnection;
}

/// The lamp sheet's actions in the order a learner really takes them (one clear next action, §10.1):
/// a lamp that is not lit yet goes lesson, then Lit check; Gold is offered only once the lamp is Lit
/// (online only, §5.1). A due recall or relight comes first for a lit lamp. Topics are never locked (R30).
List<TopicAction> topicActions({
  required NextCheck next,
  required HmLampState lamp,
  required bool hasLesson,
}) {
  final unlit = !lamp.lit && !lamp.gold && lamp.steadyLevel == 0;
  return [
    if (next == NextCheck.relight || lamp.dim != HmLampDim.bright)
      const TopicAction('Relight', CheckKind.relight),
    if (next == NextCheck.recall)
      const TopicAction('Start recall', CheckKind.recall),
    // Not lit yet: read first when there is a lesson, then take the check. No lesson text: go straight to it.
    if (unlit && hasLesson) const TopicAction('Read the lesson', null),
    if (unlit) const TopicAction('Take the Lit check', CheckKind.lit),
    if (!unlit && !lamp.gold)
      const TopicAction('Try Gold', CheckKind.gold, needsConnection: true),
    if (!unlit && hasLesson) const TopicAction('Read the lesson', null),
  ];
}
