// Study Timer (BOLT-0134): focus sessions with Pomodoro or stopwatch, app blocking on Android, subject stats,
// a daily planner, exam countdowns, and squad accountability.
import 'dart:async';

import '../common/feedback.dart';
import '../study_map/application/study_providers.dart'
    show mainExamCodeProvider, studyMapProvider;
import '../tracks/application/tracks_provider.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

import '../common/ports.dart';
import '../limits/pro_upsell.dart' show StudyBusyScope;
import '../feed/presentation/share_with_mates.dart';
import 'focus_apps.dart';
import 'focus_blocker.dart';
import 'focus_engine.dart';
import 'focus_permissions.dart';

import 'package:camera/camera.dart' show CameraController;

import 'cam_focus.dart';
import '../calendar/calendar.dart';
import '../squad/presentation/rooms_screens.dart' show RoomsPanel;
import '../engage/application/engage_providers.dart';
import '../engage/domain/engage_rules.dart';
import '../engage/presentation/next_step_panel.dart';
import '../engage/presentation/notify_explainer.dart';

/// Fallback subjects when the learner's exam syllabus is not loaded yet or is offline. Any subject can be typed.
const focusSubjects = [
  'General Studies',
  'Aptitude',
  'Reasoning',
  'English',
  'Current Affairs',
];

/// Subjects of the learner's main exam, taken from its syllabus; [focusSubjects] while that is unavailable.
final focusSubjectsProvider = FutureProvider.autoDispose<List<String>>((
  ref,
) async {
  try {
    final code = await ref.watch(mainExamCodeProvider.future);
    if (code == null) return focusSubjects;
    final map = await ref.watch(studyMapProvider(code).future);
    final names = [
      for (final s in map.subjects)
        if (s.name.trim().isNotEmpty) s.name.trim(),
    ];
    return names.isEmpty ? focusSubjects : names;
  } catch (_) {
    return focusSubjects;
  }
});

final focusStatsProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, String>(
      (ref, unit) => ref.watch(hmApiProvider).focusStats(unit),
    );

final currentFocusProvider = FutureProvider.autoDispose<Map<String, dynamic>?>(
  (ref) => ref.watch(hmApiProvider).currentFocus(),
);

final focusTasksProvider = FutureProvider.autoDispose
    .family<List<Map<String, dynamic>>, String?>(
      (ref, day) => ref.watch(hmApiProvider).focusTasks(day: day),
    );

int _int(Object? v) => v is int ? v : 0;

/// Study Timer home: exam countdown, today's progress, start a session, today's plan, links to stats and squads.
class FocusHome extends ConsumerStatefulWidget {
  const FocusHome({
    super.key,
    required this.onStartSession,
    required this.onResume,
    required this.onOpenStats,
    required this.onOpenPlanner,
    required this.onOpenSquads,
    required this.onOpenAllowedApps,
    this.onOpenReminders,
  });

  final void Function(Map<String, dynamic> session, bool blockApps)
  onStartSession;
  final void Function(Map<String, dynamic> session) onResume;
  final VoidCallback onOpenStats;
  final VoidCallback onOpenPlanner;
  final VoidCallback onOpenSquads;
  final VoidCallback onOpenAllowedApps;

  /// Opens the daily study reminder setting (Alert settings).
  final VoidCallback? onOpenReminders;

  @override
  ConsumerState<FocusHome> createState() => _FocusHomeState();
}

class _FocusHomeState extends ConsumerState<FocusHome> {
  String _subject = focusSubjects.first;
  bool _subjectPicked = false;
  String _mode = 'pomodoro';
  int _minutes = 50;
  bool _busy = false;
  bool _roomMode = false;

  void _refresh() {
    ref.invalidate(focusStatsProvider('day'));
    ref.invalidate(currentFocusProvider);
    ref.invalidate(focusTasksProvider(null));
  }

  Future<void> _customSubject() async {
    final s = await showDialog<String>(
      context: context,
      builder: (_) => const _TextPrompt(
        title: 'Subject',
        hint: 'For example: Indian National Movement',
      ),
    );
    if (s != null && s.trim().length >= 2) {
      setState(() {
        _subject = s.trim();
        _subjectPicked = true;
      });
    }
  }

