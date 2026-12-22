import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

/// One friend who used my code. No names: only how far along they are.
@immutable
class InviteRow {
  const InviteRow({required this.status, required this.studyDays});

  /// joined | studying | rewarded
  final String status;
  final int studyDays;
}

/// `GET /v1/me/referral` (contract `MyReferral`).
@immutable
class MyReferral {
  const MyReferral({
    required this.code,
    required this.link,
    required this.rewardPoints,
    required this.daysToQualify,
    required this.monthlyCap,
    this.claimWindowDays = 14,
    required this.joined,
    required this.qualified,
    required this.pointsEarned,
    required this.invites,
    this.invitedBy,
  });

  factory MyReferral.fromJson(Map<String, dynamic> j) {
    int n(Object? v) => (v as num?)?.toInt() ?? 0;
    InviteRow row(Object? o) {
      final m = (o as Map?)?.cast<String, dynamic>() ?? const {};
      return InviteRow(
        status: m['status'] as String? ?? 'joined',
        studyDays: n(m['studyDays']),
      );
    }

    return MyReferral(
      code: j['code'] as String? ?? '',
      link: j['link'] as String? ?? 'https://heymey.app/try',
      rewardPoints: n(j['rewardPoints']),
      daysToQualify: n(j['daysToQualify']),
      monthlyCap: n(j['monthlyCap']),
      // Older API builds do not send it; 14 was their fixed window.
      claimWindowDays: (j['claimWindowDays'] as num?)?.toInt() ?? 14,
      joined: n(j['joined']),
      qualified: n(j['qualified']),
      pointsEarned: n(j['pointsEarned']),
      invites: [for (final o in (j['invites'] as List?) ?? const []) row(o)],
      invitedBy: j['invitedBy'] == null ? null : row(j['invitedBy']),
    );
  }

  final String code;
  final String link;
  final int rewardPoints;
  final int daysToQualify;
  final int monthlyCap;
  final int claimWindowDays;
  final int joined;
  final int qualified;
  final int pointsEarned;
  final List<InviteRow> invites;
  final InviteRow? invitedBy;
}

final myReferralProvider = FutureProvider.autoDispose<MyReferral>(
  (ref) async =>
      MyReferral.fromJson(await ref.watch(hmApiProvider).myReferral()),
);

/// A friend's invite code typed in onboarding (or carried in a `?ref=` link), kept until it can be claimed.
class PendingInviteCode {
  PendingInviteCode(this._store);

  static const key = 'hm.pendingInviteCode';
  static final _shape = RegExp(r'^[A-Z0-9]{4,12}$');

  final SecureKeyValue _store;

  /// Upper-cased and trimmed; null when it cannot be a code.
  static String? normalise(String? raw) {
    final c = raw?.trim().toUpperCase() ?? '';
    return _shape.hasMatch(c) ? c : null;
  }

  Future<String?> read() async => normalise(await _store.read(key));

  Future<void> save(String? raw) async {
    final c = normalise(raw);
    c == null ? await _store.delete(key) : await _store.write(key, c);
  }

  Future<void> clear() => _store.delete(key);
}

final pendingInviteCodeProvider = Provider<PendingInviteCode>(
  (ref) => PendingInviteCode(ref.watch(secureKeyValueProvider)),
);

/// After sign-in: claims a pending invite code once. Guests keep it until they sign in with email.
/// A code the server refuses (wrong, own, already used, too late) is dropped; a network or server failure keeps it.
Future<void> claimPendingInviteCode({
  required PendingInviteCode pending,
  required HmApi api,
  required bool isGuest,
}) async {
  if (isGuest) return;
  final code = await pending.read();
  if (code == null) return;
  try {
    await api.claimReferral(code);
    await pending.clear();
  } on HmApiException catch (e) {
    final s = e.statusCode;
    if (e.isNetwork || s == null || s == 401 || s == 429 || s >= 500) return;
    await pending.clear();
  } on Object {
    return;
  }
}
