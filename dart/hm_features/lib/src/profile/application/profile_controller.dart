import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

import '../../alerts/application/push_registration.dart';
import '../../invite/application/invite_controller.dart';
import '../../onboarding/data/sign_in_platform.dart';

import '../data/profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ApiProfileRepository(
    ref.watch(hmApiProvider),
    ref.watch(deviceIdStoreProvider),
  ),
);

/// The signed-in user, with Calm Mode switching (§10.7).
class MeController extends AsyncNotifier<MeInfo> {
  @override
  Future<MeInfo> build() => ref.watch(profileRepositoryProvider).me();

  Future<void> setCalmMode(bool on) async {
    final updated = await ref.read(profileRepositoryProvider).setCalmMode(on);
    state = AsyncData(updated);
  }

  /// Saves the avatar picture: [key] is a catalogue key such as `f_braids_diya`, never a link.
  Future<void> setAvatarKey(String key) async {
    final updated = await ref.read(profileRepositoryProvider).setAvatarKey(key);
    state = AsyncData(updated);
  }

  Future<void> setHideFromLeaderboards(bool hide) async {
    final updated = await ref
        .read(profileRepositoryProvider)
        .setHideFromLeaderboards(hide);
    state = AsyncData(updated);
  }

  /// [on] null means automatic (on for phones with 3 GB of memory or less).
  Future<void> setLiteMode(bool? on) async {
    final updated = await ref.read(profileRepositoryProvider).setLiteMode(on);
    state = AsyncData(updated);
  }

  Future<void> setNickname(String name) async {
    final updated = await ref.read(profileRepositoryProvider).setNickname(name);
    state = AsyncData(updated);
  }

  /// Log out (this device) or log out of all devices. Signed out locally even when offline.
  Future<void> logout({bool allDevices = false}) async {
    final repo = ref.read(profileRepositoryProvider);
    // Release the phone while the session still works, so the next account gets none of this one's notices.
    await ref.read(pushRegistrarProvider).unregister();
    try {
      allDevices ? await repo.logoutAll() : await repo.logout();
    } on HmApiException {
      // The tokens are already forgotten on this phone.
    }
    // Android forgets which passkey or Google account was used, so the next sign-in asks again.
    await ref.read(signInPlatformProvider).signOut();
    ref.read(sessionProvider.notifier).markSignedOut();
  }
}

final meProvider = AsyncNotifierProvider<MeController, MeInfo>(
  MeController.new,
);

enum DeleteStep { explain, code, scheduled }

@immutable
class DeleteAccountState {
  const DeleteAccountState({
    this.step = DeleteStep.explain,
    this.busy = false,
    this.error,
    this.scheduledFor,
    this.resendAfterSeconds = 60,
  });

  final DeleteStep step;
  final bool busy;
  final String? error;
  final DateTime? scheduledFor;
  final int resendAfterSeconds;
}

/// Delete account (§38 step 7): explain the 7-day grace period → code → scheduled → signed out.
class DeleteAccountController extends Notifier<DeleteAccountState> {
  @override
  DeleteAccountState build() => const DeleteAccountState();

  Future<void> sendCode(String email) async {
    state = const DeleteAccountState(busy: true);
    try {
      final seconds = await ref
          .read(profileRepositoryProvider)
          .requestDeleteCode(email);
      state = DeleteAccountState(
        step: DeleteStep.code,
        resendAfterSeconds: seconds,
      );
    } on HmApiException catch (e) {
      state = DeleteAccountState(error: e.message);
    }
  }

  Future<void> confirm(String code) async {
    if (state.busy) return;
    state = DeleteAccountState(
      step: DeleteStep.code,
      busy: true,
      resendAfterSeconds: state.resendAfterSeconds,
    );
    try {
      final when = await ref
          .read(profileRepositoryProvider)
          .deleteAccount(code);
      state = DeleteAccountState(
        step: DeleteStep.scheduled,
        scheduledFor: when,
      );
    } on HmApiException catch (e) {
      state = DeleteAccountState(
        step: DeleteStep.code,
        error: e.message,
        resendAfterSeconds: state.resendAfterSeconds,
      );
    }
  }

  void finish() => ref.read(sessionProvider.notifier).markSignedOut();
}

final deleteAccountProvider =
    NotifierProvider.autoDispose<DeleteAccountController, DeleteAccountState>(
      DeleteAccountController.new,
    );

