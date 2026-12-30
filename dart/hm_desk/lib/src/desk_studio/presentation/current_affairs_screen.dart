// Current affairs cards: editors write them from an official page, a reviewer reads and publishes. The server checks the
// role, the source and the state of the card again on every call, and records every change in the audit log.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/desk_exams.dart';
import '../../common/desk_kit.dart';
import '../../home/presentation/desk_ui.dart';

const _statuses = {
  null: 'All',
  'draft': 'Drafts',
  'published': 'Live',
  'withdrawn': 'Withdrawn',
};

@immutable
class DeskCurrentAffairsState {
  const DeskCurrentAffairsState({
    required this.ready,
    required this.items,
    this.nextCursor,
  });

  /// False until the database has the table.
  final bool ready;
  final List<Map<String, dynamic>> items;
  final String? nextCursor;
}

class DeskCurrentAffairsController
    extends AsyncNotifier<DeskCurrentAffairsState> {
  DeskCurrentAffairsController(this.status);

  /// Null lists every status.
  final String? status;

  @override
  Future<DeskCurrentAffairsState> build() => _page(const [], null);

  Future<DeskCurrentAffairsState> _page(
    List<Map<String, dynamic>> before,
    String? cursor,
  ) async {
    final p = await ref
        .read(hmApiProvider)
        .deskCurrentAffairs(status: status, cursor: cursor);
    return DeskCurrentAffairsState(
      ready: p['ready'] == true,
      items: [
        ...before,
        for (final j in p['items'] as List) (j as Map).cast<String, dynamic>(),
      ],
      nextCursor: p['nextCursor'] as String?,
    );
  }

  Future<void> loadMore() async {
    final now = state.value;
    if (now?.nextCursor == null) return;
    final next = await _page(now!.items, now.nextCursor);
    if (ref.mounted) state = AsyncData(next);
  }
}

final deskCurrentAffairsProvider = AsyncNotifierProvider.autoDispose
    .family<DeskCurrentAffairsController, DeskCurrentAffairsState, String?>(
      DeskCurrentAffairsController.new,
    );

String _err(Object e) => switch (e) {
  HmApiException(code: 'ALREADY_REVIEWED') =>
    'This card changed after you opened it. Read it again, then decide.',
  HmApiException(code: 'STUDIO_NOT_DRAFT') =>
    'This card is live. Withdraw it before you edit it.',
  HmApiException(code: 'ALERT_SOURCE_NOT_OFFICIAL') =>
    'Link an official page: a gov.in or nic.in site, or the exam body\'s own site.',
  HmApiException() => e.message,
  _ => 'That did not work. Check your connection and try again.',
};

/// [canPublish]: reviewers and admins. Content editors write and see only their own cards.
class DeskCurrentAffairsScreen extends ConsumerStatefulWidget {
  const DeskCurrentAffairsScreen({super.key, required this.canPublish});

  final bool canPublish;

  @override
  ConsumerState<DeskCurrentAffairsScreen> createState() =>
      _DeskCurrentAffairsScreenState();
}

