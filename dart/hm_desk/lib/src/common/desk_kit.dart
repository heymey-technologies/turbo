// Shared Desk building blocks (r22): paging, filters, searchable pickers, bulk actions and the guided-tour mechanism.
// Every list screen uses the same pager, the same filter controls and the same bulk dialog, so staff learn one pattern.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hm_design/hm_design.dart';

import '../home/presentation/desk_ui.dart';
import '../sign_in/application/desk_sign_in_controller.dart';

/// The signed-in staff member's own account id, so Desk can hide actions the server refuses on your own row.
final deskViewerIdProvider = Provider<String?>(
  (ref) => ref.watch(deskSignInProvider.select((s) => s.me?.id)),
);

/// Only Support and Admin may unmask a learner's email; Ops sees the masked address only (server: 403 for Ops).
final deskCanRevealEmailProvider = Provider<bool>((ref) {
  final roles =
      ref.watch(deskSignInProvider.select((s) => s.me?.roles)) ??
      const <String>[];
  return roles.contains('SUPPORT_AGENT') || roles.contains('ADMIN');
});

/// A plain-English message for any failure, with the server's own reasons when it sent them.
String deskError(Object e) {
  if (e is HmApiException) {
    final p = e.problems;
    return p.isEmpty ? e.message : '${e.message}\n• ${p.join('\n• ')}';
  }
  return 'Something went wrong. Check your connection and try again.';
}

/// The list rows from a `{items: [...]}` response.
List<Map<String, dynamic>> deskItems(Map<String, dynamic>? page) => [
  for (final i in (page?['items'] as List? ?? const []))
    if (i is Map) i.cast<String, dynamic>(),
];

int deskInt(Object? v) => v is int ? v : 0;

// ---------------------------------------------------------------- paging

/// "21 to 40 of 312" with previous and next. Hidden when everything fits on one page.
class DeskPager extends StatelessWidget {
  const DeskPager({
    super.key,
    required this.offset,
    required this.limit,
    required this.total,
    required this.onOffset,
  });
  final int offset;
  final int limit;
  final int total;
  final ValueChanged<int> onOffset;

  @override
  Widget build(BuildContext context) {
    if (total <= limit && offset == 0) return const SizedBox.shrink();
    final from = total == 0 ? 0 : offset + 1;
    final to = offset + limit > total ? total : offset + limit;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 8,
        children: [
          Text(
            '$from to $to of $total',
            key: const Key('pager-range'),
            style: const TextStyle(color: DeskColors.muted),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              DeskButton(
                key: const Key('pager-prev'),
                label: 'Previous',
                icon: Icons.chevron_left_rounded,
                primary: false,
                onPressed: offset > 0
                    ? () => onOffset((offset - limit).clamp(0, total))
                    : null,
              ),
              const SizedBox(width: 8),
              DeskButton(
                key: const Key('pager-next'),
                label: 'Next',
                icon: Icons.chevron_right_rounded,
                primary: false,
                onPressed: offset + limit < total
                    ? () => onOffset(offset + limit)
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- filters

/// A text filter that waits for a pause in typing before it asks for results.
class DeskSearchField extends StatefulWidget {
  const DeskSearchField({
    super.key,
    required this.label,
    required this.onChanged,
    this.initial = '',
    this.width = 240,
  });
  final String label;
  final String initial;
  final double width;
  final ValueChanged<String> onChanged;

  @override
  State<DeskSearchField> createState() => _DeskSearchFieldState();
}

class _DeskSearchFieldState extends State<DeskSearchField> {
  late final _c = TextEditingController(text: widget.initial);
  Timer? _t;

  @override
  void dispose() {
    _t?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      maxWidth: widget.width,
      minWidth: widget.width < 160 ? widget.width : 160,
    ),
    child: TextField(
      controller: _c,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        labelText: widget.label,
        prefixIcon: const Icon(Icons.search_rounded, size: 20),
        isDense: true,
      ),
      onChanged: (v) {
        _t?.cancel();
        _t = Timer(
          const Duration(milliseconds: 350),
          () => widget.onChanged(v.trim()),
        );
      },
      onSubmitted: (v) {
        _t?.cancel();
        widget.onChanged(v.trim());
      },
    ),
  );
}

/// A labelled choice with "All" (null) as the first option.
class DeskSelect<T> extends StatelessWidget {
  const DeskSelect({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.allLabel = 'All',
    this.width = 190,
  });
  final String label;
  final T? value;
  final Map<T, String> options;
  final ValueChanged<T?> onChanged;
  final String allLabel;
  final double width;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(maxWidth: width, minWidth: 140),
    child: DropdownButtonFormField<T?>(
      initialValue: options.containsKey(value) ? value : null,
      isExpanded: true,
      isDense: true,
      decoration: InputDecoration(labelText: label, isDense: true),
      items: [
        DropdownMenuItem<T?>(value: null, child: Text(allLabel)),
        for (final e in options.entries)
          DropdownMenuItem<T?>(
            value: e.key,
            child: Text(e.value, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: onChanged,
    ),
  );
}

/// A filter that opens a date picker; shows the chosen day and a clear button.
class DeskDateField extends StatelessWidget {
  const DeskDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });
  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 190, minWidth: 150),
    child: InkWell(
      borderRadius: BorderRadius.circular(HmRadius.sm),
      onTap: () async {
        final now = DateTime.now();
        final d = await showDatePicker(
          context: context,
          initialDate: value ?? now,
          firstDate: DateTime(2026),
          lastDate: now.add(const Duration(days: 1)),
        );
        if (d != null) onChanged(d);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          isDense: true,
          suffixIcon: value == null
              ? const Icon(Icons.calendar_today_outlined, size: 18)
              : IconButton(
                  tooltip: 'Clear $label',
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: () => onChanged(null),
                ),
        ),
        child: Text(value == null ? 'Any day' : deskDay(value!)),
      ),
    ),
  );
}

