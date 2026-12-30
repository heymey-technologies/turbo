import 'package:flutter/foundation.dart';

/// One push as it reaches the app (server: `fcm-sender.ts`). Planned nudges carry a title, a body and a route;
/// the other alerts carry only their template key, and the app writes the words.
@immutable
class PushMessage {
  const PushMessage({
    this.templateKey = '',
    this.title,
    this.body,
    this.route,
    this.noticeId,
  });

  factory PushMessage.fromData(
    Map<String, dynamic> data, {
    String? title,
    String? body,
  }) {
    String? text(String key) {
      final v = data[key];
      return v is String && v.isNotEmpty ? v : null;
    }

    return PushMessage(
      templateKey: text('templateKey') ?? '',
      title: title,
      body: body,
      route: text('route'),
      noticeId: text('noticeId'),
    );
  }

  final String templateKey;
  final String? title;
  final String? body;
  final String? route;
  final String? noticeId;

  /// `exam_alert:<id>` is one kind of alert whatever the id is.
  String get kind => templateKey.split(':').first;

  /// The screen a tap opens. Always one the app knows; `/today` when the push names none.
  String get target {
    // This nudge is about the check itself, not the lesson.
    if (templateKey == 'nudge.lit_check_pending') {
      final topic = RegExp(r'^/topic/([\w-]{1,64})$').firstMatch(route ?? '');
      if (topic != null) return '/check/${topic[1]}/lit';
    }
    return safePushRoute(route) ??
        switch (kind) {
          'exam_alert' => '/alerts',
          'social.new_follower' => '/notices',
          'readiness.sunday_report' => '/reports',
          _ => '/today',
        };
  }

  /// One line for a toast while the app is open. Null when there is nothing worth interrupting for: rows that also
  /// land in the activity inbox are already announced from there, and a study reminder is pointless mid-study.
  String? get toast => switch (kind) {
    'exam_alert' => 'New official news about one of your exams.',
    'readiness.sunday_report' => 'Your Sunday Report is ready.',
    'study.reminder' || 'social.new_follower' => null,
    _ => noticeId == null ? (title ?? body) : null,
  };
}

/// Screens a notification may open, exactly as the app router names them.
const _screens = {
  '/today', '/map', '/alerts', '/play', '/plan', '/relight', '/mistakes', //
  '/trophies', '/notices', '/reports', '/readiness', '/exam-hall', '/papers',
  '/current-affairs', '/chats', '/rankings', '/syllabus', '/squad', '/rooms',
  '/focus', '/stats', '/journey', '/saved', '/library', '/help', '/store',
};

/// Screens that take one id.
final _withId = RegExp(
  r'^/(?:(?:lesson|reports|squad|people|practice|pyq)/[\w-]{1,64}'
  r'|help/t/[\w-]{1,64}'
  r'|check/[\w-]{1,64}/(?:lit|recall|relight|gold))$',
);

/// Turns the route in a notification into one this app has, or null. A push is outside input, so only the screens
/// above pass: no web links, no unknown paths, and never a query string. Names the server uses for screens this app
/// calls something else are translated.
String? safePushRoute(String? raw) {
  if (raw == null || !raw.startsWith('/') || raw.startsWith('//')) return null;
  final path = raw.split(RegExp('[?#]')).first;
  if (_screens.contains(path) || _withId.hasMatch(path)) return path;
  if (path == '/notifications' || path == '/follow-requests') return '/notices';
  // Opens the topic's lesson, which leads on to its checks.
  final topic = RegExp(r'^/topic/([\w-]{1,64})$').firstMatch(path);
  if (topic != null) return '/lesson/${topic[1]}';
  // Posts and squad requests open from their row in the activity inbox.
  if (RegExp(
    r'^/(?:post/[\w-]{1,64}|squad/[\w-]{1,64}/requests)$',
  ).hasMatch(path)) {
    return '/notices';
  }
  // A mock is continued from Exam Hall; there is no link to one attempt.
  if (RegExp(r'^/exam-hall/attempts/[\w-]{1,64}$').hasMatch(path)) {
    return '/exam-hall';
  }
  // "/practice?quick=1" names no exam; the map is where practice starts.
  if (path == '/practice') return '/map';
  return null;
}
