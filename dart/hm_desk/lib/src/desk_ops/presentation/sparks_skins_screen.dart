// Desk: "Sparks and skins". The cosmetics catalogue (avatars, frames, lamp skins, themes, Map skins) with its unlock
// rules and prices, and read-only Sparks reports for Finance and Support. Ops and Admin edit the catalogue; Finance, Support
// and Admin read Sparks. The server checks the role again on every call, and every change or ledger lookup is audited.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../home/presentation/desk_ui.dart';

const _kinds = {
  'avatar': 'Avatar',
  'frame': 'Frame',
  'skin': 'Lamp skin',
  'theme': 'Theme',
  'map_skin': 'Map skin',
};
const _rarities = {
  'common': 'Common',
  'rare': 'Rare',
  'epic': 'Epic',
  'legendary': 'Legendary',
};
const _rules = {
  'free': 'Free',
  'points': 'Points',
  'xp_level': 'XP level',
  'trophy': 'Trophy',
  'season_pass': 'Season Pass',
  'sparks': 'Sparks (bought)',
};
const _trophies = {
  'first_lamp': 'First lamp lit',
  'first_gold': 'First Gold',
  'subject_lit': 'A whole subject lit',
  'first_mock': 'First mock finished',
  'five_study_days': 'Five study days',
  'expo_challenge': 'Expo Challenge finished',
  'first_referral': 'First friend invited',
};

/// The role sets, kept in step with the server (cosmetics.controller.ts).
const sparksSkinsEditRoles = {'OPS', 'ADMIN'};
const sparksReadRoles = {'FINANCE', 'SUPPORT_AGENT', 'ADMIN'};

/// Query for one page of the catalogue.
typedef CosmeticQuery = ({
  String? kind,
  String? rule,
  bool? active,
  String q,
  int page,
});

/// The Desk calls for this screen. Overridden in tests.
typedef SparksSkinsApi = ({
  Future<Map<String, dynamic>> Function(CosmeticQuery q) list,
  Future<Map<String, dynamic>> Function(Map<String, Object?> item) save,
  Future<Map<String, dynamic>> Function() overview,
  Future<Map<String, dynamic>> Function({String? userId, String? email}) ledger,
  Future<Map<String, dynamic>> Function() products,
  Future<String> Function(String key, List<int> bytes, String filename) upload,
});

const sparksSkinsPageSize = 25;

final sparksSkinsApiProvider = Provider<SparksSkinsApi>((ref) {
  final api = ref.watch(hmApiProvider);
  return (
    list: (q) => api.deskCosmetics(
      kind: q.kind,
      rule: q.rule,
      active: q.active,
      q: q.q,
      page: q.page,
      pageSize: sparksSkinsPageSize,
    ),
    save: api.saveCosmetic,
    overview: api.deskSparksOverview,
    ledger: api.deskSparksLedger,
    products: api.deskProducts,
    upload: (key, bytes, filename) async => api.uploadCosmeticArtwork(
      await api.cosmeticArtworkTicket(key),
      bytes,
      filename,
    ),
  );
});

final _queryProvider =
    NotifierProvider.autoDispose<_QueryNotifier, CosmeticQuery>(
      _QueryNotifier.new,
    );

class _QueryNotifier extends Notifier<CosmeticQuery> {
  @override
  CosmeticQuery build() =>
      (kind: null, rule: null, active: null, q: '', page: 1);

  void set(CosmeticQuery q) => state = q;
}

final _catalogueProvider = FutureProvider.autoDispose<Map<String, dynamic>>((
  ref,
) {
  final q = ref.watch(_queryProvider);
  return ref.watch(sparksSkinsApiProvider).list(q);
});

String _err(Object e) => e is HmApiException
    ? e.message
    : 'That did not work. Check your connection and try again.';

Color? _hex(String s) {
  final t = s.trim().replaceFirst('#', '');
  final n = int.tryParse(t, radix: 16);
  return t.length == 6 && n != null ? Color(0xFF000000 | n) : null;
}

/// "Sparks and skins". Tabs: Catalogue (Ops, Admin) and Sparks (Finance, Support, Admin).
class SparksSkinsScreen extends ConsumerWidget {
  const SparksSkinsScreen({super.key, this.roles = const []});

