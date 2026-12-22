import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:hm_core/hm_core.dart';

import '../domain/next_action.dart';

/// What this phone remembers for one learner (release 2.3): where they stopped, the days they studied, the
/// milestones already celebrated, their best practice score, their study reminder and their last choices.
/// Nothing here is sent anywhere; it lives in the phone's secure storage under the learner's id, so a second
/// learner on the same phone starts clean.
@immutable
class EngageMemory {
  const EngageMemory({
    this.resume,
    this.activeDays = const [],
    this.seen = const {},
    this.best,
    this.notifyAsked = false,
    this.reminderOn = false,
    this.reminderMinute = 19 * 60,
    this.choices = const {},
  });

  final ResumePoint? resume;

  /// IST days (yyyy-mm-dd) with a finished activity, oldest first.
  final List<String> activeDays;

  /// Milestone names already celebrated.
  final Set<String> seen;

  /// Best practice score so far (0..1), for "personal best".
  final double? best;

  /// The notification explainer was shown once (asked after the first win, never at launch).
  final bool notifyAsked;
  final bool reminderOn;

  /// Minute of the day (IST) for the study reminder.
  final int reminderMinute;

  /// Last choices to pre-fill: exam, session length, mock settings. String values only.
  final Map<String, String> choices;

  EngageMemory copyWith({
    ResumePoint? Function()? resume,
    List<String>? activeDays,
    Set<String>? seen,
    double? Function()? best,
    bool? notifyAsked,
    bool? reminderOn,
    int? reminderMinute,
    Map<String, String>? choices,
  }) => EngageMemory(
    resume: resume == null ? this.resume : resume(),
    activeDays: activeDays ?? this.activeDays,
    seen: seen ?? this.seen,
    best: best == null ? this.best : best(),
    notifyAsked: notifyAsked ?? this.notifyAsked,
    reminderOn: reminderOn ?? this.reminderOn,
    reminderMinute: reminderMinute ?? this.reminderMinute,
    choices: choices ?? this.choices,
  );

  String toJson() => jsonEncode({
    'v': 1,
    'resume': resume?.toJson(),
    'activeDays': activeDays,
    'seen': seen.toList()..sort(),
    'best': best,
    'notifyAsked': notifyAsked,
    'reminderOn': reminderOn,
    'reminderMinute': reminderMinute,
    'choices': choices,
  });

  static EngageMemory fromJson(String? raw) {
    if (raw == null || raw.isEmpty) return const EngageMemory();
    try {
      final j = jsonDecode(raw);
      if (j is! Map) return const EngageMemory();
      final minute = (j['reminderMinute'] as num?)?.toInt() ?? 19 * 60;
      final choices = j['choices'];
      return EngageMemory(
        resume: ResumePoint.fromJson(j['resume']),
        activeDays: [
          for (final d in (j['activeDays'] as List?) ?? const [])
            if (d is String) d,
        ],
        seen: {
          for (final s in (j['seen'] as List?) ?? const [])
            if (s is String) s,
        },
        best: (j['best'] as num?)?.toDouble(),
        notifyAsked: j['notifyAsked'] == true,
        reminderOn: j['reminderOn'] == true,
        reminderMinute: minute.clamp(0, 24 * 60 - 1),
        choices: {
          if (choices is Map)
            for (final e in choices.entries)
              if (e.key is String && e.value is String)
                e.key as String: e.value as String,
        },
      );
    } on FormatException {
      return const EngageMemory();
    }
  }
}

/// Reads and writes [EngageMemory] for one learner.
class EngageStore {
  EngageStore(this._kv, this._userId);

  final SecureKeyValue _kv;
  final String _userId;

  String get _key => 'engage.v1.$_userId';

  Future<EngageMemory> read() async {
    try {
      return EngageMemory.fromJson(await _kv.read(_key));
    } on Object {
      return const EngageMemory();
    }
  }

  Future<void> write(EngageMemory m) async {
    try {
      await _kv.write(_key, m.toJson());
    } on Object {
      // Storage refused (a locked keystore). The app works without memory; nothing to tell the learner.
    }
  }
}
