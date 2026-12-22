import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../engage/application/engage_providers.dart' show routeOpenerProvider;
import 'limits_models.dart';
import 'limits_providers.dart';

/// The one Pro sheet for every limit: it says what was used, when it opens, that nothing earned is taken away,
/// and offers "Not now" first and "See Pro" second. No timer, no price, no pressure.
class ProLimitSheet extends StatelessWidget {
  const ProLimitSheet({
    super.key,
    required this.limit,
    required this.onNotNow,
    required this.onSeePro,
  });

  final FeatureLimitView limit;
  final VoidCallback onNotNow;
  final VoidCallback onSeePro;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          key: const Key('pro-limit-sheet'),
          padding: const EdgeInsets.fromLTRB(
            HmSpace.xl,
            HmSpace.sm,
            HmSpace.xl,
            HmSpace.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  LimitsCopy.sheetTitle(limit),
                  style: text.titleLarge,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: HmSpace.sm),
              Text(
                LimitsCopy.sheetBody(limit),
                style: text.bodyLarge?.copyWith(color: context.hm.textMuted),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: HmSpace.xl),
              HmPrimaryButton(
                key: const Key('pro-limit-not-now'),
                label: LimitsCopy.notNow,
                onPressed: onNotNow,
              ),
              const SizedBox(height: HmSpace.sm),
              HmSecondaryButton(
                key: const Key('pro-limit-see-pro'),
                label: LimitsCopy.seePro,
                onPressed: onSeePro,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens [ProLimitSheet] at most once per IST day per feature, and never in the middle of a question.
/// Returns true when the sheet opened. "See Pro" opens the store route through the app's route opener.
Future<bool> showProLimitSheetOnce(
  BuildContext context,
  WidgetRef ref,
  FeatureLimitView limit, {
  bool midQuestion = false,

  /// True when the learner just tapped the thing that is limited, so the answer is owed every time.
  bool force = false,
}) async {
  final seen = ref.read(limitSheetSeenProvider);
  final now = ref.read(clockProvider)();
  final last = await seen.lastDay(limit.feature);
  if (!context.mounted ||
      !(force && !midQuestion) &&
          !shouldShowProSheet(
            shownOnIstDay: last,
            now: now,
            midQuestion: midQuestion,
          )) {
    return false;
  }
  await seen.mark(limit.feature, now);
  if (!context.mounted) return false;
  final open = ref.read(routeOpenerProvider);
  var wantsPro = false;
  await showHmSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (c) => ProLimitSheet(
      limit: limit,
      onNotNow: () => Navigator.of(c).pop(),
      onSeePro: () {
        wantsPro = true;
        Navigator.of(c).pop();
      },
    ),
  );
  if (wantsPro && context.mounted) open(context, '/store');
  return true;
}

/// A quiet "12 of 15 today" line. Shows nothing for Pro, while loading, or when the numbers cannot be read,
/// so a slow network never blocks the screen it sits on.
class UsageLine extends ConsumerWidget {
  const UsageLine({super.key, required this.feature, this.prefix = ''});

  final String feature;
  final String prefix;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final line = LimitsCopy.usageLine(
      ref.watch(myLimitsProvider).value?.of(feature),
    );
    if (line == null) return const SizedBox.shrink();
    return Semantics(
      label: '$prefix$line',
      child: Text(
        '$prefix$line',
        key: Key('usage-$feature'),
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: context.hm.textMuted),
      ),
    );
  }
}

/// Said before a limit is reached: the level gate for free practice. Hidden for Pro and when unknown.
class LevelGateBanner extends ConsumerWidget {
  const LevelGateBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final limits = ref.watch(myLimitsProvider).value;
    if (limits == null) return const SizedBox.shrink();
    final copy = LimitsCopy.levelGateBanner(
      pro: limits.pro,
      level: limits.level,
      levelGate: limits.levelGate,
      practice: limits.of('practice'),
    );
    if (copy == null) return const SizedBox.shrink();
    return Container(
      key: const Key('level-gate-banner'),
      padding: const EdgeInsets.all(HmSpace.md),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(HmRadius.md),
      ),
      child: Text(copy, style: Theme.of(context).textTheme.bodyMedium),
    );
  }
}
