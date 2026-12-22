/// The "earned moment" engine: when, and only when, a free learner may be told what Pro adds.
///
/// Pure Dart. Nothing here reads a screen, a clock or storage; callers pass in what the learner really did and
/// what has already been shown. Every rule is a hard cap, so the engine can only ever say "not now".
library;

/// What the learner just did or hit. Each one maps to exactly one sentence in [EarnedMomentCopy].
enum EarnedTrigger {
  activeDays,
  lamp3,
  lamp5,
  practiceCap,
  pyqLocked,
  mistakesCap,
  statsWeeks,
  mockAllowance,
  aiDoubt,
  mockAnalysis,
  sundayReport,
}

/// Highest priority first. A limit the learner just met beats a milestone, because it is the most specific.
const _priority = <EarnedTrigger>[
  EarnedTrigger.practiceCap,
  EarnedTrigger.mockAllowance,
  EarnedTrigger.aiDoubt,
  EarnedTrigger.mockAnalysis,
  EarnedTrigger.sundayReport,
  EarnedTrigger.pyqLocked,
  EarnedTrigger.mistakesCap,
  EarnedTrigger.statsWeeks,
  EarnedTrigger.lamp5,
  EarnedTrigger.lamp3,
  EarnedTrigger.activeDays,
];

/// The hard caps. Founder-reviewed; see `docs/growth/pro-conversion.md`.
abstract final class ProNudgeCaps {
  /// No nudge in the first days after install.
  static const quietAfterInstall = Duration(days: 7);

  /// After "Not now", nothing for this long.
  static const quietAfterDismissal = Duration(days: 3);

  /// This many "Not now" taps in a row stop nudges for [pauseAfterMaxDismissals].
  static const maxDismissals = 3;
  static const pauseAfterMaxDismissals = Duration(days: 30);

  /// Distinct study days before the "you keep showing up" moment.
  static const activeDaysNeeded = 5;
}

/// Facts about the learner right now. Real numbers only.
class EarnedSignals {
  const EarnedSignals({
    this.activeDays = 0,
    this.lampsLit = 0,
    this.reachedLimits = const {},
    this.seenLocked = const {},
    this.firstMockDone = false,
    this.practiceCap,
    this.mistakesCap,
    this.statsWeeks,
  });

  /// Distinct India days the learner opened the app and studied.
  final int activeDays;
  final int lampsLit;

  /// Server feature keys at their free limit: `practice`, `mocks`, `ai_doubt`, `mistakes`.
  final Set<String> reachedLimits;

  /// Locked things the learner actually saw lately (older PYQ years, stats weeks, mock analysis, Sunday trend).
  final Set<EarnedTrigger> seenLocked;
  final bool firstMockDone;

  /// Real numbers for the sentence, when the server sent them.
  final int? practiceCap;
  final int? mistakesCap;
  final int? statsWeeks;
}

/// What this phone remembers about earlier nudges.
class NudgeHistory {
  const NudgeHistory({
    this.installedAt,
    this.lastShownAt,
    this.lastDismissedAt,
    this.dismissCount = 0,
    this.shown = const {},
  });

  /// When the account was made. Unknown means no nudge at all.
  final DateTime? installedAt;
  final DateTime? lastShownAt;
  final DateTime? lastDismissedAt;

  /// "Not now" taps since the last pause ended.
  final int dismissCount;

  /// Triggers already shown once. Each is shown at most once, ever.
  final Set<EarnedTrigger> shown;
}

/// Who and where. Any false here ends the conversation.
class NudgeContext {
  const NudgeContext({
    required this.flagOn,
    required this.isPro,
    required this.isMinor,
    required this.isGuest,
    required this.calmMode,
    required this.inQuietActivity,
  });

  /// The Desk switch `growth.pro_nudges`.
  final bool flagOn;
  final bool isPro;
  final bool isMinor;
  final bool isGuest;
  final bool calmMode;

  /// A focus session, Exam Hall, a Lit check or a game is open.
  final bool inQuietActivity;
}

/// One nudge: a short title and one honest sentence.
class EarnedMoment {
  const EarnedMoment(this.trigger, this.title, this.line);

  final EarnedTrigger trigger;
  final String title;
  final String line;
}

/// The IST day number of [t].
int istDayNumber(DateTime t) =>
    t
        .toUtc()
        .add(const Duration(hours: 5, minutes: 30))
        .millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

/// True when the hard caps allow a nudge at [now]. Separate from "is there something earned to say".
bool nudgeCapsAllow({
  required NudgeContext ctx,
  required NudgeHistory history,
  required DateTime now,
}) {
  if (!ctx.flagOn || ctx.isPro || ctx.isMinor || ctx.isGuest) return false;
  if (ctx.calmMode || ctx.inQuietActivity) return false;
  final installed = history.installedAt;
  if (installed == null ||
      now.difference(installed) < ProNudgeCaps.quietAfterInstall) {
    return false;
  }
  final shown = history.lastShownAt;
  if (shown != null && istDayNumber(shown) == istDayNumber(now)) return false;
  final dismissed = history.lastDismissedAt;
  if (dismissed != null) {
    final since = now.difference(dismissed);
    if (since < ProNudgeCaps.quietAfterDismissal) return false;
    if (history.dismissCount >= ProNudgeCaps.maxDismissals &&
        since < ProNudgeCaps.pauseAfterMaxDismissals) {
      return false;
    }
  }
  return true;
}