String deskDay(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// The filter row: wraps on a phone, one line on a desktop.
class DeskFilterBar extends StatelessWidget {
  const DeskFilterBar({super.key, required this.children, this.onClear});
  final List<Widget> children;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 12,
    runSpacing: 12,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      ...children,
      if (onClear != null)
        TextButton.icon(
          key: const Key('filters-clear'),
          onPressed: onClear,
          icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
          label: const Text('Clear filters'),
        ),
    ],
  );
}

// ---------------------------------------------------------------- searchable picker

/// One choice in a [DeskPicker]: the stored [value], what staff read, and an optional second line to search on.
class DeskChoice<T> {
  const DeskChoice(this.value, this.label, {this.hint = ''});
  final T value;
  final String label;
  final String hint;
}

/// A field that opens a searchable list (a dialog on a desktop, a sheet on a phone). Used for track, subject and topic.
class DeskPicker<T> extends StatelessWidget {
  const DeskPicker({
    super.key,
    required this.label,
    required this.choices,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.loading = false,
    this.emptyText = 'Nothing to choose from.',
    this.errorText,
    this.width = 280,
  });
  final String label;
  final List<DeskChoice<T>> choices;
  final T? value;
  final ValueChanged<T?> onChanged;
  final bool enabled;
  final bool loading;
  final String emptyText;
  final String? errorText;
  final double width;

  @override
  Widget build(BuildContext context) {
    final current = [
      for (final c in choices)
        if (c.value == value) c,
    ];
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width, minWidth: 200),
      child: InkWell(
        borderRadius: BorderRadius.circular(HmRadius.sm),
        onTap: enabled && !loading
            ? () async {
                final picked = await showDialog<_Picked<T>>(
                  context: context,
                  builder: (_) => _PickerDialog<T>(
                    title: label,
                    choices: choices,
                    value: value,
                    emptyText: emptyText,
                  ),
                );
                if (picked != null) onChanged(picked.value);
              }
            : null,
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            isDense: true,
            errorText: errorText,
            enabled: enabled,
            suffixIcon: loading
                ? const Padding(
                    padding: EdgeInsets.all(HmSpace.md),
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: HmSpinner(size: 20),
                    ),
                  )
                : const Icon(Icons.unfold_more_rounded, size: 20),
          ),
          child: Text(
            current.isEmpty ? 'Choose…' : current.first.label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: current.isEmpty ? DeskColors.muted : DeskColors.text,
            ),
          ),
        ),
      ),
    );
  }
}

