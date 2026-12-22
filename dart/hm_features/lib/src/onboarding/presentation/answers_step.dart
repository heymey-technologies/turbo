import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';

import '../application/onboarding_controller.dart';
import '../domain/avatar_choice.dart';
import '../domain/profile_draft.dart';
import 'onboarding_page.dart';

/// Step 2, one question per screen (BOLT-0121): qualification, community, Tamil medium (Tamil Nadu exams only),
/// then special categories. Mey asks each question; answers are big one-tap cards. "Next" moves on, the last
/// screen checks the picked exams. The only text field is the optional degree subject (§17.1).
class AnswersStep extends ConsumerStatefulWidget {
  const AnswersStep({super.key});

  @override
  ConsumerState<AnswersStep> createState() => _AnswersStepState();
}

class _AnswersStepState extends ConsumerState<AnswersStep> {
  int _page = 0;

  void _back() {
    if (_page == 0) {
      ref.read(onboardingControllerProvider.notifier).back();
    } else {
      setState(() => _page--);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingControllerProvider);
    final c = ref.read(onboardingControllerProvider.notifier);
    final d = state.draft;
    // Community decides the age limit for every exam; Tamil medium (page 2) matters only for Tamil Nadu exams.
    final order = d.askTn ? const [0, 1, 2, 3] : const [0, 1, 3];
    final pages = order.length;
    final page = _page.clamp(0, pages - 1);

    final (title, say, pose, body, ready) = switch (order[page]) {
      0 => (
        'Your studies',
        'Which is the highest you have finished?',
        HmPic.meyThink,
        <Widget>[
          _Options(
            children: [
              for (final q in QualificationChoice.values)
                _Option(
                  key: Key('qualification-${q.wire}'),
                  label: q.label,
                  selected: d.qualification == q,
                  onTap: () => c.setQualification(q),
                ),
            ],
          ),
          if (d.qualification?.asksDegreeSubject ?? false) ...[
            const SizedBox(height: HmSpace.md),
            _DegreePicker(
              key: ValueKey(d.qualification),
              pg: d.qualification == QualificationChoice.pg,
              initial: d.degreeSubject,
              onChanged: c.setDegreeSubject,
            ),
          ],
        ],
        d.qualification != null,
      ),
      1 => (
        d.askTn ? 'Your community' : 'Your category',
        d.askTn
            ? 'Which community are you in? We use it only for age limits and reserved seats.'
            : 'Which category are you in? Some categories get a higher age limit. We use it only for that.',
        HmPic.meyWave,
        <Widget>[
          _Options(
            children: [
              if (d.askTn)
                for (final cm in CommunityChoice.values)
                  _Option(
                    key: Key('community-${cm.wire}'),
                    label: cm.label,
                    hint: cm.meaning,
                    selected: d.community == cm,
                    onTap: () => c.setCommunity(cm),
                  )
              else
                for (final (cm, label, hint) in CommunityChoice.central)
                  _Option(
                    key: Key('community-${cm.wire}'),
                    label: label,
                    hint: hint,
                    selected: d.community == cm,
                    onTap: () => c.setCommunity(cm),
                  ),
              _Option(
                key: const Key('community-skip'),
                label: 'Prefer not to say',
                hint: 'We use the general age limits',
                selected: d.communitySkipped,
                onTap: c.skipCommunity,
              ),
            ],
          ),
        ],
        d.communityAnswered,
      ),
      2 => (
        'Tamil medium',
        'Did you study in Tamil medium (PSTM)? It can give you priority in some posts.',
        HmPic.meyWink,
        <Widget>[
          _Options(
            children: [
              _Option(
                key: const Key('pstm-yes'),
                label: 'Yes',
                selected: d.pstm == true,
                onTap: () => c.setPstm(true),
              ),
              _Option(
                key: const Key('pstm-no'),
                label: 'No',
                selected: d.pstm == false,
                onTap: () => c.setPstm(false),
              ),
            ],
          ),
        ],
        d.pstm != null,
      ),
      _ => (
        'Almost there',
        'Tap any that apply. We use this only to check age relaxations. You can skip this.',
        HmPic.meyCheer,
        <Widget>[
          for (final s in SpecialCategoryChoice.values)
            Padding(
              padding: const EdgeInsets.only(bottom: HmSpace.sm),
              child: _Option(
                key: Key('special-${s.wire}'),
                label: s.label,
                selected: d.specialCategories.contains(s),
                multi: true,
                onTap: () => c.toggleSpecialCategory(s),
              ),
            ),
          const SizedBox(height: HmSpace.lg),
          _PictureChoice(
            choice: state.avatarChoice,
            avatarKey: state.avatarKey,
            onChoose: c.setAvatarChoice,
          ),
        ],
        d.isComplete,
      ),
    };

    final last = page == pages - 1;
    return AnimatedSwitcher(
      duration: HmModes.reduceMotion(context)
          ? Duration.zero
          : const Duration(milliseconds: 240),
      transitionBuilder: (child, a) => FadeTransition(
        opacity: a,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0.06, 0),
            end: Offset.zero,
          ).animate(a),
          child: child,
        ),
      ),
      child: OnboardingPage(
        key: ValueKey(page),
        title: title,
        subtitle: say,
        pose: pose,
        children: [
          // Little dots: which of the four questions this is.
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < pages; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == page ? 22 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i <= page
                        ? context.hm.primary
                        : const Color(0xFFE6DED0),
                    borderRadius: BorderRadius.circular(HmRadius.pill),
                  ),
                ),
            ],
          ),
          const SizedBox(height: HmSpace.lg),
          ...body,
          StepError(state.error),
          const SizedBox(height: HmSpace.xl),
          if (last)
            HmPrimaryButton(
              key: const Key('answers-check'),
              label: 'Check my exams',
              busy: state.busy,
              onPressed: d.isComplete ? c.finishAnswers : null,
            )
          else
            HmPrimaryButton(
              key: const Key('answers-next'),
              label: 'Next',
              onPressed: ready ? () => setState(() => _page = page + 1) : null,
            ),
          const SizedBox(height: HmSpace.sm),
          HmSecondaryButton(label: 'Back', onPressed: _back),
        ],
      ),
    );
  }
}

