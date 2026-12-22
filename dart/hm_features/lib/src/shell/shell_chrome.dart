import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../social/application/notices_controller.dart'
    show noticeAlerterProvider;

// ------------------------------------------------------------------ unread badges (release 2.1)

/// How often the badges refresh while the app is in the foreground.
const badgesPollEvery = Duration(seconds: 60);

/// Unread counts from `GET /v1/me/badges`. The server caps each at 100, so the app can show "99+".
@immutable
class BadgeCounts {
  const BadgeCounts({this.alerts = 0, this.chats = 0, this.notifications = 0});

  factory BadgeCounts.fromJson(Map<String, dynamic> j) => BadgeCounts(
    alerts: (j['alerts'] as num?)?.toInt() ?? 0,
    chats: (j['chats'] as num?)?.toInt() ?? 0,
    notifications: (j['notifications'] as num?)?.toInt() ?? 0,
  );

  final int alerts;
  final int chats;
  final int notifications;

  static const none = BadgeCounts();
}

/// Polls the badges every [badgesPollEvery] while the app is in the foreground; stops in the background and
/// refreshes at once on return. Offline or failing: keeps the last counts (never invents a number).
class BadgesController extends Notifier<BadgeCounts> {
  Timer? _timer;
  AppLifecycleListener? _life;
  var _looked = false;

  @override
  BadgeCounts build() {
    _start();
    _life = AppLifecycleListener(
      onResume: _start,
      onPause: _stop,
      onHide: _stop,
    );
    ref.onDispose(() {
      _stop();
      _life?.dispose();
    });
    return BadgeCounts.none;
  }

  void _start() {
    _stop();
    unawaited(refresh());
    _timer = Timer.periodic(badgesPollEvery, (_) => refresh());
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> refresh() async {
    try {
      final j = await ref.read(hmApiProvider).myBadges();
      if (!ref.mounted) return;
      final next = BadgeCounts.fromJson(j);
      final before = state.notifications;
      state = next;
      // The first poll records what is already unread; later, a higher count means something new arrived while the
      // app is open, so show it as a notification on the phone.
      final alerter = ref.read(noticeAlerterProvider);
      if (!_looked) {
        _looked = true;
        if (next.notifications > 0) {
          unawaited(alerter.check());
        } else {
          alerter.primeEmpty();
        }
      } else if (next.notifications > before) {
        unawaited(alerter.check());
      }
    } on Object {
      // Keep the last counts; the next poll tries again.
    }
  }

  /// The learner opened Alerts: clear its count now, and tell the server.
  Future<void> alertsSeen() async {
    if (state.alerts == 0) return;
    state = BadgeCounts(chats: state.chats, notifications: state.notifications);
    try {
      final j = await ref.read(hmApiProvider).markBadgesSeen('alerts');
      if (ref.mounted) state = BadgeCounts.fromJson(j);
    } on Object {
      // The next poll brings the server's count back if this did not reach it.
    }
  }
}

final badgesProvider = NotifierProvider<BadgesController, BadgeCounts>(
  BadgesController.new,
);

// ------------------------------------------------------------------ hide on scroll (release 2.1)

/// Whether the top bar and bottom bar are showing. Only Today hides them (while scrolling down); every other
/// main tab keeps them fixed.
class ChromeVisible extends Notifier<bool> {
  @override
  bool build() => true;

  void show() {
    if (!state) state = true;
  }

  void hide() {
    if (state) state = false;
  }
}

final chromeVisibleProvider = NotifierProvider<ChromeVisible, bool>(
  ChromeVisible.new,
);

/// True while Mey travels to the next lamp on the Study Map: both bars slide away so the whole screen is the map,
/// and come back when Mey arrives. Set only by the map, and always cleared when it leaves the screen.
class MapJourney extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool active) {
    if (state != active) state = active;
  }
}

final mapJourneyProvider = NotifierProvider<MapJourney, bool>(MapJourney.new);

/// Hides the chrome while the learner scrolls [child] down and brings it back on scroll up or at the top.
/// Listens only to vertical scrolling of the main list (nested horizontal carousels are ignored).
class HideChromeOnScroll extends ConsumerWidget {
  const HideChromeOnScroll({
    super.key,
    required this.child,
    this.enabled = true,
  });

  final Widget child;
  final bool enabled;

  /// Small scrolls do not toggle the bars.
  static const threshold = 24.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var travelled = 0.0;
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (!enabled || n.metrics.axis != Axis.vertical) return false;
        final chrome = ref.read(chromeVisibleProvider.notifier);
        if (n.metrics.pixels <= n.metrics.minScrollExtent) {
          travelled = 0;
          chrome.show();
          return false;
        }
        if (n is UserScrollNotification) {
          if (n.direction == ScrollDirection.idle) travelled = 0;
          return false;
        }
        if (n is ScrollUpdateNotification && n.dragDetails != null) {
          final delta = n.scrollDelta ?? 0;
          if (delta.sign != travelled.sign) travelled = 0;
          travelled += delta;
          if (travelled > threshold) chrome.hide();
          if (travelled < -threshold) chrome.show();
        }
        return false;
      },
      child: child,
    );
  }
}

/// Slides a bar out of view and gives its space back to the content, or brings it back. Smooth (spring-like
/// ease) normally; instant when the OS asks for reduced motion or Calm/Lite mode is on.
class ChromeSlot extends StatelessWidget {
  const ChromeSlot({
    super.key,
    required this.visible,
    required this.edge,
    required this.child,
  });

  final bool visible;

  /// Which edge the bar leaves through.
  final VerticalDirection edge;
  final Widget child;

  static const duration = Duration(milliseconds: 220);

  @override
  Widget build(BuildContext context) {
    final still = HmModes.reduceMotion(context);
    final d = still ? Duration.zero : duration;
    final up = edge == VerticalDirection.up;
    return ClipRect(
      child: AnimatedAlign(
        duration: d,
        curve: HmMotion.standard,
        alignment: up ? Alignment.bottomCenter : Alignment.topCenter,
        heightFactor: visible ? 1 : 0,
        child: AnimatedSlide(
          duration: d,
          curve: HmMotion.standard,
          offset: visible ? Offset.zero : Offset(0, up ? -1 : 1),
          // Hidden bars are not focusable or read out.
          child: ExcludeFocus(
            excluding: !visible,
            child: ExcludeSemantics(excluding: !visible, child: child),
          ),
        ),
      ),
    );
  }
}

/// A small "Study timer" button over the Today list. It follows the bars: gone while the learner scrolls down,
/// back on scroll up. Still (no slide) under reduce motion, Calm or Lite mode.
class StudyTimerShortcut extends ConsumerWidget {
  const StudyTimerShortcut({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visible = ref.watch(chromeVisibleProvider);
    final still = HmModes.reduceMotion(context);
    final d = still ? Duration.zero : ChromeSlot.duration;
    return Positioned(
      right: HmSpace.lg,
      bottom: HmSpace.lg,
      child: IgnorePointer(
        ignoring: !visible,
        child: AnimatedSlide(
          duration: d,
          curve: Curves.easeOutCubic,
          offset: visible ? Offset.zero : const Offset(0, 2),
          child: AnimatedOpacity(
            duration: d,
            opacity: visible ? 1 : 0,
            child: ExcludeSemantics(
              excluding: !visible,
              child: FloatingActionButton(
                key: const Key('study-timer-shortcut'),
                heroTag: 'study-timer-shortcut',
                tooltip: 'Study',
                onPressed: onPressed,
                child: const Icon(Icons.timer_outlined),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
