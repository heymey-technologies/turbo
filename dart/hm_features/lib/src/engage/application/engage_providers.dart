import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../plan/application/plan_controller.dart';
import '../../practice/application/practice_providers.dart';
import '../../profile/application/profile_controller.dart';
import '../../study_map/application/study_providers.dart';
import '../data/engage_store.dart';
import '../domain/engage_rules.dart';
import '../domain/next_action.dart';

// --------------------------------------------------------------------------- navigation

/// Opens an app route such as `/lesson/abc`. The app sets this to its router (go_router `push`); features
/// never import the router themselves.
typedef RouteOpener = void Function(BuildContext context, String route);

final routeOpenerProvider = Provider<RouteOpener>(
  (ref) =>
      (context, route) => Navigator.of(context).pushNamed(route),
);

/// Leaves the current activity and goes back to Today ("Done for today").
final goTodayProvider = Provider<void Function(BuildContext context)>(
  (ref) =>
      (context) => Navigator.of(context).popUntil((r) => r.isFirst),
);

// --------------------------------------------------------------------------- memory

final engageStoreProvider = Provider<EngageStore?>((ref) {
  final id = ref.watch(meProvider.select((m) => m.value?.id));
  return id == null ? null : EngageStore(ref.watch(secureKeyValueProvider), id);
});

/// Keeps [EngageMemory] in step with storage. Every change is written straight away.
class EngageMemoryController extends AsyncNotifier<EngageMemory> {
  @override
  Future<EngageMemory> build() async {
    final store = ref.watch(engageStoreProvider);
    return store == null ? const EngageMemory() : store.read();
  }

  Future<EngageMemory> _current() async {
    final v = state.value;
    if (v != null) return v;
    return future;
  }

  Future<void> _save(EngageMemory m) async {
    state = AsyncData(m);
    await ref.read(engageStoreProvider)?.write(m);
  }

  /// The learner opened an activity they may leave half way.
  Future<void> started(ResumePoint point) async =>
      _save((await _current()).copyWith(resume: () => point));

  /// Progress inside the open activity (question 4 of 10).
  Future<void> progressed(
    String route, {
    required int step,
    required int total,
  }) async {
    final m = await _current();
    final r = m.resume;
    if (r == null || r.route != route) return;
    await _save(
      m.copyWith(
        resume: () => ResumePoint(
          kind: r.kind,
          title: r.title,
          route: r.route,
          at: ref.read(clockProvider)(),
          minutes: r.minutes,
          step: step,
          total: total,
        ),
      ),
    );
  }

  /// Records a finished activity: clears the resume point, counts the day, updates the best score and
  /// returns the milestones to celebrate (each once).
  Future<List<Milestone>> finished(
    ActivityDone done, {
    bool firstLampLit = false,
  }) async {
    final m = await _current();
    final now = ref.read(clockProvider)();
    final days = addActiveDay(m.activeDays, now);
    final reached = milestonesFor(
      done: done,
      activeDays: days.length,
      seen: m.seen,
      previousBest: m.best,
      firstLampLit: firstLampLit,
    );
    final keepResume =
        m.resume != null &&
        done.topicId != null &&
        !m.resume!.route.contains(done.topicId!);
    await _save(
      m.copyWith(
        resume: () => keepResume ? m.resume : null,
        activeDays: days,
        seen: {...m.seen, for (final r in reached) r.name},
        best: () => bestAfter(m.best, done),
      ),
    );
    return reached;
  }

  Future<void> clearResume() async =>
      _save((await _current()).copyWith(resume: () => null));

  Future<void> markNotifyAsked() async =>
      _save((await _current()).copyWith(notifyAsked: true));

  Future<void> setReminder({required bool on, int? minute}) async => _save(
    (await _current()).copyWith(reminderOn: on, reminderMinute: minute),
  );

  /// Remembers a choice to pre-fill next time (session length, mock settings).
  Future<void> remember(String key, String value) async {
    final m = await _current();
    await _save(m.copyWith(choices: {...m.choices, key: value}));
  }
}