class _DeskCurrentAffairsScreenState
    extends ConsumerState<DeskCurrentAffairsScreen> {
  String? _status;
  bool _busy = false;

  Future<void> _run(Future<void> Function() call, [String? done]) async {
    if (_busy) return;
    final toast = HmToast.of(context);
    setState(() => _busy = true);
    try {
      await call();
      if (done != null) toast.success(done);
    } on Object catch (e) {
      toast.show(_err(e), kind: HmToastKind.error);
    }
    if (!mounted) return;
    setState(() => _busy = false);
    // Also after a refusal: the card on screen may be out of date.
    if (done != null) ref.invalidate(deskCurrentAffairsProvider);
  }

  Future<void> _edit([Map<String, dynamic>? card]) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _CardForm(card: card),
    );
    if (saved != true || !mounted) return;
    HmToast.of(context).success(
      widget.canPublish
          ? 'Draft saved. Publish it when you have checked it.'
          : 'Draft saved. A reviewer checks it and publishes it.',
    );
    ref.invalidate(deskCurrentAffairsProvider);
  }

  Future<void> _confirm({
    required String title,
    required String body,
    required String action,
    required String done,
    required Future<void> Function() call,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => HmDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('ca-confirm'),
            onPressed: () => Navigator.pop(c, true),
            child: Text(action),
          ),
        ],
      ),
    );
    if (ok == true && mounted) await _run(call, done);
  }

  void _publish(Map<String, dynamic> c) => _confirm(
    title: 'Publish this card?',
    body:
        'Open the official page and check the facts and the date first. Learners see the card within 5 minutes.',
    action: 'Publish',
    done: 'Published.',
    call: () => ref
        .read(hmApiProvider)
        .publishCurrentAffairs('${c['id']}', '${c['updatedAt']}'),
  );

  void _withdraw(Map<String, dynamic> c) => _confirm(
    title: 'Withdraw this card?',
    body:
        'Learners stop seeing it within 5 minutes. You can correct it and publish it again.',
    action: 'Withdraw',
    done: 'Withdrawn.',
    call: () => ref.read(hmApiProvider).withdrawCurrentAffairs('${c['id']}'),
  );

  @override
  Widget build(BuildContext context) {
    final list = ref.watch(deskCurrentAffairsProvider(_status));
    final ready = list.value?.ready ?? false;
    return DeskPage(
      title: 'Current affairs',
      subtitle:
          'Short cards written in our own words from an official page. Learners see a card after a reviewer '
          'publishes it, for 60 days from the event date.',
      pic: HmPic.meyReading,
      onRefresh: () async => ref.invalidate(deskCurrentAffairsProvider),
      actions: [
        if (ready)
          DeskButton(
            key: const Key('ca-new'),
            label: 'Write a card',
            icon: Icons.edit_rounded,
            onPressed: _edit,
          ),
      ],
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SegmentedButton<String?>(
            segments: [
              for (final MapEntry(:key, :value) in _statuses.entries)
                ButtonSegment(value: key, label: Text(value)),
            ],
            selected: {_status},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => _status = s.first),
          ),
        ),
        ...list.when(
          loading: () => const [DeskLoading()],
          error: (e, _) => [
            DeskState.error(
              message: _err(e),
              onAction: () => ref.invalidate(deskCurrentAffairsProvider),
            ),
          ],
          data: (s) => [
            if (!s.ready)
              const DeskState(
                message:
                    'The database is not ready for this yet. Run infra/supabase/sql/run_2026_12_30/01_current_affairs.sql '
                    'in Supabase, then reload this page.',
              )
            else if (s.items.isEmpty)
              DeskState(
                message: _status == null
                    ? 'No cards yet. Write the first one from an official page.'
                    : 'No cards here.',
              ),
            for (final c in s.items) _card(c),
            if (s.nextCursor != null)
              DeskButton(
                key: const Key('ca-more'),
                label: 'Show older cards',
                primary: false,
                busy: _busy,
                onPressed: () => _run(
                  ref
                      .read(deskCurrentAffairsProvider(_status).notifier)
                      .loadMore,
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _card(Map<String, dynamic> c) {
    final id = c['id'];
    final live = c['status'] == 'published';
    final exams = [
      for (final e in c['examCodes'] as List) deskExams[e] ?? '$e',
    ];
    return DeskCard(
      key: Key('ca-card-$id'),
      title: '${c['title']}',
      subtitle:
          '${currentAffairsCategories[c['category']] ?? c['category']} · ${deskDay(DateTime.parse('${c['eventDate']}'))} · '
          '${exams.isEmpty ? 'Every exam' : exams.join(', ')}',
      trailing: DeskChip(
        live
            ? 'Live'
            : c['status'] == 'draft'
            ? 'Draft'
            : 'Withdrawn',
        color: live
            ? DeskColors.success
            : c['status'] == 'draft'
            ? DeskColors.amber
            : DeskColors.muted,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${c['summary']}',
            style: const TextStyle(color: DeskColors.text, height: 1.5),
          ),
          const SizedBox(height: HmSpace.sm),
          SelectableText(
            '${c['sourceName']}: ${c['sourceUrl']}',
            style: const TextStyle(color: DeskColors.muted, fontSize: 13),
          ),
          const SizedBox(height: HmSpace.md),
          Wrap(
            spacing: HmSpace.sm,
            runSpacing: HmSpace.sm,
            children: [
              if (!live)
                DeskButton(
                  key: Key('ca-edit-$id'),
                  label: 'Edit',
                  icon: Icons.edit_outlined,
                  primary: false,
                  onPressed: _busy ? null : () => _edit(c),
                ),
              if (!live && widget.canPublish)
                DeskButton(
                  key: Key('ca-publish-$id'),
                  label: 'Publish',
                  icon: Icons.check_rounded,
                  onPressed: _busy ? null : () => _publish(c),
                ),
              if (live && widget.canPublish)
                DeskButton(
                  key: Key('ca-withdraw-$id'),
                  label: 'Withdraw',
                  icon: Icons.visibility_off_outlined,
                  primary: false,
                  onPressed: _busy ? null : () => _withdraw(c),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Write or edit one card. It stays open on an error, so nothing typed is lost.
class _CardForm extends ConsumerStatefulWidget {
  const _CardForm({this.card});

  final Map<String, dynamic>? card;

  @override
  ConsumerState<_CardForm> createState() => _CardFormState();
}

class _CardFormState extends ConsumerState<_CardForm> {
  late final _title = _field('title');
  late final _summary = _field('summary');
  late final _sourceName = _field('sourceName');
  late final _sourceUrl = _field('sourceUrl');
  late String? _category = widget.card?['category'] as String?;
  late DateTime? _date = DateTime.tryParse('${widget.card?['eventDate']}');
  late final Set<String> _exams = {
    ...?(widget.card?['examCodes'] as List?)?.cast<String>(),
  };
  String? _error;
  bool _busy = false;

  TextEditingController _field(String key) =>
      TextEditingController(text: '${widget.card?[key] ?? ''}');

  @override
  void dispose() {
    for (final c in [_title, _summary, _sourceName, _sourceUrl]) {
      c.dispose();
    }
    super.dispose();
  }

  /// The first thing to fix, in plain words. The server checks everything again.
  String? _problem() {
    if (_title.text.trim().length < 5) return 'Write a title.';
    if (_summary.text.trim().length < 20) {
      return 'Write the summary (at least 20 characters).';
    }
    if (_category == null) return 'Choose a topic.';
    if (_date == null) return 'Choose the day it happened.';
    if (_date!.isAfter(DateTime.now())) {
      return 'The day it happened cannot be in the future.';
    }
    if (_sourceName.text.trim().length < 2) return 'Name the official source.';
    if (!_sourceUrl.text.trim().startsWith('https://')) {
      return 'Link the official page (https://).';
    }
    return null;
  }

  Future<void> _save() async {
    final problem = _problem();
    setState(() {
      _error = problem;
      _busy = problem == null;
    });
    if (problem != null) return;
    try {
      await ref.read(hmApiProvider).saveCurrentAffairs({
        'title': _title.text.trim(),
        'summary': _summary.text.trim(),
        'category': _category,
        'eventDate': _date!.toIso8601String().substring(0, 10),
        'sourceName': _sourceName.text.trim(),
        'sourceUrl': _sourceUrl.text.trim(),
        'examCodes': _exams.toList(),
      }, id: widget.card?['id'] as String?);
      if (mounted) Navigator.pop(context, true);
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _error = _err(e);
          _busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => HmDialog(
    title: Text(widget.card == null ? 'Write a card' : 'Edit card'),
    content: SizedBox(
      width: 560,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const Key('ca-title'),
              controller: _title,
              maxLength: 140,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              key: const Key('ca-summary'),
              controller: _summary,
              maxLength: 600,
              minLines: 3,
              maxLines: 8,
              decoration: const InputDecoration(
                labelText: 'Summary',
                helperText:
                    'Two or three sentences in your own words. Never copy text from the page.',
                helperMaxLines: 3,
              ),
            ),
            const SizedBox(height: HmSpace.sm),
            DropdownButtonFormField<String>(
              key: const Key('ca-category'),
              initialValue: currentAffairsCategories.containsKey(_category)
                  ? _category
                  : null,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Topic'),
              items: [
                for (final e in currentAffairsCategories.entries)
                  DropdownMenuItem(value: e.key, child: Text(e.value)),
              ],
              onChanged: (v) => setState(() => _category = v),
            ),
            const SizedBox(height: HmSpace.md),
            Align(
              alignment: Alignment.centerLeft,
              child: DeskDateField(
                key: const Key('ca-date'),
                label: 'Day it happened',
                value: _date,
                onChanged: (d) => setState(() => _date = d),
              ),
            ),
            const SizedBox(height: HmSpace.md),
            TextField(
              key: const Key('ca-source-name'),
              controller: _sourceName,
              maxLength: 80,
              decoration: const InputDecoration(
                labelText: 'Official source',
                hintText: 'Name of the ministry, office or exam body',
              ),
            ),
            TextField(
              key: const Key('ca-source-url'),
              controller: _sourceUrl,
              maxLength: 500,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'Link to the official page',
                helperText:
                    'A gov.in or nic.in page, or the exam body\'s own site.',
                helperMaxLines: 2,
              ),
            ),
            const SizedBox(height: HmSpace.sm),
            const Text('Exams. Choose none to show it for every exam.'),
            const SizedBox(height: HmSpace.sm),
            Wrap(
              spacing: HmSpace.sm,
              runSpacing: HmSpace.xs,
              children: [
                for (final code in {...deskExams.keys, ..._exams})
                  FilterChip(
                    key: Key('ca-exam-$code'),
                    label: Text(deskExams[code] ?? code),
                    selected: _exams.contains(code),
                    onSelected: (on) => setState(
                      () => on ? _exams.add(code) : _exams.remove(code),
                    ),
                  ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: HmSpace.md),
              Semantics(
                liveRegion: true,
                child: Text(
                  _error!,
                  key: const Key('ca-error'),
                  style: const TextStyle(
                    color: DeskColors.danger,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: _busy ? null : () => Navigator.pop(context, false),
        child: const Text('Cancel'),
      ),
      FilledButton(
        key: const Key('ca-save'),
        onPressed: _busy ? null : _save,
        child: Text(_busy ? 'Saving…' : 'Save draft'),
      ),
    ],
  );
}