  /// Checks Android permissions for blocking, explaining each one first. True when blocking can run.
  Future<bool> _ensureBlocking() async {
    final blocker = ref.read(focusBlockerProvider);
    if (!blocker.isSupported) return false;
    if (!await blocker.hasUsageAccess() &&
        (!mounted ||
            !await explainFocusPermission(
              context,
              FocusPermission.usageAccess,
            ))) {
      return false;
    }
    if (!await blocker.canDrawOverlays() &&
        (!mounted ||
            !await explainFocusPermission(context, FocusPermission.overlay))) {
      return false;
    }
    ref.invalidate(blockingReadinessProvider);
    return true;
  }

  Future<void> _start() async {
    if (_busy) return;
    final prefs = ref.read(focusPrefsProvider).value ?? FocusPrefs.empty;
    final block = prefs.blockApps && ref.read(focusBlockerProvider).isSupported;
    if (block && !await _ensureBlocking()) return;
    setState(() => _busy = true);
    final messenger = HmToast.of(context);
    try {
      final s = await ref
          .read(hmApiProvider)
          .startFocus(subject: _subject, mode: _mode, plannedMinutes: _minutes);
      if (!mounted) return;
      widget.onStartSession(s, block);
      _refresh();
    } on Object catch (e) {
      messenger.failure(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final today = ref.watch(focusStatsProvider('day'));
    final current = ref.watch(currentFocusProvider);
    final tasks = ref.watch(focusTasksProvider(null));
    final subjects = ref.watch(focusSubjectsProvider).value ?? focusSubjects;
    if (!_subjectPicked && subjects.isNotEmpty) _subject = subjects.first;
    final blocker = ref.watch(focusBlockerProvider);
    final s = today.value;
    final todaySec = _int(s?['todaySeconds']);
    final goal = _int(s?['goalMinutes']) == 0 ? 600 : _int(s?['goalMinutes']);
    final exams = [
      for (final e in (s?['exams'] as List? ?? const []))
        if (e is Map && e['daysLeft'] is int && (e['daysLeft'] as int) >= 0) e,
    ];
    final running = current.value;
    return HmScreen(
      title: 'Study',
      actions: [
        IconButton(
          key: const Key('focus-stats'),
          tooltip: 'Stats',
          icon: const Icon(Icons.bar_chart_rounded),
          onPressed: widget.onOpenStats,
        ),
      ],
      body: RefreshIndicator(
        onRefresh: () async => _refresh(),
        child: ListView(
          padding: const EdgeInsets.all(HmSpace.lg),
          children: [
            SegmentedButton<bool>(
              key: const Key('study-segments'),
              segments: const [
                ButtonSegment(
                  value: false,
                  label: Text('Solo timer'),
                  icon: Icon(Icons.timer_outlined),
                ),
                ButtonSegment(
                  value: true,
                  label: Text('Study room'),
                  icon: Icon(Icons.groups_2_outlined),
                ),
              ],
              selected: {_roomMode},
              showSelectedIcon: false,
              onSelectionChanged: (v) => setState(() => _roomMode = v.first),
            ),
            const SizedBox(height: HmSpace.md),
            if (_roomMode) ...[
              const RoomsPanel(inline: true),
              const SizedBox(height: HmSpace.md),
              HmSecondaryButton(
                key: const Key('study-squads'),
                label: 'Squads and hours board',
                onPressed: widget.onOpenSquads,
              ),
            ] else ...[
              if (running != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: HmSpace.md),
                  child: HmCard(
                    key: const Key('focus-resume'),
                    highlighted: true,
                    onTap: () => widget.onResume(running),
                    child: Row(
                      children: [
                        const Icon(Icons.timer_rounded),
                        const SizedBox(width: HmSpace.md),
                        Expanded(
                          child: Text(
                            'A ${running['subject']} session is running. Tap to go back to it.',
                            style: text.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              HmBentoGrid(
                children: [
                  HmBentoTile(
                    span: 2,
                    eyebrow: 'Today',
                    child: Row(
                      children: [
                        HmRing(
                          key: const Key('focus-today-ring'),
                          value: (todaySec / (goal * 60))
                              .clamp(0, 1)
                              .toDouble(),
                          size: 96,
                          semanticLabel:
                              'Today ${hoursText(todaySec)} of $goal minutes goal',
                          center: Text(
                            hoursText(todaySec),
                            style: text.titleMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(width: HmSpace.lg),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                todaySec >= goal * 60
                                    ? 'Goal reached today'
                                    : 'Daily goal: ${hoursText(goal * 60)}',
                                style: text.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 4),
                              TextButton(
                                key: const Key('focus-goal'),
                                onPressed: () async {
                                  final m = await showDialog<int>(
                                    context: context,
                                    builder: (_) => _GoalDialog(initial: goal),
                                  );
                                  if (m == null) return;
                                  await ref.read(hmApiProvider).setFocusGoal(m);
                                  ref.invalidate(focusStatsProvider('day'));
                                },
                                child: const Text('Change goal'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  for (final e in exams.take(2))
                    HmBentoTile(
                      eyebrow:
                          '${examName(e['examCode'])}${e['isMain'] == true ? '' : ' (other)'}',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'D-${e['daysLeft']}',
                            style: text.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text('Exam ${e['examDate']}', style: text.bodySmall),
                          if (DateTime.tryParse('${e['examDate']}') != null)
                            AddToCalendarButton(
                              key: Key('focus-exam-cal-${e['examCode']}'),
                              fileName: '${e['examCode']}-exam.ics',
                              events: () => [examCalendarEvent(e)],
                            ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: HmSpace.lg),
              const HmSectionTitle('Start a focus session'),
              Wrap(
                spacing: HmSpace.xs,
                runSpacing: HmSpace.xs,
                children: [
                  for (final sub in {...subjects, _subject})
                    ChoiceChip(
                      key: Key('focus-subject-$sub'),
                      label: Text(sub),
                      selected: _subject == sub,
                      onSelected: (_) => setState(() {
                        _subject = sub;
                        _subjectPicked = true;
                      }),
                    ),
                  ActionChip(
                    key: const Key('focus-subject-other'),
                    avatar: const Icon(Icons.add, size: 18),
                    label: const Text('Other'),
                    onPressed: _customSubject,
                  ),
                ],
              ),
              const SizedBox(height: HmSpace.md),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'pomodoro',
                    label: Text('Pomodoro'),
                    icon: Icon(Icons.local_fire_department_outlined),
                  ),
                  ButtonSegment(
                    value: 'stopwatch',
                    label: Text('Stopwatch'),
                    icon: Icon(Icons.timer_outlined),
                  ),
                ],
                selected: {_mode},
                showSelectedIcon: false,
                onSelectionChanged: (s) => setState(() => _mode = s.first),
              ),
              if (_mode == 'pomodoro') ...[
                const SizedBox(height: HmSpace.sm),
                Text(
                  '25 minutes of focus, then a break',
                  style: text.bodySmall?.copyWith(color: p.textMuted),
                ),
                Wrap(
                  spacing: HmSpace.sm,
                  children: [
                    for (final m in const [5, 10, 15, 20])
                      ChoiceChip(
                        key: Key('focus-break-$m'),
                        label: Text('$m min break'),
                        selected:
                            (ref.watch(focusPrefsProvider).value ??
                                    FocusPrefs.empty)
                                .breakMinutes ==
                            m,
                        onSelected: (_) async {
                          final cur =
                              ref.read(focusPrefsProvider).value ??
                              FocusPrefs.empty;
                          await ref
                              .read(focusPrefsProvider.notifier)
                              .save(cur.copyWith(breakMinutes: m));
                        },
                      ),
                  ],
                ),
              ],
              const SizedBox(height: HmSpace.md),
              Text(
                'Focus time: ${hoursText(_minutes * 60)}',
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              Slider(
                key: const Key('focus-minutes'),
                value: _minutes.toDouble(),
                min: 15,
                max: 900,
                divisions: 59,
                label: hoursText(_minutes * 60),
                onChanged: (v) => setState(() => _minutes = v.round()),
              ),
              if (blocker.isSupported)
                Padding(
                  padding: const EdgeInsets.only(bottom: HmSpace.md),
                  child: FocusBlockingCard(
                    onOpenAllowedApps: widget.onOpenAllowedApps,
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(bottom: HmSpace.sm),
                  child: Text(
                    'Blocking other apps works in the Android app. Here, keep HeyMey open while you study.',
                    style: text.bodySmall?.copyWith(color: p.textMuted),
                  ),
                ),
              HmPrimaryButton(
                key: const Key('focus-start'),
                label: 'Start focus',
                icon: Icons.play_arrow_rounded,
                busy: _busy,
                onPressed: _busy || running != null ? null : _start,
              ),
              const SizedBox(height: HmSpace.lg),
              HmSectionTitle(
                "Today's plan",
                trailing: TextButton(
                  key: const Key('focus-open-planner'),
                  onPressed: widget.onOpenPlanner,
                  child: const Text('Open planner'),
                ),
              ),
              tasks.when(
                loading: () => const HmSkeletonList(label: 'Loading plan'),
                error: (e, _) => HmErrorView(
                  message: messageOf(e),
                  onRetry: () => ref.invalidate(focusTasksProvider(null)),
                ),
                data: (list) => list.isEmpty
                    ? Text(
                        'Nothing planned yet. Add topics in the planner.',
                        style: text.bodyLarge?.copyWith(color: p.textMuted),
                      )
                    : Column(
                        children: [
                          for (final t in list.take(5))
                            CheckboxListTile(
                              key: Key('home-task-${t['id']}'),
                              contentPadding: EdgeInsets.zero,
                              value: t['done'] == true,
                              title: Text('${t['title']}'),
                              subtitle: t['subject'] == null
                                  ? null
                                  : Text('${t['subject']}'),
                              onChanged: (v) async {
                                await ref
                                    .read(hmApiProvider)
                                    .updateFocusTask(
                                      '${t['id']}',
                                      done: v ?? false,
                                    );
                                ref.invalidate(focusTasksProvider(null));
                              },
                            ),
                        ],
                      ),
              ),
              const SizedBox(height: HmSpace.md),
              HmSecondaryButton(
                key: const Key('focus-open-squads'),
                label: 'Study with your squad',
                icon: Icons.groups_rounded,
                onPressed: widget.onOpenSquads,
              ),
              if (widget.onOpenReminders != null)
                ListTile(
                  key: const Key('focus-reminders'),
                  contentPadding: EdgeInsets.zero,
                  minTileHeight: 56,
                  leading: const Icon(Icons.alarm_rounded),
                  title: const Text('Daily study reminder'),
                  subtitle: const Text(
                    'Pick the time HeyMey reminds you to study.',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: widget.onOpenReminders,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The running session: big timer, Pomodoro breaks, pause, and end. Starts and stops app blocking on Android.
class FocusRunScreen extends ConsumerStatefulWidget {
  const FocusRunScreen({
    super.key,
    required this.session,
    required this.blockApps,
    required this.onDone,
  });
  final Map<String, dynamic> session;
  final bool blockApps;
  final VoidCallback onDone;

  @override
  ConsumerState<FocusRunScreen> createState() => _FocusRunScreenState();
}

class _FocusRunScreenState extends ConsumerState<FocusRunScreen>
    with WidgetsBindingObserver {
  late final FocusEngine _engine;
  Timer? _timer;
  StreamSubscription<String>? _blockedSub;
  bool _finishing = false;
  bool _blocking = false;

  String get _id => '${widget.session['id']}';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final started =
        DateTime.tryParse('${widget.session['startedAt']}') ?? DateTime.now();
    _engine = FocusEngine(
      mode: '${widget.session['mode']}',
      plannedMinutes: _int(widget.session['plannedMinutes']),
      startedAt: started,
      breakMinutes:
          ref.read(focusPrefsProvider).value?.breakMinutes ??
          FocusPrefs.defaultBreakMinutes,
    );
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    _startBlocking();
  }

  Future<void> _startBlocking() async {
    if (!widget.blockApps) return;
    final blocker = ref.read(focusBlockerProvider);
    final started =
        DateTime.tryParse('${widget.session['startedAt']}') ?? DateTime.now();
    // Planned focus plus Pomodoro breaks, so blocking covers the whole session.
    final breaks = _engine.mode == 'pomodoro'
        ? (_engine.plannedMinutes ~/ 25) * 5
        : 0;
    final ends = started.add(
      Duration(minutes: _engine.plannedMinutes + breaks + 1),
    );
    final blocked = await blockedForSession(ref);
    if (!mounted) return;
    _blocking = await blocker.start(
      blocked: blocked,
      endsAt: ends,
      subject: '${widget.session['subject']}',
    );
    _blockedSub = blocker.blocked.listen((label) {
      if (!mounted) return;
      HmToast.of(context).show(
        '$label is closed during focus. Back to ${widget.session['subject']}!',
      );
    });
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Leaving the app while focusing counts as an interruption (it is not time taken away).
    if (state == AppLifecycleState.paused &&
        _engine.phase == FocusPhase.focus) {
      _engine.interruptions++;
    }
    // The study mirror never runs in the background.
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      _camOff();
    }
  }

  CameraController? _cam;
  bool _camBusy = false;

  void _camOff() {
    final c = _cam;
    if (c == null) return;
    _cam = null;
    if (mounted) setState(() {});
    c.dispose();
  }

  Future<void> _toggleCam() async {
    if (_cam != null) return _camOff();
    if (_camBusy) return;
    if (!await explainCamFocus(context) || !mounted) return;
    setState(() => _camBusy = true);
    final messenger = HmToast.of(context);
    try {
      final c = await ref.read(studyMirrorCameraProvider).open();
      if (!mounted) {
        await c?.dispose();
        return;
      }
      if (c == null) {
        messenger.show(
          'No camera found on this device.',
          kind: HmToastKind.warning,
        );
      }
      setState(() => _cam = c);
    } on Object {
      messenger.show(
        'The camera could not start. Check that HeyMey may use the camera.',
        kind: HmToastKind.permission,
      );
    } finally {
      if (mounted) setState(() => _camBusy = false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _blockedSub?.cancel();
    _cam?.dispose();
    _cam = null;
    if (_blocking) ref.read(focusBlockerProvider).stop();
    super.dispose();
  }

  void _tick() {
    if (!mounted) return;
    final done = _engine.tick(DateTime.now());
    setState(() {});
    if (done) _finish(completed: true);
  }

  Future<void> _finish({required bool completed}) async {
    if (_finishing) return;
    _finishing = true;
    final now = DateTime.now();
    _engine.end(now);
    _timer?.cancel();
    _camOff();
    if (_blocking) {
      await ref.read(focusBlockerProvider).stop();
      _blocking = false;
    }
    final messenger = HmToast.of(context);
    try {
      final r = await ref
          .read(hmApiProvider)
          .finishFocus(
            _id,
            focusSeconds: _engine.focusSeconds(now),
            breakSeconds: _engine.breakSeconds(now),
            interruptions: _engine.interruptions,
            completed: completed,
          );
      ref.invalidate(focusStatsProvider('day'));
      ref.invalidate(currentFocusProvider);
      if (!mounted) return;
      final focus = _int(r['focusSeconds']);
      final breaks = _int(r['breakSeconds']);
      final done = ActivityDone(
        kind: ActivityKind.focus,
        headline: completed ? 'Session done' : 'Session saved',
        facts: [
          (value: hoursText(focus), label: 'of ${r['subject']}'),
          if (breaks > 0) (value: hoursText(breaks), label: 'of breaks'),
        ],
      );
      // Release 2.3: the same "what next" sheet as every other activity. The timer screen closes first,
      // then the chosen step opens.
      final open = ref.read(routeOpenerProvider);
      if (focus >= 60) await afterWin(context, ref, done);
      if (!mounted) return;
      final picked = await CompletionSheet.show(
        context,
        done: done,
        extra: focus >= 60
            ? ShareWithMatesButton(
                kind: 'study_log',
                body:
                    'Studied ${minutesWords(focus)} of '
                    '${r['subject']}',
              )
            : null,
      );
      final ctx = context;
      widget.onDone();
      // The app's opener uses its router, so it works after this screen has closed.
      if (picked != null) open(ctx, picked.route);
    } on Object catch (e) {
      messenger.failure(e);
      _finishing = false;
      widget.onDone();
    }
  }

  Future<void> _confirmEnd() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => HmDialog(
        title: const Text('End this session?'),
        content: const Text('The time you studied so far is saved.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Keep going'),
          ),
          FilledButton(
            key: const Key('focus-end-confirm'),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('End'),
          ),
        ],
      ),
    );
    if (ok == true) await _finish(completed: false);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final now = DateTime.now();
    final phase = _engine.phase;
    final focus = _engine.focusSeconds(now);
    final progress =
        (_engine.plannedSeconds == 0 ? 0 : focus / _engine.plannedSeconds)
            .clamp(0, 1)
            .toDouble();
    final label = switch (phase) {
      FocusPhase.focus => 'Focus',
      FocusPhase.breakTime => 'Break',
      FocusPhase.paused => 'Paused',
      FocusPhase.done => 'Done',
    };
    return StudyBusyScope(
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _confirmEnd();
        },
        child: Scaffold(
          backgroundColor: phase == FocusPhase.breakTime
              ? p.success.withValues(alpha: 0.12)
              : p.background,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            title: Text('${widget.session['subject']}'),
            leading: IconButton(
              key: const Key('focus-close'),
              tooltip: 'End session',
              icon: const Icon(Icons.close_rounded),
              onPressed: _confirmEnd,
            ),
            actions: [
              IconButton(
                key: const Key('focus-cam'),
                tooltip: _cam == null ? 'Cam focus' : 'Camera off',
                isSelected: _cam != null,
                icon: _camBusy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: HmSpinner(size: 20),
                      )
                    : Icon(
                        _cam == null
                            ? Icons.videocam_outlined
                            : Icons.videocam_off_rounded,
                      ),
                onPressed: _toggleCam,
              ),
            ],
          ),
          extendBodyBehindAppBar: _cam != null,
          body: Stack(
            fit: StackFit.expand,
            children: [
              if (_cam case final cam?)
                StudyMirror(
                  controller: cam,
                  scrim: p.background.withValues(alpha: 0.55),
                ),
              _runBody(context, phase, label, focus, progress, now),
            ],
          ),
        ),
      ),
    );
  }

  Widget _runBody(
    BuildContext context,
    FocusPhase phase,
    String label,
    int focus,
    double progress,
    DateTime now,
  ) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(HmSpace.lg),
            child: Column(
              children: [
                const Spacer(),
                HmTag(label: label, color: p.primary, textColor: p.onPrimary),
                const SizedBox(height: HmSpace.lg),
                HmRing(
                  value: progress,
                  size: 260,
                  stroke: 16,
                  semanticLabel:
                      '$label, ${clockText(_engine.remaining(now))} left',
                  center: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        phase == FocusPhase.paused
                            ? clockText(focus)
                            : clockText(_engine.remaining(now)),
                        key: const Key('focus-clock'),
                        style: text.displaySmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        '${hoursText(focus)} of ${hoursText(_engine.plannedSeconds)}',
                        style: text.bodyMedium?.copyWith(color: p.textMuted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: HmSpace.lg),
                if (_blocking)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.lock_rounded, size: 18),
                      const SizedBox(width: 6),
                      Text('Other apps are blocked', style: text.bodyMedium),
                    ],
                  )
                else if (widget.blockApps)
                  Text(
                    'Blocking could not start. Check the permissions in Settings.',
                    style: text.bodySmall?.copyWith(color: p.error),
                  ),
                const Spacer(),
                if (phase == FocusPhase.breakTime)
                  HmSecondaryButton(
                    key: const Key('focus-skip-break'),
                    label: 'Skip break',
                    onPressed: () =>
                        setState(() => _engine.skipBreak(DateTime.now())),
                  ),
                const SizedBox(height: HmSpace.sm),
                Row(
                  children: [
                    Expanded(
                      child: HmSecondaryButton(
                        key: const Key('focus-pause'),
                        label: phase == FocusPhase.paused ? 'Resume' : 'Pause',
                        icon: phase == FocusPhase.paused
                            ? Icons.play_arrow_rounded
                            : Icons.pause_rounded,
                        onPressed: phase == FocusPhase.done
                            ? null
                            : () => setState(() {
                                final t = DateTime.now();
                                phase == FocusPhase.paused
                                    ? _engine.resume(t)
                                    : _engine.pause(t);
                              }),
                      ),
                    ),
                    const SizedBox(width: HmSpace.sm),
                    Expanded(
                      child: HmPrimaryButton(
                        key: const Key('focus-done'),
                        label: 'Done',
                        icon: Icons.check_rounded,
                        onPressed: _finishing
                            ? null
                            : () => _finish(
                                completed:
                                    focus >= _engine.plannedSeconds * 0.8,
                              ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Daily planner: tasks for a day, with day-by-day navigation.
class PlannerScreen extends ConsumerStatefulWidget {
  const PlannerScreen({super.key});
  @override
  ConsumerState<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends ConsumerState<PlannerScreen> {
  DateTime _day = DateTime.now().toUtc().add(
    const Duration(hours: 5, minutes: 30),
  );
  final _title = TextEditingController();
  String? _subject;

  String get _key => _day.toIso8601String().substring(0, 10);

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final t = _title.text.trim();
    if (t.length < 2) return;
    final messenger = HmToast.of(context);
    try {
      await ref
          .read(hmApiProvider)
          .addFocusTask(title: t, subject: _subject, day: _key);
      _title.clear();
      ref.invalidate(focusTasksProvider(_key));
      ref.invalidate(focusTasksProvider(null));
    } on Object catch (e) {
      messenger.failure(e);
    }
  }

  /// Lays the day's open tasks out as study blocks from a start time the learner picks.
  Future<void> _addDayToCalendar(List<Map<String, dynamic>> list) async {
    final t = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 7, minute: 0),
      helpText: 'When do you start studying?',
    );
    if (t == null || !mounted) return;
    final events = studyBlockEvents(list, startAt: atTime(_key, t));
    await addToCalendar(
      context,
      ref,
      events,
      fileName: 'heymey-plan-$_key.ics',
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final tasks = ref.watch(focusTasksProvider(_key));
    final list = tasks.value ?? const <Map<String, dynamic>>[];
    final done = list.where((t) => t['done'] == true).length;
    return HmScreen(
      title: 'Planner',
      actions: [
        IconButton(
          key: const Key('planner-calendar-feed'),
          tooltip: 'Calendar link (Google Calendar or any calendar)',
          icon: const Icon(Icons.sync_rounded),
          onPressed: () => Navigator.of(context).push<void>(
            MaterialPageRoute(builder: (_) => const CalendarFeedScreen()),
          ),
        ),
        if (list.any((t) => t['done'] != true))
          IconButton(
            key: const Key('planner-calendar'),
            tooltip: 'Add this day to calendar',
            icon: const Icon(Icons.event_available_rounded),
            onPressed: () => _addDayToCalendar(list),
          ),
      ],
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: HmSpace.md),
            child: Row(
              children: [
                IconButton(
                  key: const Key('planner-prev'),
                  tooltip: 'Previous day',
                  icon: const Icon(Icons.chevron_left_rounded),
                  onPressed: () => setState(
                    () => _day = _day.subtract(const Duration(days: 1)),
                  ),
                ),
                Expanded(
                  child: Text(
                    _key,
                    textAlign: TextAlign.center,
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                IconButton(
                  key: const Key('planner-next'),
                  tooltip: 'Next day',
                  icon: const Icon(Icons.chevron_right_rounded),
                  onPressed: () =>
                      setState(() => _day = _day.add(const Duration(days: 1))),
                ),
              ],
            ),
          ),
          if (list.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: HmSpace.lg),
              child: HmProgressBar(
                value: done / list.length,
                semanticLabel: '$done of ${list.length} done',
              ),
            ),
          Expanded(
            child: tasks.when(
              loading: () => const HmLoadingView(),
              error: (e, _) => HmErrorView(
                message: messageOf(e),
                onRetry: () => ref.invalidate(focusTasksProvider(_key)),
              ),
              data: (items) => items.isEmpty
                  ? const HmEmptyView(
                      title: 'Plan your day',
                      message:
                          'Add the topics you want to finish. Tick them off as you go.',
                    )
                  : ListView(
                      padding: const EdgeInsets.all(HmSpace.md),
                      children: [
                        for (final t in items)
                          Dismissible(
                            key: Key('task-${t['id']}'),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: HmSpace.lg),
                              color: p.error.withValues(alpha: 0.2),
                              child: const Icon(Icons.delete_outline_rounded),
                            ),
                            onDismissed: (_) async {
                              await ref
                                  .read(hmApiProvider)
                                  .deleteFocusTask('${t['id']}');
                              ref.invalidate(focusTasksProvider(_key));
                              ref.invalidate(focusTasksProvider(null));
                            },
                            child: CheckboxListTile(
                              value: t['done'] == true,
                              title: Text(
                                '${t['title']}',
                                style: TextStyle(
                                  decoration: t['done'] == true
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              subtitle: t['subject'] == null
                                  ? null
                                  : Text('${t['subject']}'),
                              onChanged: (v) async {
                                await ref
                                    .read(hmApiProvider)
                                    .updateFocusTask(
                                      '${t['id']}',
                                      done: v ?? false,
                                    );
                                ref.invalidate(focusTasksProvider(_key));
                                ref.invalidate(focusTasksProvider(null));
                              },
                            ),
                          ),
                        Text(
                          'Swipe left to delete.',
                          textAlign: TextAlign.center,
                          style: text.bodySmall?.copyWith(color: p.textMuted),
                        ),
                      ],
                    ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(HmSpace.md),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final s
                            in ref.watch(focusSubjectsProvider).value ??
                                focusSubjects)
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(s),
                              selected: _subject == s,
                              onSelected: (v) =>
                                  setState(() => _subject = v ? s : null),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: HmSpace.xs),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: const Key('planner-input'),
                          controller: _title,
                          decoration: const InputDecoration(
                            hintText: 'Add a topic or task',
                          ),
                          onSubmitted: (_) => _add(),
                        ),
                      ),
                      const SizedBox(width: HmSpace.xs),
                      IconButton.filled(
                        key: const Key('planner-add'),
                        tooltip: 'Add',
                        onPressed: _add,
                        icon: const Icon(Icons.add_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TextPrompt extends StatefulWidget {
  const _TextPrompt({required this.title, required this.hint});
  final String title;
  final String hint;
  @override
  State<_TextPrompt> createState() => _TextPromptState();
}

class _TextPromptState extends State<_TextPrompt> {
  final _c = TextEditingController();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HmDialog(
    title: Text(widget.title),
    content: TextField(
      controller: _c,
      autofocus: true,
      maxLength: 40,
      decoration: InputDecoration(hintText: widget.hint),
      onSubmitted: (v) => Navigator.pop(context, v),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _c.text),
        child: const Text('OK'),
      ),
    ],
  );
}

class _GoalDialog extends StatefulWidget {
  const _GoalDialog({required this.initial});
  final int initial;
  @override
  State<_GoalDialog> createState() => _GoalDialogState();
}

class _GoalDialogState extends State<_GoalDialog> {
  late double _v = widget.initial.clamp(15, 900).toDouble();
  @override
  Widget build(BuildContext context) => HmDialog(
    title: const Text('Daily study goal'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          hoursText(_v.round() * 60),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        Slider(
          value: _v,
          min: 15,
          max: 900,
          divisions: 59,
          onChanged: (v) => setState(() => _v = v),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _v.round()),
        child: const Text('Save'),
      ),
    ],
  );
}
