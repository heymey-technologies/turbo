import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:material_ui/material_ui.dart';

/// Light, dark or follow the phone. Kept on this phone only (it is a display choice, not account data).
class ThemeModeController extends Notifier<ThemeMode> {
  static const storageKey = 'hm.pref.theme';

  @override
  ThemeMode build() {
    unawaited(_load());
    // Warm light stays the default (BOLT-0117) until the learner picks something else.
    return ThemeMode.light;
  }

  Future<void> _load() async {
    final raw = await ref.read(secureKeyValueProvider).read(storageKey);
    final saved = ThemeMode.values.where((m) => m.name == raw).firstOrNull;
    if (saved != null && saved != state) state = saved;
  }

  Future<void> set(ThemeMode mode) async {
    state = mode;
    await ref.read(secureKeyValueProvider).write(storageKey, mode.name);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

/// "Show when I am studying" across all my groups. The server keeps it per group, so the switch reads every
/// group and writes every group. null when the learner is in no group.
class ShowStudyingController extends AsyncNotifier<bool?> {
  @override
  Future<bool?> build() async {
    final api = ref.watch(hmApiProvider);
    final mine = await api.mySquads();
    if (mine.isEmpty) return null;
    final details = await Future.wait([
      for (final s in mine) api.squadDetail('${s['id']}'),
    ]);
    return details.every((d) => d['myShowStudying'] == true);
  }

  Future<void> set(bool show) async {
    final api = ref.read(hmApiProvider);
    final previous = state.value;
    state = AsyncData(show);
    try {
      final mine = await api.mySquads();
      await Future.wait([
        for (final s in mine) api.setSquadPrivacy('${s['id']}', show),
      ]);
    } on Object {
      state = AsyncData(previous);
      rethrow;
    }
  }
}

final showStudyingProvider =
    AsyncNotifierProvider<ShowStudyingController, bool?>(
      ShowStudyingController.new,
    );
