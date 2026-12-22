import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../engage/application/engage_providers.dart'
    show routeOpenerProvider;
import '../../limits/pro_promo.dart'
    show ProLockedHint, proPromoEligibleProvider;
import '../application/pro_nudge_controller.dart';
import '../domain/earned_moment.dart';
import 'pro_nudge_card.dart' show EarnedSeenMarker;

/// A small, non-blocking "See Pro" row under a locked part of a report. It shows only for an adult free learner
/// while the Desk flag `growth.pro_nudges` is on, and it tells the earned-moment engine (on this phone only) that
/// the learner saw the locked part. It never covers the report, never opens a sheet and has no timer.
class ProInlineRow extends ConsumerWidget {
  const ProInlineRow({super.key, required this.trigger, required this.label});

  final EarnedTrigger trigger;

  /// What Pro adds, in the same words as the matching nudge, for example "Pro adds the trend across weeks."
  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(proNudgesEnabledProvider).value ?? false;
    if (!on || !ref.watch(proPromoEligibleProvider)) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EarnedSeenMarker(trigger),
        ProLockedHint(
          label: label,
          onTap: () {
            trackNudge(ref, ProNudgeEv.opened, trigger.name);
            ref.read(routeOpenerProvider)(context, '/store');
          },
        ),
      ],
    );
  }
}
