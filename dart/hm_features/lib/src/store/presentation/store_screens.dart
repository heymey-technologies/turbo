import 'package:flutter/services.dart';

import '../../common/feedback.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';
import '../../growth/growth.dart';
import '../../limits/pro_promo.dart' show proPromoAllowedProvider;
import '../../readiness/domain/readiness_models.dart';
import '../application/pro_progress.dart';
import '../application/store_controller.dart';
import '../domain/store_models.dart';
import 'cosmetics_screen.dart';
import 'pro_plans.dart';
import 'pro_status.dart';
import 'sparks_shelf.dart';

/// Pro, Exam Pass and Sparks (plan v2 Phase 1). Prices are final and come from the server.
/// One screen: three plan cards, one auto-renew switch, a pinned pill button and "Not now".
class StoreScreen extends ConsumerWidget {
  const StoreScreen({super.key, this.onOpenReceipts});

  final VoidCallback? onOpenReceipts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogue = ref.watch(catalogueProvider);
    final sub = ref.watch(subscriptionProvider).value;
    final data = catalogue.value;
    final owned = _proOwned(ref, sub);
    return HmScreen(
      title: 'HeyMey Pro',
      actions: [
        if (onOpenReceipts != null)
          TextButton(onPressed: onOpenReceipts, child: const Text('Receipts')),
      ],
      // Someone who has Pro, or has paid and is waiting for it, is never shown a buy button.
      bottomBar: !owned && data != null && proPlans(data.products).isNotEmpty
          ? ProPayBar(
              catalogue: data,
              subscription: sub,
              onBuy: (product) =>
                  _buyAfterDownsell(context, ref, data, product),
            )
          : null,
      body: catalogue.when(
        loading: () => const HmSkeletonList(label: 'Loading plans'),
        error: (e, _) => HmErrorView(
          message: messageOf(e),
          onRetry: () => ref.invalidate(catalogueProvider),
        ),
        data: (c) => _StoreBody(
          catalogue: c,
          subscription: sub,
          onOpenReceipts: onOpenReceipts,
        ),
      ),
    );
  }
}

/// Before a one-month payment, offers the longer plan once per session when it is really cheaper per month.
/// Choosing it only changes the selection; the learner then taps the pay button again. Closing the sheet buys
/// nothing. Everything is off with the Desk flag `growth.pro_nudges`, for guests and for under-18 accounts.
Future<void> _buyAfterDownsell(
  BuildContext context,
  WidgetRef ref,
  StoreCatalogue catalogue,
  ProductView product,
) async {
  final plans = proPlans(catalogue.products);
  final sel = resolveSelection(plans, ref.read(planChoiceProvider));
  final enabled = await ref.read(proNudgesEnabledProvider.future);
  final allowed = ref.read(proPromoAllowedProvider);
  final d =
      sel == null || !enabled || !allowed || ref.read(downsellShownProvider)
      ? null
      : findDownsell(plans, sel.plan);
  if (d == null || !context.mounted) {
    return buyProduct(context, ref, product);
  }
  ref.read(downsellShownProvider.notifier).mark();
  final choice = await showDownsellStep(context, ref, d);
  if (!context.mounted || choice == null) return;
  if (choice) {
    trackNudge(ref, ProNudgeEv.downsellTaken);
    ref.read(planChoiceProvider.notifier).pick(d.plan.key);
    return;
  }
  trackNudge(ref, ProNudgeEv.downsellKept);
  return buyProduct(context, ref, product);
}

/// Pro is on, or a payment went through and the server has not switched it on yet.
bool _proOwned(WidgetRef ref, SubscriptionView? sub) =>
    sub?.isPro == true ||
    sub?.paidPending == true ||
    ref.watch(proConfirmProvider.select((s) => s.awaiting));

void _openReceipts(BuildContext context, VoidCallback? onOpenReceipts) =>
    onOpenReceipts != null
    ? onOpenReceipts()
    : Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const ReceiptsScreen()));

class _StoreBody extends ConsumerWidget {
  const _StoreBody({
    required this.catalogue,
    required this.subscription,
    required this.onOpenReceipts,
  });

