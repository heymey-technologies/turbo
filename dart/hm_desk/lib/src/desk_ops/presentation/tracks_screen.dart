// Ops: Tracks (plan v2 Phase 3). Every exam in the catalogue: verify it against the official notification, fill
// the pattern and the notification link, publish or hide it, and mark when the full course is ready.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../home/presentation/desk_ui.dart';
import 'syllabus_editor.dart';

final deskTracksProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(hmApiProvider).deskTracks(),
);

const _categories = {
  'government': 'Government',
  'entrance': 'Entrance',
  'university': 'University',
  'professional': 'Professional',
  'school': 'School',
  'others': 'Others',
};

String _err(Object e) =>
    e is HmApiException ? e.message : 'Something went wrong. Please try again.';

class TracksScreen extends ConsumerWidget {
  const TracksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(deskTracksProvider);
    final counts = Map<String, dynamic>.from(
      (data.value?['counts'] as Map?) ?? const {},
    );
    return DeskPage(
      title: 'Tracks',
      subtitle:
          'Every exam learners can pick. Check each one against its official '
          'notification, then mark it verified. Unverified details show a '
          '"confirm on the official website" note in the app.',
      pic: HmPic.meyReading,
      onRefresh: () async => ref.invalidate(deskTracksProvider),
      stats: [
        DeskStat(
          label: 'Exams',
          value: '${counts['total'] ?? 0}',
          icon: Icons.layers_outlined,
        ),
        DeskStat(
          label: 'Published',
          value: '${counts['published'] ?? 0}',
          icon: Icons.visibility_outlined,
        ),
        DeskStat(
          label: 'Verified',
          value: '${counts['verified'] ?? 0}',
          icon: Icons.verified_outlined,
        ),
        DeskStat(
          label: 'Full course',
          value: '${counts['fullCourse'] ?? 0}',
          icon: Icons.school_outlined,
        ),
      ],
      children: [
        data.when(
          loading: () => const DeskLoading(),
          error: (e, _) => DeskState.error(
            message: _err(e),
            onAction: () => ref.invalidate(deskTracksProvider),
          ),
          data: (d) {
            final items = (d['items'] as List? ?? const [])
                .map((e) => Map<String, dynamic>.from(e as Map))
                .toList();
            return Column(
              children: [
                for (final entry in _categories.entries)
                  if (items.any((t) => t['category'] == entry.key))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: DeskCard(
                        title: entry.value,
                        child: Column(
                          children: [
                            for (final t in items.where(
                              (t) => t['category'] == entry.key,
                            ))
                              _TrackRow(track: t),
                          ],
                        ),
                      ),
                    ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _TrackRow extends ConsumerWidget {
  const _TrackRow({required this.track});

  final Map<String, dynamic> track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final verified = track['verifiedAt'] != null;
    final published = track['status'] == 'published';
    final q = track['patternQuestions'];
    final m = track['patternMinutes'];
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text('${track['name']}'),
      subtitle: Text(
        [
          '${track['conductingBody']}',
          if (q != null && m != null) '$q questions, $m min',
          if (track['audience'] == 'minor') 'under-18 learners',
        ].join(' · '),
      ),
      trailing: Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          DeskChip(
            verified ? 'Verified' : 'Not verified',
            color: verified ? const Color(0xFF2E7D32) : const Color(0xFFB26A00),
          ),
          if (!published) const DeskChip('Hidden', color: Color(0xFF6B6B6B)),
          if (track['fullPrep'] == true)
            const DeskChip('Full course', color: Color(0xFF1565C0)),
          IconButton(
            tooltip: 'Syllabus: subjects, levels and topics',
            icon: const Icon(Icons.account_tree_outlined),
            onPressed: () => showSyllabusEditor(
              context,
              '${track['code']}',
              '${track['name']}',
            ),
          ),
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => _EditTrack(track: track),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditTrack extends ConsumerStatefulWidget {
  const _EditTrack({required this.track});
  final Map<String, dynamic> track;

  @override
  ConsumerState<_EditTrack> createState() => _EditTrackState();
}

class _EditTrackState extends ConsumerState<_EditTrack> {
  late final _questions = TextEditingController(
    text: '${widget.track['patternQuestions'] ?? ''}',
  );
  late final _minutes = TextEditingController(
    text: '${widget.track['patternMinutes'] ?? ''}',
  );
  late final _notice = TextEditingController(
    text: '${widget.track['notificationUrl'] ?? ''}',
  );
  late bool _published = widget.track['status'] == 'published';
  late bool _full = widget.track['fullPrep'] == true;
  late bool _negative = widget.track['negativeMarking'] == true;
  late String _mode = '${widget.track['patternMode'] ?? 'cbt'}';
  late bool _verified = widget.track['verifiedAt'] != null;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _questions.dispose();
    _minutes.dispose();
    _notice.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(hmApiProvider).updateDeskTrack('${widget.track['code']}', {
        'status': _published ? 'published' : 'draft',
        'fullPrep': _full,
        'patternMode': _mode,
        'patternQuestions': int.tryParse(_questions.text.trim()),
        'patternMinutes': int.tryParse(_minutes.text.trim()),
        'negativeMarking': _negative,
        'notificationUrl': _notice.text.trim().isEmpty
            ? null
            : _notice.text.trim(),
        'verified': _verified,
      });
      ref.invalidate(deskTracksProvider);
      if (mounted) Navigator.of(context).pop();
    } on Object catch (e) {
      if (mounted) setState(() => _error = _err(e));
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) => HmDialog(
    title: Text('${widget.track['name']}'),
    content: SizedBox(
      width: 460,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Official website: ${widget.track['officialUrl']}'),
            const SizedBox(height: 12),
            TextField(
              controller: _notice,
              decoration: const InputDecoration(
                labelText: 'Current notification link (https)',
              ),
            ),
            const SizedBox(height: 12),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'cbt', label: Text('Computer test')),
                ButtonSegment(value: 'omr', label: Text('OMR sheet')),
              ],
              selected: {_mode},
              onSelectionChanged: (v) => setState(() => _mode = v.first),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _questions,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Questions'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _minutes,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Minutes'),
                  ),
                ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Negative marking'),
              value: _negative,
              onChanged: (v) => setState(() => _negative = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Show in the app'),
              value: _published,
              onChanged: (v) => setState(() => _published = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Full course ready'),
              subtitle: const Text(
                'Lessons, past papers and mocks are verified for this exam.',
              ),
              value: _full,
              onChanged: (v) => setState(() => _full = v),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'I checked these details against the official notification',
              ),
              value: _verified,
              onChanged: (v) => setState(() => _verified = v ?? false),
            ),
            if (_error != null)
              Text(_error!, style: TextStyle(color: context.hm.error)),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: _saving ? null : _save,
        child: Text(_saving ? 'Saving' : 'Save'),
      ),
    ],
  );
}