class _Options extends StatelessWidget {
  const _Options({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final cols = box.maxWidth >= 420 ? 2 : 1;
      final w = (box.maxWidth - HmSpace.sm * (cols - 1)) / cols;
      return Wrap(
        spacing: HmSpace.sm,
        runSpacing: HmSpace.sm,
        children: [for (final c in children) SizedBox(width: w, child: c)],
      );
    },
  );
}

/// A big answer card: white, amber with a tick when chosen.
class _Option extends StatelessWidget {
  const _Option({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.hint,
    this.multi = false,
  });

  final String label;
  final String? hint;
  final bool selected;
  final bool multi;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: selected,
      label: hint == null ? label : '$label, $hint',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(HmRadius.lg),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(
            horizontal: HmSpace.lg,
            vertical: HmSpace.md,
          ),
          decoration: BoxDecoration(
            color: selected ? context.tint(HmTint.amber) : p.surface,
            borderRadius: BorderRadius.circular(HmRadius.lg),
            border: Border.all(
              color: selected ? p.primary : p.outline,
              width: selected ? 2 : 1.5,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (hint != null)
                      Text(
                        hint!,
                        style: text.bodySmall?.copyWith(color: p.textMuted),
                      ),
                  ],
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 160),
                child: Icon(
                  selected
                      ? (multi
                            ? Icons.check_box_rounded
                            : Icons.check_circle_rounded)
                      : (multi
                            ? Icons.check_box_outline_blank_rounded
                            : Icons.radio_button_unchecked_rounded),
                  key: ValueKey(selected),
                  color: selected ? p.primary : p.outline,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// UG or PG: the degree itself (B.Sc., B.E., MCA ...) as one-tap chips, then an optional main subject. Sends
/// "B.Sc. Mathematics" as the degree subject, which is what exam rules ask about.
class _DegreePicker extends StatefulWidget {
  const _DegreePicker({
    super.key,
    required this.pg,
    required this.initial,
    required this.onChanged,
  });

  final bool pg;
  final String? initial;
  final ValueChanged<String> onChanged;

  static const ug = [
    'B.A.', 'B.Sc.', 'B.Com.', 'B.E.', 'B.Tech.', 'BCA', 'BBA', 'B.Ed.', //
    'B.Sc. (Agri)', 'B.Pharm.', 'MBBS', 'LLB', 'B.Lit.', 'Other',
  ];
  static const pgList = [
    'M.A.', 'M.Sc.', 'M.Com.', 'M.E.', 'M.Tech.', 'MCA', 'MBA', 'M.Ed.', //
    'M.Phil.', 'LLM', 'M.Lit.', 'Other',
  ];

  @override
  State<_DegreePicker> createState() => _DegreePickerState();
}

class _DegreePickerState extends State<_DegreePicker> {
  String? _degree;
  late final TextEditingController _subject;

  List<String> get _list => widget.pg ? _DegreePicker.pgList : _DegreePicker.ug;

  @override
  void initState() {
    super.initState();
    var rest = widget.initial ?? '';
    for (final d in _list) {
      if (d != 'Other' && (rest.startsWith('$d ') || rest == d)) {
        _degree = d;
        rest = rest.substring(d.length).trim();
        break;
      }
    }
    _subject = TextEditingController(text: rest);
  }

  @override
  void dispose() {
    _subject.dispose();
    super.dispose();
  }

  void _emit() {
    final degree = _degree == null || _degree == 'Other' ? '' : _degree!;
    widget.onChanged('$degree ${_subject.text.trim()}'.trim());
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.pg ? 'Which postgraduate degree?' : 'Which degree?',
          style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: HmSpace.sm),
        Wrap(
          spacing: HmSpace.sm,
          runSpacing: HmSpace.sm,
          children: [
            for (final d in _list)
              ChoiceChip(
                key: Key('degree-$d'),
                label: Text(d),
                selected: _degree == d,
                showCheckmark: false,
                shape: const StadiumBorder(),
                selectedColor: context.tint(HmTint.amber),
                side: BorderSide(
                  color: _degree == d ? p.primary : p.outline,
                  width: 1.5,
                ),
                onSelected: (_) {
                  setState(() => _degree = d);
                  _emit();
                },
              ),
          ],
        ),
        const SizedBox(height: HmSpace.md),
        TextField(
          key: const Key('degree-subject'),
          controller: _subject,
          maxLength: 60,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: 'Main subject (optional)',
            hintText: 'For example: Mathematics, Computer Science',
            filled: true,
            fillColor: p.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(HmRadius.lg),
            ),
          ),
          onChanged: (_) => _emit(),
        ),
      ],
    );
  }
}

