// Squads (BOLT-0133): find a squad near you or for your exam, join, chat, see who is studying, nudge, rank.
import 'dart:async';
import 'dart:math' as math;

import '../../tracks/application/tracks_provider.dart';
import '../../tracks/presentation/track_picker.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

import '../../common/ports.dart';
import 'chat/squad_chat_screen.dart';

/// Tamil Nadu's 38 districts (contract `District`).
const tnDistricts = [
  'Ariyalur',
  'Chengalpattu',
  'Chennai',
  'Coimbatore',
  'Cuddalore',
  'Dharmapuri',
  'Dindigul',
  'Erode', //
  'Kallakurichi',
  'Kancheepuram',
  'Kanyakumari',
  'Karur',
  'Krishnagiri',
  'Madurai',
  'Mayiladuthurai',
  'Nagapattinam',
  'Namakkal',
  'Nilgiris',
  'Perambalur',
  'Pudukkottai',
  'Ramanathapuram',
  'Ranipet',
  'Salem',
  'Sivaganga',
  'Tenkasi',
  'Thanjavur',
  'Theni',
  'Thoothukudi',
  'Tiruchirappalli',
  'Tirunelveli',
  'Tirupathur',
  'Tiruppur',
  'Tiruvallur',
  'Tiruvannamalai',
  'Tiruvarur',
  'Vellore',
  'Viluppuram',
  'Virudhunagar',
];

String _examName(Object? code) => examName(code);

String errorText(Object e) {
  if (e is HmApiException && e.details['reason'] is String) {
    return e.details['reason'] as String;
  }
  return messageOf(e);
}

final mySquadsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>(
  (ref) => ref.watch(hmApiProvider).mySquads(),
);

final myDistrictProvider = FutureProvider.autoDispose<String?>(
  (ref) => ref.watch(hmApiProvider).myDistrict(),
);

final myNudgesProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>(
  (ref) => ref.watch(hmApiProvider).myNudges(),
);

final discoverProvider = FutureProvider.autoDispose
    .family<List<Map<String, dynamic>>, String>(
      (ref, scope) => ref.watch(hmApiProvider).discoverSquads(scope: scope),
    );

final squadRankingProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(hmApiProvider).squadRanking(),
);

final squadDetailProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, String>(
      (ref, id) => ref.watch(hmApiProvider).squadDetail(id),
    );

/// Squads home: nudges for me, my squads, then squads to join (near me, my exam, all) and this week's ranking.
class SquadsHome extends ConsumerStatefulWidget {
  const SquadsHome({
    super.key,
    required this.onOpenSquad,
    this.onBackToToday,
    this.onOpenRankings,
  });
  final ValueChanged<String> onOpenSquad;
  final VoidCallback? onBackToToday;

  /// Opens the people rankings (hours and Points). Hidden when null.
  final VoidCallback? onOpenRankings;

  @override
  ConsumerState<SquadsHome> createState() => _SquadsHomeState();
}

class _SquadsHomeState extends ConsumerState<SquadsHome> {
  String _scope = 'nearby';

  void _refresh() {
    ref.invalidate(mySquadsProvider);
    ref.invalidate(myNudgesProvider);
    ref.invalidate(discoverProvider(_scope));
    ref.invalidate(squadRankingProvider);
  }

  Future<void> _join(String id) async {
    final messenger = HmToast.of(context);
    try {
      final s = await ref.read(hmApiProvider).joinSquad(squadId: id);
      _refresh();
      widget.onOpenSquad('${s['id']}');
    } on Object catch (e) {
      messenger.show(errorText(e), kind: HmToastKind.error);
    }
  }

  Future<void> _joinByCode() async {
    final code = await showDialog<String>(
      context: context,
      builder: (_) => const _CodeDialog(),
    );
    if (code == null || !mounted) return;
    final messenger = HmToast.of(context);
    try {
      final s = await ref.read(hmApiProvider).joinSquad(inviteCode: code);
      _refresh();
      widget.onOpenSquad('${s['id']}');
    } on Object catch (e) {
      messenger.show(errorText(e), kind: HmToastKind.error);
    }
  }

