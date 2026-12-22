// Desk Feed (plan v2 Phase 4): the newest learner posts, read-only, for moderators. Hide goes through moderation:
// the server files a case decided as "hide", the author sees the guideline reason, and the decision is audited.
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

import '../../common/desk_exams.dart';
import '../../common/desk_kit.dart';
import '../../home/presentation/desk_ui.dart';
import 'moderation_screens.dart';

String _err(Object e) =>
    e is HmApiException ? e.message : 'Something went wrong. Please try again.';

const feedPostKindLabels = {
  'text': 'Post',
  'doubt': 'Doubt',
  'question': 'Question',
  'study_log': 'Study log',
  'milestone': 'Milestone',
  'mock_score': 'Mock score',
};

/// Filters of the Desk feed. With none set, the newest posts load with a cursor; with any set, pages are counted.
class FeedFilter {
  const FeedFilter({
    this.from,
    this.to,
    this.kind,
    this.trackCode,
    this.status,
    this.author,
    this.offset = 0,
  });
  final DateTime? from;
  final DateTime? to;
  final String? kind;
  final String? trackCode;
  final String? status;
  final String? author;
  final int offset;
  static const pageSize = 20;
  bool get active =>
      from != null ||
      to != null ||
      kind != null ||
      trackCode != null ||
      status != null ||
      author != null;
  FeedFilter paged(int o) => FeedFilter(
    from: from,
    to: to,
    kind: kind,
    trackCode: trackCode,
    status: status,
    author: author,
    offset: o,
  );
}

class FeedFilterNotifier extends Notifier<FeedFilter> {
  @override
  FeedFilter build() => const FeedFilter();
  void set(FeedFilter f) => state = f;
}

final deskFeedFilterProvider = NotifierProvider<FeedFilterNotifier, FeedFilter>(
  FeedFilterNotifier.new,
);

/// The newest page of posts, or the filtered page. In cursor mode the screen appends older pages.
final deskFeedProvider = FutureProvider.autoDispose<Map<String, dynamic>>((
  ref,
) {
  final f = ref.watch(deskFeedFilterProvider);
  final api = ref.watch(hmApiProvider);
  if (!f.active) return api.deskFeed();
  DateTime? end(DateTime? d) =>
      d == null ? null : DateTime(d.year, d.month, d.day, 23, 59, 59);
  return api.deskFeed(
    limit: FeedFilter.pageSize,
    offset: f.offset,
    from: f.from?.toUtc().toIso8601String(),
    to: end(f.to)?.toUtc().toIso8601String(),
    kind: f.kind,
    trackCode: f.trackCode,
    status: f.status,
    author: f.author,
  );
});

class DeskFeedScreen extends ConsumerStatefulWidget {
  const DeskFeedScreen({super.key});

  @override
  ConsumerState<DeskFeedScreen> createState() => _DeskFeedScreenState();
}

class _DeskFeedScreenState extends ConsumerState<DeskFeedScreen> {
  final _older = <Map<String, dynamic>>[];
  final _hiddenNow = <String>{};
  String? _cursor;
  bool _cursorSet = false;
  bool _loadingMore = false;
  DeskSelection _sel = DeskSelection.none;

  void _filter(FeedFilter f) {
    ref.read(deskFeedFilterProvider.notifier).set(f);
    setState(() {
      _sel = DeskSelection.none;
      _older.clear();
      _cursorSet = false;
    });
  }

