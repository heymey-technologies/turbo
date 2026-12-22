// Desk Email and OTP usage (Admin): quota tiles with honest thresholds, the 7-day chart, empty and error states, 200% text.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_desk/hm_desk.dart';
import 'package:material_ui/material_ui.dart';

Map<String, dynamic> counts(int sent, [int failed = 0, int stop = 0]) => {
  'sent': sent,
  'failed': failed,
  'quotaExhausted': stop,
  'skipped': 0,
};

Map<String, dynamic> provider(
  String name, {
  required int used,
  required int limit,
  required String level,
  String role = 'primary',
  bool configured = true,
  int sent = 0,
  bool withDays = true,
}) => {
  'provider': name,
  'configured': configured,
  'role': role,
  'dailyLimit': limit,
  'used': used,
  'percentUsed': limit == 0 ? null : (used * 100 ~/ limit),
  'remaining': (limit - used).clamp(0, limit),
  'level': level,
  'today': counts(sent, 2, 1),
  'days': [
    for (var i = 0; i < 7; i++)
      {'dayKey': '2026-12-0${2 + i}', ...counts(i * 3, i == 6 ? 2 : 0)},
  ],
  'byPurpose': <Map<String, dynamic>>[],
};

Map<String, dynamic> report({
  bool tableReady = true,
  bool hasData = true,
  String brevoLevel = 'ok',
  int brevoUsed = 120,
}) => {
  'generatedAt': '2026-12-08T04:30:00.000Z',
  'dayKey': '2026-12-08',
  'recording': {'tableReady': tableReady, 'hasData': hasData},
  'providers': [
    provider(
      'brevo',
      used: brevoUsed,
      limit: 300,
      level: brevoLevel,
      sent: 118,
    ),
    provider(
      'smtp',
      used: 5,
      limit: 500,
      level: 'ok',
      role: 'fallback',
      sent: 5,
    ),
  ],
  'purposesToday': [
    {'purpose': 'login', ...counts(100, 2, 1)},
    {'purpose': 'password_reset', ...counts(9)},
  ],
  'abuse': {
    'guardEnabled': true,
    'refusedToday': 11,
    'refusedByReason': [
      {'reason': 'disposable_domain', 'today': 4, 'last7Days': 20},
      {'reason': 'email_limit', 'today': 7, 'last7Days': 9},
    ],
    'blocksActive': 2,
    'disposableRefusalsToday': 4,
    'budget': {
      'used': 250,
      'limit': 300,
      'percentUsed': 83,
      'signupStopAt': 240,
      'signupStopped': true,
    },
  },
  'failures': [
    {
      'at': '2026-12-08T03:00:00.000Z',
      'provider': 'brevo',
      'purpose': 'login',
      'errorCode': 'http_429',
    },
  ],
};

Future<void> pump(
  WidgetTester tester,
  Future<Map<String, dynamic>> Function() load, {
  double textScale = 1,
  Size size = const Size(1400, 2400),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [emailUsageProvider.overrideWith((ref) => load())],
      child: MaterialApp(
        theme: HmTheme.dark(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const Scaffold(body: EmailUsageScreen()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'shows Brevo and SMTP separately with used, quota and what is left',
    (tester) async {
      await pump(tester, () async => report());
      expect(find.text('Brevo'), findsOneWidget);
      expect(find.text('SMTP (Gmail)'), findsOneWidget);
      expect(find.text('120'), findsOneWidget);
      expect(find.text('of 300 today'), findsOneWidget);
      expect(find.text('of 500 today'), findsOneWidget);
      expect(find.textContaining('180 left today'), findsOneWidget);
      expect(find.text('Within quota'), findsNWidgets(2));
      expect(find.byKey(const Key('email-usage-chart-Brevo')), findsOneWidget);
      expect(find.byKey(const Key('email-usage-empty')), findsNothing);
    },
  );

  testWidgets('shows an amber warning from 80%, in words as well as colour', (
    tester,
  ) async {
    await pump(tester, () async => report(brevoLevel: 'warn', brevoUsed: 245));
    expect(find.text('Over 80%'), findsOneWidget);
  });

  testWidgets('says the quota is used up at 100%', (tester) async {
    await pump(tester, () async => report(brevoLevel: 'full', brevoUsed: 300));
    expect(find.text('Quota used up'), findsOneWidget);
    expect(find.textContaining('0 left today'), findsOneWidget);
  });

  testWidgets('abuse panel, purposes and failures show counts and codes only', (
    tester,
  ) async {
    await pump(tester, () async => report());
    expect(find.text('Daily code budget: 250 of 300'), findsOneWidget);
    expect(find.textContaining('Sign-up codes are paused'), findsNothing);
    expect(
      find.textContaining('New sign-up codes are paused (stop at 240)'),
      findsOneWidget,
    );
    expect(find.text('Throwaway mail domain'), findsOneWidget);
    expect(find.text('Blocked clients 2'), findsOneWidget);
    expect(find.text('Sign-up and sign-in'), findsOneWidget);
    expect(find.text('http_429'), findsOneWidget);
    expect(find.text('Brevo · Sign-up and sign-in'), findsOneWidget);
  });

  testWidgets(
    'before the log exists it says recording starts after the SQL, and keeps the live quota',
    (tester) async {
      await pump(tester, () async => report(tableReady: false, hasData: false));
      expect(
        find.textContaining('Recording starts after SQL 083 is run'),
        findsOneWidget,
      );
      expect(find.text('Nothing recorded yet.'), findsNWidgets(2));
      expect(find.byKey(const Key('email-usage-chart-Brevo')), findsNothing);
      expect(find.text('of 300 today'), findsOneWidget);
    },
  );

  testWidgets(
    'an error offers a retry that loads again, and offline is named',
    (tester) async {
      var calls = 0;
      await pump(tester, () async {
        calls++;
        if (calls == 1) throw HmApiException.network();
        return report();
      });
      expect(
        find.text('You are offline. Reconnect and try again.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(calls, 2);
      expect(find.text('Brevo'), findsOneWidget);
    },
  );

  testWidgets('Refresh reads the numbers again', (tester) async {
    var calls = 0;
    await pump(tester, () async {
      calls++;
      return report();
    });
    await tester.tap(find.byKey(const Key('email-usage-refresh')));
    await tester.pumpAndSettle();
    expect(calls, 2);
  });

  for (final size in const [Size(1400, 2400), Size(390, 2400)]) {
    testWidgets('holds at 200% text on a ${size.width.toInt()} px screen', (
      tester,
    ) async {
      await pump(tester, () async => report(), textScale: 2, size: size);
      expect(tester.takeException(), isNull);
      expect(find.text('Brevo'), findsOneWidget);
    });
  }

  test('only Admin can open the section', () {
    expect(DeskSection.emailUsage.openTo(['ADMIN']), isTrue);
    for (final r in [
      'OPS',
      'FINANCE',
      'SUPPORT_AGENT',
      'MODERATOR',
      'REVIEWER',
      'CREATOR',
      'INSTITUTION_ADMIN',
    ]) {
      expect(DeskSection.emailUsage.openTo([r]), isFalse, reason: r);
    }
    expect(DeskSection.emailUsage.group, 'Admin');
    expect(DeskSection.emailUsage.label, 'Email and OTP usage');
  });
}