  final StoreCatalogue catalogue;
  final SubscriptionView? subscription;
  final VoidCallback? onOpenReceipts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final paid = subscription?.isPro == true;
    final owned = _proOwned(ref, subscription);
    final hasPlans = !owned && proPlans(catalogue.products).isNotEmpty;
    final addons = catalogue.products
        .where((x) => x.kind == 'track_addon')
        .toList();
    final sparks = catalogue.products.where((x) => x.kind == 'sparks').toList();
    final buying = ref.watch(buyControllerProvider);
    final onPlay = ref.watch(distributionProvider) == Distribution.play;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        HmSpace.lg,
        HmSpace.md,
        HmSpace.lg,
        HmSpace.xxl,
      ),
      children: [
        if (!catalogue.live && !onPlay)
          Padding(
            padding: const EdgeInsets.only(bottom: HmSpace.md),
            child: HmCard(
              color: Color.alphaBlend(
                p.primary.withValues(alpha: 0.12),
                p.surface,
              ),
              child: Text(
                'Test mode: payments here use Razorpay test cards and no real '
                'money moves.',
                style: text.bodyMedium,
              ),
            ),
          ),
        if (paid)
          ProActiveCard(
            subscription: subscription!,
            onOpenReceipts: () => _openReceipts(context, onOpenReceipts),
          )
        else if (owned)
          ProConfirmingCard(
            onOpenReceipts: () => _openReceipts(context, onOpenReceipts),
          )
        else
          _ProHero(subscription: subscription),
        const SizedBox(height: HmSpace.md),
        if (hasPlans) ProValueLine(plans: proPlans(catalogue.products)),
        _YourProgress(isPro: paid),
        const SizedBox(height: HmSpace.md),
        _WhatChanges(features: catalogue.proFeatures),
        if (hasPlans) ...[
          const SizedBox(height: HmSpace.lg),
          ProPlansSection(catalogue: catalogue, subscription: subscription),
        ],
        const SizedBox(height: HmSpace.md),
        _TrustCard(onPlay: onPlay),
        for (final a in addons) ...[
          const SizedBox(height: HmSpace.lg),
          _AddonTile(product: a, busy: buying == a.id, enabled: buying == null),
        ],
        if (sparks.isNotEmpty) ...[
          const SizedBox(height: HmSpace.xl),
          SparksShelf(
            packs: sparks,
            balance: subscription?.sparks,
            buyingId: buying,
            onBuy: (pack) => buyProduct(context, ref, pack),
          ),
        ],
        const SizedBox(height: HmSpace.md),
        HmSecondaryButton(
          key: const Key('open-cosmetics'),
          label: 'Browse skins and frames',
          icon: Icons.palette_outlined,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const CosmeticsScreen()),
          ),
        ),
        const SizedBox(height: HmSpace.lg),
        Text(
          '${catalogue.priceNote} Payments are processed by '
          '${onPlay ? 'Google Play' : 'Razorpay'}. '
          'One-time plans end on their own. Auto-renew runs until you stop '
          'it, and the time you paid for stays. Refunds: heymey.app/refunds',
          key: const Key('pro-terms'),
          style: text.bodySmall?.copyWith(color: p.textMuted),
        ),
      ],
    );
  }
}

/// Mey leads: what Pro does for this learner's exam, with their Pro status when they have it.
class _ProHero extends StatelessWidget {
  const _ProHero({required this.subscription});

