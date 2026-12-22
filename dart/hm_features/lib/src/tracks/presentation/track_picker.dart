import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';
import '../application/tracks_provider.dart';
import '../domain/track_models.dart';

/// Filters from the filter sheet. Empty = every exam.
@immutable
class ExamFilters {
  const ExamFilters({this.qualification, this.level, this.fullOnly = false});

  /// The learner's highest qualification: show exams that accept it (minimum at or below it).
  final String? qualification;

  /// `central` or `state`.
  final String? level;

  /// Only exams with full lessons, past papers and mocks.
  final bool fullOnly;

  int get count =>
      (qualification == null ? 0 : 1) +
      (level == null ? 0 : 1) +
      (fullOnly ? 1 : 0);

  bool accepts(TrackView t) =>
      (qualification == null ||
          qualificationRank(t.minQualification) <=
              qualificationRank(qualification!)) &&
      (level == null || t.level == level) &&
      (!fullOnly || t.live);
}

/// The exams a search, group and filters leave, in catalogue order. Pure, so it is tested without widgets.
/// Every word of the search must match the name, body, code or group ("tn group 4", "bank po").
List<TrackView> filterExams(
  List<TrackView> all, {
  String query = '',
  String? group,
  ExamFilters filters = const ExamFilters(),
}) {
  final words = query
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();
  return [
    for (final t in all)
      if ((group == null || groupsOf(t).contains(group)) &&
          filters.accepts(t) &&
          words.every(
            (w) =>
                '${t.name} ${t.conductingBody} ${t.code} ${groupsOf(t).join(' ')}'
                    .toLowerCase()
                    .contains(w),
          ))
        t,
  ];
}

/// Pick up to 3 exams from the whole catalogue (onboarding and "My exams"). Tap an exam to add or remove it;
/// the first one is the main exam, and any chosen exam can be made the main one in "Your exams". Search by
/// name, body or group; quick groups (Tamil Nadu, SSC, Banking...); a filter sheet for qualification, central
/// or state, and full courses only.
class TrackPicker extends ConsumerStatefulWidget {
  const TrackPicker({
    super.key,
    required this.main,
    required this.others,
    required this.onMain,
    required this.onToggleOther,
    this.onClearMain,
    this.maxOthers = 2,
    this.onlyForMinors = false,
  });

  final String? main;
  final List<String> others;

  /// Make this exam the main one (it leaves the other exams if it was there).
  final ValueChanged<String> onMain;
  final ValueChanged<String> onToggleOther;

  /// Remove the main exam when it is the only one chosen. Null: the main exam can only be replaced.
  final VoidCallback? onClearMain;
  final int maxOthers;

  /// Show only exams with audience=minor (an approved under-18).
  final bool onlyForMinors;

  @override
  ConsumerState<TrackPicker> createState() => _TrackPickerState();
}

class _TrackPickerState extends ConsumerState<TrackPicker> {
  final _search = TextEditingController();
  String _q = '';
  String? _group;
  ExamFilters _filters = const ExamFilters();

  int get _max => widget.maxOthers + 1;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _toggle(TrackView t) {
    final main = widget.main;
    if (t.code == main) {
      if (widget.others.isNotEmpty) {
        widget.onMain(widget.others.first);
      } else {
        widget.onClearMain?.call();
      }
    } else if (widget.others.contains(t.code)) {
      widget.onToggleOther(t.code);
    } else if (main == null) {
      widget.onMain(t.code);
    } else if (widget.others.length < widget.maxOthers) {
      widget.onToggleOther(t.code);
    } else {
      HmToast.show(
        context,
        'You can pick up to $_max exams. Remove one first.',
        kind: HmToastKind.warning,
      );
    }
  }

  /// Swap: the tapped exam becomes the main one and the old main joins the others.
  void _makeMain(String code) {
    final old = widget.main;
    widget.onMain(code);
    if (old != null && old != code) widget.onToggleOther(old);
  }

  void _clearAll() {
    _search.clear();
    setState(() {
      _q = '';
      _group = null;
      _filters = const ExamFilters();
    });
  }

