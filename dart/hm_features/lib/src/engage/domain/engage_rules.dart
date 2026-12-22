import '../../plan/domain/plan_models.dart';
import 'next_action.dart';

/// Pure rules for engagement (release 2.3). No clocks, storage or network: callers pass everything in, so
/// the rules are easy to test and cannot invent data.

/// How long a resume point stays useful. After three days the plan's own next step is the better start.
const resumeWindow = Duration(days: 3);

/// What the device knows, gathered by the repository.
class NextActionInputs {
  const NextActionInputs({
    required this.now,
    this.today,
    this.examCode,
    this.continueTopic,
    this.resume,
  });

  final DateTime now;
  final TodayView? today;

  /// The learner's main exam, or null before they pick one.
  final String? examCode;

  /// The next topic in syllabus order from `GET /v1/me/learning-path` (id and name), when known.
  final ({String id, String name})? continueTopic;
  final ResumePoint? resume;
}

/// Works out the primary action, two alternatives and the quick option from real inputs only.
NextActions computeNextActions(NextActionInputs i) {
  final candidates = <NextAction>[];
  final resume = i.resume;
  if (resume != null &&
      i.now.difference(resume.at) < resumeWindow &&
      !i.now.isBefore(resume.at.subtract(const Duration(minutes: 5)))) {
    candidates.add(
      NextAction(
        kind: NextActionKind.resume,
        title: resume.title,
        reason: _resumeReason(resume, i.now),
        route: resume.route,
        minutes: resume.minutes,
      ),
    );
  }
  final t = i.today;
  if (t != null && t.hasPlan && t.todayCard?.canMark == true) {
    final item = t.todayCard!;
    candidates.add(
      NextAction(
        kind: _kindOf(item.kind),
        title: item.title,
        reason: 'Next step in your plan for today.',
        route: routeForPlanItem(item),
        minutes: item.minutes,
        topicId: item.topicId,
      ),
    );
  }
  if (t != null && !t.hasPlan) {
    candidates.add(
      const NextAction(
        kind: NextActionKind.setUpPlan,
        title: 'Build your study plan',
        reason: 'Two questions, then each day shows what to study.',
        route: '/plan-setup',
        minutes: 1,
      ),
    );
  }
  final topic = i.continueTopic;
  if (topic != null) {
    candidates.add(
      NextAction(
        kind: NextActionKind.lesson,
        title: topic.name,
        reason: 'The next lamp on your Study Map, in syllabus order.',
        route: '/lesson/${topic.id}',
        topicId: topic.id,
      ),
    );
  }
  if (t != null && t.relightCount > 0) {
    final n = t.relightCount;
    candidates.add(
      NextAction(
        kind: NextActionKind.relight,
        title: n == 1 ? 'Relight 1 lamp' : 'Relight $n lamps',
        reason: n == 1
            ? 'This lamp is dimming. A short recall keeps it bright.'
            : 'These lamps are dimming. A short recall keeps them bright.',
        route: '/relight',
        minutes: t.relightMinutes > 0 ? t.relightMinutes : null,
      ),
    );
  }
  final exam = i.examCode;
  if (exam != null) {
    candidates.add(
      NextAction(
        kind: NextActionKind.practice,
        title: 'Practice set',
        reason: 'Ten questions from your exam, with an answer after each one.',
        route: '/practice/${Uri.encodeComponent(exam)}',
        minutes: 8,
      ),
    );
  }
  // Something always works, even with no exam and no plan: the map lists every topic.
  candidates.add(
    const NextAction(
      kind: NextActionKind.map,
      title: 'Study Map',
      reason: 'Every topic of your exam, in order. Pick any lamp to start.',
      route: '/map',
    ),
  );
  final unique = <NextAction>[];
  final seenRoutes = <String>{};
  for (final c in candidates) {
    if (seenRoutes.add(c.route)) unique.add(c);
  }
  final primary = unique.first;
  // The map is a fallback, not an alternative worth suggesting next to real work.
  final alternatives = unique
      .skip(1)
      .where((a) => a.kind != NextActionKind.map || unique.length <= 2)
      .take(2)
      .toList();
  return NextActions(
    primary: primary,
    alternatives: alternatives,
    quick: exam == null
        ? null
        : NextAction(
            kind: NextActionKind.quickRecall,
            title: '$quickQuestionCount quick questions',
            reason:
                'For a low-energy day: about two minutes, and it still counts.',
            route: quickRoute(exam),
            minutes: 2,
          ),
  );
}

String _resumeReason(ResumePoint r, DateTime now) {
  final where = r.step != null && r.total != null
      ? ' at question ${r.step} of ${r.total}'
      : '';
  final ago = now.difference(r.at);
  final when = ago.inHours < 1
      ? 'a few minutes ago'
      : ago.inHours < 24
      ? 'earlier today'
      : ago.inHours < 48
      ? 'yesterday'
      : '${ago.inDays} days ago';
  return 'You stopped here$where $when.';
}

