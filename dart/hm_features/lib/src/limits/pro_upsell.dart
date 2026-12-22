import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../engage/application/engage_providers.dart' show routeOpenerProvider;
import '../profile/application/profile_controller.dart';
import '../store/application/store_controller.dart' show subscriptionProvider;
import 'limits_models.dart';
import 'pro_promo.dart';

/// The calm moments after which one Pro sheet may show. Each one is a finished step, never the middle of one.
enum ProUpsellMoment { lessonDone, litCheckDone, dailyLimit }

/// Plain words for the post-win Pro sheet. No price, no timer, no count the server did not send.
abstract final class ProUpsellCopy {
  static const notNow = LimitsCopy.notNow;
  static const seePro = LimitsCopy.seePro;
  static const reassurance = 'Your Study Map and plan stay free.';

  static String title(ProUpsellMoment m) => switch (m) {
    ProUpsellMoment.lessonDone => 'Lesson done.',
    ProUpsellMoment.litCheckDone => 'Check done.',
    ProUpsellMoment.dailyLimit => "That's today's free practice.",
  };

  static String body(ProUpsellMoment m) => switch (m) {
    ProUpsellMoment.lessonDone =>
      'Pro adds Listen, so you can hear lessons when your eyes are tired.',
    ProUpsellMoment.litCheckDone =>
      'Pro lifts the daily limits if you want to practise more on a day like this.',
    ProUpsellMoment.dailyLimit =>
      'It opens again tomorrow. Pro lifts the daily limits if you want more.',
  };
}

/// How long the sheet rests after "Not now".
const proUpsellQuietPeriod = Duration(days: 7);

const _shownKey = 'hm.pro_upsell.shown_at';
const _dismissedKey = 'hm.pro_upsell.dismissed_at';

/// The India day (UTC+5:30) of [t], as a whole-day number.
int _istDay(DateTime t) =>
    t
        .toUtc()
        .add(const Duration(hours: 5, minutes: 30))
        .millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

/// The frequency rules as one pure function, so they test without a widget.
/// Shows only for an adult free learner, outside Calm Mode and games, once per India day, and not within
/// [proUpsellQuietPeriod] of "Not now".
bool shouldShowProUpsell({
  required bool eligible,
  required bool calmMode,
  required bool inGame,
  required DateTime now,
  DateTime? lastShown,
  DateTime? lastDismissed,
}) {
  if (!eligible || calmMode || inGame) return false;
  if (lastShown != null && _istDay(lastShown) == _istDay(now)) return false;
  if (lastDismissed != null &&
      now.toUtc().difference(lastDismissed.toUtc()) < proUpsellQuietPeriod) {
    return false;
  }
  return true;
}

/// Games mark themselves active while a game screen is open, so no Pro sheet can appear in the middle of one.
class GameActive extends Notifier<bool> {
  @override
  bool build() => false;

  void setActive(bool active) => state = active;
}

final gameActiveProvider = NotifierProvider<GameActive, bool>(GameActive.new);

/// Wrap the focus timer, Exam Hall and Lit check in this. They share the game flag, so no Pro sheet or Today nudge
/// can appear while the learner is in the middle of one of them.
class StudyBusyScope extends StatelessWidget {
  const StudyBusyScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => GameActiveScope(child: child);
}

