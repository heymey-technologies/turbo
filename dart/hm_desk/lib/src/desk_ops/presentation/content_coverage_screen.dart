// Ops: Content coverage (R30). One card per exam, largest gap first: topics, lessons, practice questions and official paper
// drafts. Bulk publishing for one exam runs in chunks with progress; the changed ids go to the Automation log, which can undo
// them, and this screen offers "Undo" right after a run. Lessons and questions are ADMIN only: they go live without a
// line-by-line fact check (questions keep the "Practice set, not official" label).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../home/presentation/desk_ui.dart';

final contentCoverageProvider =
    FutureProvider.autoDispose<Map<String, dynamic>>(
      (ref) => ref.watch(hmApiProvider).deskContentCoverage(),
    );

String _err(Object e) => e is HmApiException
    ? e.message
    : 'Could not reach the server. Check the connection and try again.';

List<Map<String, dynamic>> _list(Object? v) => [
  for (final i in (v as List? ?? const [])) Map<String, dynamic>.from(i as Map),
];

int _n(Object? v) => (v as num?)?.toInt() ?? 0;

class ContentCoverageScreen extends ConsumerStatefulWidget {
  const ContentCoverageScreen({super.key, required this.isAdmin});

  final bool isAdmin;

  @override
  ConsumerState<ContentCoverageScreen> createState() => _ContentCoverageState();
}

class _ContentCoverageState extends ConsumerState<ContentCoverageScreen> {
  String? _busyKey;
  String? _progress;

