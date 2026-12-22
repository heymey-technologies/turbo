import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(Widget child, {ThemeData? theme, double scale = 1}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: theme ?? HmTheme.light(),
  home: MediaQuery(
    data: MediaQueryData(
      size: const Size(400, 900),
      textScaler: TextScaler.linear(scale),
    ),
    child: Scaffold(body: child),
  ),
);

class _Sheet extends StatelessWidget {
  const _Sheet();

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(HmSpace.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: HmSpace.sm,
          runSpacing: HmSpace.sm,
          children: [
            HmButton(label: 'Publish', icon: Icons.check, onPressed: () {}),
            HmButton.secondary(label: 'Export CSV', onPressed: () {}),
            HmButton.danger(label: 'Refund', onPressed: () {}),
            const HmButton(label: 'Saving', busy: true, onPressed: null),
          ],
        ),
        const SizedBox(height: HmSpace.lg),
        const HmTextField(
          label: 'Refund note',
          hint: 'Why this payment is refunded',
          helper: 'At least 5 characters. Kept in the audit log.',
        ),
        const SizedBox(height: HmSpace.md),
        const HmTextField(label: 'Amount', error: 'Enter a whole number.'),
        const SizedBox(height: HmSpace.lg),
        HmPanel(
          title: 'Payments',
          subtitle: 'Last 7 days',
          padding: const EdgeInsets.all(HmSpace.lg),
          child: HmDataTable<(String, String, String)>(
            columns: [
              HmColumn(label: 'Order', cell: (r) => Text(r.$1), flex: 2),
              HmColumn(label: 'Status', cell: (r) => HmStatusChip(r.$2)),
              HmColumn(label: 'Amount', cell: (r) => Text(r.$3), numeric: true),
            ],
            rows: const [
              ('order_A1', 'Paid', '99.00'),
              ('order_B2', 'Refunded', '199.00'),
            ],
          ),
        ),
        const SizedBox(height: HmSpace.lg),
        HmListTile(
          title: 'Notifications',
          subtitle: 'Exam Alerts and study reminders',
          icon: Icons.notifications_rounded,
          onTap: () {},
        ),
        const HmListTile(
          title: 'Delete account',
          icon: Icons.delete_outline_rounded,
          destructive: true,
        ),
      ],
    ),
  );
}

void main() {
  testWidgets('HmButton is a 48 dp button named by its label', (t) async {
    var taps = 0;
    await t.pumpWidget(
      _app(
        Center(
          child: HmButton(label: 'Publish', onPressed: () => taps++),
        ),
      ),
    );
    expect(t.getSize(find.byType(HmButton)).height, greaterThanOrEqualTo(48));
    expect(find.bySemanticsLabel('Publish'), findsOneWidget);
    await t.tap(find.byType(HmButton));
    expect(taps, 1);
  });

  testWidgets('a busy HmButton ignores taps', (t) async {
    var taps = 0;
    await t.pumpWidget(
      _app(
        Center(
          child: HmButton(label: 'Save', busy: true, onPressed: () => taps++),
        ),
      ),
    );
    await t.tap(find.byType(HmButton));
    expect(taps, 0);
    expect(find.byType(HmSpinner), findsOneWidget);
  });

  testWidgets('HmTextField shows its label above the field and its error', (
    t,
  ) async {
    await t.pumpWidget(
      _app(const HmTextField(label: 'Amount', error: 'Enter a whole number.')),
    );
    expect(find.text('Amount'), findsOneWidget);
    expect(find.text('Enter a whole number.'), findsOneWidget);
  });

  testWidgets('HmDataTable shows its empty line with no rows', (t) async {
    await t.pumpWidget(
      _app(
        const HmDataTable<String>(
          columns: [HmColumn(label: 'Name', cell: Text.new)],
          rows: [],
          empty: 'No payments in this range.',
        ),
      ),
    );
    expect(find.text('No payments in this range.'), findsOneWidget);
  });

  testWidgets('HmDataTable stacks rows at 200% text and taps a row', (t) async {
    String? opened;
    await t.pumpWidget(
      _app(
        HmDataTable<String>(
          columns: [
            const HmColumn(label: 'Name', cell: Text.new),
            HmColumn(label: 'Role', cell: (_) => const Text('Ops')),
          ],
          rows: const ['Asha'],
          onTap: (r) => opened = r,
        ),
        scale: 2,
      ),
    );
    expect(t.takeException(), isNull);
    expect(find.text('Name'), findsOneWidget); // stacked: label beside value
    await t.tap(find.text('Asha'));
    expect(opened, 'Asha');
  });

  testWidgets('showHmConfirm returns true only on the confirm action', (
    t,
  ) async {
    bool? result;
    await t.pumpWidget(
      _app(
        Builder(
          builder: (c) => Center(
            child: HmButton(
              label: 'Open',
              onPressed: () async => result = await showHmConfirm(
                c,
                title: 'Remove this role?',
                message: 'They lose access at once.',
                confirm: 'Remove role',
                destructive: true,
              ),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    expect(find.byType(HmDialog), findsOneWidget);
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(result, isFalse);
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    await t.tap(find.text('Remove role'));
    await t.pumpAndSettle();
    expect(result, isTrue);
  });

  testWidgets('Desk and the app share one dark palette', (t) async {
    expect(HmPalette.dark.background, HmRichDark.bg);
    expect(HmPalette.dark.primary, HmRichDark.amber);
    expect(HmPalette.dark.primary, HmPalette.light.primary);
  });

  for (final (name, theme) in [
    ('light', HmTheme.light()),
    ('dark', HmTheme.dark()),
  ]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'premium components golden: $name ${(scale * 100).round()}%',
        (t) async {
          t.view.physicalSize = Size(400, scale == 1 ? 1100 : 2000);
          t.view.devicePixelRatio = 1;
          addTearDown(t.view.reset);
          await t.pumpWidget(_app(const _Sheet(), theme: theme, scale: scale));
          await t.pump(const Duration(milliseconds: 50));
          expect(t.takeException(), isNull);
          await expectLater(
            find.byType(_Sheet),
            matchesGoldenFile(
              'goldens/premium_${name}_${(scale * 100).round()}.png',
            ),
          );
        },
      );
    }
  }
}