  Future<void> _openFilters() async {
    final next = await showHmSheet<ExamFilters>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _FilterSheet(initial: _filters),
    );
    if (next != null && mounted) setState(() => _filters = next);
  }

  @override
  Widget build(BuildContext context) {
    final tracks = ref.watch(tracksProvider);
    return tracks.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(HmSpace.xl),
        child: Center(child: HmSpinner()),
      ),
      error: (e, _) => HmErrorView(
        message: messageOf(e),
        onRetry: () => ref.invalidate(tracksProvider),
      ),
      data: (every) {
        final all = widget.onlyForMinors
            ? every.where((t) => t.forMinors).toList()
            : every;
        if (all.isEmpty) {
          return HmEmptyView(
            title: 'No exams yet',
            message: 'Please try again in a little while.',
            actionLabel: 'Try again',
            onAction: () => ref.invalidate(tracksProvider),
          );
        }
        return _picker(context, all);
      },
    );
  }

  Widget _picker(BuildContext context, List<TrackView> all) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final byCode = {for (final t in all) t.code: t};
    final present = [
      for (final g in examGroups)
        if (all.any((t) => groupsOf(t).contains(g))) g,
    ];
    final group = present.contains(_group) ? _group : null;
    final shown = filterExams(all, query: _q, group: group, filters: _filters);
    final chosen = [?widget.main, ...widget.others];
    final full = chosen.length >= _max;
    final narrowed =
        _q.trim().isNotEmpty || group != null || _filters.count > 0;

    // Rows under a heading per exam body, in catalogue order.
    final bodies = <String, List<TrackView>>{};
    for (final t in shown) {
      (bodies[t.conductingBody] ??= []).add(t);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (chosen.isNotEmpty) ...[
          _Chosen(
            main: byCode[widget.main],
            others: [for (final c in widget.others) ?byCode[c]],
            max: _max,
            onMakeMain: _makeMain,
            onRemove: _toggle,
            canRemoveMain:
                widget.others.isNotEmpty || widget.onClearMain != null,
          ),
          const SizedBox(height: HmSpace.md),
        ],
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('track-search'),
                controller: _search,
                textInputAction: TextInputAction.search,
                onChanged: (v) => setState(() => _q = v),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search_rounded),
                  hintText: 'Search ${all.length} exams',
                  suffixIcon: _q.isEmpty
                      ? null
                      : IconButton(
                          key: const Key('track-search-clear'),
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _search.clear();
                            setState(() => _q = '');
                          },
                        ),
                ),
              ),
            ),
            const SizedBox(width: HmSpace.sm),
            Badge(
              isLabelVisible: _filters.count > 0,
              label: Text('${_filters.count}'),
              child: IconButton.filledTonal(
                key: const Key('track-filters'),
                tooltip: 'Filters',
                icon: const Icon(Icons.tune_rounded),
                onPressed: _openFilters,
              ),
            ),
          ],
        ),
        const SizedBox(height: HmSpace.sm),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final g in [null, ...present])
                Padding(
                  padding: const EdgeInsets.only(right: HmSpace.sm),
                  child: ChoiceChip(
                    key: Key('group-${g ?? 'all'}'),
                    label: Text(g ?? 'All'),
                    selected: g == group,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _group = g),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: HmSpace.sm),
        Row(
          children: [
            Expanded(
              child: Text(
                full
                    ? '${shown.length} exam${shown.length == 1 ? '' : 's'} · '
                          '$_max chosen, remove one to pick another'
                    : '${shown.length} exam${shown.length == 1 ? '' : 's'}',
                key: const Key('track-count'),
                style: text.bodyMedium?.copyWith(color: p.textMuted),
              ),
            ),
            if (narrowed)
              TextButton(
                key: const Key('track-clear-all'),
                onPressed: _clearAll,
                child: const Text('Clear all'),
              ),
          ],
        ),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: HmSpace.lg),
            child: Column(
              children: [
                const HmMey(HmPic.meyThink, size: 88),
                const SizedBox(height: HmSpace.sm),
                Text(
                  _q.trim().isEmpty
                      ? 'No exam fits these filters.'
                      : 'No exam matches "${_q.trim()}".',
                  key: const Key('track-none'),
                  textAlign: TextAlign.center,
                  style: text.titleMedium,
                ),
                const SizedBox(height: HmSpace.sm),
                HmSecondaryButton(
                  label: 'Clear search and filters',
                  onPressed: _clearAll,
                ),
              ],
            ),
          ),
        for (final entry in bodies.entries) ...[
          Padding(
            padding: const EdgeInsets.only(top: HmSpace.md, bottom: HmSpace.xs),
            child: Semantics(
              header: true,
              child: Text(
                entry.key.isEmpty ? 'Other exams' : entry.key,
                style: text.labelLarge?.copyWith(
                  color: p.textMuted,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.4,
                ),
              ),
            ),
          ),
          for (final t in entry.value) ...[
            _ExamRow(
              track: t,
              isMain: widget.main == t.code,
              isOther: widget.others.contains(t.code),
              disabled: full && !chosen.contains(t.code),
              onTap: () => _toggle(t),
            ),
            const SizedBox(height: HmSpace.xs),
          ],
        ],
      ],
    );
  }
}