/// Wrap a game screen in this so [gameActiveProvider] is true while it is open and no Pro sheet can appear.
class GameActiveScope extends ConsumerStatefulWidget {
  const GameActiveScope({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<GameActiveScope> createState() => _GameActiveScopeState();
}

class _GameActiveScopeState extends ConsumerState<GameActiveScope> {
  GameActive? _notifier;

  @override
  void initState() {
    super.initState();
    final n = ref.read(gameActiveProvider.notifier);
    _notifier = n;
    // Providers cannot change while the tree builds.
    Future.microtask(() {
      if (mounted) n.setActive(true);
    });
  }

  @override
  void dispose() {
    final n = _notifier;
    if (n != null) {
      Future.microtask(() {
        try {
          n.setActive(false);
        } on Object {
          // The app is closing; nothing to reset.
        }
      });
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _ProUpsellSheet extends StatelessWidget {
  const _ProUpsellSheet({
    required this.moment,
    required this.onNotNow,
    required this.onSeePro,
  });

  final ProUpsellMoment moment;
  final VoidCallback onNotNow;
  final VoidCallback onSeePro;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          key: const Key('pro-upsell-sheet'),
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
                  ProUpsellCopy.title(moment),
                  style: text.titleLarge,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: HmSpace.sm),
              Text(
                ProUpsellCopy.body(moment),
                style: text.bodyLarge?.copyWith(color: context.hm.textMuted),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: HmSpace.xs),
              Text(
                ProUpsellCopy.reassurance,
                style: text.bodyMedium?.copyWith(color: context.hm.textMuted),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: HmSpace.xl),
              HmPrimaryButton(
                key: const Key('pro-upsell-not-now'),
                label: ProUpsellCopy.notNow,
                onPressed: onNotNow,
              ),
              const SizedBox(height: HmSpace.sm),
              HmSecondaryButton(
                key: const Key('pro-upsell-see-pro'),
                label: ProUpsellCopy.seePro,
                onPressed: onSeePro,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens the Pro sheet after a finished lesson, Lit check or a reached daily limit, when the frequency rules allow.
/// Returns true when it opened. Closing it any way except "See Pro" (Not now, swipe, back) starts the seven-day
/// quiet period. A storage failure never blocks study: the sheet then simply does not show.
Future<bool> maybeShowProUpsell(
  BuildContext context,
  WidgetRef ref,
  ProUpsellMoment moment,
) async {
  final kv = ref.read(secureKeyValueProvider);
  final now = ref.read(clockProvider)();
  DateTime? shown;
  DateTime? dismissed;
  try {
    final a = await kv.read(_shownKey);
    final b = await kv.read(_dismissedKey);
    shown = a == null ? null : DateTime.tryParse(a);
    dismissed = b == null ? null : DateTime.tryParse(b);
    // The profile and plan may still be loading when a win lands. Wait for both so a free adult is not skipped.
    await ref.read(meProvider.future);
    await ref.read(subscriptionProvider.future);
  } on Object {
    return false;
  }
  if (!context.mounted) return false;
  final ok = shouldShowProUpsell(
    eligible: ref.read(proPromoEligibleProvider),
    calmMode: ref.read(meProvider).value?.calmMode ?? false,
    inGame: ref.read(gameActiveProvider),
    now: now,
    lastShown: shown,
    lastDismissed: dismissed,
  );
  if (!ok) return false;
  try {
    await kv.write(_shownKey, now.toUtc().toIso8601String());
  } on Object {
    return false;
  }
  if (!context.mounted) return false;
  final open = ref.read(routeOpenerProvider);
  var wantsPro = false;
  await showHmSheet<void>(
    context: context,
    builder: (c) => _ProUpsellSheet(
      moment: moment,
      onNotNow: () => Navigator.of(c).pop(),
      onSeePro: () {
        wantsPro = true;
        Navigator.of(c).pop();
      },
    ),
  );
  if (!wantsPro) {
    try {
      await kv.write(_dismissedKey, now.toUtc().toIso8601String());
    } on Object {
      // The once-a-day rule still holds.
    }
  }
  if (wantsPro && context.mounted) open(context, '/store');
  return true;
}

/// How screens open the Pro sheet. Tests override this with a no-op so no unexpected sheet covers a screen.
typedef ProUpsellHook =
    Future<bool> Function(
      BuildContext context,
      WidgetRef ref,
      ProUpsellMoment moment,
    );

final proUpsellHookProvider = Provider<ProUpsellHook>(
  (ref) => maybeShowProUpsell,
);
