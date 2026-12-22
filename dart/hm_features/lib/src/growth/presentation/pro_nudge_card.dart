import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../engage/application/engage_providers.dart'
    show routeOpenerProvider;
import '../../limits/pro_promo.dart' show ProTodayTile;
import '../application/pro_nudge_controller.dart';
import '../domain/earned_moment.dart';

/// The Today slot for Pro. With the Desk flag on it shows the earned-moment card (or nothing); with the flag off
/// it keeps the older quiet Pro tile exactly as before. While the flag is still loading it shows nothing.
class ProNudgeSlot extends ConsumerStatefulWidget {
  const ProNudgeSlot({super.key});

  @override
  ConsumerState<ProNudgeSlot> createState() => _ProNudgeSlotState();
}

class _ProNudgeSlotState extends ConsumerState<ProNudgeSlot> {
  @override
  void initState() {
    super.initState();
    // Today open counts as a study day. It is stored on this phone only.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(proNudgeDataProvider.notifier).markActiveToday();
    });
  }

  @override
  Widget build(BuildContext context) {
    final flag = ref.watch(proNudgesEnabledProvider);
    return switch (flag) {
      AsyncData(:final value) =>
        value ? const ProNudgeCard() : const ProTodayTile(),
      _ => const SizedBox.shrink(),
    };
  }
}

/// One calm card for one earned moment. Mey, one honest sentence, "Not now" first (one tap, remembered) and
/// "See Pro". No price, no timer, no count the learner did not earn.
class ProNudgeCard extends ConsumerStatefulWidget {
  const ProNudgeCard({super.key});

  @override
  ConsumerState<ProNudgeCard> createState() => _ProNudgeCardState();
}

class _ProNudgeCardState extends ConsumerState<ProNudgeCard> {
  EarnedMoment? _shown;
  bool _closed = false;

  @override
  Widget build(BuildContext context) {
    if (_closed) return const SizedBox.shrink();
    if (_shown == null) {
      final moment = ref.watch(proNudgeMomentProvider).value;
      // Only count it as shown when this screen is the one the learner is looking at.
      final visible = ModalRoute.of(context)?.isCurrent ?? true;
      if (moment == null || !visible) return const SizedBox.shrink();
      _shown = moment;
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(proNudgeDataProvider.notifier).markShown(moment.trigger);
        trackNudge(ref, ProNudgeEv.shown, moment.trigger.name);
      });
    }
    final m = _shown!;
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final still = HmModes.reduceMotion(context);
    return Padding(
      padding: const EdgeInsets.only(top: HmSpace.lg),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: still ? 1 : 0, end: 1),
        duration: still ? Duration.zero : const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        builder: (context, v, child) => Opacity(opacity: v, child: child),
        child: HmBentoTile(
          key: const Key('pro-nudge-card'),
          span: 2,
          eyebrow: 'HeyMey Pro',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ExcludeSemantics(
                    child: HmMey(HmPic.meyThumbs, size: 56),
                  ),
                  const SizedBox(width: HmSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            m.title,
                            key: const Key('pro-nudge-title'),
                            style: text.titleMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(height: HmSpace.xs),
                        Text(
                          m.line,
                          key: const Key('pro-nudge-line'),
                          style: text.bodyLarge,
                        ),
                        const SizedBox(height: HmSpace.xs),
                        Text(
                          EarnedMomentCopy.reassurance,
                          style: text.bodyMedium?.copyWith(color: p.textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: HmSpace.md),
              Wrap(
                spacing: HmSpace.sm,
                runSpacing: HmSpace.sm,
                children: [
                  HmPrimaryButton(
                    key: const Key('pro-nudge-not-now'),
                    label: EarnedMomentCopy.notNow,
                    expand: false,
                    onPressed: () {
                      trackNudge(ref, ProNudgeEv.dismissed, m.trigger.name);
                      setState(() => _closed = true);
                      ref.read(proNudgeDataProvider.notifier).dismiss();
                    },
                  ),
                  HmSecondaryButton(
                    key: const Key('pro-nudge-see-pro'),
                    label: EarnedMomentCopy.seePro,
                    expand: false,
                    onPressed: () {
                      trackNudge(ref, ProNudgeEv.opened, m.trigger.name);
                      setState(() => _closed = true);
                      ref.read(routeOpenerProvider)(context, '/store');
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Place this where a locked thing is on screen. It tells the earned-moment engine, on this phone only, that the
/// learner saw it. It draws nothing.
class EarnedSeenMarker extends ConsumerStatefulWidget {
  const EarnedSeenMarker(this.trigger, {super.key});

  final EarnedTrigger trigger;

  @override
  ConsumerState<EarnedSeenMarker> createState() => _EarnedSeenMarkerState();
}

class _EarnedSeenMarkerState extends ConsumerState<EarnedSeenMarker> {
  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) recordEarnedSeen(ref, widget.trigger);
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
