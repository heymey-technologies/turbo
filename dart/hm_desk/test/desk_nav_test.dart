import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_desk/hm_desk.dart';
import 'package:material_ui/material_ui.dart';

/// What each role must open. Written from the work each role does, not from the code, so a drift fails here.
/// Every role also opens Home and Notifications.
const _expected = <String, Set<DeskSection>>{
  'CREATOR': {DeskSection.studio, DeskSection.questionBank},
  'REVIEWER': {
    DeskSection.review,
    DeskSection.corrections,
    DeskSection.paperQuestions,
    DeskSection.questionBank,
  },
  'PUBLISHER': {DeskSection.challenges, DeskSection.expoBank},
  'SUPPORT_AGENT': {
    DeskSection.support,
    DeskSection.users,
    DeskSection.stall,
    DeskSection.stickers,
    DeskSection.sparksSkins,
  },
  'MODERATOR': {DeskSection.moderation, DeskSection.feed},
  'OPS': {
    DeskSection.questionBank,
    DeskSection.tracks,
    DeskSection.papers,
    DeskSection.paperSources,
    DeskSection.paperCoverage,
    DeskSection.contentCoverage,
    DeskSection.mocks,
    DeskSection.paperQuestions,
    DeskSection.automationLog,
    DeskSection.users,
    DeskSection.opsHome,
    DeskSection.examChanges,
    DeskSection.examAlerts,
    DeskSection.growth,
    DeskSection.focusApps,
    DeskSection.flags,
    DeskSection.sparksSkins,
    DeskSection.stall,
    DeskSection.stickers,
    DeskSection.challenges,
    DeskSection.expoBank,
  },
  'FINANCE': {DeskSection.finance, DeskSection.sparksSkins},
  'INSTITUTION_ADMIN': {DeskSection.institutions},
};

const _everyone = {DeskSection.home, DeskSection.notifications};

List<DeskSection> _open(List<String> roles) => [
  for (final s in DeskSection.values)
    if (s.openTo(roles)) s,
];

