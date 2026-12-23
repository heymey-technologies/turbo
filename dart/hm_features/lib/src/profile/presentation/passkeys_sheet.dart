import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/feedback.dart';
import '../../onboarding/data/sign_in_platform.dart';

typedef PasskeyInfo = ({
  String credentialId,
  DateTime createdAt,
  DateTime? lastUsedAt,
});

/// This account's passkeys (r24). Reloaded after every add or remove.
final passkeysProvider = FutureProvider.autoDispose<List<PasskeyInfo>>(
  (ref) => ref.watch(hmApiProvider).listPasskeys(),
);

/// Settings > Passkeys: sign in with the phone's screen lock instead of a password.
Future<void> showPasskeysSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const PasskeysSheet(),
    );

/// Registers a passkey for the signed-in account. False when the learner closed the phone's prompt.
Future<bool> registerPasskey(WidgetRef ref) async {
  final api = ref.read(hmApiProvider);
  final ceremony = await api.passkeyRegisterOptions();
  final credential = await ref
      .read(signInPlatformProvider)
      .createPasskey(ceremony.options);
  if (credential == null) return false;
  await api.passkeyRegister(ceremony.ceremonyId, credential);
  return true;
}

class PasskeysSheet extends ConsumerStatefulWidget {
  const PasskeysSheet({super.key});

  @override
  ConsumerState<PasskeysSheet> createState() => _PasskeysSheetState();
}

class _PasskeysSheetState extends ConsumerState<PasskeysSheet> {
  bool _busy = false;

  /// [action] answers false when nothing changed (the learner closed the sheet).
  Future<void> _run(Future<bool> Function() action, String done) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      if (!await action()) return;
      ref.invalidate(passkeysProvider);
      if (mounted) {
        HmToast.show(context, done, kind: HmToastKind.success);
      }
    } on SignInPlatformException catch (e) {
      if (mounted) showFailure(context, e.message);
    } on Object catch (e) {
      if (mounted) showFailure(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _add() => _run(
    () => registerPasskey(ref),
    'Passkey added. Next time, choose "Sign in with a passkey".',
  );

  Future<void> _remove(PasskeyInfo p) => _run(() async {
    await ref.read(hmApiProvider).deletePasskey(p.credentialId);
    return true;
  }, 'Passkey removed.');

  @override
  Widget build(BuildContext context) {
    final list = ref.watch(passkeysProvider);
    final text = Theme.of(context).textTheme;
    final muted = context.hm.textMuted;
    final supported = ref.watch(signInPlatformProvider).supportsPasskeys;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          HmSpace.lg,
          0,
          HmSpace.lg,
          HmSpace.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text('Passkeys', style: text.titleLarge),
            ),
            const SizedBox(height: HmSpace.xs),
            Text(
              'Sign in with your fingerprint, face, PIN or pattern instead of typing your password. '
              'The passkey stays on your device or in your Google Password Manager.',
              style: text.bodyMedium?.copyWith(color: muted),
            ),
            const SizedBox(height: HmSpace.md),
            Flexible(
              child: list.when(
                loading: () => const HmSkeletonList(
                  label: 'Loading your passkeys',
                  count: 2,
                ),
                error: (e, _) => HmErrorView(
                  message: failureOf(e).message,
                  onRetry: () => ref.invalidate(passkeysProvider),
                ),
                data: (items) => items.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: HmSpace.md,
                        ),
                        child: Text(
                          'No passkeys yet.',
                          key: const Key('passkeys-empty'),
                          style: text.bodyLarge,
                        ),
                      )
                    : ListView(
                        shrinkWrap: true,
                        children: [
                          for (final (i, p) in items.indexed)
                            ListTile(
                              key: Key('passkey-${p.credentialId}'),
                              leading: Icon(
                                Icons.fingerprint_rounded,
                                color: muted,
                              ),
                              title: Text('Passkey ${i + 1}'),
                              subtitle: Text(
                                'Added ${_day(p.createdAt)}'
                                '${p.lastUsedAt == null ? '' : ' · last used ${_day(p.lastUsedAt!)}'}',
                              ),
                              trailing: IconButton(
                                tooltip: 'Remove passkey ${i + 1}',
                                icon: const Icon(Icons.delete_outline_rounded),
                                onPressed: _busy ? null : () => _remove(p),
                              ),
                            ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: HmSpace.md),
            if (supported)
              HmPrimaryButton(
                key: const Key('add-passkey'),
                label: 'Add a passkey',
                icon: Icons.add_rounded,
                busy: _busy,
                onPressed: _add,
              )
            else
              Text(
                passkeysComingSoon,
                style: text.bodyMedium?.copyWith(color: muted),
              ),
          ],
        ),
      ),
    );
  }
}

String _day(DateTime d) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final l = d.toLocal();
  return '${l.day} ${months[l.month - 1]} ${l.year}';
}
