import 'dart:async';

import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

/// What to tell the learner about a failure: the kind of toast, a plain sentence and, when there is one, the
/// thing they can do about it (release 2.1, item 11).
@immutable
class HmFailure {
  const HmFailure(this.kind, this.message, {this.retryable = false});

  final HmToastKind kind;
  final String message;

  /// True when trying the same thing again can work (network, timeout, rate limit, server hiccup).
  final bool retryable;
}

/// Maps any client-side failure to plain English. Server messages are already written for people, so they are
/// kept; only transport problems and bare status codes get our own words.
HmFailure failureOf(Object error) {
  if (error is TimeoutException) {
    return const HmFailure(
      HmToastKind.offline,
      'The connection is slow right now. Try again in a moment.',
      retryable: true,
    );
  }
  if (error is! HmApiException) {
    return const HmFailure(
      HmToastKind.error,
      'That did not work this time. Try again, and if it keeps happening, tell us from Help.',
      retryable: true,
    );
  }
  final e = error;
  if (e.isNetwork) {
    return const HmFailure(
      HmToastKind.offline,
      'You are offline. Check your internet and try again. Study you do offline is saved and sent later.',
      retryable: true,
    );
  }
  final status = e.statusCode ?? 0;
  if (e.code == 'RATE_LIMITED' || status == 429) {
    final wait = e.retryAfterSeconds;
    return HmFailure(
      HmToastKind.warning,
      wait != null && wait > 0
          ? 'Too many tries in a short time. Wait ${_wait(wait)} and try again.'
          : 'Too many tries in a short time. Wait a little and try again.',
      retryable: true,
    );
  }
  if (e.code == 'DM_NOT_ALLOWED') {
    return HmFailure(
      HmToastKind.warning,
      _hasOwnWords(e)
          ? e.message
          : 'You can message them once you follow each other, or if they allow messages from anyone.',
    );
  }
  if (e.code == 'CHAT_PAUSED' ||
      e.code == 'CHAT_UNAVAILABLE' ||
      e.code == 'CHAT_ENCRYPTION_NOT_CONFIGURED') {
    return const HmFailure(
      HmToastKind.warning,
      'People chats are paused on our side for now. Your account is fine. Try again a little later.',
      retryable: true,
    );
  }
  if (e.code == 'USER_NOT_FOUND') {
    return const HmFailure(
      HmToastKind.warning,
      'We could not find that person. They may have left HeyMey.',
    );
  }
  if (status == 401 || e.code == 'UNAUTHENTICATED') {
    return const HmFailure(
      HmToastKind.permission,
      'You are signed out. Sign in again to carry on.',
    );
  }
  if (status == 403 || e.code == 'FORBIDDEN') {
    return HmFailure(
      HmToastKind.permission,
      _hasOwnWords(e) ? e.message : 'Your account cannot do this.',
    );
  }
  if (status >= 500 &&
      e.code != HmApiException.unknownError &&
      _hasOwnWords(e)) {
    // The server named the problem (for example "The challenge is not ready yet"): say that, not a vague apology.
    return HmFailure(HmToastKind.warning, e.message, retryable: true);
  }
  if (e.code == HmApiException.unknownError || status >= 500) {
    return const HmFailure(
      HmToastKind.error,
      'This one is on our side, not yours. Nothing was lost. Try again in a minute.',
      retryable: true,
    );
  }
  return HmFailure(HmToastKind.error, e.message);
}

bool _hasOwnWords(HmApiException e) =>
    e.message.trim().isNotEmpty && e.message != HmApiException.unknownMessage;

String _wait(int seconds) {
  if (seconds < 60) return '$seconds seconds';
  final m = (seconds / 60).ceil();
  return m == 1 ? '1 minute' : '$m minutes';
}

/// Shows [error] as a toast. Pass [onRetry] to offer "Try again" when trying again can help.
void showFailure(BuildContext context, Object error, {VoidCallback? onRetry}) {
  final f = failureOf(error);
  HmToast.show(
    context,
    f.message,
    kind: f.kind,
    actionLabel: f.retryable && onRetry != null ? 'Try again' : null,
    onAction: f.retryable ? onRetry : null,
  );
}

/// A device permission was refused (camera, notifications, usage access). [onOpenSettings] opens the place where
/// the learner can allow it.
void showPermissionDenied(
  BuildContext context,
  String what, {
  VoidCallback? onOpenSettings,
}) => HmToast.show(
  context,
  'HeyMey needs $what for this. You can allow it in your phone settings.',
  kind: HmToastKind.permission,
  actionLabel: onOpenSettings == null ? null : 'Open settings',
  onAction: onOpenSettings,
);

/// [showFailure] for a target captured before an `await` with `HmToast.of(context)`.
extension HmToastFailures on HmToastTarget {
  void failure(Object error, {VoidCallback? onRetry}) {
    final f = failureOf(error);
    show(
      f.message,
      kind: f.kind,
      actionLabel: f.retryable && onRetry != null ? 'Try again' : null,
      onAction: f.retryable ? onRetry : null,
    );
  }
}

/// A full-screen failure with the reason and, when trying again can help, a retry button. Offline, signed-out and
/// not-allowed failures each get their own title, so the learner knows what kind of problem it is.
class HmFailureView extends StatelessWidget {
  const HmFailureView({super.key, required this.error, this.onRetry});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final f = failureOf(error);
    return HmErrorView(
      title: switch (f.kind) {
        HmToastKind.offline => 'No connection',
        HmToastKind.permission => 'Not available to you',
        HmToastKind.warning => 'Please wait a moment',
        _ => 'Could not load this',
      },
      mood: f.kind == HmToastKind.offline ? HmMood.worried : HmMood.oops,
      message: f.message,
      onRetry: f.retryable || f.kind == HmToastKind.error ? onRetry : null,
    );
  }
}
