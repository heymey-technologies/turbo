import 'dart:async';
import 'dart:collection';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../tokens.dart';
import 'mey.dart';

/// The six kinds of feedback (release 2.1, item 11). Each has its own icon, colour, Mey mood and haptic, so a
/// learner can tell them apart without reading, and a screen reader says the kind before the message.
enum HmToastKind {
  success('Done', Icons.check_circle_rounded, HmPic.meyThumbs),
  info('Note', Icons.info_rounded, HmPic.meyPeek),
  warning('Heads up', Icons.warning_amber_rounded, HmPic.meyThink),
  error('Problem', Icons.error_rounded, HmPic.meyPuzzled),
  offline('Offline', Icons.wifi_off_rounded, HmPic.meySleepy),
  permission('Permission needed', Icons.lock_outline_rounded, HmPic.meyThink);

  const HmToastKind(this.spoken, this.icon, this.mey);

  /// Read out before the message, e.g. "Problem: Could not save."
  final String spoken;
  final IconData icon;
  final HmPic mey;
}

/// One message in the queue.
@immutable
class HmToastData {
  const HmToastData({
    required this.kind,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.duration,
  });

  final HmToastKind kind;
  final String message;

  /// A verb, e.g. "Try again" or "Open settings". Shown only with [onAction].
  final String? actionLabel;
  final VoidCallback? onAction;

  /// null picks a length from the kind and whether there is an action.
  final Duration? duration;

  Duration get shownFor =>
      duration ??
      (onAction != null || kind == HmToastKind.error
          ? const Duration(seconds: 6)
          : const Duration(seconds: 4));
}

/// Shows feedback. Use the app-wide [HmToaster] when one is above [context]; otherwise falls back to the nearest
/// [ScaffoldMessenger] with the same look, so screens work in tests and in Desk.
abstract final class HmToast {
  /// Where to show feedback, looked up now so it can be used after an `await` (like ScaffoldMessenger.of).
  static HmToastTarget of(BuildContext context) => HmToastTarget._(
    context.findAncestorStateOfType<_HmToasterState>(),
    ScaffoldMessenger.maybeOf(context),
  );

  static void show(
    BuildContext context,
    String message, {
    HmToastKind kind = HmToastKind.info,
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration,
  }) => of(context).show(
    message,
    kind: kind,
    actionLabel: actionLabel,
    onAction: onAction,
    duration: duration,
  );

  static void success(BuildContext c, String m) =>
      show(c, m, kind: HmToastKind.success);

  static void info(BuildContext c, String m) => show(c, m);

  static void warning(BuildContext c, String m) =>
      show(c, m, kind: HmToastKind.warning);

  static void error(
    BuildContext c,
    String m, {
    String? actionLabel,
    VoidCallback? onAction,
  }) => show(
    c,
    m,
    kind: HmToastKind.error,
    actionLabel: actionLabel,
    onAction: onAction,
  );
}

/// A captured place to show toasts. See [HmToast.of].
class HmToastTarget {
  HmToastTarget._(this._host, this._messenger);

  final _HmToasterState? _host;
  final ScaffoldMessengerState? _messenger;

  void show(
    String message, {
    HmToastKind kind = HmToastKind.info,
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration,
  }) {
    final data = HmToastData(
      kind: kind,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
      duration: duration,
    );
    final host = _host;
    if (host != null && host.mounted) {
      host.enqueue(data);
      return;
    }
    final messenger = _messenger;
    if (messenger == null || !messenger.mounted) return;
    _feedback(data.kind);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.transparent,
          elevation: 0,
          padding: EdgeInsets.zero,
          duration: data.shownFor,
          content: HmToastCard(
            data: data,
            onClose: messenger.hideCurrentSnackBar,
          ),
        ),
      );
  }

  void success(String m) => show(m, kind: HmToastKind.success);
}

void _feedback(HmToastKind kind) {
  switch (kind) {
    case HmToastKind.success:
      unawaited(HapticFeedback.lightImpact());
    case HmToastKind.error:
    case HmToastKind.permission:
      unawaited(HapticFeedback.mediumImpact());
    case HmToastKind.warning:
    case HmToastKind.offline:
      unawaited(HapticFeedback.selectionClick());
    case HmToastKind.info:
      break;
  }
}

/// Put once above the app's routes (in `MaterialApp.builder`). Shows one toast at a time, in order; the next
/// waits until the current one leaves. Swipe sideways or tap the close button to dismiss.
class HmToaster extends StatefulWidget {
  const HmToaster({super.key, required this.child});

  final Widget child;

  @override
  State<HmToaster> createState() => _HmToasterState();
}

class _HmToasterState extends State<HmToaster> {
  final _queue = Queue<HmToastData>();
  HmToastData? _current;
  Timer? _timer;
  int _serial = 0;