/// The "Not now" count after one more tap at [now]. A finished 30-day pause starts the count again.
int nextDismissCount(NudgeHistory h, DateTime now) {
  final last = h.lastDismissedAt;
  final pauseOver =
      h.dismissCount >= ProNudgeCaps.maxDismissals &&
      last != null &&
      now.difference(last) >= ProNudgeCaps.pauseAfterMaxDismissals;
  return pauseOver ? 1 : h.dismissCount + 1;
}

/// The triggers whose real condition holds, in priority order, minus those already shown.
List<EarnedTrigger> earnedTriggers(EarnedSignals s, NudgeHistory h) {
  bool holds(EarnedTrigger t) => switch (t) {
    EarnedTrigger.practiceCap => s.reachedLimits.contains('practice'),
    EarnedTrigger.mockAllowance => s.reachedLimits.contains('mocks'),
    EarnedTrigger.aiDoubt => s.reachedLimits.contains('ai_doubt'),
    EarnedTrigger.mistakesCap => s.reachedLimits.contains('mistakes'),
    EarnedTrigger.mockAnalysis =>
      s.firstMockDone && s.seenLocked.contains(EarnedTrigger.mockAnalysis),
    EarnedTrigger.sundayReport => s.seenLocked.contains(
      EarnedTrigger.sundayReport,
    ),
    EarnedTrigger.pyqLocked => s.seenLocked.contains(EarnedTrigger.pyqLocked),
    EarnedTrigger.statsWeeks => s.seenLocked.contains(EarnedTrigger.statsWeeks),
    EarnedTrigger.lamp5 => s.lampsLit >= 5,
    // Five lit lamps say the bigger thing once; the three-lamp line is never shown after it.
    EarnedTrigger.lamp3 => s.lampsLit >= 3 && s.lampsLit < 5,
    EarnedTrigger.activeDays => s.activeDays >= ProNudgeCaps.activeDaysNeeded,
  };
  return [
    for (final t in _priority)
      if (!h.shown.contains(t) && holds(t)) t,
  ];
}

/// The one nudge to show now, or null. Null is the common answer.
EarnedMoment? pickEarnedMoment({
  required NudgeContext ctx,
  required EarnedSignals signals,
  required NudgeHistory history,
  required DateTime now,
}) {
  if (!nudgeCapsAllow(ctx: ctx, history: history, now: now)) return null;
  final all = earnedTriggers(signals, history);
  if (all.isEmpty) return null;
  final t = all.first;
  return EarnedMomentCopy.build(t, signals);
}

/// Plain words, one sentence each. Every number comes from [EarnedSignals]; none is typed here.
abstract final class EarnedMomentCopy {
  static const seePro = 'See Pro';
  static const notNow = 'Not now';
  static const reassurance = 'Your Study Map and plan stay free.';

  static EarnedMoment build(EarnedTrigger t, EarnedSignals s) {
    switch (t) {
      case EarnedTrigger.activeDays:
        return EarnedMoment(
          t,
          'You keep showing up',
          'You have studied on ${s.activeDays} different days. Pro lifts the daily practice limit for days when you want to do more.',
        );
      case EarnedTrigger.lamp3:
        return EarnedMoment(
          t,
          'Three lamps lit',
          'You have lit ${s.lampsLit} lamps. Pro has no daily practice limit, so you can light the next one in one sitting.',
        );
      case EarnedTrigger.lamp5:
        return EarnedMoment(
          t,
          'Five lamps lit',
          'You have lit ${s.lampsLit} lamps. Pro adds the readiness trend, so you can see how they add up week by week.',
        );
      case EarnedTrigger.practiceCap:
        final cap = s.practiceCap;
        return EarnedMoment(
          t,
          "That was today's free practice",
          cap == null
              ? 'You used all of your free questions today. Pro has no daily limit.'
              : 'You answered all $cap free questions today. Pro has no daily limit.',
        );
      case EarnedTrigger.pyqLocked:
        return EarnedMoment(
          t,
          'Older papers are in Pro',
          'You reached the oldest paper year that is free. Pro opens every year.',
        );
      case EarnedTrigger.mistakesCap:
        final n = s.mistakesCap;
        return EarnedMoment(
          t,
          'Older mistakes are kept',
          n == null
              ? 'Your older mistakes are safe. Pro opens all of them so you can relight them.'
              : 'Your latest $n mistakes are open and the older ones are safe. Pro opens all of them so you can relight them.',
        );
      case EarnedTrigger.statsWeeks:
        final n = s.statsWeeks;
        return EarnedMoment(
          t,
          'More history is waiting',
          n == null
              ? 'The free plan shows your latest weeks. Pro shows your full study history.'
              : 'The free plan shows your latest $n weeks. Pro shows your full study history.',
        );
      case EarnedTrigger.mockAllowance:
        return EarnedMoment(
          t,
          "You used this month's free mock",
          'Your next free full mock opens next month. Pro has every full mock.',
        );
      case EarnedTrigger.aiDoubt:
        return EarnedMoment(
          t,
          'That was your free AI doubt help',
          'You used all of the free AI doubt questions for this month. Pro gives you more every day.',
        );
      case EarnedTrigger.mockAnalysis:
        return EarnedMoment(
          t,
          'Your first mock is done',
          'Pro adds the section-wise report and the time you spent on each question.',
        );
      case EarnedTrigger.sundayReport:
        return EarnedMoment(
          t,
          'Your Sunday Report is ready',
          'Pro adds the trend across weeks to this report.',
        );
    }
  }
}