NextActionKind _kindOf(PlanItemKindView k) => switch (k) {
  PlanItemKindView.lesson => NextActionKind.lesson,
  PlanItemKindView.litCheck => NextActionKind.litCheck,
  PlanItemKindView.relight => NextActionKind.relight,
  PlanItemKindView.practice => NextActionKind.practice,
  PlanItemKindView.pyq => NextActionKind.pyq,
  PlanItemKindView.gold => NextActionKind.gold,
  PlanItemKindView.mock => NextActionKind.mock,
  PlanItemKindView.mistakeReview => NextActionKind.mistakes,
  PlanItemKindView.checklist => NextActionKind.map,
};

// --------------------------------------------------------------------------- completed activities

/// The kinds of activity that end with the "what next" panel (engagement step 2).
enum ActivityKind {
  lesson,
  litCheck,
  recall,
  practice,
  quick,
  pyq,
  mock,
  focus,
  dailyGoal,
}

/// One real number from the finished activity: "8 of 10" + "right".
typedef ActivityFact = ({String value, String label});

/// A finished activity, with only facts the activity itself produced.
class ActivityDone {
  const ActivityDone({
    required this.kind,
    required this.headline,
    this.facts = const [],
    this.correct,
    this.total,
    this.hardCorrect = 0,
    this.topicId,
  });

  final ActivityKind kind;
  final String headline;
  final List<ActivityFact> facts;

  /// For practice-like activities: right answers and questions answered.
  final int? correct;
  final int? total;

  /// Right answers on the hardest questions (difficulty 4 or 5).
  final int hardCorrect;

  /// The topic just studied, so the next step is not the same topic again.
  final String? topicId;
}

/// Removes the activity the learner just finished from the suggestions, so "next" is really next.
NextActions afterActivity(NextActions next, ActivityDone done) {
  bool same(NextAction a) =>
      (done.topicId != null &&
          a.topicId == done.topicId &&
          (a.kind == NextActionKind.lesson ||
              a.kind == NextActionKind.resume)) ||
      (done.kind == ActivityKind.quick && a.kind == NextActionKind.quickRecall);
  final all = [next.primary, ...next.alternatives].where((a) => !same(a));
  final list = all.toList();
  if (list.isEmpty) return next;
  return NextActions(
    primary: list.first,
    alternatives: list.skip(1).take(2).toList(),
    quick: done.kind == ActivityKind.quick ? null : next.quick,
    source: next.source,
  );
}

// --------------------------------------------------------------------------- milestones

/// Real milestones the app can see for itself. Each is shown once per account on this phone.
enum Milestone {
  firstLamp,
  activeDays3,
  activeDays7,
  personalBest,
  hardQuestion,
}

/// Active days on this phone (IST calendar days with a finished activity), most recent last. Not a streak:
/// missing a day resets nothing (CLAUDE.md §5 rule 2).
List<String> addActiveDay(List<String> days, DateTime nowUtc) {
  final key = istDayKey(nowUtc);
  if (days.contains(key)) return days;
  final out = [...days, key];
  // Keep a year at most; older days are not needed for milestones or the journey view.
  return out.length > 366 ? out.sublist(out.length - 366) : out;
}

String istDayKey(DateTime nowUtc) {
  final ist = nowUtc.toUtc().add(const Duration(hours: 5, minutes: 30));
  final m = ist.month.toString().padLeft(2, '0');
  final d = ist.day.toString().padLeft(2, '0');
  return '${ist.year}-$m-$d';
}

/// Which milestones this finished activity reaches, given what was already celebrated.
List<Milestone> milestonesFor({
  required ActivityDone done,
  required int activeDays,
  required Set<String> seen,
  required double? previousBest,
  bool firstLampLit = false,
}) {
  final out = <Milestone>[];
  void add(Milestone m) {
    if (!seen.contains(m.name)) out.add(m);
  }

  if (firstLampLit) add(Milestone.firstLamp);
  if (activeDays >= 7) {
    add(Milestone.activeDays7);
  } else if (activeDays >= 3) {
    add(Milestone.activeDays3);
  }
  final c = done.correct;
  final n = done.total;
  // A personal best needs a real set (5 or more questions) and a real earlier score to beat. It may repeat,
  // so it is not limited by [seen].
  if (c != null &&
      n != null &&
      n >= quickQuestionCount &&
      previousBest != null) {
    if (c / n > previousBest && c > 0) out.add(Milestone.personalBest);
  }
  if (done.hardCorrect > 0) add(Milestone.hardQuestion);
  return out;
}

/// The new best score after [done], or the old one.
double? bestAfter(double? previous, ActivityDone done) {
  final c = done.correct;
  final n = done.total;
  if (c == null || n == null || n < quickQuestionCount) return previous;
  final score = c / n;
  return previous == null || score > previous ? score : previous;
}