/// Optional: picks the default profile picture. The answer is never saved; only the picture is.
class _PictureChoice extends StatelessWidget {
  const _PictureChoice({
    required this.choice,
    required this.avatarKey,
    required this.onChoose,
  });

  final AvatarChoice? choice;
  final String? avatarKey;
  final ValueChanged<AvatarChoice> onChoose;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      key: const Key('picture-choice'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text('Your profile picture', style: text.titleMedium),
        ),
        const SizedBox(height: HmSpace.xs),
        Text(
          'Optional. We use this only to pick your first picture. '
          'You can change it any time in Profile.',
          style: text.bodyMedium?.copyWith(color: context.hm.textMuted),
        ),
        const SizedBox(height: HmSpace.md),
        Row(
          children: [
            ExcludeSemantics(
              child: HmAvatar(
                key: const Key('picture-preview'),
                avatarKey: avatarKey,
                name: 'You',
                size: 56,
              ),
            ),
            const SizedBox(width: HmSpace.md),
            Expanded(
              child: Text(
                choice == null
                    ? 'No choice yet. You will see your first letter.'
                    : avatarKey == null
                    ? 'You will see your first letter.'
                    : 'This is your first picture.',
                style: text.bodyMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: HmSpace.md),
        _Options(
          children: [
            for (final a in AvatarChoice.values)
              _Option(
                key: Key('picture-${a.name}'),
                label: a.label,
                selected: choice == a,
                onTap: () => onChoose(a),
              ),
          ],
        ),
      ],
    );
  }
}
