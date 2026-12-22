import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';
import '../../social/application/follow_state_provider.dart';
import '../../social/presentation/follow_state_button.dart';
import '../application/feed_controller.dart';
import '../domain/feed_models.dart' show PersonView;
import '../../study_map/application/study_providers.dart';
import '../../study_map/domain/study_map_view.dart';
import 'feed_screens.dart';
import 'post_card.dart';
import '../../squad/application/chats_provider.dart' show chatInboxProvider;
import '../../squad/presentation/chat/squad_icons.dart';

/// One group in search results: what a stranger may see (name, icon, size, privacy) and whether I already asked.
class GroupHit {
  const GroupHit({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.memberCount,
    required this.isOpen,
    this.requested = false,
    this.description = '',
  });

  factory GroupHit.fromJson(Map<String, dynamic> j) {
    final s = j['squad'] is Map
        ? Map<String, dynamic>.from(j['squad'] as Map)
        : <String, dynamic>{};
    return GroupHit(
      id: '${s['id']}',
      name: '${s['name'] ?? ''}',
      iconKey: '${s['iconKey'] ?? 'lamp'}',
      memberCount: (s['memberCount'] as num?)?.toInt() ?? 0,
      isOpen: s['isOpen'] != false,
      requested: j['joinState'] == 'pending',
      description: '${s['description'] ?? ''}',
    );
  }

  final String id;
  final String name;
  final String iconKey;
  final int memberCount;
  final bool isOpen;
  final bool requested;
  final String description;

  GroupHit asRequested() => GroupHit(
    id: id,
    name: name,
    iconKey: iconKey,
    memberCount: memberCount,
    isOpen: isOpen,
    requested: true,
    description: description,
  );
}