enum SaveProgressStep { email, code, done }

@immutable
class SaveProgressState {
  const SaveProgressState({
    this.step = SaveProgressStep.email,
    this.email = '',
    this.busy = false,
    this.error,
    this.resendAfterSeconds = 60,
    this.merged = true,
  });

  final SaveProgressStep step;
  final String email;
  final bool busy;
  final String? error;
  final int resendAfterSeconds;

  /// False when the email already had an account: signed in there, guest progress not moved.
  final bool merged;
}

/// Guest mode "Save your progress": email → code → signed in with the email (same account, or the
/// email's existing account with the guest progress left behind, said plainly).
class SaveProgressController extends Notifier<SaveProgressState> {
  static final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  @override
  SaveProgressState build() => const SaveProgressState();

  Future<void> sendCode(String email) async {
    final trimmed = email.trim();
    if (!_emailPattern.hasMatch(trimmed)) {
      state = SaveProgressState(
        email: trimmed,
        error: 'Please enter a valid email address.',
      );
      return;
    }
    state = SaveProgressState(email: trimmed, busy: true);
    try {
      final seconds = await ref
          .read(profileRepositoryProvider)
          .requestSaveProgressCode(trimmed);
      state = SaveProgressState(
        step: SaveProgressStep.code,
        email: trimmed,
        resendAfterSeconds: seconds,
      );
    } on HmApiException catch (e) {
      state = SaveProgressState(email: trimmed, error: e.message);
    }
  }

  Future<void> confirm(String code) async {
    if (state.busy) return;
    final email = state.email;
    final resend = state.resendAfterSeconds;
    state = SaveProgressState(
      step: SaveProgressStep.code,
      email: email,
      busy: true,
      resendAfterSeconds: resend,
    );
    try {
      final progress = await ref
          .read(profileRepositoryProvider)
          .saveGuestProgress(email, code);
      state = SaveProgressState(
        step: SaveProgressStep.done,
        email: email,
        merged: progress != 'not_merged',
      );
      ref.invalidate(meProvider);
      // The session may belong to another account now, so this phone's push token moves to it.
      unawaited(ref.read(pushRegistrarProvider).registerIfAvailable());
      // The guest kept the invite code until now; the account exists with an email, so claim it once.
      // It never throws and keeps the code when the network fails, so it cannot break saving progress.
      await claimPendingInviteCode(
        pending: ref.read(pendingInviteCodeProvider),
        api: ref.read(hmApiProvider),
        isGuest: false,
      );
    } on HmApiException catch (e) {
      state = SaveProgressState(
        step: SaveProgressStep.code,
        email: email,
        error: e.message,
        resendAfterSeconds: resend,
      );
    }
  }
}

final saveProgressProvider =
    NotifierProvider.autoDispose<SaveProgressController, SaveProgressState>(
      SaveProgressController.new,
    );

/// The user's DPDP choices: the current notice and the latest choice per purpose (§23, §30).
@immutable
class DataChoices {
  const DataChoices({required this.notice, required this.choices});

  final ConsentNoticeInfo notice;

  /// Purpose wire value → granted.
  final Map<String, bool> choices;

  List<ConsentPurposeInfo> get optional =>
      notice.purposes.where((p) => !p.required).toList();

  bool granted(String purpose) => choices[purpose] == true;
}

/// "Your data choices" in Profile: optional purposes can be switched any time. Every save sends ALL
/// purposes with the CURRENT notice version (never hard-coded); required purposes stay granted.
class DataChoicesController extends AsyncNotifier<DataChoices> {
  @override
  Future<DataChoices> build() async {
    final repo = ref.watch(profileRepositoryProvider);
    final (notice, choices) = await (
      repo.consentNotice(),
      repo.myConsents(),
    ).wait;
    return DataChoices(notice: notice, choices: choices);
  }

  Future<void> setOptional(String purpose, bool granted) async {
    final current = state.value;
    if (current == null) return;
    final all = {
      for (final p in current.notice.purposes)
        p.purpose: p.required
            ? true
            : (p.purpose == purpose ? granted : current.granted(p.purpose)),
    };
    await ref
        .read(profileRepositoryProvider)
        .saveConsents(current.notice.version, all);
    state = AsyncData(DataChoices(notice: current.notice, choices: all));
  }
}

final dataChoicesProvider =
    AsyncNotifierProvider<DataChoicesController, DataChoices>(
      DataChoicesController.new,
    );
