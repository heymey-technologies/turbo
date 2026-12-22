import 'package:flutter/foundation.dart';

import '../../plan/domain/plan_models.dart';

/// What the learner can do next (release 2.3, engagement steps 1 and 2). One primary action, up to two
/// alternatives and a two-minute option, each with a plain reason. Everything here comes from real data: the
/// server's plan, the learning path, the relight queue, or the place this learner stopped on this phone.
enum NextActionKind {
  resume,
  lesson,
  litCheck,
  relight,
  practice,
  quickRecall,
  pyq,
  mock,
  mistakes,
  gold,
  setUpPlan,
  map,
}

@immutable
class NextAction {
  const NextAction({
    required this.kind,
    required this.title,
    required this.reason,
    required this.route,
    this.minutes,
    this.topicId,
  });

  final NextActionKind kind;

  /// The thing itself: a topic name, "Relight 3 lamps", "5 quick questions".
  final String title;

  /// Why this is suggested, in one plain sentence.
  final String reason;

  /// Where it opens, as an app route (`/lesson/<id>`).
  final String route;
  final int? minutes;
  final String? topicId;

  /// The verb for the button: "Continue", "Start", "Relight".
  String get verb => switch (kind) {
    NextActionKind.resume => 'Continue',
    NextActionKind.relight => 'Relight',
    NextActionKind.setUpPlan => 'Set up',
    NextActionKind.map => 'Open',
    NextActionKind.mistakes => 'Review',
    _ => 'Start',
  };

  /// "6 min" or null.
  String? get minutesLabel =>
      minutes == null || minutes! <= 0 ? null : '$minutes min';

  Map<String, Object?> toJson() => {
    'kind': kind.name,
    'title': title,
    'reason': reason,
    'route': route,
    'minutes': minutes,
    'topicId': topicId,
  };