  void enqueue(HmToastData data) {
    // The same message twice in a row is noise (a retry that failed again): show it once.
    if (_current?.message == data.message ||
        _queue.any((q) => q.message == data.message)) {
      return;
    }
    _queue.add(data);
    if (_current == null) _next();
  }

  void _next() {
    _timer?.cancel();
    if (!mounted) return;
    if (_queue.isEmpty) {
      setState(() => _current = null);
      return;
    }
    final data = _queue.removeFirst();
    setState(() {
      _current = data;
      _serial++;
    });
    _feedback(data.kind);
    final view = View.maybeOf(context);
    if (view != null) {
      unawaited(
        SemanticsService.sendAnnouncement(
          view,
          '${data.kind.spoken}: ${data.message}',
          Directionality.of(context),
        ),
      );
    }
    _timer = Timer(data.shownFor, _next);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = _current;
    final still = HmModes.reduceMotion(context);
    return Stack(
      children: [
        widget.child,
        Positioned(
          left: HmSpace.md,
          right: HmSpace.md,
          bottom: MediaQuery.paddingOf(context).bottom + HmSpace.xl + 56,
          child: SafeArea(
            top: false,
            child: AnimatedSwitcher(
              duration: still ? Duration.zero : HmMotion.screenTransition,
              reverseDuration: still ? Duration.zero : HmMotion.fast,
              switchInCurve: HmMotion.spring,
              switchOutCurve: HmMotion.standard,
              transitionBuilder: (child, a) => FadeTransition(
                opacity: a,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, 0.3),
                    end: Offset.zero,
                  ).animate(a),
                  child: child,
                ),
              ),
              child: current == null
                  ? const SizedBox.shrink()
                  : Dismissible(
                      key: ValueKey(_serial),
                      direction: DismissDirection.horizontal,
                      onDismissed: (_) => _next(),
                      child: Material(
                        type: MaterialType.transparency,
                        child: HmToastCard(data: current, onClose: _next),
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The toast's card: Mey, the kind's icon and colour, the message, an optional action and a close button.
class HmToastCard extends StatelessWidget {
  const HmToastCard({super.key, required this.data, this.onClose});

  final HmToastData data;
  final VoidCallback? onClose;

  (Color, Color, Color) _colours(HmPalette p) => switch (data.kind) {
    HmToastKind.success => (p.successTint, p.onSuccessTint, p.success),
    HmToastKind.info => (p.infoTint, p.onInfoTint, p.info),
    HmToastKind.warning => (HmTint.amber, p.goldText, p.primary),
    HmToastKind.error => (p.errorTint, p.onErrorTint, p.error),
    HmToastKind.offline => (p.surface2, p.text, p.textMuted),
    HmToastKind.permission => (HmTint.sky, p.onInfoTint, p.steady),
  };

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final (bg, fg, edge) = _colours(p);
    final text = Theme.of(context).textTheme;
    final action = data.onAction;
    return Semantics(
      container: true,
      liveRegion: true,
      label: '${data.kind.spoken}: ${data.message}',
      child: Container(
        key: Key('hm-toast-${data.kind.name}'),
        constraints: const BoxConstraints(maxWidth: 560),
        padding: const EdgeInsets.fromLTRB(
          HmSpace.sm,
          HmSpace.sm,
          HmSpace.xs,
          HmSpace.sm,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(HmRadius.lg),
          border: Border.all(color: edge, width: HmBauhaus.stroke),
          boxShadow: [
            BoxShadow(
              color: p.shadow,
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            ExcludeSemantics(child: HmMey(data.kind.mey, size: 40)),
            const SizedBox(width: HmSpace.sm),
            ExcludeSemantics(
              child: Icon(data.kind.icon, color: edge, size: 20),
            ),
            const SizedBox(width: HmSpace.sm),
            Expanded(
              child: ExcludeSemantics(
                child: Text(
                  data.message,
                  style: text.bodyMedium?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            if (action != null && data.actionLabel != null)
              TextButton(
                key: const Key('hm-toast-action'),
                style: TextButton.styleFrom(
                  foregroundColor: fg,
                  minimumSize: const Size(48, 48),
                  textStyle: const TextStyle(fontWeight: FontWeight.w900),
                ),
                onPressed: () {
                  onClose?.call();
                  action();
                },
                child: Text(data.actionLabel!),
              ),
            if (onClose != null)
              IconButton(
                key: const Key('hm-toast-close'),
                // No tooltip: the toaster sits above the Navigator's Overlay, which tooltips need.
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: Icon(
                  Icons.close_rounded,
                  color: fg,
                  size: 20,
                  semanticLabel: 'Dismiss',
                ),
                onPressed: onClose,
              ),
          ],
        ),
      ),
    );
  }
}
