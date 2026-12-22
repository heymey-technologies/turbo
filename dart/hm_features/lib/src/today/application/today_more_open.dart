import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

const _key = 'hm.today.more.day';

/// True the first time Today opens on a calendar day (the phone's day), false after that. "More for today" opens
/// once so the day's check-in, alerts and goals are noticed, then rests as one summary line the learner can open.
/// Never blocks anything: if storage fails the section stays closed.
final todayMoreOpenProvider = FutureProvider<bool>((ref) async {
  final kv = ref.read(secureKeyValueProvider);
  final now = ref.read(clockProvider)();
  final day =
      '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  try {
    if (await kv.read(_key) == day) return false;
    await kv.write(_key, day);
    return true;
  } on Object {
    return false;
  }
});