  /// Counts first (a dry run), asks for confirmation, then publishes chunk by chunk until nothing is left.
  Future<void> _publish(Map<String, dynamic> row, String kind) async {
    final api = ref.read(hmApiProvider);
    final messenger = ScaffoldMessenger.of(context);
    final code = '${row['examCode']}';
    final name = '${row['name']}';
    final key = '$code:$kind';
    try {
      final dry = await api.deskContentPublish(
        kind: kind,
        examCode: code,
        dryRun: true,
      );
      final total = _n(dry['matched']);
      if (total == 0) {
        messenger.showSnackBar(
          SnackBar(content: Text('Nothing is waiting for $name.')),
        );
        return;
      }
      if (!mounted) return;
      final ok = await _confirm(
        context,
        kind: kind,
        name: name,
        total: total,
        note: '${dry['note']}',
      );
      if (ok != true || !mounted) return;
      setState(() {
        _busyKey = key;
        _progress = '0 of $total';
      });
      var done = 0;
      final logIds = <int>[];
      var failed = false;
      while (mounted && done < total) {
        final r = await api.deskContentPublish(
          kind: kind,
          examCode: code,
          confirmReviewed: true,
        );
        final changed = _n(r['changed']);
        done += changed;
        final logId = r['logId'];
        if (logId is num) logIds.add(logId.toInt());
        if (mounted) setState(() => _progress = '$done of $total');
        if (changed == 0 || _n(r['remaining']) == 0) {
          failed = changed == 0 && _n(r['remaining']) > 0;
          break;
        }
      }
      ref.invalidate(contentCoverageProvider);
      messenger.showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 12),
          content: Text(
            failed
                ? 'Published $done of $total for $name. The rest could not be '
                      'published; refresh and check the Automation log.'
                : 'Published $done for $name.',
          ),
          action: logIds.isEmpty
              ? null
              : SnackBarAction(label: 'Undo', onPressed: () => _undo(logIds)),
        ),
      );
    } on Object catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(_err(e))));
    } finally {
      if (mounted) {
        setState(() {
          _busyKey = null;
          _progress = null;
        });
      }
    }
  }

  Future<void> _undo(List<int> ids) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final r = await ref.read(hmApiProvider).undoAutomation(ids);
      messenger.showSnackBar(
        SnackBar(content: Text('Undone: ${_n(r['undone'])}.')),
      );
      ref.invalidate(contentCoverageProvider);
    } on Object catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(_err(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(contentCoverageProvider);
    final rows = _list(data.value?['items']);
    int sum(String k) => rows.fold(0, (n, r) => n + _n(r[k]));
    return DeskPage(
      title: 'Content coverage',
      subtitle:
          'Every exam, largest gap first. A gap is a topic without a lesson or '
          'without three published questions. Publishing here is audited and '
          'can be undone from the Automation log.',
      pic: HmPic.meyReading,
      onRefresh: () async => ref.invalidate(contentCoverageProvider),
      stats: [
        DeskStat(
          label: 'Held topics',
          value: '${sum('topicsHeld')}',
          icon: Icons.pause_circle_outline,
        ),
        DeskStat(
          label: 'Lessons in review',
          value: '${sum('lessonsInReview')}',
          icon: Icons.menu_book_outlined,
        ),
        DeskStat(
          label: 'Questions in review',
          value: '${sum('questionsInReview')}',
          icon: Icons.quiz_outlined,
        ),
        DeskStat(
          label: 'Paper drafts pending',
          value: '${sum('papersPending')}',
          icon: Icons.description_outlined,
        ),
      ],
      children: [
        data.when(
          loading: () => const DeskLoading(),
          error: (e, _) => DeskState.error(
            message: _err(e),
            onAction: () => ref.invalidate(contentCoverageProvider),
          ),
          data: (_) => rows.isEmpty
              ? const DeskState(message: 'No exams in the catalogue yet.')
              : Column(
                  children: [
                    for (final r in rows)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _ExamCard(
                          row: r,
                          isAdmin: widget.isAdmin,
                          busyKey: _busyKey,
                          progress: _progress,
                          onPublish: _publish,
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

Future<bool?> _confirm(
  BuildContext context, {
  required String kind,
  required String name,
  required int total,
  required String note,
}) {
  final noun = switch (kind) {
    'topics' => 'syllabus topics',
    'lessons' => 'lessons',
    _ => 'practice questions',
  };
  var checked = false;
  return showDialog<bool>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, setLocal) => AlertDialog(
        title: Text('Publish $total $noun for $name?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(note),
            const SizedBox(height: 12),
            CheckboxListTile(
              key: const Key('content-confirm-checked'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: checked,
              onChanged: (v) => setLocal(() => checked = v ?? false),
              title: const Text('I checked this against its official source.'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('content-confirm-publish'),
            onPressed: checked ? () => Navigator.of(c).pop(true) : null,
            child: Text('Publish $total'),
          ),
        ],
      ),
    ),
  );
}

class _ExamCard extends StatelessWidget {
  const _ExamCard({
    required this.row,
    required this.isAdmin,
    required this.busyKey,
    required this.progress,
    required this.onPublish,
  });

  final Map<String, dynamic> row;
  final bool isAdmin;
  final String? busyKey;
  final String? progress;
  final Future<void> Function(Map<String, dynamic> row, String kind) onPublish;

  @override
  Widget build(BuildContext context) {
    final code = '${row['examCode']}';
    final topics = _n(row['topics']);
    final held = _n(row['topicsHeld']);
    final lessonsWaiting = _n(row['lessonsInReview']);
    final questionsWaiting = _n(row['questionsInReview']);
    final gap = _n(row['gapPercent']);
    Widget action(String kind, String label, int waiting, IconData icon) {
      final key = '$code:$kind';
      final busy = busyKey == key;
      return DeskButton(
        key: Key('content-$kind-$code'),
        label: busy ? '$label ($progress)' : '$label ($waiting)',
        icon: icon,
        primary: false,
        busy: busy,
        onPressed: busyKey != null ? null : () => onPublish(row, kind),
      );
    }

    return DeskCard(
      title: '${row['name']}',
      subtitle: topics == 0
          ? 'No topics on the Study Map yet. $held held for review.'
          : 'Gap $gap%. $topics topics, ${_n(row['topicsWithLessons'])} with '
                'a lesson, ${_n(row['topicsWithQuestions'])} with three or more '
                'questions.',
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Questions ${_n(row['questionsPublished'])} published, '
              '$questionsWaiting in review · '
              'Lessons $lessonsWaiting in review · '
              'Previous-year questions ${_n(row['pyqPublished'])} live · '
              'Paper drafts ${_n(row['papersPending'])} pending '
              '(${_n(row['papersAutoChecked'])} auto-checked), '
              '${_n(row['papersApproved'])} approved',
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                if (held > 0)
                  action(
                    'topics',
                    'Publish held topics',
                    held,
                    Icons.play_circle_outline,
                  ),
                if (isAdmin && lessonsWaiting > 0)
                  action(
                    'lessons',
                    'Publish lessons',
                    lessonsWaiting,
                    Icons.menu_book_outlined,
                  ),
                if (isAdmin && questionsWaiting > 0)
                  action(
                    'questions',
                    'Publish questions',
                    questionsWaiting,
                    Icons.quiz_outlined,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
