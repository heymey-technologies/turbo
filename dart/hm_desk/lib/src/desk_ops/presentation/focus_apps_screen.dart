// Distracting apps list for Focus blocking (CLAUDE.md 10a, item 10). Ops and Admin add, edit, hide and remove
// entries; the learner's app sorts installed apps by this list. Every change is audited on the server.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../home/presentation/desk_ui.dart';

const focusAppCategories = {
  'social': 'Social',
  'games': 'Games',
  'video': 'Video',
  'shopping': 'Shopping',
  'chat': 'Chat',
};

/// The Desk calls for this screen. Overridden in tests.
typedef FocusAppsDeskApi = ({
  Future<List<Map<String, dynamic>>> Function() list,
  Future<void> Function(Map<String, Object?> entry) save,
  Future<void> Function(String packageName) remove,
});

final focusAppsDeskApiProvider = Provider<FocusAppsDeskApi>((ref) {
  final api = ref.watch(hmApiProvider);
  return (
    list: api.deskDistractingApps,
    save: (e) => api.saveDistractingApp(
      packageName: '${e['packageName']}',
      name: '${e['name']}',
      category: '${e['category']}',
      defaultBlocked: e['defaultBlocked'] == true,
      active: e['active'] as bool?,
    ),
    remove: api.removeDistractingApp,
  );
});

final focusAppsDeskProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>(
      (ref) => ref.watch(focusAppsDeskApiProvider).list(),
    );

String _err(Object e) => e is HmApiException
    ? e.message
    : 'The change did not save. Check your connection and try again.';

final _packagePattern = RegExp(r'^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+)+$');

class FocusAppsDeskScreen extends ConsumerStatefulWidget {
  const FocusAppsDeskScreen({super.key});
  @override
  ConsumerState<FocusAppsDeskScreen> createState() =>
      _FocusAppsDeskScreenState();
}

class _FocusAppsDeskScreenState extends ConsumerState<FocusAppsDeskScreen> {
  String _q = '';

  Future<void> _run(Future<void> Function() call, String done) async {
    final messenger = HmToast.of(context);
    try {
      await call();
      ref.invalidate(focusAppsDeskProvider);
      messenger.success(done);
    } on Object catch (e) {
      messenger.show(_err(e), kind: HmToastKind.error);
    }
  }

  Future<void> _edit([Map<String, dynamic>? entry]) async {
    final out = await showDialog<Map<String, Object?>>(
      context: context,
      builder: (_) => _EntryDialog(entry: entry),
    );
    if (out == null || !mounted) return;
    await _run(
      () => ref.read(focusAppsDeskApiProvider).save(out),
      entry == null ? 'Added ${out['name']}' : 'Saved ${out['name']}',
    );
  }

