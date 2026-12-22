import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

import 'limits_models.dart';

/// What the free plan includes and what I have used (server truth; not kept across sign-ins).
final myLimitsProvider = FutureProvider.autoDispose<MyLimitsView>(
  (ref) async =>
      MyLimitsView.fromJson(await ref.watch(hmApiProvider).getMyLimits()),
);

/// Remembers, on this phone, the IST day the Pro sheet last opened for each feature.
class LimitSheetSeen {
  LimitSheetSeen(this._kv);
  final SecureKeyValue _kv;

  static String key(String feature) => 'hm.limit_sheet.$feature';

  Future<String?> lastDay(String feature) => _kv.read(key(feature));
  Future<void> mark(String feature, DateTime now) =>
      _kv.write(key(feature), istDayOf(now));
}

final limitSheetSeenProvider = Provider<LimitSheetSeen>(
  (ref) => LimitSheetSeen(ref.watch(secureKeyValueProvider)),
);