/// "Your exams": the main exam (star) and the others. Tap another exam to make it the main one; the cross
/// removes it.
class _Chosen extends StatelessWidget {
  const _Chosen({
    required this.main,
    required this.others,
    required this.max,
    required this.onMakeMain,
    required this.onRemove,
    required this.canRemoveMain,
  });

  final TrackView? main;
  final List<TrackView> others;
  final int max;
  final ValueChanged<String> onMakeMain;
  final ValueChanged<TrackView> onRemove;
  final bool canRemoveMain;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final count = (main == null ? 0 : 1) + others.length;
    return Container(
      key: const Key('track-chosen'),
      padding: const EdgeInsets.all(HmSpace.md),
      decoration: BoxDecoration(
        color: p.surface2,
        borderRadius: BorderRadius.circular(HmRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your exams · $count of $max',
            style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: HmSpace.sm),
          // Long names (or 200% text) wrap inside the chip instead of being cut off.
          LayoutBuilder(
            builder: (context, box) => Wrap(
              spacing: HmSpace.sm,
              runSpacing: HmSpace.sm,
              children: [
                if (main case final m?)
                  InputChip(
                    key: Key('chosen-${m.code}'),
                    avatar: Icon(Icons.star_rounded, color: p.primary),
                    label: _chipLabel('${m.name} (main)', box.maxWidth),
                    onDeleted: canRemoveMain ? () => onRemove(m) : null,
                    deleteButtonTooltipMessage: 'Remove ${m.name}',
                  ),
                for (final o in others)
                  InputChip(
                    key: Key('chosen-${o.code}'),
                    label: _chipLabel(o.name, box.maxWidth),
                    tooltip: 'Make ${o.name} your main exam',
                    onPressed: () => onMakeMain(o.code),
                    onDeleted: () => onRemove(o),
                    deleteButtonTooltipMessage: 'Remove ${o.name}',
                  ),
              ],
            ),
          ),
          if (others.isNotEmpty) ...[
            const SizedBox(height: HmSpace.xs),
            Text(
              'Tap an exam to make it your main one.',
              style: text.bodySmall?.copyWith(color: p.textMuted),
            ),
          ],
        ],
      ),
    );
  }
}

class _ExamRow extends StatelessWidget {
  const _ExamRow({
    required this.track,
    required this.isMain,
    required this.isOther,
    required this.disabled,
    required this.onTap,
  });

