import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

import '../../profile/application/profile_controller.dart';

/// Product analytics on the phone (release 2.3, engagement step 7).
///
/// - Nothing is recorded without the "product research" consent, and nothing at all for an under-18 account
///   (CLAUDE.md §5 rule 3). Turning consent off drops the waiting events.
/// - Events wait in a small queue in secure storage, so they survive being offline or the app closing, and go
///   to the server in batches. The queue is capped; the oldest events are dropped first.
/// - Events carry a name, a time and a few plain properties (screen, kind, count). Never names, emails,
///   free text or question content.
class AnalyticsEvent {
  const AnalyticsEvent(this.name, this.at, [this.props = const {}]);

  final String name;
  final DateTime at;
  final Map<String, Object> props;

  Map<String, Object?> toJson() => {
    'name': name,
    'at': at.toUtc().toIso8601String(),
    if (props.isNotEmpty) 'props': props,
  };

  static AnalyticsEvent? fromJson(Object? j) {
    if (j is! Map) return null;
    final name = j['name'];
    final at = DateTime.tryParse('${j['at']}');
    if (name is! String || at == null) return null;
    final props = j['props'];
    return AnalyticsEvent(name, at, {
      if (props is Map)
        for (final e in props.entries)
          if (e.key is String &&
              (e.value is String || e.value is num || e.value is bool))
            e.key as String: e.value as Object,
    });
  }
}

/// Where batches go. The API sink posts to `POST /v1/me/events`.
abstract interface class AnalyticsSink {
  /// True when the server took the batch. False keeps it queued for later.
  Future<bool> send(List<AnalyticsEvent> batch);
}

class ApiAnalyticsSink implements AnalyticsSink {
  ApiAnalyticsSink(this._api);

  final HmApi _api;

  /// The route is not on this server yet: keep events queued and stop trying until the app restarts.
  bool _missing = false;

  @override
  Future<bool> send(List<AnalyticsEvent> batch) async {
    if (_missing) return false;
    try {
      await _api.sendAnalyticsEvents([for (final e in batch) e.toJson()]);
      return true;
    } on HmApiException catch (e) {
      if (e.statusCode == 404 || e.statusCode == 405) _missing = true;
      // A 400 means the batch itself is bad; sending it again will not help.
      return e.statusCode == 400 || e.statusCode == 422;
    } on Object {
      return false;
    }
  }
}

/// Only these property keys are kept, so free text can never slip in.
const allowedPropKeys = {
  'screen',
  'kind',
  'step',
  'count',
  'minutes',
  'source',
  'result',
  'category',
  'exam',
};

/// Plain event names. Keep the list short; each one answers a product question.
abstract final class Ev {
  static const screen = 'screen_view';
  static const actionStart = 'action_start';
  static const activityDone = 'activity_done';
  static const nextChosen = 'next_chosen';
  static const doneForToday = 'done_for_today';
  static const onboardingStep = 'onboarding_step';
  static const notificationOpen = 'notification_open';
  static const notifyPrompt = 'notify_prompt';
  static const milestone = 'milestone';
  static const search = 'search';
}

class AnalyticsClient {
  AnalyticsClient({
    required SecureKeyValue store,
    required AnalyticsSink sink,
    required DateTime Function() clock,
    required bool Function() allowed,
    this.maxQueue = 500,
    this.batchSize = 50,
  }) : _store = store,
       _sink = sink,
       _clock = clock,
       _allowed = allowed;

  static const storageKey = 'analytics.queue.v1';

  final SecureKeyValue _store;
  final AnalyticsSink _sink;
  final DateTime Function() _clock;
  final bool Function() _allowed;
  final int maxQueue;
  final int batchSize;

  List<AnalyticsEvent>? _queue;
  Future<void>? _flushing;
  Future<void> _writes = Future.value();

  Future<List<AnalyticsEvent>> _load() async {
    if (_queue != null) return _queue!;
    try {
      final raw = await _store.read(storageKey);
      final Object? list = raw == null ? null : jsonDecode(raw);
      _queue = [
        if (list is List)
          for (final j in list) ?AnalyticsEvent.fromJson(j),
      ];
    } on Object {
      _queue = [];
    }
    return _queue!;
  }

  Future<void> _persist() {
    final snapshot = jsonEncode([
      for (final e in _queue ?? const <AnalyticsEvent>[]) e.toJson(),
    ]);
    return _writes = _writes.then((_) async {
      try {
        await _store.write(storageKey, snapshot);
      } on Object {
        // Storage refused; events stay in memory for this run.
      }
    });
  }

