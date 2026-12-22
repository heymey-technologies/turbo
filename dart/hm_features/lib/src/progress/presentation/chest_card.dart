import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';
import '../application/chest_controller.dart';

/// The daily chest on Today (plan v2 section 5). It appears once the server says today's chest
/// is ready (after a check-in or a study task) and stays as a small "opened" note after that.
/// Before that it takes no space: there is nothing to nag about.
class ChestCard extends ConsumerWidget {
  const ChestCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chest = ref.watch(chestProvider).value;
    if (chest == null || chest.status == ChestStatus.studyFirst) {
      return const SizedBox.shrink();
    }
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final light = p.brightness == Brightness.light;
    if (chest.status == ChestStatus.opened) {
      return Padding(
        padding: const EdgeInsets.only(top: HmSpace.lg),
        child: HmCard(
          key: const Key('today-chest-opened'),
          semanticLabel:
              'Daily chest opened. You won ${chest.rewardPoints ?? 0} Points. A new chest comes tomorrow.',
          child: ExcludeSemantics(
            child: Row(
              children: [
                const HmPicture(HmPic.chest, height: 44),
                const SizedBox(width: HmSpace.md),
                Expanded(
                  child: Text(
                    'Chest opened: +${chest.rewardPoints ?? 0} Points. A new one tomorrow.',
                    style: text.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: HmSpace.lg),
      child: HmCard(
        key: const Key('today-chest'),
        color: light ? context.tint(HmTint.amber) : p.surface2,
        onTap: () => showChestSheet(context),
        semanticLabel: 'Your daily chest is ready. Open your chest.',
        child: ExcludeSemantics(
          child: Row(
            children: [
              const HmPicture(HmPic.chest, height: 72),
              const SizedBox(width: HmSpace.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your daily chest',
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: HmSpace.xxs),
                    Text(
                      'You studied today. Open it for a few Points.',
                      style: text.bodyMedium?.copyWith(color: p.textMuted),
                    ),
                    const SizedBox(height: HmSpace.sm),
                    HmPrimaryButton(
                      key: const Key('today-chest-open'),
                      label: 'Open your chest',
                      expand: false,
                      onPressed: () => showChestSheet(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The chest sheet: the public odds, one button to open, then the prize with Mey.
Future<void> showChestSheet(BuildContext context) => showHmSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  backgroundColor: context.hm.surface,
  builder: (_) => const ChestSheet(),
);

class ChestSheet extends ConsumerStatefulWidget {
  const ChestSheet({super.key});

  @override
  ConsumerState<ChestSheet> createState() => _ChestSheetState();
}

class _ChestSheetState extends ConsumerState<ChestSheet> {
  bool _busy = false;
  ChestView? _result;
  String? _error;

  Future<void> _open() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final v = await openTodaysChest(ref);
      if (!mounted) return;
      if (!HmModes.reduceMotion(context)) {
        unawaited(HapticFeedback.mediumImpact());
      }
      setState(() => _result = v);
    } on Object catch (e) {
      if (mounted) setState(() => _error = messageOf(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final chest = _result ?? ref.watch(chestProvider).value;
    final won = _result?.rewardPoints;
    final still = HmModes.reduceMotion(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          kHmScreenPadding,
          0,
          kHmScreenPadding,
          kHmScreenPadding,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: AnimatedSwitcher(
                duration: still ? Duration.zero : HmMotion.pop,
                switchInCurve: HmMotion.spring,
                transitionBuilder: (child, a) =>
                    ScaleTransition(scale: a, child: child),
                child: won == null
                    ? const HmPicture(
                        HmPic.chest,
                        key: ValueKey('closed'),
                        height: 120,
                      )
                    : HmMey(
                        HmMood.wow.pic,
                        key: const ValueKey('open'),
                        size: 120,
                      ),
              ),
            ),
            const SizedBox(height: HmSpace.md),
            Semantics(
              header: true,
              liveRegion: won != null,
              child: Text(
                won == null ? 'Your daily chest' : '+$won Points!',
                key: const Key('chest-sheet-title'),
                textAlign: TextAlign.center,
                style: text.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(height: HmSpace.xs),
            Text(
              won == null
                  ? 'One chest a day after you study. What is inside is decided by the odds below.'
                  : 'Added to your Points. Come back tomorrow for the next one.',
              textAlign: TextAlign.center,
              style: text.bodyLarge?.copyWith(color: p.textMuted),
            ),
            if (chest != null && chest.odds.isNotEmpty) ...[
              HmSection(
                title: 'What can be inside',
                subtitle: 'Points only. Never money or Sparks.',
                child: Container(
                  key: const Key('chest-odds'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: HmSpace.lg,
                    vertical: HmSpace.sm,
                  ),
                  decoration: BoxDecoration(
                    color: p.surface2,
                    borderRadius: BorderRadius.circular(HmRadius.lg),
                  ),
                  child: Column(
                    children: [
                      for (final o in chest.odds)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: HmSpace.xs,
                          ),
                          child: Row(
                            children: [
                              const HmPicture(HmPic.coin, height: 22),
                              const SizedBox(width: HmSpace.sm),
                              Expanded(
                                child: Text(
                                  '${o.points} Points',
                                  style: text.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Text(o.chanceLabel, style: text.bodyLarge),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: HmSpace.md),
              Semantics(
                liveRegion: true,
                child: Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.copyWith(color: p.error),
                ),
              ),
            ],
            const SizedBox(height: HmSpace.xl),
            if (won == null && chest?.status != ChestStatus.opened) ...[
              HmPrimaryButton(
                key: const Key('chest-open'),
                label: 'Open your chest',
                busy: _busy,
                onPressed: _busy || chest?.status != ChestStatus.ready
                    ? null
                    : _open,
              ),
              const SizedBox(height: HmSpace.sm),
              HmGhostButton(
                label: 'Not now',
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ] else
              HmPrimaryButton(
                key: const Key('chest-done'),
                label: 'Done',
                onPressed: () => Navigator.of(context).maybePop(),
              ),
          ],
        ),
      ),
    );
  }
}