  final TrackView track;
  final bool isMain;
  final bool isOther;
  final bool disabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final chosen = isMain || isOther;
    final detail = [
      qualificationLabel(track.minQualification),
      if (track.level == 'state') 'State' else 'Central',
    ].join(' · ');
    return Semantics(
      button: true,
      selected: chosen,
      label:
          '${track.name}, ${track.conductingBody}, needs $detail'
          '${track.live ? ', full course' : ''}'
          '${isMain
              ? ', main exam'
              : isOther
              ? ', chosen'
              : ''}',
      excludeSemantics: true,
      child: Material(
        // A primary wash reads in light and dark themes alike.
        color: chosen ? p.primary.withValues(alpha: 0.14) : p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(HmRadius.md),
          side: BorderSide(
            color: chosen ? p.primary : p.outline,
            width: chosen ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          key: Key('track-${track.code}'),
          borderRadius: BorderRadius.circular(HmRadius.md),
          onTap: onTap,
          child: Opacity(
            opacity: disabled ? 0.55 : 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: HmSpace.md,
                vertical: HmSpace.sm,
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(HmRadius.sm),
                    child: HmPicture(trackPic(track), width: 40, height: 40),
                  ),
                  const SizedBox(width: HmSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          track.name,
                          style: text.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          track.live ? '$detail · Full course' : detail,
                          style: text.bodySmall?.copyWith(color: p.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: HmSpace.sm),
                  if (isMain)
                    HmTag(
                      label: 'Main',
                      icon: Icons.star_rounded,
                      color: p.primary,
                      textColor: p.onPrimary,
                      dense: true,
                    )
                  else
                    Icon(
                      isOther
                          ? Icons.check_circle_rounded
                          : Icons.add_circle_outline_rounded,
                      color: isOther ? p.primary : p.textMuted,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.initial});

  final ExamFilters initial;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String? _qualification = widget.initial.qualification;
  late String? _level = widget.initial.level;
  late bool _fullOnly = widget.initial.fullOnly;

  Widget _chips({
    required String keyPrefix,
    required List<(String?, String)> options,
    required String? value,
    required ValueChanged<String?> onChanged,
  }) => Wrap(
    spacing: HmSpace.sm,
    runSpacing: HmSpace.sm,
    children: [
      for (final (v, label) in options)
        ChoiceChip(
          key: Key('$keyPrefix-${v ?? 'any'}'),
          label: Text(label),
          selected: v == value,
          showCheckmark: false,
          onSelected: (_) => setState(() => onChanged(v)),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final heading = text.titleSmall?.copyWith(fontWeight: FontWeight.w800);
    return SingleChildScrollView(
      key: const Key('track-filter-sheet'),
      padding: const EdgeInsets.fromLTRB(HmSpace.xl, 0, HmSpace.xl, HmSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              'Filter exams',
              style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(height: HmSpace.lg),
          Text('My highest qualification', style: heading),
          const SizedBox(height: HmSpace.xs),
          Text(
            'Shows exams that accept it.',
            style: text.bodySmall?.copyWith(color: context.hm.textMuted),
          ),
          const SizedBox(height: HmSpace.sm),
          _chips(
            keyPrefix: 'filter-qualification',
            options: [
              (null, 'Any'),
              for (final (wire, label) in qualificationLevels) (wire, label),
            ],
            value: _qualification,
            onChanged: (v) => _qualification = v,
          ),
          const SizedBox(height: HmSpace.lg),
          Text('Central or state', style: heading),
          const SizedBox(height: HmSpace.sm),
          _chips(
            keyPrefix: 'filter-level',
            options: const [
              (null, 'Both'),
              ('central', 'Central'),
              ('state', 'State'),
            ],
            value: _level,
            onChanged: (v) => _level = v,
          ),
          const SizedBox(height: HmSpace.md),
          SwitchListTile(
            key: const Key('filter-full'),
            contentPadding: EdgeInsets.zero,
            value: _fullOnly,
            title: const Text('Full courses only'),
            subtitle: const Text(
              'Exams with full lessons, past papers and mock tests now.',
            ),
            onChanged: (v) => setState(() => _fullOnly = v),
          ),
          const SizedBox(height: HmSpace.lg),
          HmPrimaryButton(
            key: const Key('filter-apply'),
            label: 'Show exams',
            onPressed: () => Navigator.of(context).pop(
              ExamFilters(
                qualification: _qualification,
                level: _level,
                fullOnly: _fullOnly,
              ),
            ),
          ),
          const SizedBox(height: HmSpace.sm),
          HmSecondaryButton(
            key: const Key('filter-reset'),
            label: 'Reset filters',
            onPressed: () => Navigator.of(context).pop(const ExamFilters()),
          ),
        ],
      ),
    );
  }
}

/// A form field for ONE exam (squads and other forms): shows the chosen exam and opens [ExamSearchSheet].
class ExamField extends ConsumerWidget {
  const ExamField({
    super.key,
    required this.value,
    required this.onChanged,
    this.label = 'Exam',
  });

  final String value;
  final ValueChanged<String> onChanged;
  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watching the catalogue fills examName's cache, so the name shows as soon as it loads.
    ref.watch(tracksProvider);
    return InkWell(
      key: const Key('exam-field'),
      borderRadius: BorderRadius.circular(HmRadius.md),
      onTap: () async {
        final code = await showHmSheet<String>(
          context: context,
          isScrollControlled: true,
          builder: (_) => ExamSearchSheet(selected: value),
        );
        if (code != null) onChanged(code);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.search_rounded),
        ),
        child: Text(value.isEmpty ? 'Choose an exam' : examName(value)),
      ),
    );
  }
}