  final SubscriptionView? subscription;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final until = subscription?.proUntil;
    final isPro = subscription?.isPro == true;
    return HmCard(
      key: const Key('pro-hero'),
      color: Color.alphaBlend(
        context.hm.primary.withValues(alpha: 0.12),
        context.hm.surface,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HmMey(isPro ? HmPic.meyCheer : HmPic.meyHoldLamp, size: 96),
          const SizedBox(width: HmSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    isPro
                        ? 'You have Pro'
                        : 'Practice as much as your exam needs',
                    style: text.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: HmSpace.xs),
                Text(
                  isPro && until != null
                      ? 'Until ${_date(until)}. Thank you for backing HeyMey.'
                      : 'Pro lifts the daily practice limit, opens every '
                            'full mock test and shows your whole readiness '
                            'meter. Pay by the month or save on a longer plan.',
                  style: text.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The learner's own numbers, and what Pro would add to them. Only real figures; a missing one shows a dash.
class _YourProgress extends ConsumerWidget {
  const _YourProgress({required this.isPro});

  final bool isPro;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final progress = ref.watch(proProgressProvider);
    return HmCard(
      key: const Key('pro-progress'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              'Your study so far',
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(height: HmSpace.md),
          switch (progress) {
            AsyncData(:final value) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: HmSpace.lg,
                  runSpacing: HmSpace.md,
                  children: [
                    _Figure(
                      key: const Key('pro-progress-lamps'),
                      value: value.lampsLit == null
                          ? '-'
                          : (value.lampsTotal ?? 0) == 0
                          ? '${value.lampsLit}'
                          : '${value.lampsLit} of ${value.lampsTotal}',
                      label: 'lamps lit',
                    ),
                    _Figure(
                      key: const Key('pro-progress-mocks'),
                      value: value.mocksDone == null
                          ? '-'
                          : '${value.mocksDone}',
                      label: value.mocksDone == 1
                          ? 'mock test done'
                          : 'mock tests done',
                    ),
                    _Figure(
                      key: const Key('pro-progress-hours'),
                      value: value.focusSecondsThisMonth == null
                          ? '-'
                          : _hours(value.focusSecondsThisMonth!),
                      label: 'focused this month',
                    ),
                    _Figure(
                      key: const Key('pro-progress-readiness'),
                      value: value.readinessLabel == null
                          ? '-'
                          : ReadinessCopy.label(value.readinessLabel!),
                      label: 'readiness',
                    ),
                  ],
                ),
                if (!isPro) ...[
                  const SizedBox(height: HmSpace.md),
                  HmMeySays(
                    key: const Key('pro-mey-says'),
                    pose: HmPic.meyThumbs,
                    size: 64,
                    text: meyProLine(value),
                  ),
                ],
              ],
            ),
            AsyncError() => Text(
              'Your numbers could not load. You can still pick a plan below.',
              style: text.bodyMedium?.copyWith(color: p.textMuted),
            ),
            _ => const HmLoadingView(label: 'Loading your study numbers'),
          },
        ],
      ),
    );
  }

  static String _hours(int seconds) {
    final m = seconds ~/ 60;
    if (m < 60) return '${m}m';
    return '${m ~/ 60}h ${(m % 60).toString().padLeft(2, '0')}m';
  }
}

/// What Mey says about Pro, built only from the learner's own numbers.
@visibleForTesting
String meyProLine(ProProgress v) {
  final lit = v.lampsLit ?? 0;
  final mocks = v.mocksDone ?? 0;
  final locked = v.lockedReadinessBars ?? 0;
  final parts = <String>[];
  if (lit > 0) {
    parts.add(
      'You have lit $lit ${lit == 1 ? 'lamp' : 'lamps'}. With Pro you can '
      'keep practising past the daily limit while it is fresh.',
    );
  } else {
    parts.add(
      'With Pro you can practice past the daily limit on any topic in '
      'your syllabus.',
    );
  }
  if (mocks > 0) {
    parts.add(
      'You have taken $mocks ${mocks == 1 ? 'mock' : 'mocks'}; Pro opens '
      'every full mock with a detailed report.',
    );
  } else {
    parts.add('Pro opens every full mock test with a detailed report.');
  }
  if (locked > 0) {
    parts.add(
      'It also shows the $locked readiness '
      '${locked == 1 ? 'bar' : 'bars'} you cannot see yet.',
    );
  }
  return parts.join(' ');
}

class _Figure extends StatelessWidget {
  const _Figure({super.key, required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    return Semantics(
      label: value == '-' ? '$label: not loaded' : '$value $label',
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
            Text(label, style: text.bodySmall?.copyWith(color: p.textMuted)),
          ],
        ),
      ),
    );
  }
}

/// Free and Pro side by side. The Pro lines come from the catalogue (Desk edits them). Plain facts only.
class _WhatChanges extends StatelessWidget {
  const _WhatChanges({required this.features});

  final List<String> features;

  static const _proDefault = [
    'Unlimited practice and full mock tests',
    'Full Sunday Report and readiness trend',
    'AI doubt help',
  ];

