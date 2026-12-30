import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';

import '../router.dart';

/// Notifications for the signed-in learner, above the router so there is exactly one listener: registers this
/// phone, follows token changes, opens the right screen for a tap, and shows a small toast for a push that arrives
/// while the app is open. When the session ends, this phone forgets its token.
///
/// Taps come from two places: notifications this app draws itself (the daily reminder, `PushReceiver.kt`) and those
/// Android draws from a push that carries its own words.
class PushHost extends ConsumerStatefulWidget {
  const PushHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PushHost> createState() => _PushHostState();
}

class _PushHostState extends ConsumerState<PushHost> {
  final _subs = <StreamSubscription<Object?>>[];

  /// Nothing pops up over these: a mock, a check, a practice set or a running focus session.
  static const _quiet = ['/exam-hall', '/check', '/practice', '/focus/run'];
  static const _tabs = {'/today', '/map', '/alerts', '/play'};

  @override
  void initState() {
    super.initState();
    ref.listenManual(sessionProvider, (_, next) {
      switch (next) {
        case SessionStatus.signedIn:
          if (_subs.isEmpty) unawaited(_start());
        case SessionStatus.signedOut:
          _stop();
          unawaited(ref.read(pushTokenSourceProvider).forget());
        case SessionStatus.unknown:
          break;
      }
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  void _stop() {
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    _subs.clear();
  }

  Future<void> _start() async {
    final source = ref.read(pushTokenSourceProvider);
    final device = ref.read(deviceNotificationsProvider);
    final registrar = ref.read(pushRegistrarProvider);
    _subs
      ..add(device.taps.listen(_openOwn))
      ..add(source.opened.listen((m) => _open(m.target, 'push')))
      ..add(source.foreground.listen(_arrived))
      ..add(source.refreshes.listen((t) => unawaited(registrar.register(t))));
    unawaited(registrar.registerIfAvailable());
    final own = await device.takeLaunchRoute();
    if (own != null) _openOwn(own);
    final message = await source.takeLaunchMessage();
    if (message != null) _open(message.target, 'push');
  }

  /// A notification this app drew. PushReceiver marks its routes with `?from=push`.
  void _openOwn(String raw) {
    final route = safePushRoute(raw);
    if (route == null) return;
    _open(route, raw.endsWith('?from=push') ? 'push' : 'reminder');
  }

  String get _path {
    final now = ref.read(routerProvider).routerDelegate.currentConfiguration;
    return now.isEmpty ? '' : now.last.matchedLocation;
  }

  void _open(String route, String source) {
    // Signed out since the tap: it was meant for the last account.
    if (!mounted || _subs.isEmpty) return;
    final router = ref.read(routerProvider);
    // A cold start is still on its way from the splash to the first screen.
    if (const ['', '/loading', '/start'].contains(_path)) {
      late final VoidCallback retry;
      retry = () {
        router.routerDelegate.removeListener(retry);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _open(route, source);
        });
      };
      router.routerDelegate.addListener(retry);
      return;
    }
    track(ref, Ev.notificationOpen, {'source': source});
    if (_path == route || _isHeld) return;
    // Tabs are switched to: a second copy of the tab shell on top of another screen breaks the navigator.
    if (_tabs.contains(route)) {
      router.go(route);
    } else {
      unawaited(router.push(route));
    }
  }

  /// A mock with its clock running and a focus session stay on screen; the alert is waiting in Alerts afterwards.
  bool get _isHeld =>
      _path.startsWith('/focus/run') ||
      (_path.startsWith('/exam-hall') &&
          const {
            ExamPhase.starting,
            ExamPhase.active,
            ExamPhase.submitting,
          }.contains(ref.read(examHallControllerProvider).phase));

  bool get _isQuiet => _quiet.any(_path.startsWith);

  void _arrived(PushMessage m) {
    if (!mounted || _isQuiet) return;
    unawaited(ref.read(badgesProvider.notifier).refresh());
    final words = m.toast;
    final context = rootNavigatorKey.currentContext;
    if (words == null || context == null) return;
    HmToast.show(
      context,
      words,
      actionLabel: 'Open',
      onAction: () => _open(m.target, 'push'),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
