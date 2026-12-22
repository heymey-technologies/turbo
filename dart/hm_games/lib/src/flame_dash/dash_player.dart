import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import 'dash_models.dart';

/// Plays one Flame Dash run: a 60-second course with Mey the lamp on a glowing path. Gates arrive with two or three
/// lanes; tap a lane to lock in your answer. The widget only records taps and time. The server holds the right lanes,
/// scores the run and shows the review, so a tap can never be "corrected" here.
///
/// Motion: with Calm Mode, Lite Mode or the OS reduce-motion setting the player is a calm tap-based version (a still
/// background, a slow timer, no particles). Otherwise it draws a parallax path and a particle flame in one
/// [CustomPaint] repainted by a ticker, with no per-frame widget rebuilds.
class FlameDashPlayer extends StatefulWidget {
  const FlameDashPlayer({
    super.key,
    required this.course,
    required this.onFinished,
    this.startOffsetMs = 0,
    this.haptic = _defaultHaptic,
  });

  final DashCourse course;

  /// Called once, when the run time is up, with every tap in gate order.
  final void Function(List<DashChoice> choices) onFinished;

  /// How far into the run we already are (a restored run after a dropped connection).
  final int startOffsetMs;

  /// Replaceable in tests.
  final void Function(bool strong) haptic;

  static void _defaultHaptic(bool strong) => unawaited(
    strong ? HapticFeedback.mediumImpact() : HapticFeedback.selectionClick(),
  );

  @override
  State<FlameDashPlayer> createState() => _FlameDashPlayerState();
}

class _FlameDashPlayerState extends State<FlameDashPlayer>
    with SingleTickerProviderStateMixin {
  late final DashRun _run = DashRun(widget.course);
  final ValueNotifier<int> _elapsed = ValueNotifier<int>(0);
  Ticker? _ticker;
  bool _started = false;
  bool _done = false;
  int _gateKey = -2;
  int _secondKey = -1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _elapsed.value = widget.startOffsetMs;
    // The calm version still keeps time with the ticker, but only wakes the screen five times a second.
    final calm = HmModes.reduceMotion(context);
    var last = -1000;
    _ticker = createTicker((d) {
      final ms = widget.startOffsetMs + d.inMilliseconds;
      if (calm && ms - last < 200 && !_run.isFinished(ms)) return;
      last = ms;
      _advance(ms);
    })..start();
  }

  void _advance(int ms) {
    if (_done) return;
    _elapsed.value = ms;
    if (_run.isFinished(ms)) {
      _done = true;
      _ticker?.stop();
      widget.onFinished(_run.choices);
    }
    final gate = _run.gateAt(ms)?.index ?? -1;
    final second = ms ~/ 1000;
    if (mounted && (gate != _gateKey || second != _secondKey)) {
      setState(() {
        _gateKey = gate;
        _secondKey = second;
      });
    }
  }

  void _tap(String laneId) {
    if (_done || !_run.choose(laneId, _elapsed.value)) return;
    widget.haptic(_run.answeredCount % 3 == 0);
    setState(() {});
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _elapsed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final animated = !HmModes.reduceMotion(context);
    final text = Theme.of(context).textTheme;
    final ms = _elapsed.value;
    final left = ((widget.course.durationMs - ms) / 1000).ceil().clamp(0, 60);
    final gate = _run.gateAt(ms);
    final p = context.hm;
    final hud = Row(
      children: [
        Semantics(
          label: '$left seconds left',
          excludeSemantics: true,
          child: Text(
            '$left s',
            key: const Key('dash-time'),
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
        ),
        const SizedBox(width: HmSpace.md),
        Expanded(
          child: Text(
            '${_run.answeredCount} of ${widget.course.gates.length} locked in',
            key: const Key('dash-progress'),
            textAlign: TextAlign.end,
            style: text.bodyMedium?.copyWith(color: p.textMuted),
          ),
        ),
      ],
    );
    final Widget body;
    if (_run.inCountdown(ms)) {
      body = Center(
        child: Semantics(
          liveRegion: true,
          label: 'Starting in ${_run.countdownNumber(ms)}',
          child: Text(
            '${_run.countdownNumber(ms)}',
            key: const Key('dash-countdown'),
            style: text.displayLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
        ),
      );
    } else if (gate == null) {
      body = Center(
        child: Text(
          'Mey is running on…',
          key: const Key('dash-between'),
          style: text.titleMedium,
        ),
      );
    } else {
      body = _GatePanel(
        key: ValueKey('gate-${gate.index}'),
        gate: gate,
        chosen: _run.laneChosen(gate.index),
        onTap: _tap,
      );
    }

    final layers = <Widget>[
      if (animated)
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              key: const Key('dash-canvas'),
              painter: DashScenePainter(
                _elapsed,
                sky: p.background,
                path: p.gold,
                flame: p.flame,
              ),
            ),
          ),
        )
      else
        Positioned.fill(child: ColoredBox(color: p.background)),
      Positioned(
        left: HmSpace.lg,
        right: HmSpace.lg,
        top: HmSpace.md,
        child: hud,
      ),
      Positioned(
        left: HmSpace.lg,
        right: HmSpace.lg,
        top: HmSpace.xxl + HmSpace.md,
        bottom: HmSpace.md,
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: HmMey(
                _run.answeredCount > 0 ? HmPic.meyCheer : HmPic.meyPeek,
                size: 72,
              ),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    ];
    return Stack(key: const Key('dash-player'), children: layers);
  }
}

