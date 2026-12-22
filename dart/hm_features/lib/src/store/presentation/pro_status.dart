import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../application/store_controller.dart';
import '../domain/store_models.dart';

/// "30 Dec 2026", in the phone's time zone.
String storeDate(DateTime d) {
  const m = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final l = d.toLocal();
  return '${l.day} ${m[l.month - 1]} ${l.year}';
}

/// One tap to stop auto-renew, with a clear confirm that says what happens: no further charges, Pro stays until the
/// end of the paid period. Returns true when auto-renew was stopped.
Future<bool> confirmStopAutoRenew(
  BuildContext context,
  WidgetRef ref,
  AutopayView a, {
  DateTime? proUntil,
}) async {
  final messenger = HmToast.of(context);
  final until = a.currentPeriodEnd ?? proUntil;
  final sure = await showDialog<bool>(
    context: context,
    builder: (dialog) => HmDialog(
      title: const Text('Stop auto-renew?'),
      content: Text(
        until == null
            ? 'There will be no further charges. The time you have paid for '
                  'stays.'
            : 'Nothing more will be charged. Pro stays on until '
                  '${storeDate(until)}, the end of the time you paid for, '
                  'then it ends unless you buy again.',
      ),
      actions: [
        TextButton(
          key: const Key('stop-autopay-keep'),
          onPressed: () => Navigator.of(dialog).pop(false),
          child: const Text('Keep it'),
        ),
        FilledButton(
          key: const Key('stop-autopay-confirm'),
          onPressed: () => Navigator.of(dialog).pop(true),
          child: const Text('Stop auto-renew'),
        ),
      ],
    ),
  );
  if (sure != true) return false;
  final error = await ref
      .read(buyControllerProvider.notifier)
      .stopAutoRenew(a.id);
  messenger.show(
    error ?? 'Auto-renew stopped. No further charges.',
    kind: error == null ? HmToastKind.success : HmToastKind.error,
  );
  return error == null;
}

/// What a learner with Pro sees on the Pro screen instead of the plans: the plan, when it renews and for how much, how
/// to stop auto-renew, and the way to the receipts. No buy button.
class ProActiveCard extends ConsumerWidget {
  const ProActiveCard({
    super.key,
    required this.subscription,
    required this.onOpenReceipts,
  });

  final SubscriptionView subscription;
  final VoidCallback onOpenReceipts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final live = subscription.liveAutopay;
    final until = subscription.proUntil;
    final stopped = subscription.autopay.where(
      (a) => a.cancelAtCycleEnd && a.status != 'cancelled',
    );
    final line = live != null && live.nextChargeAt != null && live.canCancel
        ? 'Renews on ${storeDate(live.nextChargeAt!)} for '
              '${rupees(live.amountPaise)}.'
        : stopped.isNotEmpty && until != null
        ? 'Auto-renew is off. Pro stays on until ${storeDate(until)}.'
        : until != null
        ? 'Pro is on until ${storeDate(until)}. It does not renew on its own.'
        : 'Pro is on.';
    return HmCard(
      key: const Key('pro-active'),
      color: Color.alphaBlend(p.primary.withValues(alpha: 0.12), p.surface),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const HmMey(HmPic.meyCheer, size: 96),
              const SizedBox(width: HmSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        'You are Pro',
                        style: text.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(height: HmSpace.xs),
                    Text(
                      subscription.planName,
                      key: const Key('pro-active-plan'),
                      style: text.titleMedium,
                    ),
                    const SizedBox(height: HmSpace.xs),
                    Text(
                      line,
                      key: const Key('pro-active-line'),
                      style: text.bodyMedium,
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
              if (live != null && live.canCancel)
                OutlinedButton(
                  key: Key('pro-stop-${live.id}'),
                  onPressed: () =>
                      confirmStopAutoRenew(context, ref, live, proUntil: until),
                  child: const Text('Stop auto-renew'),
                ),
              TextButton(
                key: const Key('pro-open-receipts'),
                onPressed: onOpenReceipts,
                child: const Text('Plan and receipts'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A calm "we are confirming" card for a payment that went through at checkout. It asks the server every 3 seconds for
/// up to 2 minutes, stops when the learner leaves, and never offers the buy button.
class ProConfirmingCard extends ConsumerStatefulWidget {
  const ProConfirmingCard({super.key, required this.onOpenReceipts});

  final VoidCallback onOpenReceipts;

  @override
  ConsumerState<ProConfirmingCard> createState() => _ProConfirmingCardState();
}

class _ProConfirmingCardState extends ConsumerState<ProConfirmingCard> {
  late final ProConfirmController _poller;

  @override
  void initState() {
    super.initState();
    _poller = ref.read(proConfirmProvider.notifier);
    // After the first frame: starting the poller changes provider state, which cannot happen while building.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _poller.start();
    });
  }

  @override
  void dispose() {
    // Not while the tree is being torn down: provider state may not change then.
    scheduleMicrotask(_poller.stop);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final timedOut = ref.watch(proConfirmProvider.select((s) => s.timedOut));
    return HmCard(
      key: const Key('pro-confirming'),
      color: Color.alphaBlend(p.primary.withValues(alpha: 0.12), p.surface),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const HmMey(HmPic.meyHoldLamp, size: 96),
              const SizedBox(width: HmSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      liveRegion: true,
                      child: Text(
                        timedOut
                            ? 'Still confirming your payment'
                            : 'Confirming your payment',
                        style: text.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(height: HmSpace.xs),
                    Text(
                      timedOut
                          ? 'Razorpay has not confirmed it yet. You do not need '
                                'to pay again. Pro turns on here as soon as it '
                                'does, and the receipt appears in Plan and '
                                'receipts. If it was not charged, nothing is '
                                'taken.'
                          : 'Your payment went through. Pro turns on here by '
                                'itself, usually within a minute. You do not '
                                'need to pay again.',
                      key: const Key('pro-confirming-line'),
                      style: text.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: HmSpace.md),
          if (!timedOut)
            const Row(
              children: [
                SizedBox.square(dimension: 20, child: HmSpinner()),
                SizedBox(width: HmSpace.sm),
                Text('Checking'),
              ],
            ),
          Wrap(
            spacing: HmSpace.sm,
            children: [
              if (timedOut)
                OutlinedButton(
                  key: const Key('pro-check-again'),
                  onPressed: _poller.start,
                  child: const Text('Check again'),
                ),
              TextButton(
                key: const Key('pro-open-receipts'),
                onPressed: widget.onOpenReceipts,
                child: const Text('Plan and receipts'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