  Future<void> _bulk(String action, List<String> guidelines) async {
    final ids = _sel.ids.toList();
    String? reason;
    if (action == 'hide') {
      reason = await showDialog<String>(
        context: context,
        builder: (_) => ModReasonDialog(action: 'hide', guidelines: guidelines),
      );
      if (reason == null || !mounted) return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => HmDialog(
        title: Text(
          '${action == 'hide' ? 'Hide' : 'Restore'} ${ids.length} posts?',
        ),
        content: Text(
          action == 'hide'
              ? 'Authors will see the reason. Each hide is recorded and audited.'
              : 'These posts show for learners again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('feed-bulk-confirm'),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final messenger = HmToast.of(context);
    try {
      final r = await ref
          .read(hmApiProvider)
          .bulkDeskFeed(action: action, ids: ids, reasonShown: reason);
      final skipped = [
        for (final x in (r['skipped'] as List? ?? const []))
          if (x is Map) '${x['reason']}: ${x['count']}',
      ];
      messenger.success(
        '${r['changed']} changed.${skipped.isEmpty ? '' : ' Skipped: ${skipped.join(', ')}.'}',
      );
      setState(() => _sel = DeskSelection.none);
      ref.invalidate(deskFeedProvider);
    } on Object catch (e) {
      messenger.show(deskError(e), kind: HmToastKind.error);
    }
  }

  List<Map<String, dynamic>> _items(Object? v) => [
    for (final i in (v as List? ?? const []))
      if (i is Map) i.cast<String, dynamic>(),
  ];

  Future<void> _refresh() async {
    setState(() {
      _older.clear();
      _hiddenNow.clear();
      _cursorSet = false;
    });
    ref.invalidate(deskFeedProvider);
  }

  Future<void> _more() async {
    final cursor = _cursor;
    if (cursor == null) return;
    setState(() => _loadingMore = true);
    try {
      final page = await ref.read(hmApiProvider).deskFeed(cursor: cursor);
      if (!mounted) return;
      setState(() {
        _older.addAll(_items(page['items']));
        _cursor = page['nextCursor'] as String?;
        _cursorSet = true;
      });
    } on Object catch (e) {
      if (mounted) {
        HmToast.error(context, _err(e));
      }
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  Future<void> _hide(Map<String, dynamic> post, List<String> guidelines) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => ModReasonDialog(action: 'hide', guidelines: guidelines),
    );
    if (reason == null || !mounted) return;
    final messenger = HmToast.of(context);
    try {
      await ref
          .read(hmApiProvider)
          .deskFeedHide(
            targetKind: 'post',
            targetId: '${post['id']}',
            reasonShown: reason,
          );
      setState(() => _hiddenNow.add('${post['id']}'));
      messenger.success('Hidden. Learners no longer see this post.');
    } on Object catch (e) {
      messenger.show(_err(e), kind: HmToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final first = ref.watch(deskFeedProvider);
    final firstItems = _items(first.value?['items']);
    if (!_cursorSet && first.hasValue) {
      _cursor = first.value?['nextCursor'] as String?;
    }
    final guidelines = [
      for (final g in (first.value?['guidelines'] as List? ?? const [])) '$g',
    ];
    final posts = [...firstItems, ..._older];
    final f = ref.watch(deskFeedFilterProvider);
    final total = first.value?['total'] is int
        ? first.value!['total'] as int
        : posts.length;
    final tracks = deskExams;
    return DeskPage(
      title: 'Feed',
      subtitle:
          'The newest learner posts, as they were written. Hide one when it breaks the Community Guidelines; the author sees the reason.',
      pic: HmPic.meyReading,
      onRefresh: _refresh,
      children: [
        DeskCard(
          title: 'Find posts',
          child: DeskFilterBar(
            onClear: f.active ? () => _filter(const FeedFilter()) : null,
            children: [
              DeskSelect<String>(
                key: const Key('feed-status'),
                label: 'Status',
                value: f.status,
                options: const {
                  'visible': 'Visible',
                  'hidden': 'Hidden',
                  'reported': 'Reported',
                },
                onChanged: (v) => _filter(
                  FeedFilter(
                    from: f.from,
                    to: f.to,
                    kind: f.kind,
                    trackCode: f.trackCode,
                    status: v,
                    author: f.author,
                  ),
                ),
              ),
              DeskSelect<String>(
                key: const Key('feed-kind'),
                label: 'Kind',
                value: f.kind,
                options: feedPostKindLabels,
                onChanged: (v) => _filter(
                  FeedFilter(
                    from: f.from,
                    to: f.to,
                    kind: v,
                    trackCode: f.trackCode,
                    status: f.status,
                    author: f.author,
                  ),
                ),
              ),
              DeskSelect<String>(
                key: const Key('feed-track'),
                label: 'Track',
                value: f.trackCode,
                options: tracks,
                onChanged: (v) => _filter(
                  FeedFilter(
                    from: f.from,
                    to: f.to,
                    kind: f.kind,
                    trackCode: v,
                    status: f.status,
                    author: f.author,
                  ),
                ),
              ),
              DeskDateField(
                key: const Key('feed-from'),
                label: 'Posted from',
                value: f.from,
                onChanged: (v) => _filter(
                  FeedFilter(
                    from: v,
                    to: f.to,
                    kind: f.kind,
                    trackCode: f.trackCode,
                    status: f.status,
                    author: f.author,
                  ),
                ),
              ),
              DeskDateField(
                key: const Key('feed-to'),
                label: 'Posted to',
                value: f.to,
                onChanged: (v) => _filter(
                  FeedFilter(
                    from: f.from,
                    to: v,
                    kind: f.kind,
                    trackCode: f.trackCode,
                    status: f.status,
                    author: f.author,
                  ),
                ),
              ),
              DeskSearchField(
                key: const Key('feed-author'),
                label: 'Author name',
                onChanged: (v) => _filter(
                  FeedFilter(
                    from: f.from,
                    to: f.to,
                    kind: f.kind,
                    trackCode: f.trackCode,
                    status: f.status,
                    author: v.isEmpty ? null : v,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (f.active)
          DeskBulkBar(
            selection: _sel,
            pageIds: [for (final p in posts) '${p['id']}'],
            total: total,
            onChanged: (v) => setState(
              () => _sel = v.allMatching
                  ? DeskSelection(ids: {for (final p in posts) '${p['id']}'})
                  : v,
            ),
            actions: [
              DeskButton(
                key: const Key('feed-bulk-hide'),
                label: 'Hide',
                icon: Icons.visibility_off_outlined,
                onPressed: () => _bulk('hide', guidelines),
              ),
              DeskButton(
                key: const Key('feed-bulk-restore'),
                label: 'Restore',
                primary: false,
                onPressed: () => _bulk('restore', guidelines),
              ),
            ],
          ),
        first.when(
          loading: () => const DeskLoading(),
          error: (e, _) => DeskState.error(
            message: _err(e),
            onAction: () => ref.invalidate(deskFeedProvider),
          ),
          data: (_) => posts.isEmpty
              ? DeskCard(
                  child: DeskState(
                    message: f.active
                        ? 'No posts match these filters.'
                        : 'No posts yet.',
                    actionLabel: f.active ? 'Clear filters' : null,
                    onAction: f.active
                        ? () => _filter(const FeedFilter())
                        : null,
                  ),
                )
              : Column(
                  children: [
                    for (final p in posts)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _PostCard(
                          p: p,
                          hidden:
                              p['hidden'] == true ||
                              _hiddenNow.contains('${p['id']}'),
                          onHide: () => _hide(p, guidelines),
                          selected: f.active
                              ? _sel.contains('${p['id']}')
                              : null,
                          onSelect: () =>
                              setState(() => _sel = _sel.toggle('${p['id']}')),
                        ),
                      ),
                    if (f.active)
                      DeskPager(
                        offset: f.offset,
                        limit: FeedFilter.pageSize,
                        total: total,
                        onOffset: (o) => _filter(f.paged(o)),
                      )
                    else if (_cursor != null)
                      DeskButton(
                        key: const Key('desk-feed-more'),
                        label: 'Load older posts',
                        primary: false,
                        busy: _loadingMore,
                        onPressed: _loadingMore ? null : _more,
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _PostCard extends StatelessWidget {
  const _PostCard({
    required this.p,
    required this.hidden,
    required this.onHide,
    this.selected,
    this.onSelect,
  });
  final bool? selected;
  final VoidCallback? onSelect;
  final Map<String, dynamic> p;
  final bool hidden;
  final VoidCallback onHide;

  @override
  Widget build(BuildContext context) {
    const muted = TextStyle(color: DeskColors.muted);
    final images = [
      for (final i in (p['images'] as List? ?? const []))
        if (i is Map && i['url'] is String) '${i['url']}',
    ];
    final imageCount = (p['imageCount'] as num?)?.toInt() ?? 0;
    return DeskCard(
      key: Key('desk-post-${p['id']}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (selected != null)
                Checkbox(
                  key: Key('pick-post-${p['id']}'),
                  value: selected,
                  onChanged: (_) => onSelect?.call(),
                ),
              if (p['reported'] == true)
                const DeskChip('Reported', color: DeskColors.warning),
              Text(
                '${p['authorName']}',
                style: const TextStyle(
                  color: DeskColors.text,
                  fontWeight: FontWeight.w800,
                ),
              ),
              DeskChip(
                feedPostKindLabels['${p['kind']}'] ?? '${p['kind']}',
                color: DeskColors.info,
              ),
              if (hidden) const DeskChip('Hidden', color: DeskColors.danger),
              Text('· ${deskAgo('${p['createdAt']}')}', style: muted),
            ],
          ),
          const SizedBox(height: 12),
          if ('${p['body']}'.isEmpty)
            const Text('(Photo post, no caption)', style: muted)
          else
            Text(
              '${p['body']}',
              style: TextStyle(
                color: hidden ? DeskColors.muted : DeskColors.text,
                height: 1.45,
              ),
            ),
          if (images.isNotEmpty || imageCount > 0) ...[
            const SizedBox(height: 12),
            _Photos(images: images, expected: imageCount, hidden: hidden),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                '${p['likeCount']} reactions · ${p['commentCount']} comments',
                style: muted,
              ),
              const Spacer(),
              if (!hidden)
                OutlinedButton.icon(
                  key: Key('desk-post-${p['id']}-hide'),
                  onPressed: onHide,
                  icon: const Icon(Icons.visibility_off_outlined, size: 18),
                  label: const Text('Hide'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A photo post's images for the moderator (signed links valid for 15 minutes; reload the list for fresh ones).
/// Hidden posts are blurred so staff are not shown removed content again by accident; tap to look.
class _Photos extends StatefulWidget {
  const _Photos({
    required this.images,
    required this.expected,
    required this.hidden,
  });
  final List<String> images;
  final int expected;
  final bool hidden;

  @override
  State<_Photos> createState() => _PhotosState();
}

class _PhotosState extends State<_Photos> {
  bool _reveal = false;

  @override
  Widget build(BuildContext context) {
    if (widget.images.isEmpty) {
      return Text(
        '${widget.expected} photo${widget.expected == 1 ? '' : 's'}. Could not load them; reload the list.',
        style: const TextStyle(color: DeskColors.muted),
      );
    }
    final blur = widget.hidden && !_reveal;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (i, url) in widget.images.indexed)
          Semantics(
            image: true,
            label: 'Photo ${i + 1} of ${widget.images.length}',
            child: InkWell(
              onTap: blur ? () => setState(() => _reveal = true) : null,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(HmRadius.sm),
                child: SizedBox.square(
                  dimension: 160,
                  child: ImageFiltered(
                    enabled: blur,
                    imageFilter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                    child: Image.network(
                      url,
                      fit: BoxFit.cover,
                      cacheWidth: 320,
                      errorBuilder: (_, _, _) => const ColoredBox(
                        color: DeskColors.muted,
                        child: Center(child: Icon(Icons.broken_image_outlined)),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
