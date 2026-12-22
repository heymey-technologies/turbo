import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:hm_core/hm_core.dart';
import 'package:hm_data/hm_data.dart';

/// The app's provider scope, rebuilt from scratch whenever the learner signs out (on purpose or because the
/// server ended the session). Every cached provider (Today, progress, profile and the rest) is dropped, and the
/// study data on the phone (outbox, lamps, Exam Hall answers) is wiped first, so the next account on this
/// phone never sees or sends the previous account's data.
class UserScope extends StatefulWidget {
  const UserScope({super.key, required this.overrides, required this.child});

  final List<Override> overrides;
  final Widget child;

  @override
  State<UserScope> createState() => _UserScopeState();
}

class _UserScopeState extends State<UserScope> {
  int _epoch = 0;

  Future<void> _reset(UserDataWiper wiper) async {
    try {
      await wiper.wipe();
    } on Object {
      // The stamped outbox still refuses another account's rows; carry on with the reset.
    }
    if (mounted) setState(() => _epoch++);
  }

  @override
  Widget build(BuildContext context) => ProviderScope(
    key: ValueKey(_epoch),
    // Errors are shown with a "Try again" button instead of silent retries.
    retry: (_, _) => null,
    overrides: widget.overrides,
    child: _SignOutWatcher(onSignedOut: _reset, child: widget.child),
  );
}

class _SignOutWatcher extends ConsumerWidget {
  const _SignOutWatcher({required this.onSignedOut, required this.child});

  final Future<void> Function(UserDataWiper wiper) onSignedOut;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(sessionProvider, (previous, next) {
      if (previous == SessionStatus.signedIn &&
          next == SessionStatus.signedOut) {
        onSignedOut(ref.read(userDataWiperProvider));
      }
    });
    return child;
  }
}
