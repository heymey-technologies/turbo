import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';
import '../application/profile_controller.dart';
import 'avatar_picker.dart';

/// Allowed by the API: 3-24 letters, digits, spaces, dots or underscores.
final _nameRule = RegExp(r'^[A-Za-z0-9 ._]{3,24}$');

/// "What should we call you?" (right after onboarding): a display name and an avatar. The name is what the leaderboard
/// shows if you join it; it never has to be your real name. A name is required: there is no "Later", and the back
/// button and swipe do nothing until the name is saved. [mandatory] is false only when a learner opens it on purpose
/// from a screen that offers a way back (for example the feed).
class NameScreen extends ConsumerStatefulWidget {
  const NameScreen({super.key, this.mandatory = true});

  final bool mandatory;

  @override
  ConsumerState<NameScreen> createState() => _NameScreenState();
}

class _NameScreenState extends ConsumerState<NameScreen> {
  late final _name = TextEditingController(
    text: ref.read(meProvider).value?.nickname ?? '',
  );
  late String? _key;
  late final String? _startKey;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final me = ref.read(meProvider).value;
    // The account already has a default picked from the user id, so there is always something to show.
    _startKey = me?.avatarKey;
    _key = me?.avatarKey ?? HmAvatars.defaultKey(me?.id ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (!_nameRule.hasMatch(name)) {
      setState(
        () => _error =
            'Use 3 to 24 English letters or numbers, like Priya or Arun K.',
      );
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(meProvider.notifier).setNickname(name);
      final key = _key;
      if (key != null && key != _startKey) {
        await ref.read(meProvider.notifier).setAvatarKey(key);
      }
      // pop() (not maybePop) so the screen closes even though the back button is blocked while it is required.
      if (mounted) Navigator.of(context).pop();
    } on Object catch (e) {
      if (mounted) setState(() => _error = messageOf(e));
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    return PopScope(
      canPop: !widget.mandatory,
      child: Scaffold(
        backgroundColor: p.background,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: ListView(
                padding: const EdgeInsets.all(HmSpace.lg),
                children: [
                  if (!widget.mandatory)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        key: const Key('name-back'),
                        tooltip: 'Back',
                        icon: const Icon(Icons.arrow_back_rounded),
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ),
                  Center(
                    child: Semantics(
                      label: 'Your avatar',
                      child: HmAvatar(
                        key: const Key('avatar-preview'),
                        avatarKey: _key,
                        name: _name.text,
                        size: 112,
                      ),
                    ),
                  ),
                  const SizedBox(height: HmSpace.lg),
                  Text(
                    'What should we call you?',
                    textAlign: TextAlign.center,
                    style: text.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: HmSpace.xs),
                  Text(
                    'Mey will greet you by this name, and friends see it if you join the feed or a leaderboard. It does not have to be your real name. Then pick a picture.',
                    textAlign: TextAlign.center,
                    style: text.bodyMedium?.copyWith(color: p.textMuted),
                  ),
                  const SizedBox(height: HmSpace.lg),
                  TextField(
                    key: const Key('name-field'),
                    controller: _name,
                    maxLength: 24,
                    textCapitalization: TextCapitalization.words,
                    autofillHints: const [AutofillHints.givenName],
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => _save(),
                    decoration: InputDecoration(
                      labelText: 'Your name',
                      errorText: _error,
                      filled: true,
                      fillColor: p.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(HmRadius.lg),
                      ),
                    ),
                  ),
                  const SizedBox(height: HmSpace.md),
                  AvatarPickerPanel(
                    selected: _key,
                    onSelect: (k) => setState(() => _key = k),
                  ),
                  const SizedBox(height: HmSpace.xl),
                  HmChunkyButton(
                    key: const Key('name-save'),
                    label: 'Save and continue',
                    expand: true,
                    busy: _busy,
                    onPressed: _busy || _name.text.trim().isEmpty
                        ? null
                        : _save,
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

/// Opens [NameScreen] after onboarding whenever the account has no name yet. The screen cannot be skipped, so an
/// account that never saved a name is asked again the next time Today opens until it does.
class NamePrompt extends ConsumerStatefulWidget {
  const NamePrompt({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<NamePrompt> createState() => _NamePromptState();
}

class _NamePromptState extends ConsumerState<NamePrompt> {
  bool _checked = false;

  Future<void> _check(MeInfo me) async {
    _checked = true;
    if ((me.nickname ?? '').trim().isNotEmpty || !mounted) return;
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const NameScreen(),
          fullscreenDialog: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(meProvider).value;
    if (me != null && !_checked) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_check(me));
      });
    }
    return widget.child;
  }
}