Future<void> _pump(
  WidgetTester tester, {
  required List<DeskSection> sections,
  DeskSection current = DeskSection.home,
  bool compact = false,
  List<String> roles = const ['ADMIN'],
  Map<DeskSection, int> badges = const {},
  double textScale = 1,
  double height = 1000,
  void Function(DeskSection)? onSelect,
}) async {
  tester.view.physicalSize = Size(1400, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: HmTheme.dark(),
        builder: (c, child) => MediaQuery(
          data: MediaQuery.of(
            c,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          body: Row(
            children: [
              DeskSidebar(
                sections: sections,
                current: current,
                compact: compact,
                email: 'asha@heymey.app',
                roles: roles,
                badges: badges,
                onSelect: onSelect ?? (_) {},
              ),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('who sees what', () {
    for (final e in _expected.entries) {
      test('${e.key} opens exactly its own pages', () {
        expect(_open([e.key]).toSet(), {..._everyone, ...e.value});
      });
    }

    test('ADMIN opens every page', () {
      expect(_open(['ADMIN']), DeskSection.values);
    });

    test('no other role opens anything in the Admin group', () {
      for (final role in _expected.keys) {
        for (final s in DeskSection.values.where((s) => s.group == 'Admin')) {
          expect(
            s.openTo([role]),
            isFalse,
            reason: '$role must not see ${s.label}',
          );
        }
      }
    });

    test('Admin-only pages hold ADMIN and nothing else', () {
      for (final s in [
        DeskSection.staff,
        DeskSection.roleDefs,
        DeskSection.audit,
      ]) {
        expect(s.roles, {'ADMIN'});
      }
    });

    test('a person with two roles sees the union', () {
      expect(_open(['REVIEWER', 'MODERATOR']).toSet(), {
        ..._everyone,
        ..._expected['REVIEWER']!,
        ..._expected['MODERATOR']!,
      });
    });

    test('someone with no Desk role sees nothing, not even Home', () {
      expect(_open(const []), isEmpty);
      expect(_open(['ASPIRANT']), isEmpty);
    });

    test('every Desk role has a plain label, including Publisher', () {
      for (final r in [..._expected.keys, 'ADMIN']) {
        expect(deskRoleLabels[r], isNotNull, reason: r);
      }
      expect(deskRoleLabels['PUBLISHER'], 'Publisher');
    });

    test('every section belongs to a known group', () {
      for (final s in DeskSection.values) {
        expect(deskGroupOrder, contains(s.group), reason: s.name);
        expect(deskGroupIcons[s.group], isNotNull);
      }
    });

    test('groups come out in sidebar order and skip empty ones', () {
      final g = deskNavGroups(_open(['MODERATOR'])).map((e) => e.$1).toList();
      expect(g, ['Overview', 'Moderation']);
    });
  });

  group('sidebar', () {
    testWidgets('a non-admin never sees the Admin group', (tester) async {
      await _pump(tester, sections: _open(['OPS']), roles: ['OPS']);
      expect(find.byKey(const Key('nav-group-Admin')), findsNothing);
      expect(find.byKey(const Key('nav-staff')), findsNothing);
    });

    testWidgets('a big role starts with only the current group open', (
      tester,
    ) async {
      await _pump(tester, sections: _open(['ADMIN']));
      expect(find.byKey(const Key('nav-group-Money')), findsOneWidget);
      expect(find.byKey(const Key('nav-finance')), findsNothing);
    });

    testWidgets('a group opens and closes, and the choice sticks', (
      tester,
    ) async {
      await _pump(tester, sections: _open(['ADMIN']));
      await tester.tap(find.byKey(const Key('nav-group-Money')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('nav-finance')), findsOneWidget);
      expect(find.byKey(const Key('nav-sparksSkins')), findsOneWidget);
      await tester.tap(find.byKey(const Key('nav-group-Money')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('nav-finance')), findsNothing);
    });

    testWidgets('the group of the current page opens by itself', (
      tester,
    ) async {
      await _pump(
        tester,
        sections: _open(['ADMIN']),
        current: DeskSection.audit,
      );
      expect(find.byKey(const Key('nav-audit')), findsOneWidget);
      expect(find.byKey(const Key('nav-finance')), findsNothing);
    });

    testWidgets('a small role sees everything open at once', (tester) async {
      await _pump(
        tester,
        sections: _open(['SUPPORT_AGENT']),
        roles: ['SUPPORT_AGENT'],
      );
      expect(find.byKey(const Key('nav-support')), findsOneWidget);
      expect(find.byKey(const Key('nav-stickers')), findsOneWidget);
    });

    testWidgets('tapping a page reports it', (tester) async {
      DeskSection? picked;
      await _pump(
        tester,
        sections: _open(['FINANCE']),
        roles: ['FINANCE'],
        onSelect: (s) => picked = s,
      );
      await tester.tap(find.byKey(const Key('nav-finance')));
      expect(picked, DeskSection.finance);
    });

    testWidgets('badges show only real counts, and a collapsed group sums them', (
      tester,
    ) async {
      await _pump(
        tester,
        sections: _open(['ADMIN']),
        badges: {DeskSection.support: 3, DeskSection.users: 2},
      );
      // Collapsed: the group header carries the total, the pages are not drawn.
      expect(find.text('5'), findsOneWidget);
      await tester.tap(find.byKey(const Key('nav-group-People and support')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('nav-badge-support')), findsOneWidget);
      expect(find.byKey(const Key('nav-badge-users')), findsOneWidget);
      expect(find.byKey(const Key('nav-badge-moderation')), findsNothing);
    });

    testWidgets('role chips show plain names', (tester) async {
      await _pump(
        tester,
        sections: _open(['REVIEWER', 'MODERATOR']),
        roles: ['MODERATOR', 'REVIEWER', 'ASPIRANT'],
      );
      expect(find.text('asha@heymey.app'), findsOneWidget);
      expect(find.byKey(const Key('desk-role-REVIEWER')), findsOneWidget);
      expect(find.byKey(const Key('desk-role-MODERATOR')), findsOneWidget);
      expect(find.text('Reviewer'), findsOneWidget);
      expect(find.byKey(const Key('desk-role-ASPIRANT')), findsNothing);
    });

    testWidgets('rail mode has no group headers and shows tooltips', (
      tester,
    ) async {
      await _pump(
        tester,
        sections: _open(['ADMIN']),
        compact: true,
        height: 3000,
      );
      expect(find.byKey(const Key('nav-group-Money')), findsNothing);
      expect(find.byKey(const Key('nav-finance')), findsOneWidget);
      expect(find.byType(Divider), findsWidgets);
      expect(find.byTooltip('Finance'), findsOneWidget);
    });

    testWidgets('200% text does not overflow in the full sidebar', (
      tester,
    ) async {
      await _pump(
        tester,
        sections: _open(['ADMIN']),
        textScale: 2,
        roles: ['ADMIN', 'OPS', 'REVIEWER'],
      );
      await tester.tap(find.byKey(const Key('nav-group-Content and papers')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