class _GatePanel extends StatelessWidget {
  const _GatePanel({
    super.key,
    required this.gate,
    required this.chosen,
    required this.onTap,
  });

  final DashGate gate;
  final String? chosen;
  final void Function(String laneId) onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final big = MediaQuery.textScalerOf(context).scale(16) > 22;
    final lanes = [
      for (final l in gate.lanes)
        _LaneButton(
          lane: l,
          chosen: chosen == l.id,
          locked: chosen != null,
          onTap: () => onTap(l.id),
        ),
    ];
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Semantics(
          header: true,
          child: Text(
            gate.prompt,
            key: const Key('dash-prompt'),
            textAlign: TextAlign.center,
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
        ),
        const SizedBox(height: HmSpace.md),
        if (big)
          Column(
            children: [
              for (final l in lanes)
                Padding(
                  padding: const EdgeInsets.only(bottom: HmSpace.sm),
                  child: l,
                ),
            ],
          )
        else
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < lanes.length; i++) ...[
                  if (i > 0) const SizedBox(width: HmSpace.sm),
                  Expanded(child: lanes[i]),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _LaneButton extends StatelessWidget {
  const _LaneButton({
    required this.lane,
    required this.chosen,
    required this.locked,
    required this.onTap,
  });

  final DashLane lane;
  final bool chosen;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: chosen,
      enabled: !locked,
      label: lane.text,
      excludeSemantics: true,
      onTap: locked ? null : onTap,
      child: GestureDetector(
        key: Key('lane-${lane.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: locked ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.all(HmSpace.md),
          decoration: BoxDecoration(
            color: chosen ? p.primary : p.surface,
            borderRadius: BorderRadius.circular(HmRadius.md),
            border: Border.all(color: chosen ? p.primary : p.outline, width: 2),
          ),
          alignment: Alignment.center,
          child: Text(
            lane.text,
            textAlign: TextAlign.center,
            style: text.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: chosen ? p.onPrimary : p.text,
            ),
          ),
        ),
      ),
    );
  }
}

/// Parallax hills, a glowing path and a particle flame, all derived from the run clock so there is no state to
/// keep and nothing allocated per frame beyond a few paths. Particles are a fixed 14, positioned by sine waves.
class DashScenePainter extends CustomPainter {
  DashScenePainter(
    this.elapsedMs, {
    required this.sky,
    required this.path,
    required this.flame,
  }) : super(repaint: elapsedMs);

  final ValueListenable<int> elapsedMs;
  final Color sky;
  final Color path;
  final Color flame;

  @override
  void paint(Canvas canvas, Size size) {
    final t = elapsedMs.value / 1000.0;
    canvas.drawRect(Offset.zero & size, Paint()..color = sky);
    for (var layer = 0; layer < 3; layer++) {
      final speed = 8.0 + layer * 18.0;
      final shift = (t * speed) % size.width;
      final hills = Paint()
        ..color = Color.lerp(sky, flame, 0.06 + layer * 0.05) ?? sky;
      final base = size.height * (0.55 + layer * 0.1);
      final trail = Path()..moveTo(-shift, size.height);
      for (var x = -shift; x <= size.width * 2; x += 24) {
        trail.lineTo(
          x,
          base - math.sin((x / size.width) * math.pi * 4 + layer) * 14,
        );
      }
      trail
        ..lineTo(size.width * 2, size.height)
        ..close();
      canvas.drawPath(trail, hills);
    }
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.9, size.width, size.height * 0.02),
      Paint()..color = path.withValues(alpha: 0.9),
    );
    final origin = Offset(size.width * 0.12, size.height * 0.2);
    for (var i = 0; i < 14; i++) {
      final life = (t * 1.4 + i / 14) % 1.0;
      final dx = math.sin(t * 3 + i * 1.7) * 6 * life;
      final dy = -life * 36;
      canvas.drawCircle(
        origin.translate(dx, dy),
        (1 - life) * 6 + 1,
        Paint()..color = flame.withValues(alpha: (1 - life) * 0.8),
      );
    }
  }

  @override
  bool shouldRepaint(DashScenePainter old) =>
      old.sky != sky || old.path != path || old.flame != flame;
}