  Future<void> _create() async {
    final created = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const CreateSquadScreen()),
    );
    if (created == null) return;
    _refresh();
    widget.onOpenSquad(created);
  }

  Future<void> _pickDistrict() async {
    final d = await showHmSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const DistrictPicker(),
    );
    if (d == null) return;
    await ref.read(hmApiProvider).setMyDistrict(d);
    ref.invalidate(myDistrictProvider);
    ref.invalidate(discoverProvider(_scope));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final mine = ref.watch(mySquadsProvider);
    final nudges = ref.watch(myNudgesProvider);
    final district = ref.watch(myDistrictProvider);
    final found = ref.watch(discoverProvider(_scope));
    final ranking = ref.watch(squadRankingProvider);
    final mineList = mine.value ?? const [];
    return HmScreen(
      title: 'Squads',
      actions: [
        IconButton(
          key: const Key('squads-join-code'),
          tooltip: 'Join with a code',
          icon: const Icon(Icons.vpn_key_outlined),
          onPressed: _joinByCode,
        ),
      ],
      floatingActionButton: mineList.length < 3
          ? FloatingActionButton.extended(
              key: const Key('squads-create'),
              onPressed: _create,
              icon: const Icon(Icons.group_add_rounded),
              label: const Text('Start a squad'),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: () async => _refresh(),
        child: ListView(
          // Centred column on tablet and web; full width on a phone.
          padding: EdgeInsets.fromLTRB(
            math.max(HmSpace.lg, (MediaQuery.sizeOf(context).width - 720) / 2),
            HmSpace.md,
            math.max(HmSpace.lg, (MediaQuery.sizeOf(context).width - 720) / 2),
            96,
          ),
          children: [
            for (final n in nudges.value ?? const <Map<String, dynamic>>[])
              Padding(
                padding: const EdgeInsets.only(bottom: HmSpace.sm),
                child: HmCard(
                  key: Key('nudge-${n['id']}'),
                  highlighted: true,
                  child: Row(
                    children: [
                      const Icon(Icons.alarm_rounded),
                      const SizedBox(width: HmSpace.md),
                      Expanded(
                        child: Text(
                          '${n['from']} from ${n['squadName']} says: time to study!',
                          style: text.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if ((nudges.value ?? const []).isNotEmpty)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () async {
                    await ref.read(hmApiProvider).seenNudges();
                    ref.invalidate(myNudgesProvider);
                  },
                  child: const Text('Got it'),
                ),
              ),
            HmEnter(
              child: HmBentoHero(
                key: const Key('squads-hero'),
                eyebrow: 'Squads',
                title: mineList.isEmpty
                    ? 'Study better together'
                    : 'Your squads, ${mineList.length} of 3',
                message:
                    'See who is studying now, cheer each other on, and climb the weekly board.',
                pic: HmPic.meySquad,
                picSize: 112,
                actionLabel: mineList.length < 3 ? 'Start a squad' : null,
                actionIcon: Icons.group_add_rounded,
                onAction: mineList.length < 3 ? _create : null,
              ),
            ),
            const SizedBox(height: HmSpace.lg),
            HmSectionTitle(
              'My squads',
              trailing: Text(
                '${mineList.length}/3',
                style: text.labelLarge?.copyWith(color: p.textMuted),
              ),
            ),
            mine.when(
              loading: () => const HmSkeletonList(label: 'Loading your squads'),
              error: (e, _) => HmErrorView(
                message: messageOf(e),
                onRetry: () => ref.invalidate(mySquadsProvider),
              ),
              data: (list) => list.isEmpty
                  ? const HmEmptyView(
                      key: Key('squads-mine-empty'),
                      title: 'No squad yet',
                      message: 'Join one below or start your own.',
                    )
                  : Column(
                      children: [
                        for (final s in list)
                          _SquadCard(
                            s: s,
                            action: 'Open',
                            onTap: () => widget.onOpenSquad('${s['id']}'),
                          ),
                      ],
                    ),
            ),
            const SizedBox(height: HmSpace.lg),
            const HmSectionTitle('Find a squad'),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'nearby', label: Text('Near me')),
                ButtonSegment(value: 'exam', label: Text('My exam')),
                ButtonSegment(value: 'all', label: Text('All')),
              ],
              selected: {_scope},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _scope = s.first),
            ),
            const SizedBox(height: HmSpace.sm),
            if (_scope == 'nearby')
              Padding(
                padding: const EdgeInsets.only(bottom: HmSpace.sm),
                child: Row(
                  children: [
                    const Icon(Icons.place_outlined, size: 18),
                    const SizedBox(width: HmSpace.xs),
                    Expanded(
                      child: Text(
                        district.value == null
                            ? 'Pick your district to see squads near you.'
                            : 'Near you: ${district.value}',
                        style: text.bodyMedium,
                      ),
                    ),
                    TextButton(
                      key: const Key('squads-district'),
                      onPressed: _pickDistrict,
                      child: Text(district.value == null ? 'Pick' : 'Change'),
                    ),
                  ],
                ),
              ),
            found.when(
              loading: () => const HmSkeletonList(label: 'Finding squads'),
              error: (e, _) => HmErrorView(
                message: messageOf(e),
                onRetry: () => ref.invalidate(discoverProvider(_scope)),
              ),
              data: (list) => list.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: HmSpace.md),
                      child: Text(
                        _scope == 'nearby'
                            ? 'No open squads near you yet. Start the first one!'
                            : 'No open squads here yet. Start the first one!',
                        style: text.bodyLarge?.copyWith(color: p.textMuted),
                      ),
                    )
                  : Column(
                      children: [
                        for (final s in list)
                          _SquadCard(
                            s: s,
                            action: mineList.length >= 3 ? null : 'Join',
                            onTap: mineList.length >= 3
                                ? null
                                : () => _join('${s['id']}'),
                          ),
                      ],
                    ),
            ),
            const SizedBox(height: HmSpace.lg),
            const HmSectionTitle('This week: squad ranking'),
            ranking.when(
              loading: () => const HmSkeletonList(label: 'Loading ranking'),
              error: (e, _) => HmErrorView(
                message: messageOf(e),
                onRetry: () => ref.invalidate(squadRankingProvider),
              ),
              data: (r) {
                final items = [
                  for (final i in (r['items'] as List? ?? const []))
                    if (i is Map) i,
                ];
                if (items.isEmpty) {
                  return Text(
                    (r['examCode'] as String? ?? '').isEmpty
                        ? 'Choose your main exam to see the ranking.'
                        : 'No study hours logged by ${_examName(r['examCode'])} squads this week yet. Start a focus session to put your squad on the board.',
                    style: text.bodyLarge?.copyWith(color: p.textMuted),
                  );
                }
                return HmCard(
                  child: Column(
                    children: [
                      for (var i = 0; i < items.length; i++)
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            radius: 14,
                            backgroundColor: i < 3 ? p.primary : p.surface,
                            child: Text(
                              '${i + 1}',
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                color: i < 3 ? p.onPrimary : null,
                              ),
                            ),
                          ),
                          title: Text(
                            '${items[i]['name']}${items[i]['mine'] == true ? ' (yours)' : ''}',
                            style: TextStyle(
                              fontWeight: items[i]['mine'] == true
                                  ? FontWeight.w900
                                  : FontWeight.w600,
                            ),
                          ),
                          subtitle: items[i]['district'] == null
                              ? null
                              : Text('${items[i]['district']}'),
                          trailing: Text(
                            _hours(items[i]['weekFocusMinutes']),
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      Text(
                        'Counts only hours members chose to share.',
                        style: text.bodySmall?.copyWith(color: p.textMuted),
                      ),
                      if (widget.onOpenRankings != null)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            key: const Key('squads-open-rankings'),
                            onPressed: widget.onOpenRankings,
                            icon: const Icon(Icons.leaderboard_outlined),
                            label: const Text('See people rankings'),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

String _hours(Object? minutes) {
  final m = minutes is int ? minutes : 0;
  return m < 60 ? '${m}m' : '${m ~/ 60}h ${m % 60}m';
}

class _SquadCard extends StatelessWidget {
  const _SquadCard({required this.s, this.action, this.onTap});
  final Map<String, dynamic> s;
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: HmSpace.sm),
      child: HmCard(
        key: Key('squad-${s['id']}'),
        onTap: onTap,
        semanticLabel: '${s['name']}, ${s['memberCount']} members',
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: p.primary.withValues(alpha: 0.15),
              child: Text(
                '${s['name']}'.isEmpty ? '?' : '${s['name']}'[0].toUpperCase(),
                style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
              ),
            ),
            const SizedBox(width: HmSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${s['name']}',
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    [
                      _examName(s['examCode']),
                      if (s['district'] != null) '${s['district']}',
                      '${s['memberCount']}/${s['capacity']} members',
                      if (s['language'] == 'ta') 'Tamil',
                    ].join(' · '),
                    style: text.bodySmall?.copyWith(color: p.textMuted),
                  ),
                  if (s['nearby'] == true)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: HmTag(
                        label: 'Near you',
                        dense: true,
                        color: p.primary,
                        textColor: p.onPrimary,
                      ),
                    ),
                ],
              ),
            ),
            if (action != null)
              Container(
                constraints: const BoxConstraints(minHeight: 40),
                padding: const EdgeInsets.symmetric(horizontal: HmSpace.md),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: p.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(HmRadius.pill),
                ),
                child: Text(
                  action!,
                  style: text.labelLarge?.copyWith(
                    color: p.primaryText,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CodeDialog extends StatefulWidget {
  const _CodeDialog();
  @override
  State<_CodeDialog> createState() => _CodeDialogState();
}

class _CodeDialogState extends State<_CodeDialog> {
  final _c = TextEditingController();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HmDialog(
    title: const Text('Join with a code'),
    content: TextField(
      key: const Key('squad-code'),
      controller: _c,
      textCapitalization: TextCapitalization.characters,
      decoration: const InputDecoration(hintText: '8-letter invite code'),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        key: const Key('squad-code-join'),
        onPressed: () {
          final v = _c.text.trim().toUpperCase();
          if (v.length >= 6) Navigator.pop(context, v);
        },
        child: const Text('Join'),
      ),
    ],
  );
}

/// Bottom sheet listing the 38 districts with a search box.
class DistrictPicker extends StatefulWidget {
  const DistrictPicker({super.key});
  @override
  State<DistrictPicker> createState() => _DistrictPickerState();
}

class _DistrictPickerState extends State<DistrictPicker> {
  String _q = '';
  @override
  Widget build(BuildContext context) {
    final list = [
      for (final d in tnDistricts)
        if (d.toLowerCase().contains(_q.toLowerCase())) d,
    ];
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.75,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(HmSpace.md),
            child: TextField(
              key: const Key('district-search'),
              autofocus: true,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search_rounded),
                hintText: 'Your district',
              ),
              onChanged: (v) => setState(() => _q = v),
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                ListTile(
                  key: const Key('district-skip'),
                  title: const Text('Not in Tamil Nadu / Skip'),
                  onTap: () => Navigator.pop(context),
                ),
                if (list.isEmpty)
                  const ListTile(
                    key: Key('district-empty'),
                    title: Text('No district matches. Try another spelling.'),
                  ),
                for (final d in list)
                  ListTile(
                    key: Key('district-$d'),
                    title: Text(d),
                    onTap: () => Navigator.pop(context, d),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Start a squad: name, exam, district, language, open or invite only.
class CreateSquadScreen extends ConsumerStatefulWidget {
  const CreateSquadScreen({super.key});
  @override
  ConsumerState<CreateSquadScreen> createState() => _CreateSquadScreenState();
}

class _CreateSquadScreenState extends ConsumerState<CreateSquadScreen> {
  final _name = TextEditingController();
  final _about = TextEditingController();
  String _exam = '';
  String? _district;
  String _language = 'en';
  bool _open = true;
  bool _busy = false;
  String? _error;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _prefill();
  }

  Future<void> _prefill() async {
    final api = ref.read(hmApiProvider);
    try {
      final exams = await api.getMyExams();
      final d = await api.myDistrict();
      if (!mounted) return;
      setState(() {
        if (exams.mainCode != null) _exam = exams.mainCode!;
        _district = d;
        _loaded = true;
      });
    } on Object {
      if (mounted) setState(() => _loaded = true);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _about.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.length < 3 || name.length > 40) {
      setState(() => _error = 'Give the squad a name of 3 to 40 letters.');
      return;
    }
    if (_exam.isEmpty) {
      setState(() => _error = 'Pick the exam this squad studies for.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final s = await ref
          .read(hmApiProvider)
          .createSquad(
            name: name,
            description: _about.text.trim(),
            examCode: _exam,
            district: _district,
            language: _language,
            isOpen: _open,
          );
      if (mounted) Navigator.pop(context, '${s['id']}');
    } on Object catch (e) {
      setState(() {
        _busy = false;
        _error = errorText(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    return HmScreen(
      title: 'Start a squad',
      body: !_loaded
          ? const HmLoadingView()
          : ListView(
              padding: const EdgeInsets.all(HmSpace.lg),
              children: [
                TextField(
                  key: const Key('squad-name'),
                  controller: _name,
                  maxLength: 40,
                  decoration: const InputDecoration(labelText: 'Squad name'),
                ),
                TextField(
                  controller: _about,
                  maxLength: 300,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'What is it about? (optional)',
                    hintText: 'Daily mocks at 6 am',
                  ),
                ),
                // Plan v2: any exam in the catalogue, found by search.
                ExamField(
                  value: _exam,
                  onChanged: (v) => setState(() => _exam = v),
                ),
                const SizedBox(height: HmSpace.md),
                DropdownButtonFormField<String?>(
                  initialValue: _district,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'District'),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Not in Tamil Nadu / Skip'),
                    ),
                    for (final d in tnDistricts)
                      DropdownMenuItem<String?>(value: d, child: Text(d)),
                  ],
                  onChanged: (v) => setState(() => _district = v),
                ),
                const SizedBox(height: HmSpace.md),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'en', label: Text('English')),
                    ButtonSegment(value: 'ta', label: Text('தமிழ்')),
                  ],
                  selected: {_language},
                  showSelectedIcon: false,
                  onSelectionChanged: (s) =>
                      setState(() => _language = s.first),
                ),
                SwitchListTile(
                  key: const Key('squad-open'),
                  contentPadding: EdgeInsets.zero,
                  value: _open,
                  title: const Text('Anyone can join'),
                  subtitle: Text(
                    _open
                        ? 'It shows up in Find a squad.'
                        : 'Only people with the invite code can join.',
                  ),
                  onChanged: (v) => setState(() => _open = v),
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: HmSpace.sm),
                    child: Text(_error!, style: TextStyle(color: p.error)),
                  ),
                HmPrimaryButton(
                  key: const Key('squad-create-save'),
                  label: 'Start squad',
                  busy: _busy,
                  onPressed: _busy ? null : _save,
                ),
              ],
            ),
    );
  }
}

/// One squad: the chat (WhatsApp style). Members, About and the admin tools live in the squad info screen, opened
/// by tapping the title.
class SquadRoomScreen extends StatelessWidget {
  const SquadRoomScreen({
    super.key,
    required this.id,
    required this.onLeft,
    this.onOpenRankings,
  });
  final String id;
  final VoidCallback onLeft;

  /// Opens this squad's study-hours board. Hidden when null.
  final ValueChanged<String>? onOpenRankings;

  @override
  Widget build(BuildContext context) =>
      SquadChatScreen(id: id, onLeft: onLeft, onOpenRankings: onOpenRankings);
}