  final List<String> roles;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canEdit = roles.any(sparksSkinsEditRoles.contains);
    final canRead = roles.any(sparksReadRoles.contains);
    final tabs = [
      if (canEdit) ('Catalogue', _CatalogueTab(canEdit: canEdit)),
      if (canRead)
        (
          'Sparks',
          _SparksTab(
            canSeePacks: roles.contains('FINANCE') || roles.contains('ADMIN'),
          ),
        ),
    ];
    if (tabs.isEmpty) {
      return const DeskState(
        message:
            'Your role cannot open this page. Ask an Admin if you need it.',
      );
    }
    return DefaultTabController(
      length: tabs.length,
      child: Column(
        children: [
          if (tabs.length > 1)
            Material(
              color: DeskColors.bg,
              child: TabBar(
                key: const Key('sparks-skins-tabs'),
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                labelColor: DeskColors.amber,
                unselectedLabelColor: DeskColors.muted,
                indicatorColor: DeskColors.amber,
                tabs: [for (final t in tabs) Tab(text: t.$1)],
              ),
            ),
          Expanded(
            child: TabBarView(
              physics: const NeverScrollableScrollPhysics(),
              children: [for (final t in tabs) t.$2],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------------------------------- Catalogue

class _CatalogueTab extends ConsumerStatefulWidget {
  const _CatalogueTab({required this.canEdit});
  final bool canEdit;

  @override
  ConsumerState<_CatalogueTab> createState() => _CatalogueTabState();
}

class _CatalogueTabState extends ConsumerState<_CatalogueTab> {
  final _search = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _update(CosmeticQuery Function(CosmeticQuery q) f) =>
      ref.read(_queryProvider.notifier).set(f(ref.read(_queryProvider)));

  Future<void> _run(Future<void> Function() call, String done) async {
    final messenger = HmToast.of(context);
    try {
      await call();
      ref.invalidate(_catalogueProvider);
      messenger.success(done);
    } on Object catch (e) {
      messenger.show(_err(e), kind: HmToastKind.error);
    }
  }

  Future<void> _edit([Map<String, dynamic>? item]) async {
    final out = await showDialog<Map<String, Object?>>(
      context: context,
      builder: (_) => _ItemDialog(item: item),
    );
    if (out == null || !mounted) return;
    await _run(
      () async => ref.read(sparksSkinsApiProvider).save(out),
      item == null ? 'Added ${out['name']}' : 'Saved ${out['name']}',
    );
  }

  Future<void> _toggle(Map<String, dynamic> item, bool active) => _run(
    () async => ref.read(sparksSkinsApiProvider).save({
      ..._toBody(item),
      'active': active,
    }),
    active ? 'Showing ${item['name']}' : 'Hidden ${item['name']}',
  );

  @override
  Widget build(BuildContext context) {
    final q = ref.watch(_queryProvider);
    final page = ref.watch(_catalogueProvider);
    final data = page.value;
    final items = [
      for (final i in (data?['items'] as List? ?? const []))
        if (i is Map) i.cast<String, dynamic>(),
    ];
    final total = (data?['total'] as num?)?.toInt() ?? 0;
    final pages = (total / sparksSkinsPageSize).ceil().clamp(1, 1 << 30);
    return DeskPage(
      title: 'Sparks and skins',
      subtitle:
          'Avatars, frames, lamp skins, themes and Study Map skins. Only items set to "Sparks (bought)" are sold for money. '
          'Every other rule is earned, and no game ever pays out a Sparks item.',
      pic: HmPic.meyThumbs,
      onRefresh: () async => ref.invalidate(_catalogueProvider),
      actions: [
        if (widget.canEdit)
          DeskButton(
            key: const Key('cosmetic-add'),
            label: 'Add item',
            icon: Icons.add_rounded,
            onPressed: () => _edit(),
          ),
      ],
      stats: [
        DeskStat(
          label: 'Matching items',
          value: data == null ? '-' : '$total',
          icon: Icons.palette_outlined,
        ),
      ],
      children: [
        DeskCard(
          title: 'Catalogue',
          subtitle: 'Changes reach learners the next time they open the Store.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 260,
                    child: TextField(
                      key: const Key('cosmetic-search'),
                      controller: _search,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search_rounded),
                        labelText: 'Search by name or key',
                      ),
                      onChanged: (v) {
                        _debounce?.cancel();
                        _debounce = Timer(
                          const Duration(milliseconds: 350),
                          () => _update(
                            (q) => (
                              kind: q.kind,
                              rule: q.rule,
                              active: q.active,
                              q: v,
                              page: 1,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  _Filter<String>(
                    fieldKey: const Key('cosmetic-filter-kind'),
                    label: 'Kind',
                    value: q.kind,
                    options: _kinds,
                    onChanged: (v) => _update(
                      (q) => (
                        kind: v,
                        rule: q.rule,
                        active: q.active,
                        q: q.q,
                        page: 1,
                      ),
                    ),
                  ),
                  _Filter<String>(
                    fieldKey: const Key('cosmetic-filter-rule'),
                    label: 'Unlock rule',
                    value: q.rule,
                    options: _rules,
                    onChanged: (v) => _update(
                      (q) => (
                        kind: q.kind,
                        rule: v,
                        active: q.active,
                        q: q.q,
                        page: 1,
                      ),
                    ),
                  ),
                  _Filter<String>(
                    fieldKey: const Key('cosmetic-filter-active'),
                    label: 'Status',
                    value: q.active == null
                        ? null
                        : (q.active! ? 'shown' : 'hidden'),
                    options: const {'shown': 'Shown', 'hidden': 'Hidden'},
                    onChanged: (v) => _update(
                      (q) => (
                        kind: q.kind,
                        rule: q.rule,
                        active: v == null ? null : v == 'shown',
                        q: q.q,
                        page: 1,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              page.when(
                loading: () => const DeskLoading(),
                error: (e, _) => DeskState.error(
                  message: _err(e),
                  onAction: () => ref.invalidate(_catalogueProvider),
                ),
                data: (_) => items.isEmpty
                    ? const DeskState(
                        message:
                            'Nothing matches these filters. Clear a filter or add an item.',
                      )
                    : Column(
                        children: [
                          for (final i in items)
                            _ItemRow(
                              item: i,
                              canEdit: widget.canEdit,
                              onEdit: () => _edit(i),
                              onToggle: (v) => _toggle(i, v),
                            ),
                        ],
                      ),
              ),
              if (total > 0) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Page ${q.page} of $pages · $total items',
                        key: const Key('cosmetic-page-label'),
                        style: const TextStyle(color: DeskColors.muted),
                      ),
                    ),
                    IconButton(
                      key: const Key('cosmetic-prev'),
                      tooltip: 'Previous page',
                      onPressed: q.page > 1
                          ? () => _update(
                              (q) => (
                                kind: q.kind,
                                rule: q.rule,
                                active: q.active,
                                q: q.q,
                                page: q.page - 1,
                              ),
                            )
                          : null,
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    IconButton(
                      key: const Key('cosmetic-next'),
                      tooltip: 'Next page',
                      onPressed: q.page < pages
                          ? () => _update(
                              (q) => (
                                kind: q.kind,
                                rule: q.rule,
                                active: q.active,
                                q: q.q,
                                page: q.page + 1,
                              ),
                            )
                          : null,
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// The body the server expects, rebuilt from a catalogue row.
Map<String, Object?> _toBody(Map<String, dynamic> i) => {
  'key': i['key'],
  'kind': i['kind'],
  'name': i['name'],
  'description': i['description'] ?? '',
  'rarity': i['rarity'],
  'unlockRule': i['unlockRule'],
  'pricePoints': i['pricePoints'],
  'priceSparks': i['priceSparks'],
  'minLevel': i['minLevel'],
  'trophyCode': i['trophyCode'],
  'seasonTag': i['seasonTag'],
  'collection': i['collection'],
  'artworkUrl': i['artworkUrl'],
  'palette': [for (final c in (i['palette'] as List? ?? const [])) '$c'],
  'sortOrder': i['sortOrder'] ?? 0,
};

String _ruleText(Map<String, dynamic> i) => switch (i['unlockRule']) {
  'free' => 'Free',
  'points' => '${i['pricePoints']} Points',
  'sparks' => '${i['priceSparks']} Sparks',
  'xp_level' => 'Level ${i['minLevel']}',
  'trophy' => 'Trophy: ${_trophies[i['trophyCode']] ?? i['trophyCode']}',
  'season_pass' => 'Season Pass ${i['seasonTag'] ?? ''}'.trim(),
  _ => '${i['unlockRule']}',
};

class _Filter<T> extends StatelessWidget {
  const _Filter({
    required this.fieldKey,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final Key fieldKey;
  final String label;
  final T? value;
  final Map<T, String> options;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 190,
    child: DropdownButtonFormField<T?>(
      key: fieldKey,
      isExpanded: true,
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: [
        const DropdownMenuItem(value: null, child: Text('All')),
        for (final e in options.entries)
          DropdownMenuItem<T?>(value: e.key, child: Text(e.value)),
      ],
      onChanged: onChanged,
    ),
  );
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.item});
  final Map<String, dynamic> item;

  @override
  Widget build(BuildContext context) {
    final cols = [
      for (final c in (item['palette'] as List? ?? const [])) ?_hex('$c'),
    ];
    final art = item['artworkUrl'] as String?;
    final key = '${item['key']}';
    final bundled = HmAvatars.byKey(key);
    Widget child;
    if (item['kind'] == 'avatar') {
      child = HmAvatar(
        avatarKey: key,
        name: '${item['name']}',
        size: 44,
        ring: false,
      );
    } else if (art != null) {
      child = ClipRRect(
        borderRadius: BorderRadius.circular(HmRadius.sm),
        child: Image.network(
          art,
          width: 44,
          height: 44,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined),
        ),
      );
    } else {
      child = Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(HmRadius.sm),
          gradient: LinearGradient(
            colors: cols.length >= 2
                ? cols
                : [DeskColors.raised, DeskColors.border],
          ),
        ),
      );
    }
    return Semantics(
      label: bundled != null ? 'Picture of ${item['name']}' : 'Preview',
      child: child,
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({
    required this.item,
    required this.canEdit,
    required this.onEdit,
    required this.onToggle,
  });

  final Map<String, dynamic> item;
  final bool canEdit;
  final VoidCallback onEdit;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final active = item['active'] == true;
    final owners = (item['owners'] as num?)?.toInt() ?? 0;
    return Row(
      children: [
        Expanded(
          child: DeskRow(
            key: Key('cosmetic-${item['key']}'),
            leading: _Swatch(item: item),
            title: '${item['name']}',
            subtitle:
                '${_kinds[item['kind']] ?? item['kind']} · ${_rarities[item['rarity']] ?? item['rarity']} · ${_ruleText(item)}'
                '${owners > 0 ? ' · $owners bought' : ''}',
            chip: active
                ? null
                : const DeskChip('Hidden', color: DeskColors.muted),
            onTap: canEdit ? onEdit : null,
          ),
        ),
        if (canEdit)
          Semantics(
            label: active ? 'Hide ${item['name']}' : 'Show ${item['name']}',
            child: Switch(
              key: Key('cosmetic-active-${item['key']}'),
              value: active,
              onChanged: onToggle,
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------------------------------- Edit dialog

class _ItemDialog extends ConsumerStatefulWidget {
  const _ItemDialog({this.item});
  final Map<String, dynamic>? item;

  @override
  ConsumerState<_ItemDialog> createState() => _ItemDialogState();
}

class _ItemDialogState extends ConsumerState<_ItemDialog> {
  late final Map<String, dynamic> _i = widget.item ?? const {};
  late final _key = TextEditingController(text: '${_i['key'] ?? ''}');
  late final _name = TextEditingController(text: '${_i['name'] ?? ''}');
  late final _desc = TextEditingController(text: '${_i['description'] ?? ''}');
  late final _pricePoints = TextEditingController(
    text: _i['pricePoints'] == null ? '' : '${_i['pricePoints']}',
  );
  late final _priceSparks = TextEditingController(
    text: _i['priceSparks'] == null ? '' : '${_i['priceSparks']}',
  );
  late final _level = TextEditingController(
    text: _i['minLevel'] == null ? '' : '${_i['minLevel']}',
  );
  late final _season = TextEditingController(text: '${_i['seasonTag'] ?? ''}');
  late final _palette = TextEditingController(
    text: [
      for (final c in (_i['palette'] as List? ?? const [])) '$c',
    ].join(', '),
  );
  late final _art = TextEditingController(text: '${_i['artworkUrl'] ?? ''}');
  late final _order = TextEditingController(text: '${_i['sortOrder'] ?? 0}');
  late String _kind = '${_i['kind'] ?? 'frame'}';
  late String _rarity = '${_i['rarity'] ?? 'common'}';
  late String _rule = '${_i['unlockRule'] ?? 'free'}';
  late String _trophy = '${_i['trophyCode'] ?? 'first_lamp'}';
  late String _collection = '${_i['collection'] ?? 'female'}';
  late bool _active = _i['active'] as bool? ?? true;
  final _errors = <String, String>{};
  bool _uploading = false;
  String? _uploadError;

  bool get _editing => widget.item != null;

  @override
  void dispose() {
    for (final c in [
      _key,
      _name,
      _desc,
      _pricePoints,
      _priceSparks,
      _level,
      _season,
      _palette,
      _art,
      _order,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  int? _int(TextEditingController c) => int.tryParse(c.text.trim());

  Future<void> _upload() async {
    final key = _key.text.trim();
    if (!RegExp(r'^[a-z][a-z0-9_]{2,47}$').hasMatch(key)) {
      setState(
        () => _uploadError =
            'Fill in a valid key first. The image is saved under it.',
      );
      return;
    }
    setState(() {
      _uploading = true;
      _uploadError = null;
    });
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 768,
        maxHeight: 768,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (bytes.length > 1500000) {
        throw const HmApiException(
          'ARTWORK_TOO_LARGE',
          'That image is over 1.5 MB. Pick a smaller one.',
        );
      }
      final url = await ref
          .read(sparksSkinsApiProvider)
          .upload(key, bytes, file.name);
      if (mounted) setState(() => _art.text = url);
    } on Object catch (e) {
      if (mounted) setState(() => _uploadError = _err(e));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  void _submit() {
    final errors = <String, String>{};
    final key = _key.text.trim();
    if (!RegExp(r'^[a-z][a-z0-9_]{2,47}$').hasMatch(key)) {
      errors['key'] =
          'Lower-case letters, digits and underscores, starting with a letter';
    }
    if (_name.text.trim().length < 2) {
      errors['name'] = 'Give it a name learners see';
    }
    final points = _int(_pricePoints);
    final sparks = _int(_priceSparks);
    final level = _int(_level);
    if (_rule == 'points' && (points == null || points < 1)) {
      errors['points'] = 'Set a Points price of 1 or more';
    }
    if (_rule == 'sparks' && (sparks == null || sparks < 1)) {
      errors['sparks'] = 'Set a Sparks price of 1 or more';
    }
    if (_rule == 'xp_level' && (level == null || level < 2)) {
      errors['level'] = 'Level 2 or higher';
    }
    if (_rule == 'season_pass' &&
        !RegExp(r'^[a-z0-9-]{2,30}$').hasMatch(_season.text.trim())) {
      errors['season'] = 'A tag like season-1';
    }
    final cols = _palette.text
        .split(RegExp(r'[,\s]+'))
        .where((s) => s.isNotEmpty)
        .toList();
    if (cols.any((c) => _hex(c) == null) || cols.length > 4) {
      errors['palette'] =
          'Up to four colours like #F59E0B, separated by commas';
    } else if (_kind != 'avatar' &&
        _art.text.trim().isEmpty &&
        cols.length < 2) {
      errors['palette'] = 'Give two to four colours, or artwork';
    }
    final art = _art.text.trim();
    if (art.isNotEmpty && !art.startsWith('https://')) {
      errors['art'] = 'Use an https link, or upload an image';
    }
    setState(() {
      _errors
        ..clear()
        ..addAll(errors);
    });
    if (errors.isNotEmpty) return;
    Navigator.pop(context, <String, Object?>{
      'key': key,
      'kind': _kind,
      'name': _name.text.trim(),
      'description': _desc.text.trim(),
      'rarity': _rarity,
      'unlockRule': _rule,
      'pricePoints': _rule == 'points' ? points : null,
      'priceSparks': _rule == 'sparks' ? sparks : null,
      'minLevel': _rule == 'xp_level' ? level : null,
      'trophyCode': _rule == 'trophy' ? _trophy : null,
      'seasonTag': _rule == 'season_pass' ? _season.text.trim() : null,
      'collection': _kind == 'avatar' ? _collection : null,
      'artworkUrl': art.isEmpty ? null : art,
      'palette': cols,
      'sortOrder': _int(_order) ?? 0,
      'active': _active,
    });
  }

  Widget _dropdown<T>({
    required Key key,
    required String label,
    required T value,
    required Map<T, String> options,
    required ValueChanged<T> onChanged,
    bool enabled = true,
  }) => DropdownButtonFormField<T>(
    key: key,
    isExpanded: true,
    initialValue: value,
    decoration: InputDecoration(labelText: label),
    items: [
      for (final e in options.entries)
        DropdownMenuItem(value: e.key, child: Text(e.value)),
    ],
    onChanged: enabled ? (v) => onChanged(v as T) : null,
  );

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 600;
    final previewColours = [
      for (final c in _palette.text.split(RegExp(r'[,\s]+'))) ?_hex(c),
    ];
    final preview = {
      'key': _key.text.trim(),
      'kind': _kind,
      'name': _name.text.trim(),
      'palette': [for (final c in _palette.text.split(RegExp(r'[,\s]+'))) c],
      'artworkUrl': _art.text.trim().startsWith('https://')
          ? _art.text.trim()
          : null,
    };
    return Dialog(
      insetPadding: narrow
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
      shape: narrow
          ? const RoundedRectangleBorder()
          : RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(HmRadius.lg),
            ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 640,
          maxHeight: narrow ? double.infinity : 760,
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: Text(_editing ? 'Edit item' : 'Add item'),
            actions: [
              IconButton(
                tooltip: 'Close',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(HmSpace.xl),
            children: [
              Row(
                children: [
                  _Swatch(item: preview),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      previewColours.length >= 2 ||
                              preview['artworkUrl'] != null ||
                              _kind == 'avatar'
                          ? 'Preview of how it looks'
                          : 'Add two colours or artwork to see a preview',
                      style: const TextStyle(color: DeskColors.muted),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('cosmetic-key'),
                controller: _key,
                enabled: !_editing,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Key',
                  helperText:
                      'Never changes once saved, for example frame_neem_leaf',
                  errorText: _errors['key'],
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('cosmetic-name'),
                controller: _name,
                maxLength: 60,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Name',
                  errorText: _errors['name'],
                ),
              ),
              TextField(
                key: const Key('cosmetic-desc'),
                controller: _desc,
                maxLength: 200,
                decoration: const InputDecoration(
                  labelText: 'Short description',
                ),
              ),
              const SizedBox(height: 8),
              _dropdown<String>(
                key: const Key('cosmetic-kind'),
                label: 'Kind',
                value: _kind,
                options: _kinds,
                enabled: !_editing,
                onChanged: (v) => setState(() => _kind = v),
              ),
              const SizedBox(height: 12),
              _dropdown<String>(
                key: const Key('cosmetic-rarity'),
                label: 'Rarity',
                value: _rarity,
                options: _rarities,
                onChanged: (v) => setState(() => _rarity = v),
              ),
              if (_kind == 'avatar') ...[
                const SizedBox(height: 12),
                _dropdown<String>(
                  key: const Key('cosmetic-collection'),
                  label: 'Group',
                  value: _collection,
                  options: const {'female': 'Female', 'male': 'Male'},
                  onChanged: (v) => setState(() => _collection = v),
                ),
              ],
              const SizedBox(height: 12),
              _dropdown<String>(
                key: const Key('cosmetic-rule'),
                label: 'How learners get it',
                value: _rule,
                options: _rules,
                onChanged: (v) => setState(() => _rule = v),
              ),
              if (_rule == 'points') ...[
                const SizedBox(height: 12),
                TextField(
                  key: const Key('cosmetic-price-points'),
                  controller: _pricePoints,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Price in Points',
                    errorText: _errors['points'],
                  ),
                ),
              ],
              if (_rule == 'sparks') ...[
                const SizedBox(height: 12),
                TextField(
                  key: const Key('cosmetic-price-sparks'),
                  controller: _priceSparks,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Price in Sparks',
                    helperText:
                        'Sparks are bought with money. Setting a price here changes nothing about the Sparks packs.',
                    errorText: _errors['sparks'],
                  ),
                ),
              ],
              if (_rule == 'xp_level') ...[
                const SizedBox(height: 12),
                TextField(
                  key: const Key('cosmetic-level'),
                  controller: _level,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Level needed',
                    errorText: _errors['level'],
                  ),
                ),
              ],
              if (_rule == 'trophy') ...[
                const SizedBox(height: 12),
                _dropdown<String>(
                  key: const Key('cosmetic-trophy'),
                  label: 'Trophy needed',
                  value: _trophies.containsKey(_trophy)
                      ? _trophy
                      : 'first_lamp',
                  options: _trophies,
                  onChanged: (v) => setState(() => _trophy = v),
                ),
              ],
              if (_rule == 'season_pass') ...[
                const SizedBox(height: 12),
                TextField(
                  key: const Key('cosmetic-season'),
                  controller: _season,
                  decoration: InputDecoration(
                    labelText: 'Season tag',
                    helperText:
                        'Locked in the Store until a Season Pass opens.',
                    errorText: _errors['season'],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              TextField(
                key: const Key('cosmetic-palette'),
                controller: _palette,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Colours',
                  helperText: 'Two to four, like #F59E0B, #FFD36E',
                  errorText: _errors['palette'],
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('cosmetic-art'),
                controller: _art,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Artwork link (optional)',
                  helperText:
                      'Upload below, or paste an https link from Cloudinary or Supabase Storage.',
                  errorText: _errors['art'] ?? _uploadError,
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: DeskButton(
                  key: const Key('cosmetic-upload'),
                  label: 'Upload image',
                  icon: Icons.upload_rounded,
                  primary: false,
                  busy: _uploading,
                  onPressed: _uploading ? null : _upload,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('cosmetic-order'),
                controller: _order,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Sort order',
                  helperText: 'Lower numbers come first.',
                ),
              ),
              SwitchListTile(
                key: const Key('cosmetic-active-switch'),
                contentPadding: EdgeInsets.zero,
                title: const Text('Shown in the Store'),
                value: _active,
                onChanged: (v) => setState(() => _active = v),
              ),
            ],
          ),
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.all(HmSpace.lg),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                DeskButton(
                  key: const Key('cosmetic-save'),
                  label: 'Save item',
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------------------------------- Sparks

final _overviewProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(sparksSkinsApiProvider).overview(),
);

final _packsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((
  ref,
) async {
  final json = await ref.watch(sparksSkinsApiProvider).products();
  return [
    for (final p in (json['items'] as List? ?? const []))
      if (p is Map && p['kind'] == 'sparks') p.cast<String, dynamic>(),
  ];
});

class _SparksTab extends ConsumerStatefulWidget {
  const _SparksTab({required this.canSeePacks});
  final bool canSeePacks;

  @override
  ConsumerState<_SparksTab> createState() => _SparksTabState();
}

class _SparksTabState extends ConsumerState<_SparksTab> {
  final _who = TextEditingController();
  Map<String, dynamic>? _ledger;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _who.dispose();
    super.dispose();
  }

  Future<void> _lookup() async {
    final raw = _who.text.trim();
    if (raw.isEmpty) {
      setState(() => _error = 'Type a user id or an email address.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final isEmail = raw.contains('@');
      final out = await ref
          .read(sparksSkinsApiProvider)
          .ledger(userId: isEmail ? null : raw, email: isEmail ? raw : null);
      if (mounted) setState(() => _ledger = out);
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _ledger = null;
          _error = e is HmApiException && e.code == 'NOT_FOUND'
              ? 'No learner matches that id or email.'
              : _err(e);
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final overview = ref.watch(_overviewProvider);
    final o = overview.value;
    String n(String k) => o == null ? '-' : '${o[k]}';
    final last = (o?['last30Days'] as Map?) ?? const {};
    return DeskPage(
      title: 'Sparks',
      subtitle:
          'Read-only. Sparks are only ever bought, and only spent on cosmetics. Nothing here can add, remove or move Sparks.',
      pic: HmPic.meyThink,
      onRefresh: () async {
        ref.invalidate(_overviewProvider);
        ref.invalidate(_packsProvider);
      },
      stats: [
        DeskStat(
          label: 'Sold, all time',
          value: n('sold'),
          icon: Icons.shopping_bag_outlined,
        ),
        DeskStat(
          label: 'Spent on cosmetics',
          value: n('spent'),
          icon: Icons.palette_outlined,
        ),
        DeskStat(
          label: 'Taken back after refunds',
          value: n('reversed'),
          icon: Icons.undo_rounded,
        ),
        DeskStat(
          label: 'Held by learners now',
          value: n('outstanding'),
          icon: Icons.account_balance_wallet_outlined,
          sub: o == null ? null : '${o['holders']} learners',
        ),
      ],
      children: [
        overview.when(
          loading: () => const DeskLoading(),
          error: (e, _) => DeskState.error(
            message: _err(e),
            onAction: () => ref.invalidate(_overviewProvider),
          ),
          data: (d) => DeskGrid(
            children: [
              DeskCard(
                title: 'Last 30 days',
                child: Text(
                  'Sold ${last['sold'] ?? 0} Sparks, spent ${last['spent'] ?? 0}.',
                  key: const Key('sparks-last-30'),
                  style: const TextStyle(color: DeskColors.text),
                ),
              ),
              DeskCard(
                title: 'Most bought with Sparks',
                child: ((d['topItems'] as List?) ?? const []).isEmpty
                    ? const Text(
                        'Nothing has been bought with Sparks yet.',
                        style: TextStyle(color: DeskColors.muted),
                      )
                    : Column(
                        children: [
                          for (final t
                              in (d['topItems'] as List)
                                  .whereType<Map<String, dynamic>>())
                            DeskRow(
                              title: '${t['name']}',
                              subtitle: '${t['buyers']} buyers',
                              trailing: '${t['sparksSpent']} Sparks',
                            ),
                        ],
                      ),
              ),
            ],
          ),
        ),
        if (widget.canSeePacks) _packs(),
        DeskCard(
          title: 'Look up one learner',
          subtitle:
              'For support. Type a user id or an email. Every lookup is written to the audit log.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                key: const Key('sparks-who'),
                controller: _who,
                keyboardType: TextInputType.emailAddress,
                onSubmitted: (_) => _lookup(),
                decoration: InputDecoration(
                  labelText: 'User id or email',
                  errorText: _error,
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: DeskButton(
                  key: const Key('sparks-lookup'),
                  label: 'Show ledger',
                  icon: Icons.search_rounded,
                  busy: _busy,
                  onPressed: _busy ? null : _lookup,
                ),
              ),
              if (_ledger case final l?) ...[
                const SizedBox(height: 16),
                Text(
                  '${l['nickname'] ?? 'No name'} · balance ${l['balance']} Sparks',
                  key: const Key('sparks-balance'),
                  style: const TextStyle(
                    color: DeskColors.text,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                if (((l['entries'] as List?) ?? const []).isEmpty)
                  const Text(
                    'No Sparks entries for this learner.',
                    style: TextStyle(color: DeskColors.muted),
                  )
                else
                  for (final e
                      in (l['entries'] as List)
                          .whereType<Map<String, dynamic>>())
                    DeskRow(
                      title:
                          '${(e['delta'] as num) > 0 ? '+' : ''}${e['delta']} Sparks · ${e['source']}',
                      subtitle: '${e['reference']}',
                      trailing: deskIst('${e['at']}'),
                    ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _packs() => Consumer(
    builder: (context, ref, _) {
      final packs = ref.watch(_packsProvider);
      return DeskCard(
        title: 'Sparks packs',
        subtitle: 'Prices and switches are edited in Finance.',
        child: packs.when(
          loading: () => const DeskLoading(),
          error: (e, _) => DeskState.error(
            message: _err(e),
            onAction: () => ref.invalidate(_packsProvider),
          ),
          data: (rows) => rows.isEmpty
              ? const Text(
                  'No Sparks packs are set up.',
                  style: TextStyle(color: DeskColors.muted),
                )
              : Column(
                  children: [
                    for (final p in rows)
                      DeskRow(
                        key: Key('pack-${p['id']}'),
                        title: '${p['title']}',
                        subtitle:
                            '${p['sparks']} Sparks · ${_rupees((p['pricePaise'] as num).toInt())}',
                        chip: p['active'] == true
                            ? null
                            : const DeskChip('Off', color: DeskColors.muted),
                      ),
                  ],
                ),
        ),
      );
    },
  );
}

String _rupees(int paise) {
  final r = paise ~/ 100;
  final p = paise % 100;
  return p == 0 ? '₹$r' : '₹$r.${p.toString().padLeft(2, '0')}';
}
