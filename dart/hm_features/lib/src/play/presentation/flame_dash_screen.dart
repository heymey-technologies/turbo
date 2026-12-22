import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_games/hm_games.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';
import '../../home/presentation/home_shell_parts.dart';
import '../../limits/pro_upsell.dart' show GameActiveScope;
import '../../progress/application/progress_controller.dart';
import '../../study_map/application/study_providers.dart';
import '../application/flame_dash_controller.dart';

const _story = [
  StoryStep(
    HmPic.meyPeek,
    'Meet Flame Dash',
    'Mey runs along a glowing path for 60 seconds. At each gate, tap the lane with the right answer. The questions come from your own exam.',
  ),
  StoryStep(
    HmPic.meyCheer,
    'Same course for everyone',
    'Everyone on your exam gets the same course each day. You get one scored run, then you can practice it as often as you like.',
  ),
];

/// Flame Dash (R31): the daily 60-second run. Skill only, no stake, Points only. The rules card is always on this
/// screen before you start. The server scores the run; this screen records taps and shows what the server sends.
class FlameDashScreen extends ConsumerStatefulWidget {
  const FlameDashScreen({super.key});

  @override
  ConsumerState<FlameDashScreen> createState() => _FlameDashScreenState();
}

class _FlameDashScreenState extends ConsumerState<FlameDashScreen> {
  DashCourse? _course;
  int _offsetMs = 0;
  DashResultView? _result;
  ({String exam, DashCourse course, List<DashChoice> choices})? _unsent;
  bool _busy = false;
  String? _error;