/// Search and pick one exam: the same search and quick groups as [TrackPicker], in a tall sheet.
class ExamSearchSheet extends ConsumerStatefulWidget {
  const ExamSearchSheet({super.key, this.selected = ''});

  final String selected;

  @override
  ConsumerState<ExamSearchSheet> createState() => _ExamSearchSheetState();
}

class _ExamSearchSheetState extends ConsumerState<ExamSearchSheet> {
  String _q = '';
  String? _group;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final height = MediaQuery.sizeOf(context).height * 0.85;
    return SizedBox(
      key: const Key('exam-search-sheet'),
      height: height,
      child: ref
          .watch(tracksProvider)
          .when(
            loading: () => const Center(child: HmSpinner()),
            error: (e, _) => HmErrorView(
              message: messageOf(e),
              onRetry: () => ref.invalidate(tracksProvider),
            ),
            data: (all) {
              final present = [
                for (final g in examGroups)
                  if (all.any((t) => groupsOf(t).contains(g))) g,
              ];
              final shown = filterExams(all, query: _q, group: _group);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      HmSpace.lg,
                      0,
                      HmSpace.lg,
                      HmSpace.sm,
                    ),
                    child: TextField(
                      key: const Key('exam-search'),
                      autofocus: true,
                      onChanged: (v) => setState(() => _q = v),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search_rounded),
                        hintText: 'Search ${all.length} exams',
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 44,
                    child: ListView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: HmSpace.lg,
                      ),
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (final g in [null, ...present])
                          Padding(
                            padding: const EdgeInsets.only(right: HmSpace.sm),
                            child: ChoiceChip(
                              label: Text(g ?? 'All'),
                              selected: g == _group,
                              showCheckmark: false,
                              onSelected: (_) => setState(() => _group = g),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: shown.isEmpty
                        ? Center(
                            child: Text(
                              'No exam matches. Try another word.',
                              style: text.bodyLarge,
                            ),
                          )
                        : ListView.builder(
                            itemCount: shown.length,
                            itemBuilder: (context, i) {
                              final t = shown[i];
                              final on = t.code == widget.selected;
                              return ListTile(
                                key: Key('exam-option-${t.code}'),
                                leading: ClipRRect(
                                  borderRadius: BorderRadius.circular(
                                    HmRadius.sm,
                                  ),
                                  child: HmPicture(
                                    trackPic(t),
                                    width: 36,
                                    height: 36,
                                  ),
                                ),
                                title: Text(t.name),
                                subtitle: Text(t.conductingBody),
                                trailing: on
                                    ? Icon(
                                        Icons.check_circle_rounded,
                                        color: context.hm.primary,
                                      )
                                    : null,
                                selected: on,
                                onTap: () => Navigator.of(context).pop(t.code),
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          ),
    );
  }
}

/// A chip label that wraps onto a second line rather than overflowing the row (room left for icon and remove).
Widget _chipLabel(String label, double rowWidth) => ConstrainedBox(
  constraints: BoxConstraints(maxWidth: math.max(80, rowWidth - 96)),
  child: Text(label, maxLines: 2, overflow: TextOverflow.ellipsis),
);