  static const _free = [
    'Your Study Map and lessons',
    'Daily practice, up to the daily limit',
    'Focus timer, plan and mates',
  ];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    Widget column(String title, List<String> lines, {required bool pro}) =>
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: text.titleSmall?.copyWith(
                fontWeight: FontWeight.w900,
                color: pro ? p.primaryText : p.textMuted,
              ),
            ),
            const SizedBox(height: HmSpace.sm),
            for (final words in lines)
              Padding(
                padding: const EdgeInsets.only(bottom: HmSpace.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      pro ? Icons.check_circle_rounded : Icons.check_rounded,
                      size: 20,
                      color: pro ? p.primaryText : p.textMuted,
                    ),
                    const SizedBox(width: HmSpace.sm),
                    Expanded(child: Text(words, style: text.bodyMedium)),
                  ],
                ),
              ),
          ],
        );
    return HmCard(
      key: const Key('pro-what-changes'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              'Free and Pro compared',
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(height: HmSpace.md),
          LayoutBuilder(
            builder: (context, box) {
              final free = column('Free', _free, pro: false);
              final pro = column(
                'Pro: everything in Free, plus',
                features.isEmpty ? _proDefault : features,
                pro: true,
              );
              // Side by side when there is room; stacked at large text sizes.
              if (box.maxWidth < 520) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    free,
                    const Divider(height: HmSpace.lg),
                    pro,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: free),
                  const SizedBox(width: HmSpace.lg),
                  Expanded(child: pro),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Facts that make paying safe, each one true of how billing works today.
class _TrustCard extends ConsumerWidget {
  const _TrustCard({required this.onPlay});

  final bool onPlay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    Widget line(IconData icon, String words) => Padding(
      padding: const EdgeInsets.only(bottom: HmSpace.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(child: Icon(icon, size: 20, color: p.primaryText)),
          const SizedBox(width: HmSpace.sm),
          Expanded(child: Text(words, style: text.bodyMedium)),
        ],
      ),
    );
    return HmCard(
      key: const Key('pro-trust'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              'Paying for Pro',
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(height: HmSpace.md),
          line(
            Icons.lock_outline_rounded,
            onPlay
                ? 'Google Play handles the payment. HeyMey never sees your card or UPI details.'
                : 'Razorpay handles the payment. HeyMey never sees your card or UPI details.',
          ),
          line(
            Icons.event_repeat_rounded,
            'Stop auto-renew any time. You keep Pro until the end of the time you paid for.',
          ),
          line(
            Icons.receipt_long_rounded,
            'Every payment gets a receipt in the app and by email.',
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              key: const Key('pro-refunds'),
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              icon: const Icon(Icons.open_in_new_rounded, size: 18),
              label: const Text('Read the refund policy'),
              onPressed: () async {
                final messenger = HmToast.of(context);
                final opened = await ref
                    .read(linkOpenerProvider)
                    .open('https://heymey.app/refunds');
                if (!opened) {
                  messenger.show(
                    'Could not open the refund policy. It is at heymey.app/refunds.',
                    kind: HmToastKind.error,
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

String _date(DateTime d) => storeDate(d);

/// Starts a purchase and reports the outcome: a thank-you dialog, a calm note when the learner backs out or Checkout
/// is dismissed, or the reason it failed.
Future<void> buyProduct(
  BuildContext context,
  WidgetRef ref,
  ProductView product,
) async {
  final outcome = await ref
      .read(buyControllerProvider.notifier)
      .buy(
        product,
        confirmMandate: (terms) async {
          if (!context.mounted) return false;
          final agreed = await showDialog<bool>(
            context: context,
            builder: (_) => _MandateDialog(terms: terms),
          );
          return agreed ?? false;
        },
      );
  if (!context.mounted) return;
  switch (outcome) {
    case BuyPaid(:final subscription, :final processing):
      await HapticFeedback.heavyImpact();
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => _PaidDialog(
          product: product,
          subscription: subscription,
          processing: processing,
        ),
      );
    case BuyCancelled(:final message):
      if (message != null && message.isNotEmpty) {
        HmToast.of(
          context,
        ).show('Payment not completed. $message', kind: HmToastKind.warning);
      }
    case BuyFailed(:final message):
      HmToast.of(context).show(message, kind: HmToastKind.error);
  }
}

/// The extra-tracks add-on (auto-renewing, switched on by the founder). A plain row, not a plan.
class _AddonTile extends ConsumerWidget {
  const _AddonTile({
    required this.product,
    required this.busy,
    required this.enabled,
  });

  final ProductView product;
  final bool busy;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    return HmCard(
      key: Key('plan-${product.id}'),
      onTap: enabled ? () => buyProduct(context, ref, product) : null,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.title,
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: HmSpace.xs),
                Text(
                  product.description,
                  style: text.bodySmall?.copyWith(color: p.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: HmSpace.md),
          if (busy)
            const SizedBox.square(dimension: 24, child: HmSpinner())
          else
            Text(
              product.price,
              style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
        ],
      ),
    );
  }
}

class _PaidDialog extends StatelessWidget {
  const _PaidDialog({
    required this.product,
    required this.subscription,
    this.processing = false,
  });

  final ProductView product;
  final SubscriptionView subscription;
  final bool processing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final until = subscription.proUntil;
    final (title, body) = switch (product) {
      _ when processing => (
        'Payment received',
        'We are confirming it with Razorpay. Pro turns on by itself, usually '
            'within a minute, and the receipt appears in Plan and receipts. '
            'You do not need to pay again.',
      ),
      ProductView(kind: 'track_addon') => (
        'Extra tracks are on',
        'Pro features now cover your other tracks too. Your receipt is in '
            'Receipts.',
      ),
      ProductView(isPro: true) when until != null => (
        'Pro is on',
        'Enjoy everything in Pro until ${_date(until)}. Your receipt is in '
            'Receipts.',
      ),
      _ => (
        '${product.sparks} Sparks added',
        'Your balance is ${subscription.sparks} Sparks. Your receipt is in '
            'Receipts.',
      ),
    };
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(HmSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const HmMey(HmPic.meyWow, size: 140),
            const SizedBox(height: HmSpace.md),
            Text(
              title,
              style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: HmSpace.xs),
            Text(body, textAlign: TextAlign.center, style: text.bodyMedium),
            const SizedBox(height: HmSpace.lg),
            HmChunkyButton(
              label: 'Back to studying',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

/// The e-mandate terms from the server, shown before Checkout opens. "Not now" is as easy as agreeing.
class _MandateDialog extends StatelessWidget {
  const _MandateDialog({required this.terms});

  final String terms;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return HmDialog(
      title: const Text('Auto-renew terms'),
      content: SingleChildScrollView(
        child: Text(
          terms,
          key: const Key('mandate-terms'),
          style: text.bodyMedium,
        ),
      ),
      actions: [
        TextButton(
          key: const Key('mandate-not-now'),
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Not now'),
        ),
        FilledButton(
          key: const Key('mandate-agree'),
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Agree and continue'),
        ),
      ],
    );
  }
}

/// Auto-renewing plans on Plan and receipts: next charge, the pre-debit notice and a one-tap "Stop auto-renew".
class _AutopaySection extends ConsumerWidget {
  const _AutopaySection({required this.subscription});

  final SubscriptionView subscription;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Auto-renew', style: text.titleLarge),
        const SizedBox(height: HmSpace.sm),
        for (final a in subscription.autopay)
          Padding(
            padding: const EdgeInsets.only(bottom: HmSpace.sm),
            child: HmCard(
              key: Key('autopay-${a.id}'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          a.title,
                          style: text.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      Text(rupees(a.amountPaise), style: text.titleMedium),
                    ],
                  ),
                  const SizedBox(height: HmSpace.xs),
                  Text(_autopayLine(a), style: text.bodyMedium),
                  if (a.canCancel) ...[
                    const SizedBox(height: HmSpace.sm),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton(
                        key: Key('stop-autopay-${a.id}'),
                        onPressed: () => _stop(context, ref, a),
                        child: const Text('Stop auto-renew'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        if (subscription.preDebitNotice.isNotEmpty)
          Text(
            subscription.preDebitNotice,
            style: text.bodySmall?.copyWith(color: p.textMuted),
          ),
      ],
    );
  }

  static String _autopayLine(AutopayView a) {
    final next = a.nextChargeAt;
    final end = a.currentPeriodEnd;
    return switch (a.status) {
      'active' || 'authenticated' when next != null =>
        'Next charge ${rupees(a.amountPaise)} on ${_date(next)}.',
      'halted' || 'pending' =>
        'The last charge did not go through. Razorpay will try again; you '
            'can also stop auto-renew.',
      'cancelled' || 'completed' || 'expired' => 'Auto-renew has ended.',
      _ when a.cancelAtCycleEnd && end != null =>
        'Auto-renew stopped. Pro you paid for stays until ${_date(end)}.',
      _ when !a.canCancel => 'Auto-renew stopped. No further charges.',
      _ => 'Auto-renew is on.',
    };
  }

  static Future<void> _stop(
    BuildContext context,
    WidgetRef ref,
    AutopayView a,
  ) async {
    await confirmStopAutoRenew(
      context,
      ref,
      a,
      proUntil: ref.read(subscriptionProvider).value?.proUntil,
    );
  }
}

/// My plan and receipts.
class ReceiptsScreen extends ConsumerWidget {
  const ReceiptsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sub = ref.watch(subscriptionProvider);
    final invoiceIds = ref.watch(invoiceIdsProvider).value ?? const {};
    final text = Theme.of(context).textTheme;
    return HmScreen(
      title: 'Plan and receipts',
      body: sub.when(
        loading: () => const HmSkeletonList(label: 'Loading receipts'),
        error: (e, _) => HmErrorView(
          message: messageOf(e),
          onRetry: () => ref.invalidate(subscriptionProvider),
        ),
        data: (s) => ListView(
          padding: const EdgeInsets.all(HmSpace.lg),
          children: [
            HmCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  s.isPro
                      ? Icons.workspace_premium_rounded
                      : Icons.person_rounded,
                ),
                title: Text(s.isPro ? 'Pro' : 'Free plan'),
                subtitle: Text(
                  s.proUntil != null
                      ? s.autopay.any((a) => a.canCancel)
                            ? 'Until ${_date(s.proUntil!)}. Auto-renew is on.'
                            : 'Until ${_date(s.proUntil!)}. Does not renew on its own.'
                      : 'Everything you need to study every day.',
                ),
                trailing: Text('${s.sparks} Sparks', style: text.labelLarge),
              ),
            ),
            const SizedBox(height: HmSpace.lg),
            if (s.autopay.isNotEmpty) ...[
              _AutopaySection(subscription: s),
              const SizedBox(height: HmSpace.lg),
            ],
            Text('Receipts', style: text.titleLarge),
            const SizedBox(height: HmSpace.sm),
            if (s.receipts.isEmpty)
              const HmEmptyView(
                title: 'No purchases yet',
                message:
                    'When you buy Pro or Sparks, the receipt appears here.',
              ),
            for (final r in s.receipts)
              Padding(
                key: Key('receipt-${r.id}'),
                padding: const EdgeInsets.symmetric(vertical: HmSpace.xs),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: Text(r.title, style: text.titleMedium)),
                        const SizedBox(width: HmSpace.sm),
                        Text(
                          r.amountPaise == null ? '' : rupees(r.amountPaise!),
                          style: text.titleMedium,
                        ),
                      ],
                    ),
                    Text(
                      [
                        _date(r.createdAt),
                        _status(r.status),
                        if (r.paymentRef != null) r.paymentRef!,
                      ].join(' · '),
                      style: text.bodySmall,
                    ),
                    if (invoiceIds[r.id] != null)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          key: Key('invoice-${r.id}'),
                          onPressed: () =>
                              _openInvoice(context, ref, invoiceIds[r.id]!),
                          child: const Text('View PDF'),
                        ),
                      ),
                  ],
                ),
              ),
            for (final r in s.receipts)
              if (r.refund != null) _RefundLine(receipt: r, offer: r.refund!),
            const SizedBox(height: HmSpace.md),
            Text(
              'Refunds: your first Pro purchase within 7 days, if you have '
              'started fewer than 3 full mock tests. Sparks packs are '
              'delivered at once and are not refundable. Stop auto-renew any '
              'time and keep the time you paid for.',
              key: const Key('refund-rule'),
              style: text.bodySmall,
            ),
            const SizedBox(height: HmSpace.md),
            HmSecondaryButton(
              key: const Key('restore-purchases'),
              label: 'Restore purchases',
              icon: Icons.refresh_rounded,
              onPressed: () => _restore(context, ref),
            ),
          ],
        ),
      ),
    );
  }

  /// Pro and Sparks belong to the account, so restoring means asking the server again.
  static Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final messenger = HmToast.of(context);
    final error = await ref.read(buyControllerProvider.notifier).restore();
    messenger.show(
      error ?? 'Checked. Your plan and receipts are up to date.',
      kind: error == null ? HmToastKind.success : HmToastKind.error,
    );
  }

  /// Asks the server for a 10 minute signed link, then opens the printable receipt in the browser.
  static Future<void> _openInvoice(
    BuildContext context,
    WidgetRef ref,
    String invoiceId,
  ) async {
    final messenger = HmToast.of(context);
    try {
      final url = await ref.read(hmApiProvider).invoiceUrl(invoiceId);
      // The same signed link, asking for the PDF file; the phone opens or saves it.
      final opened = await ref.read(linkOpenerProvider).open('$url?format=pdf');
      if (!opened) {
        messenger.show(
          'Could not open the receipt. Please try again.',
          kind: HmToastKind.error,
        );
      }
    } on Object catch (e) {
      messenger.failure(e);
    }
  }

  static String _status(String s) => switch (s) {
    'paid' => 'Paid',
    'refunded' => 'Refunded',
    'failed' => 'Not completed',
    _ => 'Waiting for payment',
  };
}

