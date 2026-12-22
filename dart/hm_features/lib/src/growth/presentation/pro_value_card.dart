import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../limits/pro_promo.dart' show proPromoAllowedProvider;
import '../../store/domain/store_models.dart';
import '../application/pro_nudge_controller.dart';
import '../domain/pro_value.dart';

/// The price in plain terms, from the real one-month price. Shows nothing when the Desk flag is off, when the
/// learner is under 18 or a guest, or when the month price is not below the comparison price in [ProComparison].
class ProValueLine extends ConsumerWidget {
  const ProValueLine({super.key, required this.plans});

  final List<ProPlan> plans;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!(ref.watch(proNudgesEnabledProvider).value ?? false)) {
      return const SizedBox.shrink();
    }
    if (!ref.watch(proPromoAllowedProvider)) return const SizedBox.shrink();
    final line = proValueLine(plans);
    if (line == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: HmSpace.md),
      child: HmCard(
        key: const Key('pro-value-line'),
        child: Text(line, style: Theme.of(context).textTheme.bodyLarge),
      ),
    );
  }
}

/// "Before you pay": shown once per session when the learner is about to pay for the one-month plan and a longer
/// plan is really cheaper per month. Returns true to switch to the longer plan, false to keep one month, and null
/// when the learner closed the sheet (nothing is bought then). Nothing is bought here either way.
Future<bool?> showDownsellStep(
  BuildContext context,
  WidgetRef ref,
  ProDownsell d,
) {
  trackNudge(ref, ProNudgeEv.downsellShown);
  return showHmSheet<bool>(
    context: context,
    builder: (c) {
      final text = Theme.of(c).textTheme;
      return SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            key: const Key('pro-downsell-sheet'),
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
                    d.headline,
                    style: text.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: HmSpace.sm),
                Text(
                  d.line,
                  key: const Key('pro-downsell-line'),
                  style: text.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: HmSpace.xs),
                Text(
                  d.detail,
                  style: text.bodyMedium?.copyWith(color: c.hm.textMuted),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: HmSpace.xl),
                HmPrimaryButton(
                  key: const Key('pro-downsell-switch'),
                  label: 'Choose ${d.months} months',
                  onPressed: () => Navigator.of(c).pop(true),
                ),
                const SizedBox(height: HmSpace.sm),
                HmSecondaryButton(
                  key: const Key('pro-downsell-keep'),
                  label: 'Keep 1 month',
                  onPressed: () => Navigator.of(c).pop(false),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