  static NextAction? fromJson(Object? json) {
    if (json is! Map) return null;
    final kind = NextActionKind.values.where((k) => k.name == json['kind']);
    final title = json['title'];
    final topicId = json['topicId'] as String?;
    final route = json['route'] is String
        ? json['route'] as String
        : kind.isEmpty
        ? null
        : routeFor(
            kind.first,
            topicId: topicId,
            examCode: json['examCode'] as String?,
          );
    if (kind.isEmpty || title is! String || route == null) return null;
    if (!route.startsWith('/')) return null;
    return NextAction(
      kind: kind.first,
      title: title,
      reason: json['reason'] is String ? json['reason'] as String : '',
      route: route,
      minutes: (json['minutes'] as num?)?.toInt(),
      topicId: json['topicId'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is NextAction && other.kind == kind && other.route == route;

  @override
  int get hashCode => Object.hash(kind, route);
}

/// Where the suggestion came from. `server` once `GET /v1/me/next` is live; `device` when it is worked out
/// on the phone from the plan, the learning path and the relight queue.
enum NextActionSource { server, device }

@immutable
class NextActions {
  const NextActions({
    required this.primary,
    this.alternatives = const [],
    this.quick,
    this.source = NextActionSource.device,
  });

  final NextAction primary;

  /// At most two, never the same as [primary].
  final List<NextAction> alternatives;

  /// The two-minute option for a low-energy day (five quick questions). Null when there is no exam yet.
  final NextAction? quick;
  final NextActionSource source;

  /// Parses the `GET /v1/me/next` body: `{ primary, alternatives[], quick }`. Null when it is not usable.
  static NextActions? fromJson(Object? json) {
    if (json is! Map) return null;
    final primary = NextAction.fromJson(json['primary']);
    if (primary == null) return null;
    final alts = json['alternatives'];
    return NextActions(
      primary: primary,
      alternatives: [
        if (alts is List)
          for (final a in alts) ?NextAction.fromJson(a),
      ].where((a) => a != primary).take(2).toList(),
      quick: NextAction.fromJson(json['quick']),
      source: NextActionSource.server,
    );
  }
}

/// The place the learner last stopped on this phone (a lesson opened and not finished, a practice set left
/// half way). Saved locally so "Continue" can open exactly that.
@immutable
class ResumePoint {
  const ResumePoint({
    required this.kind,
    required this.title,
    required this.route,
    required this.at,
    this.minutes,
    this.step,
    this.total,
  });

  final NextActionKind kind;
  final String title;
  final String route;
  final DateTime at;
  final int? minutes;

  /// Progress inside the activity, for example question 4 of 10.
  final int? step;
  final int? total;

  Map<String, Object?> toJson() => {
    'kind': kind.name,
    'title': title,
    'route': route,
    'at': at.toUtc().toIso8601String(),
    'minutes': minutes,
    'step': step,
    'total': total,
  };

  static ResumePoint? fromJson(Object? json) {
    if (json is! Map) return null;
    final kind = NextActionKind.values.where((k) => k.name == json['kind']);
    final at = DateTime.tryParse('${json['at']}');
    final title = json['title'];
    final route = json['route'];
    if (kind.isEmpty || at == null || title is! String || route is! String) {
      return null;
    }
    return ResumePoint(
      kind: kind.first,
      title: title,
      route: route,
      at: at,
      minutes: (json['minutes'] as num?)?.toInt(),
      step: (json['step'] as num?)?.toInt(),
      total: (json['total'] as num?)?.toInt(),
    );
  }
}

/// Where a plan item opens. Navigation only; the server chose the item.
String routeForPlanItem(PlanItemView item) {
  final topic = item.topicId;
  final code = item.examCode;
  final exam = code == null ? null : Uri.encodeComponent(code);
  return switch (item.kind) {
    PlanItemKindView.lesson when topic != null => '/lesson/$topic',
    PlanItemKindView.litCheck when topic != null => '/check/$topic/lit',
    PlanItemKindView.gold when topic != null => '/check/$topic/gold',
    PlanItemKindView.relight when topic != null => '/check/$topic/relight',
    PlanItemKindView.relight => '/relight',
    PlanItemKindView.practice when exam != null => Uri(
      path: '/practice/$exam',
      queryParameters: {'topicId': ?topic},
    ).toString(),
    PlanItemKindView.pyq when exam != null => '/pyq/$exam',
    PlanItemKindView.mock => '/exam-hall',
    PlanItemKindView.mistakeReview => '/mistakes',
    _ => '/map',
  };
}

/// Where an action of [kind] opens when the server sends ids and not a route. Null when it cannot open.
String? routeFor(NextActionKind kind, {String? topicId, String? examCode}) {
  final exam = examCode == null ? null : Uri.encodeComponent(examCode);
  return switch (kind) {
    NextActionKind.lesson when topicId != null => '/lesson/$topicId',
    NextActionKind.litCheck when topicId != null => '/check/$topicId/lit',
    NextActionKind.gold when topicId != null => '/check/$topicId/gold',
    NextActionKind.relight when topicId != null => '/check/$topicId/relight',
    NextActionKind.relight => '/relight',
    NextActionKind.practice when exam != null => Uri(
      path: '/practice/$exam',
      queryParameters: {'topicId': ?topicId},
    ).toString(),
    NextActionKind.quickRecall when examCode != null => quickRoute(examCode),
    NextActionKind.pyq when exam != null => '/pyq/$exam',
    NextActionKind.mock => '/exam-hall',
    NextActionKind.mistakes => '/mistakes',
    NextActionKind.setUpPlan => '/plan-setup',
    NextActionKind.map => '/map',
    _ => null,
  };
}

/// The two-minute session: five quick questions from the learner's exam.
String quickRoute(String examCode) =>
    '/practice/${Uri.encodeComponent(examCode)}?size=5';

/// Questions in the two-minute session.
const quickQuestionCount = 5;