  Future<void> _start(String exam, {bool practice = false}) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final c = await ref
          .read(flameDashRepositoryProvider)
          .start(exam, practice: practice);
      final since = ref.read(clockProvider)().difference(c.startedAt);
      if (!mounted) return;
      setState(() {
        _course = c;
        _result = null;
        _offsetMs = since.inMilliseconds.clamp(0, c.durationMs);
      });
    } on Object catch (e) {
      if (mounted) setState(() => _error = messageOf(e));
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _submit(
    String exam,
    DashCourse course,
    List<DashChoice> choices,
  ) async {
    setState(() {
      _busy = true;
      _error = null;
      _unsent = (exam: exam, course: course, choices: choices);
      _course = null;
    });
    try {
      final r = await ref
          .read(flameDashRepositoryProvider)
          .submit(exam, course, choices);
      ref
        ..invalidate(myProgressProvider)
        ..invalidate(flameDashStateProvider(exam));
      if (mounted) {
        setState(() {
          _result = r;
          _course = null;
          _unsent = null;
        });
      }
    } on Object catch (e) {
      if (mounted) setState(() => _error = messageOf(e));
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _toggleBoard(String exam, bool on) async {
    try {
      await ref.read(flameDashRepositoryProvider).setBoard(optIn: on);
      ref.invalidate(flameDashStateProvider(exam));
    } on Object catch (e) {
      if (mounted) setState(() => _error = messageOf(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final exam = ref.watch(mainExamCodeProvider);
    final course = _course;
    return GameActiveScope(
      child: StoryCoach(
        id: 'flame-dash',
        steps: _story,
        child: Scaffold(
          appBar: AppBar(title: const Text('Flame Dash')),
          body: SafeArea(
            child: course != null
                ? FlameDashPlayer(
                    key: ValueKey(course.digest + course.startedAt.toString()),
                    course: course,
                    startOffsetMs: _offsetMs,
                    onFinished: (choices) =>
                        _submit(exam.value!, course, choices),
                  )
                : exam.when(
                    loading: () =>
                        const HmLoadingView(label: 'Getting your course'),
                    error: (e, _) => HmErrorView(
                      message: messageOf(e),
                      onRetry: () => ref.invalidate(mainExamCodeProvider),
                    ),
                    data: (code) => code == null
                        ? const HmEmptyView(
                            title: 'Pick your exam first',
                            message:
                                'Flame Dash uses questions from your exam. Choose one in your profile.',
                          )
                        : _body(context, code),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, String exam) {
    final unsent = _unsent;
    if (unsent != null) return _unsentView(unsent);
    final r = _result;
    if (r != null) {
      return _ResultView(
        result: r,
        state: ref.watch(flameDashStateProvider(exam)).value,
        onPractice: () => _start(exam, practice: true),
        busy: _busy,
        error: _error,
      );
    }
    return ref
        .watch(flameDashStateProvider(exam))
        .when(
          loading: () => const HmLoadingView(label: 'Getting your course'),
          error: (e, _) => HmErrorView(
            message: messageOf(e),
            onRetry: () => ref.invalidate(flameDashStateProvider(exam)),
          ),
          data: (s) => _stateView(context, exam, s),
        );
  }

  Widget _unsentView(
    ({String exam, DashCourse course, List<DashChoice> choices}) u,
  ) => HmErrorView(
    title: 'Your run is saved on this phone',
    message: _error ?? 'We could not send your run yet.',
    retryLabel: 'Send my run again',
    onRetry: _busy ? null : () => _submit(u.exam, u.course, u.choices),
  );

  Widget _stateView(BuildContext context, String exam, DashStateView s) {
    final played = s.status == 'played' && s.result != null;
    if (played) {
      return _ResultView(
        result: s.result!,
        state: s,
        onPractice: s.asleep ? null : () => _start(exam, practice: true),
        busy: _busy,
        error: _error,
      );
    }
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final blocked = s.asleep
        ? 'Games are sleeping now. They wake up at 5 AM. Study is open.'
        : s.status == 'not_enough_questions'
        ? 'There are not enough questions for your exam yet. Flame Dash will open when there are.'
        : null;
    return ListView(
      padding: const EdgeInsets.all(HmSpace.lg),
      children: [
        const HmMey(HmPic.meyPeek, size: 140),
        const SizedBox(height: HmSpace.md),
        Text(
          'Keep the flame bright',
          textAlign: TextAlign.center,
          style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: HmSpace.xs),
        Text(
          '${s.durationSeconds} seconds with Mey. Tap the right lane at each gate.',
          textAlign: TextAlign.center,
        ),
        if (s.flameTrailToday) ...[
          const SizedBox(height: HmSpace.sm),
          Text(
            'You topped your friends board yesterday, so Mey has a flame trail today.',
            key: const Key('dash-trail'),
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: p.primaryText),
          ),
        ],
        const SizedBox(height: HmSpace.lg),
        _RulesCard(state: s),
        const SizedBox(height: HmSpace.md),
        SwitchListTile(
          key: const Key('dash-board-toggle'),
          contentPadding: EdgeInsets.zero,
          title: const Text('Friends board'),
          subtitle: const Text(
            'Show my score to mates and squad mates who also turned this on. Off until you turn it on. There is no public board.',
          ),
          value: s.boardOptIn,
          onChanged: (v) => _toggleBoard(exam, v),
        ),
        const SizedBox(height: HmSpace.lg),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: HmSpace.sm),
            child: Text(
              _error!,
              key: const Key('dash-error'),
              style: TextStyle(color: p.error),
            ),
          ),
        if (blocked != null)
          Text(
            blocked,
            key: const Key('dash-blocked'),
            textAlign: TextAlign.center,
          )
        else
          HmChunkyButton(
            key: const Key('dash-start'),
            label: s.status == 'in_progress'
                ? 'Continue my run'
                : 'Start my run',
            busy: _busy,
            onPressed: _busy ? null : () => _start(exam),
          ),
      ],
    );
  }
}

class _RulesCard extends StatelessWidget {
  const _RulesCard({required this.state});

  final DashStateView state;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final s = state;
    final lines = [
      'Skill only. There is no luck in it and nothing to pay.',
      'Each right answer scores ${s.correctPoints}. A combo adds ${s.comboBonusPerStep} for each step, up to ${s.comboStepsMax} steps. A quick tap adds up to ${s.speedBonusMax}.',
      'A wrong lane scores 0 for that gate and nothing else happens.',
      'Finish your one scored run today and earn ${s.finishPoints} Points. Points only, never money.',
      'After your run you can practice the same course as often as you like. Practice is not recorded and earns nothing.',
    ];
    return HmCard(
      key: const Key('dash-rules'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'How it works',
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: HmSpace.sm),
          for (final l in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: HmSpace.xs),
              child: Text('• $l', style: text.bodyMedium),
            ),
        ],
      ),
    );
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView({
    required this.result,
    required this.state,
    required this.onPractice,
    required this.busy,
    required this.error,
  });

  final DashResultView result;
  final DashStateView? state;
  final VoidCallback? onPractice;
  final bool busy;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final r = result;
    final pointsLine = r.notCounted
        ? 'This run could not be counted, so there are no Points this time. Your answers are below.'
        : r.practice
        ? 'Practice: not recorded, nothing earned.'
        : r.pointsAwarded > 0
        ? '+${r.pointsAwarded} Points for finishing'
        : 'Run recorded.';
    final board = r.board.isNotEmpty ? r.board : (state?.board ?? const []);
    return ListView(
      key: const Key('dash-result'),
      padding: const EdgeInsets.all(HmSpace.lg),
      children: [
        HmMey(
          r.accuracyPercent >= 50 ? HmPic.meyCheer : HmPic.meyThink,
          size: 120,
        ),
        const SizedBox(height: HmSpace.sm),
        Text(
          '${r.score}',
          key: const Key('dash-score'),
          textAlign: TextAlign.center,
          style: text.displayMedium?.copyWith(fontWeight: FontWeight.w900),
        ),
        Text(
          '${r.correctCount} of ${r.totalGates} right · ${r.accuracyPercent}% · best combo ${r.bestCombo}',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: HmSpace.xs),
        Text(
          pointsLine,
          key: const Key('dash-points-line'),
          textAlign: TextAlign.center,
          style: text.bodyMedium?.copyWith(color: p.textMuted),
        ),
        const SizedBox(height: HmSpace.lg),
        Text(
          'Friends board',
          style: text.titleMedium?.copyWith(fontWeight: FontWeight.w900),
        ),
        if (board.isEmpty)
          Text(
            state?.boardOptIn ?? false
                ? 'No mates have played today yet.'
                : 'Turn on the friends board on the start screen to compare with mates.',
            key: const Key('dash-board-empty'),
          )
        else
          for (final b in board)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(b.isMe ? '${b.displayName} (you)' : b.displayName),
              trailing: Text('${b.score}'),
            ),
        const SizedBox(height: HmSpace.lg),
        Text(
          'Your answers',
          style: text.titleMedium?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: HmSpace.xs),
        for (final g in r.review)
          Padding(
            padding: const EdgeInsets.only(bottom: HmSpace.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(g.prompt, style: text.titleSmall),
                Text(
                  g.correct
                      ? 'Right: ${g.correctText}'
                      : g.chosenLane == null
                      ? 'No answer. The right answer: ${g.correctText}'
                      : 'The right answer: ${g.correctText}',
                  style: text.bodyMedium?.copyWith(
                    color: g.correct ? p.success : p.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (g.explanation.isNotEmpty)
                  Text(
                    g.explanation,
                    style: text.bodySmall?.copyWith(color: p.textMuted),
                  ),
              ],
            ),
          ),
        if (error != null) Text(error!, style: TextStyle(color: p.error)),
        if (onPractice != null && !r.practice)
          HmChunkyButton(
            key: const Key('dash-practice'),
            label: 'Practice this course',
            tone: HmButtonTone.secondary,
            busy: busy,
            onPressed: busy ? null : onPractice,
          ),
        if (onPractice != null && r.practice)
          HmChunkyButton(
            key: const Key('dash-practice'),
            label: 'Practice again',
            tone: HmButtonTone.secondary,
            busy: busy,
            onPressed: busy ? null : onPractice,
          ),
        const SizedBox(height: HmSpace.md),
        Text(
          'A new course opens tomorrow. Come back whenever you like.',
          key: const Key('dash-tomorrow'),
          textAlign: TextAlign.center,
          style: text.bodyMedium?.copyWith(color: p.textMuted),
        ),
      ],
    );
  }
}