class _Picked<T> {
  const _Picked(this.value);
  final T? value;
}

class _PickerDialog<T> extends StatefulWidget {
  const _PickerDialog({
    required this.title,
    required this.choices,
    required this.value,
    required this.emptyText,
  });
  final String title;
  final List<DeskChoice<T>> choices;
  final T? value;
  final String emptyText;

  @override
  State<_PickerDialog<T>> createState() => _PickerDialogState<T>();
}

class _PickerDialogState<T> extends State<_PickerDialog<T>> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final q = _q.toLowerCase();
    final shown = [
      for (final c in widget.choices)
        if (q.isEmpty ||
            c.label.toLowerCase().contains(q) ||
            c.hint.toLowerCase().contains(q))
          c,
    ];
    return Dialog(
      backgroundColor: DeskColors.surface,
      insetPadding: const EdgeInsets.all(HmSpace.lg),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 560),
        child: Padding(
          padding: const EdgeInsets.all(HmSpace.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title,
                style: const TextStyle(
                  color: DeskColors.text,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('picker-search'),
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search',
                  prefixIcon: Icon(Icons.search_rounded),
                  isDense: true,
                ),
                onChanged: (v) => setState(() => _q = v.trim()),
              ),
              const SizedBox(height: 8),
              Flexible(
                child: shown.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(HmSpace.xl),
                        child: Text(
                          widget.choices.isEmpty
                              ? widget.emptyText
                              : 'No match for "$_q".',
                          style: const TextStyle(color: DeskColors.muted),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        itemCount: shown.length,
                        itemBuilder: (_, i) {
                          final c = shown[i];
                          return ListTile(
                            key: Key('pick-${c.value}'),
                            dense: true,
                            selected: c.value == widget.value,
                            selectedColor: DeskColors.amber,
                            title: Text(c.label),
                            subtitle: c.hint.isEmpty ? null : Text(c.hint),
                            onTap: () =>
                                Navigator.pop(context, _Picked<T>(c.value)),
                          );
                        },
                      ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- selection and bulk actions

/// What is selected in a list: ticked rows on this page, or everything that matches the filters.
class DeskSelection {
  const DeskSelection({this.ids = const {}, this.allMatching = false});
  final Set<String> ids;
  final bool allMatching;

  bool get isEmpty => ids.isEmpty && !allMatching;
  bool contains(String id) => allMatching || ids.contains(id);
  DeskSelection toggle(String id) => allMatching
      ? DeskSelection(ids: {...ids}..remove(id))
      : DeskSelection(
          ids: ids.contains(id) ? ({...ids}..remove(id)) : {...ids, id},
        );
  DeskSelection selectPage(Iterable<String> page) =>
      DeskSelection(ids: {...ids, ...page});
  static const none = DeskSelection();
  static const everything = DeskSelection(allMatching: true);
}

/// The bar above a list: how many are chosen, "select all N matching", and the bulk buttons.
class DeskBulkBar extends StatelessWidget {
  const DeskBulkBar({
    super.key,
    required this.selection,
    required this.pageIds,
    required this.total,
    required this.onChanged,
    required this.actions,
  });
  final DeskSelection selection;
  final List<String> pageIds;
  final int total;
  final ValueChanged<DeskSelection> onChanged;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final onPage = pageIds.where(selection.contains).length;
    final all = pageIds.isNotEmpty && onPage == pageIds.length;
    final count = selection.allMatching ? total : selection.ids.length;
    return Container(
      key: const Key('bulk-bar'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: selection.isEmpty
            ? Colors.transparent
            : DeskColors.amber.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(HmRadius.md),
        border: Border.all(color: DeskColors.border),
      ),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          Checkbox(
            key: const Key('select-page'),
            value: all ? true : (onPage == 0 ? false : null),
            tristate: true,
            onChanged: pageIds.isEmpty
                ? null
                : (_) => onChanged(
                    all
                        ? DeskSelection(
                            ids: {...selection.ids}..removeAll(pageIds),
                          )
                        : selection.selectPage(pageIds),
                  ),
          ),
          Text(
            selection.isEmpty
                ? 'Select to act on several at once'
                : selection.allMatching
                ? 'All $total matching are selected'
                : '$count selected',
            key: const Key('bulk-count'),
            style: TextStyle(
              color: selection.isEmpty ? DeskColors.muted : DeskColors.text,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (all && !selection.allMatching && total > pageIds.length)
            TextButton(
              key: const Key('select-all-matching'),
              onPressed: () => onChanged(DeskSelection.everything),
              child: Text('Select all $total matching'),
            ),
          if (!selection.isEmpty)
            TextButton(
              key: const Key('select-none'),
              onPressed: () => onChanged(DeskSelection.none),
              child: const Text('Clear'),
            ),
          if (!selection.isEmpty) ...actions,
        ],
      ),
    );
  }
}

/// What a finished bulk run reports.
class BulkTotals {
  BulkTotals();
  int changed = 0;
  int looked = 0;
  final Map<String, int> skipped = {};

  void add(Map<String, dynamic> r) {
    changed += deskInt(r['changed']);
    looked += deskInt(r['matched']);
    for (final s in (r['skipped'] as List? ?? const [])) {
      if (s is Map) {
        skipped['${s['reason']}'] =
            (skipped['${s['reason']}'] ?? 0) + deskInt(s['count']);
      }
    }
  }

  int get skippedTotal => skipped.values.fold(0, (a, b) => a + b);
}

/// A confirmation dialog for a bulk action: it first asks the server what would change (a dry run), shows the counts and
/// every skip reason, waits for a clear yes, then runs the chunks and shows progress and the final numbers.
/// Returns the totals when something ran, or null if staff cancelled.
Future<BulkTotals?> showDeskBulkDialog(
  BuildContext context, {
  required String title,
  required String confirmLabel,
  required Future<Map<String, dynamic>> Function() preview,
  required Future<Map<String, dynamic>> Function(String? afterId) runChunk,
  Widget? extra,
  bool Function()? extraReady,
  Listenable? readyListenable,
  String unit = 'items',
}) => showDialog<BulkTotals>(
  context: context,
  barrierDismissible: false,
  builder: (_) => _BulkDialog(
    title: title,
    confirmLabel: confirmLabel,
    preview: preview,
    runChunk: runChunk,
    extra: extra,
    extraReady: extraReady,
    readyListenable: readyListenable,
    unit: unit,
  ),
);

class _BulkDialog extends StatefulWidget {
  const _BulkDialog({
    required this.title,
    required this.confirmLabel,
    required this.preview,
    required this.runChunk,
    required this.extra,
    required this.extraReady,
    required this.readyListenable,
    required this.unit,
  });
  final String title;
  final String confirmLabel;
  final Future<Map<String, dynamic>> Function() preview;
  final Future<Map<String, dynamic>> Function(String? afterId) runChunk;
  final Widget? extra;
  final bool Function()? extraReady;
  final Listenable? readyListenable;
  final String unit;

  @override
  State<_BulkDialog> createState() => _BulkDialogState();
}

enum _Phase { loading, ready, running, done, failed }

class _BulkDialogState extends State<_BulkDialog> {
  _Phase _phase = _Phase.loading;
  Map<String, dynamic> _preview = const {};
  final _totals = BulkTotals();
  String? _error;
  bool _stop = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _phase = _Phase.loading);
    try {
      final p = await widget.preview();
      if (!mounted) return;
      setState(() {
        _preview = p;
        _phase = _Phase.ready;
      });
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _error = deskError(e);
        _phase = _Phase.failed;
      });
    }
  }

  Future<void> _run() async {
    setState(() => _phase = _Phase.running);
    String? after;
    try {
      for (var i = 0; i < 500 && !_stop; i++) {
        final r = await widget.runChunk(after);
        if (!mounted) return;
        setState(() => _totals.add(r));
        if (r['done'] == true || r['nextAfterId'] == null) break;
        after = '${r['nextAfterId']}';
      }
      if (mounted) setState(() => _phase = _Phase.done);
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _error =
            '${deskError(e)}\nWhat already ran stays done. You can run it again safely.';
        _phase = _Phase.failed;
      });
    }
  }

  static final _never = ValueNotifier<int>(0);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.readyListenable ?? _never,
    builder: (context, _) => _content(context),
  );

  Widget _content(BuildContext context) {
    final matched = deskInt(_preview['matched']);
    final skipped = [
      for (final s in (_preview['skipped'] as List? ?? const []))
        if (s is Map) s,
    ];
    final ready = widget.extraReady?.call() ?? true;
    Widget body;
    switch (_phase) {
      case _Phase.loading:
        body = const Padding(
          padding: EdgeInsets.all(HmSpace.xl),
          child: Center(child: HmSpinner()),
        );
      case _Phase.failed:
        body = Text(
          _error ?? 'Something went wrong.',
          key: const Key('bulk-error'),
          style: const TextStyle(color: DeskColors.danger),
        );
      case _Phase.ready:
        body = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              matched == 0
                  ? 'Nothing here can be changed.'
                  : '$matched ${widget.unit} will change.',
              key: const Key('bulk-matched'),
              style: const TextStyle(
                color: DeskColors.text,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (skipped.isNotEmpty) ...[
              const SizedBox(height: 10),
              const Text(
                'These will be skipped:',
                style: TextStyle(color: DeskColors.muted),
              ),
              for (final s in skipped)
                Text(
                  '• ${s['reason']}: ${s['count']}',
                  style: const TextStyle(color: DeskColors.warning),
                ),
            ],
            if (widget.extra != null) ...[
              const SizedBox(height: 14),
              widget.extra!,
            ],
          ],
        );
      case _Phase.running:
        body = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const LinearProgressIndicator(),
            const SizedBox(height: 12),
            Text(
              '${_totals.changed} changed so far…',
              key: const Key('bulk-progress'),
              style: const TextStyle(color: DeskColors.text),
            ),
          ],
        );
      case _Phase.done:
        body = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${_totals.changed} ${widget.unit} changed.',
              key: const Key('bulk-done'),
              style: const TextStyle(
                color: DeskColors.success,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            for (final e in _totals.skipped.entries)
              Text(
                '• ${e.key}: ${e.value}',
                style: const TextStyle(color: DeskColors.warning),
              ),
          ],
        );
    }
    return HmDialog(
      backgroundColor: DeskColors.surface,
      title: Text(widget.title),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(child: body),
      ),
      actions: [
        if (_phase == _Phase.running)
          TextButton(
            onPressed: () => setState(() => _stop = true),
            child: const Text('Stop after this batch'),
          )
        else if (_phase == _Phase.done)
          FilledButton(
            key: const Key('bulk-close'),
            onPressed: () => Navigator.pop(context, _totals),
            child: const Text('Close'),
          )
        else ...[
          TextButton(
            key: const Key('bulk-cancel'),
            onPressed: () => Navigator.pop(
              context,
              _phase == _Phase.failed && _totals.changed > 0 ? _totals : null,
            ),
            child: Text(_phase == _Phase.failed ? 'Close' : 'Cancel'),
          ),
          if (_phase == _Phase.ready)
            FilledButton(
              key: const Key('bulk-confirm'),
              onPressed: matched > 0 && ready ? _run : null,
              child: Text(widget.confirmLabel),
            ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------- guided tours

/// One screen of a tour: what this is, why it exists, and what happens when staff act.
class DeskTourStep {
  const DeskTourStep({
    required this.icon,
    required this.title,
    required this.body,
  });
  final IconData icon;
  final String title;
  final String body;
}

/// A guided walkthrough. [id] is what is remembered per staff member: "flags", "home.reviewer".
class DeskTourDef {
  const DeskTourDef({
    required this.id,
    required this.title,
    required this.steps,
  });
  final String id;
  final String title;
  final List<DeskTourStep> steps;
}

/// Tours this staff member has already seen (from the server).
final deskToursSeenProvider = FutureProvider<Set<String>>(
  (ref) => ref.watch(hmApiProvider).deskToursSeen(),
);

/// How a tour is remembered as seen. Tests replace it so they stay off the network.
final deskTourMarkerProvider = Provider<Future<void> Function(String)>(
  (ref) => ref.watch(hmApiProvider).markDeskTourSeen,
);

/// Opens the tour as a story-style dialog: one idea per page, progress dots, Back and Next. Remembers it as seen.
Future<void> showDeskTour(
  BuildContext context,
  WidgetRef ref,
  DeskTourDef tour,
) async {
  final mark = ref.read(deskTourMarkerProvider);
  unawaited(
    mark(tour.id).then((_) {
      ref.invalidate(deskToursSeenProvider);
    }, onError: (_) {}),
  );
  await showDialog<void>(
    context: context,
    builder: (_) => _TourDialog(tour: tour),
  );
}

class _TourDialog extends StatefulWidget {
  const _TourDialog({required this.tour});
  final DeskTourDef tour;

  @override
  State<_TourDialog> createState() => _TourDialogState();
}

class _TourDialogState extends State<_TourDialog> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    final steps = widget.tour.steps;
    final s = steps[_i];
    final last = _i == steps.length - 1;
    return Dialog(
      key: const Key('tour-dialog'),
      backgroundColor: DeskColors.surface,
      insetPadding: const EdgeInsets.all(HmSpace.lg),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.tour.title,
                      style: const TextStyle(
                        color: DeskColors.muted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    key: const Key('tour-close'),
                    tooltip: 'Close the tour',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: Column(
                  key: ValueKey(_i),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: DeskColors.amber.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(HmRadius.md),
                      ),
                      child: Icon(s.icon, color: DeskColors.amber, size: 28),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      s.title,
                      key: const Key('tour-title'),
                      style: const TextStyle(
                        color: DeskColors.text,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      s.body,
                      style: const TextStyle(
                        color: DeskColors.text,
                        fontSize: 16,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  for (var d = 0; d < steps.length; d++)
                    Container(
                      width: d == _i ? 22 : 8,
                      height: 8,
                      margin: const EdgeInsets.only(right: 6),
                      decoration: BoxDecoration(
                        color: d == _i ? DeskColors.amber : DeskColors.border,
                        borderRadius: BorderRadius.circular(HmRadius.pill),
                      ),
                    ),
                  const Spacer(),
                  if (_i > 0)
                    TextButton(
                      key: const Key('tour-back'),
                      onPressed: () => setState(() => _i--),
                      child: const Text('Back'),
                    ),
                  const SizedBox(width: 6),
                  FilledButton(
                    key: const Key('tour-next'),
                    onPressed: () =>
                        last ? Navigator.pop(context) : setState(() => _i++),
                    child: Text(last ? 'Got it' : 'Next'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Wraps a screen so its tour opens by itself the first time this staff member lands on it, and never again.
class DeskTourGate extends ConsumerStatefulWidget {
  const DeskTourGate({super.key, required this.tour, required this.child});
  final DeskTourDef tour;
  final Widget child;

  @override
  ConsumerState<DeskTourGate> createState() => _DeskTourGateState();
}

class _DeskTourGateState extends ConsumerState<DeskTourGate> {
  bool _shown = false;

  @override
  Widget build(BuildContext context) {
    final seen = ref.watch(deskToursSeenProvider);
    final s = seen.value;
    if (s != null && !_shown && !s.contains(widget.tour.id)) {
      _shown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showDeskTour(context, ref, widget.tour);
      });
    }
    return widget.child;
  }
}

/// "Take the tour": reopens the tour any time.
class DeskTourButton extends ConsumerWidget {
  const DeskTourButton({super.key, required this.tour});
  final DeskTourDef tour;

  @override
  Widget build(BuildContext context, WidgetRef ref) => DeskButton(
    key: const Key('take-the-tour'),
    label: 'Take the tour',
    icon: Icons.explore_outlined,
    primary: false,
    onPressed: () => showDeskTour(context, ref, tour),
  );
}
