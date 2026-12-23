import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/feedback.dart';
import '../../profile/presentation/passkeys_sheet.dart';
import 'package:hm_design/hm_design.dart';

/// True after a sign-in or sign-up on a phone and server that support passkeys. Today shows the offer once.
class PasskeyOfferPending extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final passkeyOfferPendingProvider = NotifierProvider<PasskeyOfferPending, bool>(
  PasskeyOfferPending.new,
);

/// The device remembers that the offer was shown, so nobody is asked twice.
const passkeyOfferSeenKey = 'hm-passkey-offer-seen';

/// Wraps Today. Right after sign-in it asks once whether to add a passkey. "Not now" closes it and
/// the choice stays available in Settings > Passkeys.
class PasskeyOfferGate extends ConsumerStatefulWidget {
  const PasskeyOfferGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PasskeyOfferGate> createState() => _PasskeyOfferGateState();
}

class _PasskeyOfferGateState extends ConsumerState<PasskeyOfferGate> {
  bool _asked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_asked) return;
    _asked = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeOffer());
  }

  Future<void> _maybeOffer() async {
    if (!mounted || !ref.read(passkeyOfferPendingProvider)) return;
    ref.read(passkeyOfferPendingProvider.notifier).set(false);
    final kv = ref.read(secureKeyValueProvider);
    if (await kv.read(passkeyOfferSeenKey) != null || !mounted) return;
    await kv.write(passkeyOfferSeenKey, '1');
    if (!mounted) return;
    final add = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        key: const Key('passkey-offer'),
        title: const Text('Sign in faster next time'),
        content: const Text(
          'A passkey lets you sign in with your phone screen lock. '
          'You can add or remove it later in Settings.',
        ),
        actions: [
          TextButton(
            key: const Key('passkey-offer-skip'),
            onPressed: () => Navigator.of(d).pop(false),
            child: const Text('Not now'),
          ),
          FilledButton(
            key: const Key('passkey-offer-add'),
            onPressed: () => Navigator.of(d).pop(true),
            child: const Text('Add a passkey'),
          ),
        ],
      ),
    );
    if (add != true || !mounted) return;
    try {
      if (await registerPasskey(ref) && mounted) {
        HmToast.show(
          context,
          'Passkey added. Next time, choose "Sign in with a passkey".',
          kind: HmToastKind.success,
        );
      }
    } on Object catch (e) {
      if (mounted) showFailure(context, e);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
