// The page an emailed set-up link opens (r22): shows who invited you and to what, signs you in with an email code sent to the
// invited address, accepts once, then sends you to Desk sign-in. The token comes from the link's fragment, so it never
// reaches a server log; it is sent only in request bodies.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../home/presentation/desk_ui.dart';

String _err(Object e) =>
    e is HmApiException ? e.message : 'Something went wrong. Please try again.';

class InviteAcceptScreen extends ConsumerStatefulWidget {
  const InviteAcceptScreen({super.key, required this.token, this.onDone});
  final String token;
  final VoidCallback? onDone;
  @override
  ConsumerState<InviteAcceptScreen> createState() => _InviteAcceptScreenState();
}

class _InviteAcceptScreenState extends ConsumerState<InviteAcceptScreen> {
  Map<String, dynamic>? _preview;
  String? _error;
  bool _busy = false;
  bool _codeSent = false;
  bool _done = false;
  final _email = TextEditingController();
  final _code = TextEditingController();

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final p = await ref
          .read(hmApiProvider)
          .previewInstitutionInvite(widget.token);
      if (mounted) setState(() => _preview = p);
    } on Object catch (e) {
      if (mounted) setState(() => _error = _err(e));
    }
  }

  Future<void> _run(Future<void> Function() step) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await step();
    } on Object catch (e) {
      if (mounted) _error = _err(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = _preview;
    final role = p?['role'] == 'MENTOR' ? 'teacher or mentor' : 'administrator';
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: DeskCard(
              title: 'Set up your access',
              child: _done
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'You are set. Sign in to Desk with the same email. You will set up your authenticator app the first time.',
                        ),
                        const SizedBox(height: 12),
                        DeskButton(
                          key: const Key('invite-done'),
                          label: 'Go to Desk sign-in',
                          onPressed: widget.onDone,
                        ),
                      ],
                    )
                  : p == null && _error == null
                  ? const DeskLoading()
                  : p == null
                  ? DeskState(message: _error!)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'You are invited as $role of ${p['institutionName']}. The invitation was sent to ${p['emailHint']}.',
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          key: const Key('invite-email'),
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Your email address',
                          ),
                        ),
                        if (_codeSent)
                          TextField(
                            key: const Key('invite-code'),
                            controller: _code,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: '6-digit code from your email',
                            ),
                          ),
                        if (_error != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              _error!,
                              style: const TextStyle(color: DeskColors.danger),
                            ),
                          ),
                        const SizedBox(height: 12),
                        DeskButton(
                          key: const Key('invite-go'),
                          label: _codeSent
                              ? 'Confirm and accept'
                              : 'Send me a code',
                          busy: _busy,
                          onPressed: _busy
                              ? null
                              : () => unawaited(
                                  _run(() async {
                                    final api = ref.read(hmApiProvider);
                                    if (!_codeSent) {
                                      await api.requestOtp(_email.text.trim());
                                      setState(() => _codeSent = true);
                                      return;
                                    }
                                    await api.verifyOtp(
                                      email: _email.text.trim(),
                                      code: _code.text.trim(),
                                      deviceId: await ref
                                          .read(deviceIdStoreProvider)
                                          .deviceId(),
                                      platform: ClientPlatform.web,
                                    );
                                    await api.acceptInstitutionInvite(
                                      widget.token,
                                    );
                                    await api.logout();
                                    setState(() => _done = true);
                                  }),
                                ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