final engageMemoryProvider =
    AsyncNotifierProvider<EngageMemoryController, EngageMemory>(
      EngageMemoryController.new,
    );

// --------------------------------------------------------------------------- next action

/// Where suggestions come from. Switch between server and device here only.
abstract interface class NextActionRepository {
  Future<NextActions> next();
}

/// Works the suggestion out on the phone from existing routes: today's plan, the learning path, the relight
/// count and where the learner stopped. Used until `GET /v1/me/next` is live.
class DeviceNextActionRepository implements NextActionRepository {
  DeviceNextActionRepository(this._ref);

  final Ref _ref;

  @override
  Future<NextActions> next() async {
    final now = _ref.read(clockProvider)();
    Future<T?> soft<T>(Future<T> f) async {
      try {
        return await f;
      } on Object {
        return null;
      }
    }

    final exam = await soft(_ref.read(mainExamCodeProvider.future));
    final (today, memory, path, map) = await (
      soft(_ref.read(todayProvider.future)),
      soft(_ref.read(engageMemoryProvider.future)),
      exam == null
          ? Future.value(null)
          : soft(_ref.read(learningPathProvider(exam).future)),
      exam == null
          ? Future.value(null)
          : soft(_ref.read(studyMapProvider(exam).future)),
    ).wait;
    ({String id, String name})? continueTopic;
    final id = path?.continueTopicId;
    if (id != null && map != null) {
      for (final s in map.subjects) {
        for (final t in s.topics) {
          if (t.id == id) continueTopic = (id: t.id, name: t.name);
        }
      }
    }
    return computeNextActions(
      NextActionInputs(
        now: now,
        today: today,
        examCode: exam,
        continueTopic: continueTopic,
        resume: memory?.resume,
      ),
    );
  }
}

/// Asks the server first. When the route is missing (404, not deployed yet) it uses the device rules, so the
/// learner always gets a real suggestion and never a made-up one.
class FallbackNextActionRepository implements NextActionRepository {
  FallbackNextActionRepository(this._fetch, this._device);

  /// `GET /v1/me/next`.
  final Future<Map<String, dynamic>> Function() _fetch;
  final NextActionRepository _device;
  bool _serverMissing = false;

  @override
  Future<NextActions> next() async {
    if (!_serverMissing) {
      try {
        final parsed = NextActions.fromJson(await _fetch());
        if (parsed != null) return parsed;
      } on HmApiException catch (e) {
        if (e.statusCode == 404 || e.statusCode == 405) _serverMissing = true;
      } on Object {
        // Network trouble: the device rules work offline from cached plan data.
      }
    }
    return _device.next();
  }
}

final nextActionRepositoryProvider = Provider<NextActionRepository>(
  (ref) => FallbackNextActionRepository(
    ref.watch(hmApiProvider).getMyNext,
    DeviceNextActionRepository(ref),
  ),
);

final nextActionsProvider = FutureProvider<NextActions>((ref) async {
  // Recompute when the plan or the stop point changes.
  ref.watch(todayProvider);
  ref.watch(engageMemoryProvider.select((m) => m.value?.resume?.route));
  return ref.watch(nextActionRepositoryProvider).next();
});

/// Records a finished activity, celebrates what it reached, then shows the "what next" sheet. Used by every
/// activity that ends without its own result screen; result screens use [NextStepPanel] inline.
Future<List<Milestone>> recordFinished(
  WidgetRef ref,
  ActivityDone done, {
  bool firstLampLit = false,
}) async {
  try {
    final reached = await ref
        .read(engageMemoryProvider.notifier)
        .finished(done, firstLampLit: firstLampLit);
    ref.invalidate(nextActionsProvider);
    return reached;
  } on Object {
    return const [];
  }
}

/// Fire and forget, for callers that cannot await.
void recordFinishedLater(WidgetRef ref, ActivityDone done) =>
    unawaited(recordFinished(ref, done));