/// One purchase the learner can refund from the app, or the plain reason it cannot be refunded any more.
class _RefundLine extends ConsumerWidget {
  const _RefundLine({required this.receipt, required this.offer});

  final ReceiptView receipt;
  final RefundOffer offer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final busy = ref.watch(buyControllerProvider) != null;
    return HmCard(
      key: Key('refund-${receipt.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(receipt.title, style: text.titleSmall),
          const SizedBox(height: HmSpace.xs),
          Text(
            offer.eligible
                ? 'You can get a full refund until ${_date(offer.until!)}.'
                : offer.reason ?? 'This purchase cannot be refunded.',
            style: text.bodyMedium,
          ),
          if (offer.eligible) ...[
            const SizedBox(height: HmSpace.sm),
            HmSecondaryButton(
              key: Key('refund-button-${receipt.id}'),
              label: 'Get a refund',
              icon: Icons.undo_rounded,
              onPressed: busy ? null : () => _confirm(context, ref),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _confirm(BuildContext context, WidgetRef ref) async {
    final messenger = HmToast.of(context);
    final pro = !receipt.productId.startsWith('sparks');
    final sure = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Get a full refund?'),
        content: Text(
          pro
              ? 'We send ${receipt.amountPaise == null ? 'the full amount' : rupees(receipt.amountPaise!)} back the way you paid. Pro ends now, and auto-renew stops if it was on. Your bank or UPI app usually shows the money in 5 to 7 working days.'
              : 'We send ${receipt.amountPaise == null ? 'the full amount' : rupees(receipt.amountPaise!)} back the way you paid, and the Sparks from this pack leave your balance. Your bank or UPI app usually shows the money in 5 to 7 working days.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text('Keep it'),
          ),
          TextButton(
            key: const Key('refund-confirm'),
            onPressed: () => Navigator.of(c).pop(true),
            child: const Text('Refund'),
          ),
        ],
      ),
    );
    if (sure != true) return;
    final error = await ref
        .read(buyControllerProvider.notifier)
        .refund(receipt.id);
    if (error == null) {
      messenger.show(
        'Refund started. You get a refund receipt by email.',
        kind: HmToastKind.success,
      );
    } else {
      messenger.show(error, kind: HmToastKind.error);
    }
  }
}

/// The first three lines of what Pro gives, from the catalogue when it has loaded (Desk edits them), else a short default.
List<String> _paywallFeatures(BuildContext context) {
  final loaded = ProviderScope.containerOf(
    context,
  ).read(catalogueProvider).value?.proFeatures;
  return (loaded == null || loaded.isEmpty
          ? const [
              'Unlimited practice and full mock tests',
              'Full Sunday Report and readiness trend',
              'AI doubt help',
            ]
          : loaded)
      .take(3)
      .toList();
}

/// The paywall (plan v2 §7): what Pro adds, the plan to pick, and an equal "Not now" (no confirm-shaming).
Future<void> showPaywall(
  BuildContext context, {
  required String reason,
  required VoidCallback onSeePlans,
}) => showHmSheet<void>(
  context: context,
  showDragHandle: true,
  builder: (sheet) {
    final text = Theme.of(sheet).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(HmSpace.lg, 0, HmSpace.lg, HmSpace.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const HmMey(HmPic.meyThink, size: 110),
          const SizedBox(height: HmSpace.sm),
          Text(reason, style: text.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: HmSpace.md),
          for (final words in _paywallFeatures(sheet))
            ListTile(
              dense: true,
              leading: const Icon(Icons.check_circle_rounded),
              title: Text(words),
            ),
          const SizedBox(height: HmSpace.md),
          HmChunkyButton(
            key: const Key('paywall-plans'),
            label: 'See Pro plans',
            onPressed: () {
              Navigator.of(sheet).pop();
              onSeePlans();
            },
          ),
          const SizedBox(height: HmSpace.sm),
          HmChunkyButton(
            key: const Key('paywall-not-now'),
            label: 'Not now',
            tone: HmButtonTone.secondary,
            onPressed: () => Navigator.of(sheet).pop(),
          ),
        ],
      ),
    );
  },
);