  Future<void> _remove(Map<String, dynamic> e) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => HmDialog(
        title: Text('Remove ${e['name']}?'),
        content: const Text(
          'Learners will see this app under its Android category, or Other, from their next refresh.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep'),
          ),
          FilledButton(
            key: const Key('focus-app-remove-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await _run(
      () => ref.read(focusAppsDeskApiProvider).remove('${e['packageName']}'),
      'Removed ${e['name']}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = ref.watch(focusAppsDeskProvider);
    final rows = list.value ?? const <Map<String, dynamic>>[];
    final q = _q.trim().toLowerCase();
    final shown = [
      for (final r in rows)
        if (q.isEmpty ||
            '${r['name']} ${r['packageName']}'.toLowerCase().contains(q))
          r,
    ];
    final active = rows.where((r) => r['active'] == true).length;
    return DeskPage(
      title: 'Distracting apps',
      subtitle:
          'The app sorts learners\' installed apps by this list and blocks the marked ones by default. '
          'Phone, messages, maps, banking and HeyMey can never be added.',
      pic: HmPic.meyThink,
      onRefresh: () async => ref.invalidate(focusAppsDeskProvider),
      actions: [
        DeskButton(
          key: const Key('focus-app-add'),
          label: 'Add app',
          icon: Icons.add_rounded,
          onPressed: () => _edit(),
        ),
      ],
      stats: [
        DeskStat(
          label: 'Listed',
          value: '${rows.length}',
          icon: Icons.list_alt_rounded,
        ),
        DeskStat(
          label: 'Shown to learners',
          value: '$active',
          icon: Icons.visibility_outlined,
        ),
        DeskStat(
          label: 'Blocked by default',
          icon: Icons.block_rounded,
          value:
              '${rows.where((r) => r['active'] == true && r['defaultBlocked'] == true).length}',
        ),
      ],
      children: [
        list.when(
          loading: () => const DeskLoading(),
          error: (e, _) => DeskState.error(
            message: _err(e),
            onAction: () => ref.invalidate(focusAppsDeskProvider),
          ),
          data: (_) => DeskCard(
            title: 'Apps',
            subtitle:
                'Changes reach phones within an hour. Every change is in the audit log.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  key: const Key('focus-app-search'),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search_rounded),
                    labelText: 'Search by name or package',
                  ),
                  onChanged: (v) => setState(() => _q = v),
                ),
                const SizedBox(height: HmSpace.md),
                if (rows.isEmpty)
                  const DeskState(
                    message:
                        'The list is empty. Learners\' apps are sorted by Android\'s own categories until you add some.',
                  )
                else if (shown.isEmpty)
                  Text('Nothing matches "${_q.trim()}".')
                else
                  for (final r in shown)
                    Row(
                      children: [
                        Expanded(
                          child: DeskRow(
                            key: Key('focus-app-${r['packageName']}'),
                            title: '${r['name']}',
                            subtitle:
                                '${r['packageName']} · ${focusAppCategories[r['category']] ?? r['category']} · '
                                '${r['defaultBlocked'] == true ? 'blocked by default' : 'open by default'}',
                            chip: r['active'] == true
                                ? null
                                : const DeskChip(
                                    'Hidden',
                                    color: DeskColors.muted,
                                  ),
                            onTap: () => _edit(r),
                          ),
                        ),
                        IconButton(
                          key: Key('focus-app-remove-${r['packageName']}'),
                          tooltip: 'Remove ${r['name']}',
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: () => _remove(r),
                        ),
                      ],
                    ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _EntryDialog extends StatefulWidget {
  const _EntryDialog({this.entry});
  final Map<String, dynamic>? entry;
  @override
  State<_EntryDialog> createState() => _EntryDialogState();
}

class _EntryDialogState extends State<_EntryDialog> {
  late final _package = TextEditingController(
    text: '${widget.entry?['packageName'] ?? ''}',
  );
  late final _name = TextEditingController(
    text: '${widget.entry?['name'] ?? ''}',
  );
  late String _category = '${widget.entry?['category'] ?? 'social'}';
  late bool _blocked = widget.entry?['defaultBlocked'] as bool? ?? true;
  late bool _active = widget.entry?['active'] as bool? ?? true;
  String? _packageError;
  String? _nameError;

  @override
  void dispose() {
    _package.dispose();
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final pkg = _package.text.trim();
    final name = _name.text.trim();
    setState(() {
      _packageError = _packagePattern.hasMatch(pkg)
          ? null
          : 'Use the Android package name, for example com.example.app';
      _nameError = name.isEmpty ? 'Type the app name learners see' : null;
    });
    if (_packageError != null || _nameError != null) return;
    Navigator.pop(context, {
      'packageName': pkg,
      'name': name,
      'category': _category,
      'defaultBlocked': _blocked,
      'active': _active,
    });
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.entry != null;
    return HmDialog(
      title: Text(editing ? 'Edit app' : 'Add app'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const Key('focus-app-package'),
              controller: _package,
              enabled: !editing,
              decoration: InputDecoration(
                labelText: 'Package name',
                errorText: _packageError,
              ),
            ),
            const SizedBox(height: HmSpace.md),
            TextField(
              key: const Key('focus-app-name'),
              controller: _name,
              maxLength: 80,
              decoration: InputDecoration(
                labelText: 'App name',
                errorText: _nameError,
              ),
            ),
            DropdownButtonFormField<String>(
              key: const Key('focus-app-category'),
              initialValue: focusAppCategories.containsKey(_category)
                  ? _category
                  : 'social',
              decoration: const InputDecoration(labelText: 'Category'),
              items: [
                for (final e in focusAppCategories.entries)
                  DropdownMenuItem(value: e.key, child: Text(e.value)),
              ],
              onChanged: (v) => setState(() => _category = v ?? _category),
            ),
            SwitchListTile(
              key: const Key('focus-app-default'),
              contentPadding: EdgeInsets.zero,
              title: const Text('Blocked by default'),
              subtitle: const Text('Learners can still change it.'),
              value: _blocked,
              onChanged: (v) => setState(() => _blocked = v),
            ),
            SwitchListTile(
              key: const Key('focus-app-active'),
              contentPadding: EdgeInsets.zero,
              title: const Text('Shown to learners'),
              value: _active,
              onChanged: (v) => setState(() => _active = v),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('focus-app-save'),
          onPressed: _submit,
          child: Text(editing ? 'Save changes' : 'Add app'),
        ),
      ],
    );
  }
}
