import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../engage/application/engage_providers.dart' show routeOpenerProvider;
import '../profile/application/profile_controller.dart';
import '../store/application/store_controller.dart';
import 'limits_models.dart';
import 'limits_providers.dart';

/// Plain, honest words for the quiet Pro entry points. No price, no timer, no numbers the server did not send.
abstract final class ProPromoCopy {
  static const title = 'HeyMey Pro';
  static const sideLine = 'Lifts the daily limits and adds Listen.';
  static const tileLine =
      'Pro lifts the daily limits and adds Listen. Your Study Map and plan stay free.';
  static const seePro = LimitsCopy.seePro;
  static const notNow = LimitsCopy.notNow;
  static const yourPlan = 'Your Pro plan';
  static const yourPlanLine = 'See what your plan includes.';
  static const chip = 'Pro';
}

/// How long the Today Pro tile stays hidden after "Not now".
const proTileQuietPeriod = Duration(days: 7);

/// True for an adult, signed-in learner. Guests and under-18 accounts never see a Pro prompt.
final proPromoAllowedProvider = Provider<bool>((ref) {
  final me = ref.watch(meProvider).value;
  return me != null && !me.isGuest && !me.isMinor;
});

/// True when a Pro prompt may show on Today and in the top bar: an allowed learner whose plan is known to be free.
/// While the plan is still loading nothing shows, so a Pro learner never sees a flash of the free prompt.
final proPromoEligibleProvider = Provider<bool>((ref) {
  if (!ref.watch(proPromoAllowedProvider)) return false;
  final sub = ref.watch(subscriptionProvider).value;
  return sub != null && !sub.isPro;
});

const _dismissedKey = 'hm.pro_tile.dismissed_at';

/// Whether the Today Pro tile may show. After "Not now" it rests for [proTileQuietPeriod]. The time of the
/// dismissal is kept on this phone in the app's key-value store. A storage failure never blocks anything.
class ProTileVisibility extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    final kv = ref.read(secureKeyValueProvider);
    final now = ref.read(clockProvider)();
    try {
      final raw = await kv.read(_dismissedKey);
      final at = raw == null ? null : DateTime.tryParse(raw);
      if (at == null) return true;
      return now.toUtc().difference(at.toUtc()) >= proTileQuietPeriod;
    } on Object {
      return true;
    }
  }

  Future<void> dismiss() async {
    state = const AsyncData(false);
    final now = ref.read(clockProvider)();
    try {
      await ref
          .read(secureKeyValueProvider)
          .write(_dismissedKey, now.toUtc().toIso8601String());
    } on Object {
      // The tile is already hidden for this session.
    }
  }
}

final proTileVisibilityProvider =
    AsyncNotifierProvider<ProTileVisibility, bool>(ProTileVisibility.new);

/// One calm Pro tile for Today. Free learners only. It shows real free-plan use when the server sent it,
/// otherwise one plain line. "Not now" comes first and is larger; it hides the tile for seven days.
class ProTodayTile extends ConsumerWidget {
  const ProTodayTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(proPromoEligibleProvider)) return const SizedBox.shrink();
    if (!(ref.watch(proTileVisibilityProvider).value ?? false)) {
      return const SizedBox.shrink();
    }
    final text = Theme.of(context).textTheme;
    final usage = LimitsCopy.usageLine(
      ref.watch(myLimitsProvider).value?.of('practice'),
    );
    return Padding(
      padding: const EdgeInsets.only(top: HmSpace.lg),
      child: HmBentoTile(
        key: const Key('pro-today-tile'),
        span: 2,
        eyebrow: ProPromoCopy.title,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(ProPromoCopy.tileLine, style: text.bodyLarge),
            if (usage != null) ...[
              const SizedBox(height: HmSpace.xs),
              Text(
                'Free practice used: $usage.',
                key: const Key('pro-today-usage'),
                style: text.bodyMedium?.copyWith(color: context.hm.textMuted),
              ),
            ],
            const SizedBox(height: HmSpace.md),
            Wrap(
              spacing: HmSpace.sm,
              runSpacing: HmSpace.sm,
              children: [
                HmPrimaryButton(
                  key: const Key('pro-today-not-now'),
                  label: ProPromoCopy.notNow,
                  expand: false,
                  onPressed: () =>
                      ref.read(proTileVisibilityProvider.notifier).dismiss(),
                ),
                HmSecondaryButton(
                  key: const Key('pro-today-see-pro'),
                  label: ProPromoCopy.seePro,
                  expand: false,
                  onPressed: () =>
                      ref.read(routeOpenerProvider)(context, '/store'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A small, quiet "Pro" chip for the top bar. Free learners only; no animation and no count.
class ProTopBarChip extends ConsumerWidget {
  const ProTopBarChip({super.key, required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(proPromoEligibleProvider)) return const SizedBox.shrink();
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: 'See HeyMey Pro',
      excludeSemantics: true,
      child: InkWell(
        key: const Key('home-pro-chip'),
        borderRadius: BorderRadius.circular(HmRadius.pill),
        onTap: onOpen,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: HmSpace.sm,
                vertical: HmSpace.xs,
              ),
              decoration: BoxDecoration(
                color: p.surface2,
                borderRadius: BorderRadius.circular(HmRadius.pill),
              ),
              child: Text(
                ProPromoCopy.chip,
                style: text.labelMedium?.copyWith(
                  color: p.textMuted,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A one-line hint for a locked feature: a lock, what Pro adds, and a tap. At least 48 dp tall; the text wraps.
class ProLockedHint extends StatelessWidget {
  const ProLockedHint({super.key, required this.label, required this.onTap});

  /// What Pro adds, for example "Pro adds Listen."
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    return Semantics(
      button: true,
      label: '$label See Pro',
      excludeSemantics: true,
      child: InkWell(
        key: const Key('pro-locked-hint'),
        borderRadius: BorderRadius.circular(HmRadius.md),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              Icon(Icons.lock_outline_rounded, size: 18, color: p.textMuted),
              const SizedBox(width: HmSpace.sm),
              Flexible(
                child: Text(
                  label,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: p.textMuted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
