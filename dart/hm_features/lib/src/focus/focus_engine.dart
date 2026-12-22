/// Pure timer logic for a focus session (BOLT-0134), so it can be tested without widgets.
///
/// Pomodoro: 25 minutes of focus, then a 5-minute break, repeated until the planned focus time is done.
/// Stopwatch: focus until the planned time or until the user ends it. Pausing counts as break time.
/// Time is read from the clock on every tick, so the timer stays right after the phone sleeps.
enum FocusPhase { focus, breakTime, paused, done }

class FocusEngine {
  FocusEngine({
    required this.mode,
    required this.plannedMinutes,
    required DateTime startedAt,
    this.focusBlockMinutes = 25,
    this.breakMinutes = 5,
  }) : _phaseStart = startedAt;

  final String mode; // pomodoro | stopwatch
  final int plannedMinutes;
  final int focusBlockMinutes;
  final int breakMinutes;

  FocusPhase phase = FocusPhase.focus;
  int _focusDone = 0;
  int _breakDone = 0;
  int interruptions = 0;
  DateTime _phaseStart;
  FocusPhase _beforePause = FocusPhase.focus;

  int get plannedSeconds => plannedMinutes * 60;

  int _inPhase(DateTime now) =>
      now.difference(_phaseStart).inSeconds.clamp(0, 1 << 30);

  int focusSeconds(DateTime now) =>
      _focusDone + (phase == FocusPhase.focus ? _inPhase(now) : 0);

  int breakSeconds(DateTime now) =>
      _breakDone +
      (phase == FocusPhase.breakTime || phase == FocusPhase.paused
          ? _inPhase(now)
          : 0);

  /// Seconds left in the current pomodoro block or break, or in the whole plan for the stopwatch.
  int remaining(DateTime now) {
    switch (phase) {
      case FocusPhase.focus:
        final leftPlan = plannedSeconds - focusSeconds(now);
        if (mode != 'pomodoro') return leftPlan.clamp(0, plannedSeconds);
        final block = focusBlockMinutes * 60;
        final inBlock = focusSeconds(now) % block;
        return (block - inBlock).clamp(0, leftPlan.clamp(0, block));
      case FocusPhase.breakTime:
        return (breakMinutes * 60 - _inPhase(now)).clamp(0, breakMinutes * 60);
      case FocusPhase.paused:
      case FocusPhase.done:
        return 0;
    }
  }

  void _close(DateTime now) {
    final s = _inPhase(now);
    if (phase == FocusPhase.focus) _focusDone += s;
    if (phase == FocusPhase.breakTime || phase == FocusPhase.paused) {
      _breakDone += s;
    }
    _phaseStart = now;
  }

  /// Advances phases. Returns true when the plan is complete.
  bool tick(DateTime now) {
    if (phase == FocusPhase.done || phase == FocusPhase.paused) {
      return phase == FocusPhase.done;
    }
    if (focusSeconds(now) >= plannedSeconds) {
      // Count only up to the plan; the extra seconds are not study.
      final over = focusSeconds(now) - plannedSeconds;
      _close(now);
      _focusDone -= over;
      phase = FocusPhase.done;
      return true;
    }
    if (mode == 'pomodoro') {
      if (phase == FocusPhase.focus) {
        final block = focusBlockMinutes * 60;
        final before = _focusDone ~/ block;
        final after = focusSeconds(now) ~/ block;
        if (after > before) {
          _close(now);
          phase = FocusPhase.breakTime;
        }
      } else if (phase == FocusPhase.breakTime &&
          _inPhase(now) >= breakMinutes * 60) {
        _close(now);
        phase = FocusPhase.focus;
      }
    }
    return false;
  }

  void pause(DateTime now) {
    if (phase == FocusPhase.paused || phase == FocusPhase.done) return;
    _close(now);
    _beforePause = phase;
    phase = FocusPhase.paused;
  }

  void resume(DateTime now) {
    if (phase != FocusPhase.paused) return;
    _close(now);
    phase = _beforePause == FocusPhase.breakTime
        ? FocusPhase.breakTime
        : FocusPhase.focus;
  }

  void skipBreak(DateTime now) {
    if (phase != FocusPhase.breakTime) return;
    _close(now);
    phase = FocusPhase.focus;
  }

  void end(DateTime now) {
    if (phase == FocusPhase.done) return;
    _close(now);
    phase = FocusPhase.done;
  }
}

String clockText(int seconds) {
  final s = seconds.clamp(0, 359999);
  final h = s ~/ 3600;
  final m = (s % 3600) ~/ 60;
  final sec = s % 60;
  String two(int v) => v.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(sec)}' : '${two(m)}:${two(sec)}';
}

String hoursText(int seconds) {
  final m = seconds ~/ 60;
  if (m < 60) return '${m}m';
  return '${m ~/ 60}h ${m % 60}m';
}

/// "45 min", "1 h 30 min": for the words of a shared study log.
String minutesWords(int seconds) {
  final m = seconds ~/ 60;
  if (m < 60) return '$m min';
  final rest = m % 60;
  return rest == 0 ? '${m ~/ 60} h' : '${m ~/ 60} h $rest min';
}