  /// Records one event when the learner allowed it. Never throws.
  Future<void> track(
    String name, [
    Map<String, Object> props = const {},
  ]) async {
    if (!_allowed()) return;
    final q = await _load();
    q.add(
      AnalyticsEvent(name, _clock(), {
        for (final e in props.entries)
          if (allowedPropKeys.contains(e.key)) e.key: e.value,
      }),
    );
    if (q.length > maxQueue) q.removeRange(0, q.length - maxQueue);
    await _persist();
    if (q.length >= batchSize) unawaited(flush());
  }

  int get queued => _queue?.length ?? 0;

  /// Sends what is waiting, one batch at a time. Stops at the first batch the server does not take.
  /// A call during a running flush waits for it, then sends what is still waiting.
  Future<void> flush() async {
    while (_flushing != null) {
      await _flushing;
    }
    final run = _flushing = _flush();
    try {
      await run;
    } finally {
      _flushing = null;
    }
  }

  Future<void> _flush() async {
    if (!_allowed()) {
      await clear();
      return;
    }
    final q = await _load();
    while (q.isNotEmpty) {
      final batch = q.take(batchSize).toList();
      if (!await _sink.send(batch)) return;
      q.removeRange(0, batch.length);
      await _persist();
    }
  }

  /// Drops everything waiting (consent withdrawn, sign-out).
  Future<void> clear() async {
    _queue = [];
    await _persist();
  }
}

/// True when this learner allowed product research and is an adult.
final analyticsAllowedProvider = Provider<bool>((ref) {
  // Signed out (onboarding before the account exists): no consent on record yet, so nothing.
  if (ref.watch(sessionProvider) != SessionStatus.signedIn) return false;
  final me = ref.watch(meProvider).value;
  if (me == null || me.isMinor) return false;
  return ref.watch(analyticsConsentProvider).value?.granted ?? false;
});

/// The analytics switch as the server holds it (`/v1/me/analytics-consent`, purpose `product_analytics`).
class AnalyticsConsentState {
  const AnalyticsConsentState({
    required this.granted,
    required this.title,
    required this.description,
  });

  factory AnalyticsConsentState.fromJson(Map<String, dynamic> j) =>
      AnalyticsConsentState(
        granted: j['granted'] == true,
        title: j['title'] is String
            ? j['title'] as String
            : 'Share how you use the app',
        description: j['description'] is String
            ? j['description'] as String
            : '',
      );

  final bool granted;
  final String title;
  final String description;
}

class AnalyticsConsentController extends AsyncNotifier<AnalyticsConsentState> {
  @override
  Future<AnalyticsConsentState> build() async {
    if (ref.watch(sessionProvider) != SessionStatus.signedIn) {
      return const AnalyticsConsentState(
        granted: false,
        title: 'Share how you use the app',
        description: '',
      );
    }
    return AnalyticsConsentState.fromJson(
      await ref.read(hmApiProvider).getAnalyticsConsent(),
    );
  }

  /// Saves the choice. Throws on failure so the caller can say why; the old value stays.
  Future<void> set(bool granted) async {
    final next = AnalyticsConsentState.fromJson(
      await ref.read(hmApiProvider).putAnalyticsConsent(granted: granted),
    );
    state = AsyncData(next);
  }
}

final analyticsConsentProvider =
    AsyncNotifierProvider<AnalyticsConsentController, AnalyticsConsentState>(
      AnalyticsConsentController.new,
    );

final analyticsSinkProvider = Provider<AnalyticsSink>(
  (ref) => ApiAnalyticsSink(ref.watch(hmApiProvider)),
);

final analyticsProvider = Provider<AnalyticsClient>((ref) {
  final client = AnalyticsClient(
    store: ref.watch(secureKeyValueProvider),
    sink: ref.watch(analyticsSinkProvider),
    clock: ref.watch(clockProvider),
    allowed: () => ref.read(analyticsAllowedProvider),
  );
  // Consent withdrawn: drop what is waiting straight away.
  ref.listen(analyticsAllowedProvider, (was, now) {
    if (was == true && !now) unawaited(client.clear());
  });
  return client;
});

/// Shorthand for widgets: `track(ref, Ev.screen, {'screen': 'today'})`.
void track(WidgetRef ref, String name, [Map<String, Object> props = const {}]) {
  try {
    unawaited(ref.read(analyticsProvider).track(name, props));
  } on Object {
    // Analytics must never break a screen.
  }
}

/// Sends a one-time milestone (for example `first_open`). A marker is kept on the device so it never repeats,
/// and nothing is sent or marked unless analytics is allowed (consent given, adult account).
Future<void> trackOnce(
  WidgetRef ref,
  String marker,
  String name, [
  Map<String, Object> props = const {},
]) async {
  try {
    if (!ref.read(analyticsAllowedProvider)) return;
    final store = ref.read(secureKeyValueProvider);
    final key = 'analytics.once.$marker';
    if (await store.read(key) != null) return;
    await store.write(key, '1');
    await ref.read(analyticsProvider).track(name, props);
  } on Object {
    // Analytics must never break a screen.
  }
}
