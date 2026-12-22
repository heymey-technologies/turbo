import 'dart:async';

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';
import '../../profile/application/profile_controller.dart';
import 'expo_challenge_screen.dart';
import 'expo_checklist_screen.dart';

const _seenKey = 'hm-expo-welcome-seen';

/// True when someone passed the Expo Challenge before signing in and still has to post about it. Today then opens the
/// sticker checklist once, as soon as the account has a name.
class ExpoPostPending extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final expoPostPendingProvider = NotifierProvider<ExpoPostPending, bool>(
  ExpoPostPending.new,
);

/// First thing a new visitor sees (stall flow): the Expo Challenge comes before the long set-up, so people who scan
/// the QR can play at once. [child] is the normal onboarding. The welcome shows once per device; "Set up my account"
/// and finishing the challenge both lead on to [child].
class ExpoFirstGate extends ConsumerStatefulWidget {
  const ExpoFirstGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ExpoFirstGate> createState() => _ExpoFirstGateState();
}

class _ExpoFirstGateState extends ConsumerState<ExpoFirstGate> {
  bool? _seen;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    bool seen;
    try {
      seen = await ref.read(secureKeyValueProvider).read(_seenKey) != null;
    } on Object {
      seen = true; // storage trouble must never trap a visitor on the welcome
    }
    if (mounted) setState(() => _seen = seen);
  }

  Future<void> _leave({required bool needsPost}) async {
    if (needsPost) ref.read(expoPostPendingProvider.notifier).set(true);
    try {
      await ref.read(secureKeyValueProvider).write(_seenKey, '1');
    } on Object {
      // Ignored: worst case the welcome shows once more.
    }
    if (mounted) setState(() => _seen = true);
  }

  @override
  Widget build(BuildContext context) {
    final seen = _seen;
    if (seen == null) {
      return const Scaffold(body: HmLoadingView(label: 'Opening HeyMey'));
    }
    if (seen) return widget.child;
    return ExpoWelcomeScreen(onLeave: _leave);
  }
}

/// "Play the Expo Challenge" before any account set-up (stall flow). Playing makes a guest profile on this phone (18+
/// only, as for "Try it now"); the sticker code itself still needs a signed-in account and a post, so the result
/// leads to sign-in and then back to the checklist.
class ExpoWelcomeScreen extends ConsumerStatefulWidget {
  const ExpoWelcomeScreen({super.key, required this.onLeave});

  /// Called with true when the visitor passed and still has to post for the sticker code.
  final Future<void> Function({required bool needsPost}) onLeave;

  @override
  ConsumerState<ExpoWelcomeScreen> createState() => _ExpoWelcomeScreenState();
}

class _ExpoWelcomeScreenState extends ConsumerState<ExpoWelcomeScreen> {
  bool _adult = false;
  bool _busy = false;
  String? _error;

  Future<void> _play() async {
    if (!_adult || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(hmApiProvider)
          .startGuestSession(
            deviceId: await ref.read(deviceIdStoreProvider).deviceId(),
            platform: kIsWeb
                ? ClientPlatform.web
                : defaultTargetPlatform == TargetPlatform.iOS
                ? ClientPlatform.ios
                : ClientPlatform.android,
          );
      if (!mounted) return;
      final needsPost = await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          builder: (ctx) => ExpoChallengeScreen(
            onContinueToSignIn: (passed) => Navigator.of(ctx).pop(passed),
          ),
        ),
      );
      if (needsPost != null) await widget.onLeave(needsPost: needsPost);
    } on Object catch (e) {
      if (mounted) setState(() => _error = messageOf(e));
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.all(HmSpace.lg),
              children: [
                const HmMey(HmPic.meyHandsUp, size: 130, float: false),
                const SizedBox(height: HmSpace.md),
                Semantics(
                  header: true,
                  child: Text(
                    'Play the Expo Challenge',
                    textAlign: TextAlign.center,
                    style: text.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: HmSpace.xs),
                Text(
                  '10 questions, 20 seconds each, about 4 minutes. No sign-in needed to play.',
                  textAlign: TextAlign.center,
                  style: text.bodyLarge?.copyWith(color: p.textMuted),
                ),
                const SizedBox(height: HmSpace.lg),
                HmCard(
                  key: const Key('expo-welcome-steps'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (i, line) in const [
                        'Play and pass the challenge.',
                        'Sign in and post about it on the feed.',
                        'Your sticker code appears. Show it at the stall.',
                      ].indexed)
                        Padding(
                          padding: const EdgeInsets.only(bottom: HmSpace.xs),
                          child: Text('${i + 1}. $line', style: text.bodyLarge),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: HmSpace.md),
                CheckboxListTile(
                  key: const Key('expo-age-confirm'),
                  value: _adult,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text('I am 18 or older'),
                  subtitle: const Text(
                    'Playing makes a temporary guest profile on this phone. Under 18? Set up your account instead and we will help you ask a parent or guardian.',
                  ),
                  onChanged: (v) => setState(() => _adult = v ?? false),
                ),
                if (_error != null) ...[
                  const SizedBox(height: HmSpace.sm),
                  Text(
                    _error!,
                    key: const Key('expo-welcome-error'),
                    style: text.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: HmSpace.lg),
                HmPrimaryButton(
                  key: const Key('expo-welcome-play'),
                  label: _busy ? 'Getting ready' : 'Play now',
                  onPressed: _adult && !_busy ? _play : null,
                ),
                const SizedBox(height: HmSpace.sm),
                HmSecondaryButton(
                  key: const Key('expo-welcome-skip'),
                  label: 'Set up my account',
                  onPressed: _busy
                      ? null
                      : () => widget.onLeave(needsPost: false),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens the sticker checklist once on Today after a pre-sign-in pass, when the account has its name. The checklist is
/// where the learner posts and the code then appears.
class ExpoResumePrompt extends ConsumerStatefulWidget {
  const ExpoResumePrompt({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ExpoResumePrompt> createState() => _ExpoResumePromptState();
}

class _ExpoResumePromptState extends ConsumerState<ExpoResumePrompt> {
  bool _opened = false;

  @override
  Widget build(BuildContext context) {
    final pending = ref.watch(expoPostPendingProvider);
    final me = ref.watch(meProvider).value;
    final named = (me?.nickname ?? '').trim().isNotEmpty;
    if (pending && named && !_opened) {
      _opened = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(expoPostPendingProvider.notifier).set(false);
        unawaited(
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const ExpoChecklistScreen(),
            ),
          ),
        );
      });
    }
    return widget.child;
  }
}