/// Search (release 2.1): People by display name, Posts by words or exam, and Groups by name or topic, in three tabs. Results come as you
/// type (after 2 letters, with a short pause so every key press is not a request). Each tab keeps its own
/// loading, empty, error and offline state.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.initialTab = 0});

  /// 0 People, 1 Posts, 2 Groups.
  final int initialTab;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen>
    with SingleTickerProviderStateMixin {
  final _q = TextEditingController();
  late final _tabs = TabController(
    length: 3,
    vsync: this,
    initialIndex: widget.initialTab,
  );
  Timer? _debounce;
  SearchResults _results = const SearchResults();
  List<GroupHit> _groups = const [];
  final _joining = <String>{};
  String _searched = '';
  bool _busy = false;
  Object? _error;
  int _seq = 0;

  static const pause = Duration(milliseconds: 350);

  @override
  void dispose() {
    _debounce?.cancel();
    _tabs.dispose();
    _q.dispose();
    super.dispose();
  }

  void _changed(String v) {
    _debounce?.cancel();
    final term = v.trim();
    if (term.length < 2) {
      setState(() {
        _results = const SearchResults();
        _groups = const [];
        _searched = '';
        _error = null;
        _busy = false;
      });
      return;
    }
    _debounce = Timer(pause, () => _run(term));
  }

  Future<void> _run(String term) async {
    final mine = ++_seq;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final api = ref.read(hmApiProvider);
      final found = await Future.wait<Object>([
        api.search(term),
        // Groups failing must not hide people and posts.
        _findGroups(term),
      ]);
      final r = SearchResults.fromJson(found[0] as Map<String, dynamic>);
      final g = [
        for (final j in (found[1] as List<Map<String, dynamic>>))
          GroupHit.fromJson(j),
      ];
      if (!mounted || mine != _seq) return;
      setState(() {
        _results = r;
        _groups = g;
        _searched = term;
      });
    } on Object catch (e) {
      if (!mounted || mine != _seq) return;
      setState(() => _error = e);
    }
    if (mounted && mine == _seq) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final short = _q.text.trim().length < 2;
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          key: const Key('search-input'),
          controller: _q,
          autofocus: true,
          onChanged: _changed,
          textInputAction: TextInputAction.search,
          onSubmitted: (v) {
            _debounce?.cancel();
            if (v.trim().length >= 2) _run(v.trim());
          },
          decoration: const InputDecoration(
            hintText: 'Search learners, posts and groups',
            border: InputBorder.none,
          ),
        ),
        actions: [
          if (_q.text.isNotEmpty)
            IconButton(
              tooltip: 'Clear search',
              icon: const Icon(Icons.close_rounded),
              onPressed: () {
                _q.clear();
                _changed('');
              },
            ),
        ],
        bottom: TabBar(
          key: const Key('search-tabs'),
          controller: _tabs,
          tabs: [
            Tab(text: _count('People', _results.people.length, short)),
            Tab(text: _count('Posts', _results.posts.length, short)),
            Tab(text: _count('Groups', _groups.length, short)),
          ],
        ),
      ),
      body: Column(
        children: [
          if (_busy)
            const LinearProgressIndicator(semanticsLabel: 'Searching')
          else
            const SizedBox(height: 4),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [_people(short), _posts(short), _groupsTab(short)],
            ),
          ),
        ],
      ),
    );
  }

  String _count(String label, int n, bool short) =>
      short || _searched.isEmpty ? label : '$label ($n${n >= 20 ? '+' : ''})';

  /// Fills the box with a suggested topic and searches posts for it (release 2.3: no empty dead end).
  void _suggest(String term) {
    _q.text = term;
    _q.selection = TextSelection.collapsed(offset: term.length);
    _debounce?.cancel();
    _tabs.animateTo(1);
    _run(term);
  }

  Widget? _state(bool short, bool empty, String what) {
    if (short) {
      return SearchSuggestions(
        title: what == 'people' ? 'Find your mates' : 'Find posts',
        message: what == 'people'
            ? 'Type at least 2 letters of a display name, or look at posts on a topic from your exam.'
            : 'Type at least 2 letters, or start with a topic from your exam.',
        onPick: _suggest,
      );
    }
    if (_error != null && empty) {
      return HmErrorView(
        message: messageOf(_error!),
        onRetry: () => _run(_q.text.trim()),
      );
    }
    if (empty && !_busy && _searched.isNotEmpty) {
      return SearchSuggestions(
        title: what == 'people' ? 'No one found' : 'No posts found',
        message: what == 'people'
            ? 'Try another spelling, or look at posts on a topic from your exam.'
            : 'Try a shorter word, or one of these topics from your exam.',
        onPick: _suggest,
        exclude: _searched,
      );
    }
    return null;
  }

  Future<void> _toggle(PersonView p) async {
    final current = ref
        .read(followStatesProvider.notifier)
        .of(p.id, p.followState);
    final toast = HmToast.of(context);
    try {
      await ref.read(followStatesProvider.notifier).toggle(p.id, current);
    } on Object catch (e) {
      toast.show(messageOf(e), kind: HmToastKind.error);
    }
  }

  Widget _people(bool short) {
    final list = _results.people;
    final follows = ref.watch(followStatesProvider);
    final state = _state(short, list.isEmpty, 'people');
    if (state != null) return state;
    return ListView(
      key: const Key('search-people'),
      children: [
        for (final p in list)
          ListTile(
            leading: HmAvatar(
              avatarKey: p.avatarKey,
              name: p.name,
              size: 40,
              ring: false,
            ),
            title: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: FollowStateButton(
              key: Key('search-follow-${p.id}'),
              state: follows[p.id] ?? p.followState,
              name: p.name,
              busy: false,
              onPressed: () => _toggle(p),
            ),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => PublicProfileScreen(userId: p.id),
              ),
            ),
          ),
      ],
    );
  }

  Future<List<Map<String, dynamic>>> _findGroups(String term) async {
    try {
      return await ref.read(hmApiProvider).searchSquads(term);
    } on Object {
      return const <Map<String, dynamic>>[];
    }
  }

  Future<void> _joinGroup(GroupHit g) async {
    if (_joining.contains(g.id)) return;
    setState(() => _joining.add(g.id));
    final toast = HmToast.of(context);
    final api = ref.read(hmApiProvider);
    try {
      if (g.isOpen) {
        await api.joinSquad(squadId: g.id);
        ref.invalidate(chatInboxProvider);
        if (mounted) {
          setState(
            () => _groups = [
              for (final x in _groups)
                if (x.id != g.id) x,
            ],
          );
        }
        toast.success('You joined ${g.name}.');
      } else {
        await api.requestJoinSquad(g.id);
        if (mounted) {
          setState(
            () => _groups = [
              for (final x in _groups) x.id == g.id ? x.asRequested() : x,
            ],
          );
        }
        toast.success('Request sent. The group admins will see it.');
      }
    } on Object catch (e) {
      toast.show(messageOf(e), kind: HmToastKind.error);
    } finally {
      if (mounted) setState(() => _joining.remove(g.id));
    }
  }

  Widget _groupsTab(bool short) {
    final list = _groups;
    if (short) {
      return const SearchSuggestions(
        title: 'Find a group',
        message: 'Type at least 2 letters of a group name or topic.',
        onPick: _noop,
      );
    }
    if (_error != null && list.isEmpty) {
      return HmErrorView(
        message: messageOf(_error!),
        onRetry: () => _run(_q.text.trim()),
      );
    }
    if (list.isEmpty && !_busy && _searched.isNotEmpty) {
      return const SearchSuggestions(
        title: 'No groups found',
        message: 'Try a shorter word or another topic.',
        onPick: _noop,
      );
    }
    final text = Theme.of(context).textTheme;
    return ListView(
      key: const Key('search-groups'),
      children: [
        for (final g in list)
          ListTile(
            key: Key('search-group-${g.id}'),
            leading: SquadIconAvatar(iconKey: g.iconKey, size: 40),
            title: Text(g.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(
              '${g.memberCount} ${g.memberCount == 1 ? 'member' : 'members'} · ${g.isOpen ? 'Public' : 'Private'}',
              style: text.bodySmall?.copyWith(color: context.hm.textMuted),
            ),
            trailing: g.requested
                ? OutlinedButton(
                    key: Key('search-group-requested-${g.id}'),
                    onPressed: null,
                    child: Semantics(
                      label: 'Join request sent, waiting for approval',
                      excludeSemantics: true,
                      child: const Text('Requested'),
                    ),
                  )
                : FilledButton(
                    key: Key('search-group-join-${g.id}'),
                    onPressed: _joining.contains(g.id)
                        ? null
                        : () => _joinGroup(g),
                    child: Text(g.isOpen ? 'Join' : 'Request to join'),
                  ),
          ),
      ],
    );
  }

  static void _noop(String _) {}

  Widget _posts(bool short) {
    final list = _results.posts;
    final state = _state(short, list.isEmpty, 'posts');
    if (state != null) return state;
    return ListView(
      key: const Key('search-posts'),
      padding: const EdgeInsets.all(HmSpace.lg),
      children: [
        for (final p in list)
          Padding(
            padding: const EdgeInsets.only(bottom: HmSpace.md),
            child: PostCard(post: p),
          ),
        if (list.length >= 20)
          Padding(
            padding: const EdgeInsets.all(HmSpace.md),
            child: Text(
              'Showing the 20 newest matches. Add a word to narrow it down.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}

/// An empty search never ends in a blank page: topics from the learner's own exam, in syllabus order, one tap
/// to search posts about them. With no exam (or the map not loaded) it shows only the hint.
class SearchSuggestions extends ConsumerWidget {
  const SearchSuggestions({
    super.key,
    required this.title,
    required this.message,
    required this.onPick,
    this.exclude,
  });

  final String title;
  final String message;
  final ValueChanged<String> onPick;

  /// The term already searched, left out of the list.
  final String? exclude;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exam = ref.watch(mainExamCodeProvider).value;
    final map = exam == null ? null : ref.watch(studyMapProvider(exam)).value;
    final picks = map == null
        ? const <String>[]
        : suggestedTopics(map, exclude: exclude);
    final text = Theme.of(context).textTheme;
    return ListView(
      key: const Key('search-suggestions'),
      padding: const EdgeInsets.all(HmSpace.xl),
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: text.titleLarge,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: HmSpace.sm),
        Text(
          message,
          textAlign: TextAlign.center,
          style: text.bodyMedium?.copyWith(color: context.hm.textMuted),
        ),
        if (picks.isNotEmpty) ...[
          const SizedBox(height: HmSpace.xl),
          Text('Topics in your exam', style: text.titleSmall),
          const SizedBox(height: HmSpace.sm),
          Wrap(
            spacing: HmSpace.sm,
            runSpacing: HmSpace.sm,
            children: [
              for (final t in picks)
                ActionChip(
                  key: Key('search-suggest-$t'),
                  label: Text(t),
                  tooltip: 'Search posts about $t',
                  onPressed: () => onPick(t),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Up to 8 topic names: the first unlit topics in study order (what the learner is about to meet), then the
/// subject names. Real syllabus names only.
List<String> suggestedTopics(StudyMapView map, {String? exclude}) {
  final out = <String>[];
  final skip = exclude?.toLowerCase();
  void add(String name) {
    final n = name.trim();
    if (n.isEmpty || out.contains(n) || n.toLowerCase() == skip) return;
    out.add(n);
  }

  for (final s in map.subjects) {
    for (final t in s.topics.where((t) => !t.lamp.lit).take(2)) {
      add(t.name);
    }
    if (out.length >= 6) break;
  }
  for (final s in map.subjects) {
    add(s.name);
  }
  return out.take(8).toList();
}
