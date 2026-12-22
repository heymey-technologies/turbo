// Ops: Mock tests (R25). For each exam, the paper pattern against the reviewed questions we have, the live mocks,
// what is missing, and "Build mocks now". The daily job does the same on its own; the API audits manual runs.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../home/presentation/desk_ui.dart';

final mockCoverageProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(hmApiProvider).deskMockCoverage(),
);

String _err(Object e) => e is HmApiException
    ? e.message
    : 'Could not reach the server. Check the connection and try again.';

List<Map<String, dynamic>> _list(Object? v) => [
  for (final i in (v as List? ?? const [])) Map<String, dynamic>.from(i as Map),
];

List<String> _strings(Object? v) => [
  for (final i in (v as List? ?? const [])) '$i',
];

int _n(Object? v) => (v as num?)?.toInt() ?? 0;

/// "Easy 20% / medium 50% / hard 30%": the mix new full tests are built to (Admin > Settings).
String _mixLine(Object? targets) {
  final m = (targets is Map ? targets['mix'] : null);
  if (m is! Map) return '';
  final valid = (targets as Map)['mixValid'] != false;
  return 'New full tests aim at ${_n(m['easy'])}% easy, ${_n(m['medium'])}% '
      'medium and ${_n(m['hard'])}% hard questions. Change it in Settings'
      '${valid ? '.' : ' (the saved numbers do not add up to 100, so the default is used).'}';
}

class MocksDeskScreen extends ConsumerStatefulWidget {
  const MocksDeskScreen({super.key});

  @override
  ConsumerState<MocksDeskScreen> createState() => _MocksDeskState();
}

class _MocksDeskState extends ConsumerState<MocksDeskScreen> {
  bool _busy = false;
  String? _note;
  bool _failed = false;

  Future<void> _build() async {
    setState(() {
      _busy = true;
      _note = null;
      _failed = false;
    });
    try {
      final r = await ref.read(hmApiProvider).deskBuildMocks();
      _note =
          'Added ${_n(r['created'])} mocks, retired ${_n(r['archived'])}.'
          '${_n(r['blocked']) > 0 ? ' ${_n(r['blocked'])} exams have no full test yet because of pattern problems below.' : ''}'
          '${r['done'] == true ? '' : ' Some exams are left: press again.'}';
      ref.invalidate(mockCoverageProvider);
    } on Object catch (e) {
      _note = _err(e);
      _failed = true;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(mockCoverageProvider);
    final items = _list(data.value?['items']);
    int sum(String key) => items.fold(0, (n, r) => n + _n(r[key]));
    final broken = items.where((r) => _strings(r['issues']).isNotEmpty).length;
    final mixLine = _mixLine(data.value?['targets']);
    return DeskPage(
      title: 'Mock tests',
      subtitle:
          'Mocks are built from published questions only, in each exam\'s paper '
          'pattern. A full test is only built when its paper has a time limit and '
          'the official question count. This runs every night; you can also run it now.',
      pic: HmPic.meyReading,
      onRefresh: () async => ref.invalidate(mockCoverageProvider),
      stats: [
        DeskStat(
          label: 'Full mocks',
          value: '${sum('liveFull')}',
          icon: Icons.fact_check_outlined,
        ),
        DeskStat(
          label: 'Sectional tests',
          value: '${sum('liveSectional')}',
          icon: Icons.segment_outlined,
        ),
        DeskStat(
          label: 'Exams to fix',
          value: '$broken',
          icon: Icons.rule_outlined,
          sub: broken == 0 ? 'All patterns complete' : 'Full tests paused',
        ),
      ],
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton(
              key: const Key('mocks-build'),
              onPressed: _busy ? null : _build,
              child: Text(_busy ? 'Building' : 'Build mocks now'),
            ),
            if (_note != null)
              Text(
                _note!,
                style: _failed
                    ? TextStyle(color: Theme.of(context).colorScheme.error)
                    : null,
              ),
          ],
        ),
        if (mixLine.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(mixLine, key: const Key('mocks-mix')),
        ],
        const SizedBox(height: 16),
        data.when(
          loading: () => const DeskLoading(),
          error: (e, _) => DeskState.error(
            message: _err(e),
            onAction: () => ref.invalidate(mockCoverageProvider),
          ),
          data: (_) => items.isEmpty
              ? const DeskState(
                  message: 'No published exams yet. Publish one in Tracks.',
                )
              : Column(
                  children: [
                    for (final r in items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _ExamMocks(row: r),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _ExamMocks extends StatelessWidget {
  const _ExamMocks({required this.row});
  final Map<String, dynamic> row;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final paper = row['paperName'] as String?;
    return DeskCard(
      title: '${row['examName']}',
      subtitle: paper == null
          ? 'No paper pattern'
          : row['practice'] == true
          ? '$paper. Learners see these as practice tests.'
          : paper,
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_n(row['liveFull'])} full (${_n(row['liveFree'])} free) · '
              '${_n(row['liveSectional'])} sectional · '
              '${_n(row['archived'])} retired',
            ),
            if (row['durationMinutes'] != null)
              Text(
                'Paper: ${_n(row['totalQuestions'])} questions in '
                '${_n(row['durationMinutes'])} minutes.',
                style: text.bodySmall,
              ),
            for (final s in _list(row['sections']))
              Text(
                '${s['name']}: ${_n(s['available'])} questions, '
                '${_n(s['needed'])} needed',
                style: text.bodySmall,
              ),
            if (row['difficulty'] is Map)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Difficulty of what we have: '
                  '${_n((row['difficulty'] as Map)['easy'])} easy, '
                  '${_n((row['difficulty'] as Map)['medium'])} medium, '
                  '${_n((row['difficulty'] as Map)['hard'])} hard.'
                  '${_n(row['needsHard']) > 0 ? ' Needs ${_n(row['needsHard'])} more hard questions for one full test at the Desk mix. Mark hard questions 4 or 5 in Studio.' : ''}',
                  key: Key('hard-${row['examCode']}'),
                  style: text.bodySmall,
                ),
              ),
            for (final i in _strings(row['issues']))
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'Fix: $i',
                  key: Key('issue-${row['examCode']}'),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            for (final i in _strings(row['liveIssues']))
              Text(
                'Live test does not match: $i',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            for (final i in _strings(row['notes']))
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(i, style: text.bodySmall),
              ),
            if (row['missing'] != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('${row['missing']}'),
              ),
          ],
        ),
      ),
    );
  }
}
