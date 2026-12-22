// Ops and Studio: one exam's syllabus by subject and level. Add, rename, move between levels, reorder and retire
// topics. Every change is audited on the server. Retired topics leave the learner Study Map; their ids stay.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hm_design/hm_design.dart';

import '../../home/presentation/desk_ui.dart';

const syllabusLevels = {
  'basics': 'Basics',
  'core': 'Core',
  'advanced': 'Advanced',
  'practice': 'Exam practice',
};

final deskSyllabusProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, String>(
      (ref, exam) => ref.watch(hmApiProvider).deskSyllabus(exam),
    );

String _err(Object e) =>
    e is HmApiException ? e.message : 'Something went wrong. Please try again.';

/// Opens the editor for [examCode] in a dialog.
Future<void> showSyllabusEditor(
  BuildContext context,
  String examCode,
  String examName,
) => showDialog<void>(
  context: context,
  builder: (_) => Dialog(
    child: SizedBox(
      width: 760,
      height: 640,
      child: SyllabusEditor(examCode: examCode, examName: examName),
    ),
  ),
);

class SyllabusEditor extends ConsumerStatefulWidget {
  const SyllabusEditor({
    super.key,
    required this.examCode,
    required this.examName,
  });
  final String examCode;
  final String examName;

  @override
  ConsumerState<SyllabusEditor> createState() => _SyllabusEditorState();
}

class _SyllabusEditorState extends ConsumerState<SyllabusEditor> {
  String? _error;

  Future<void> _run(Future<void> Function() f) async {
    setState(() => _error = null);
    try {
      await f();
      ref.invalidate(deskSyllabusProvider(widget.examCode));
    } on Object catch (e) {
      if (mounted) setState(() => _error = _err(e));
    }
  }

  Future<String?> _ask(String title, {String initial = ''}) {
    final c = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (ctx) => HmDialog(
        title: Text(title),
        content: TextField(
          controller: c,
          autofocus: true,
          maxLength: 120,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, c.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _add(String subject, String level) async {
    final name = await _ask('New topic');
    if (name == null || name.length < 2) return;
    await _run(
      () async => ref.read(hmApiProvider).createDeskTopic({
        'subjectCode': subject,
        'name': name,
        'level': level,
        'examCodes': [widget.examCode],
      }),
    );
  }

  Future<void> _rename(Map<String, dynamic> t) async {
    final name = await _ask('Rename topic', initial: '${t['name']}');
    if (name == null || name.length < 2 || name == t['name']) return;
    await _run(
      () async =>
          ref.read(hmApiProvider).updateDeskTopic('${t['id']}', {'name': name}),
    );
  }

  Future<void> _patch(Map<String, dynamic> t, Map<String, Object?> patch) =>
      _run(
        () async =>
            ref.read(hmApiProvider).updateDeskTopic('${t['id']}', patch),
      );

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(deskSyllabusProvider(widget.examCode));
    return Padding(
      padding: const EdgeInsets.all(HmSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${widget.examName}: syllabus',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton(
                tooltip: 'Close',
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          Expanded(
            child: data.when(
              loading: () => const DeskLoading(),
              error: (e, _) => DeskState.error(
                message: _err(e),
                onAction: () =>
                    ref.invalidate(deskSyllabusProvider(widget.examCode)),
              ),
              data: (d) => ListView(
                children: [
                  for (final s in (d['subjects'] as List? ?? const []))
                    _subject(Map<String, dynamic>.from(s as Map)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _subject(Map<String, dynamic> s) {
    final topics = [
      for (final t in (s['topics'] as List? ?? const []))
        Map<String, dynamic>.from(t as Map),
    ];
    return ExpansionTile(
      key: PageStorageKey('syl-${s['code']}'),
      title: Text('${s['name']}  (${topics.length})'),
      children: [
        for (final level in syllabusLevels.entries) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    level.value,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add topic'),
                  onPressed: () => _add('${s['code']}', level.key),
                ),
              ],
            ),
          ),
          for (final t in topics.where((t) => t['level'] == level.key))
            _topicRow(t),
        ],
      ],
    );
  }

  Widget _topicRow(Map<String, dynamic> t) {
    final retired = t['retired'] == true;
    final order = (t['order'] as int?) ?? 1;
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.only(left: 32, right: 8),
      title: Text(
        '${t['name']}',
        style: retired
            ? const TextStyle(decoration: TextDecoration.lineThrough)
            : null,
      ),
      subtitle: Text(
        retired
            ? 'Retired: hidden from learners'
            : '${(t['examCodes'] as List? ?? const []).length} exams',
      ),
      trailing: Wrap(
        children: [
          IconButton(
            tooltip: 'Move up',
            icon: const Icon(Icons.arrow_upward, size: 18),
            onPressed: () => _patch(t, {'order': order > 1 ? order - 1 : 1}),
          ),
          IconButton(
            tooltip: 'Move down',
            icon: const Icon(Icons.arrow_downward, size: 18),
            onPressed: () => _patch(t, {'order': order + 1}),
          ),
          PopupMenuButton<String>(
            tooltip: 'Move to level',
            icon: const Icon(Icons.swap_vert, size: 18),
            onSelected: (l) => _patch(t, {'level': l}),
            itemBuilder: (_) => [
              for (final l in syllabusLevels.entries)
                PopupMenuItem(value: l.key, child: Text(l.value)),
            ],
          ),
          IconButton(
            tooltip: 'Rename',
            icon: const Icon(Icons.edit_outlined, size: 18),
            onPressed: () => _rename(t),
          ),
          IconButton(
            tooltip: retired ? 'Restore' : 'Retire',
            icon: Icon(
              retired ? Icons.restore : Icons.visibility_off_outlined,
              size: 18,
            ),
            onPressed: () => _patch(t, {'retired': !retired}),
          ),
        ],
      ),
    );
  }
}
