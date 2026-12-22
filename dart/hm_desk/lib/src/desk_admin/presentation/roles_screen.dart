// Role definitions (r22): an Admin edits what each role may do. The server checks the permission on every call; hiding a
// control here is never security. Admin holds every permission and is not edited, so Desk can never lock itself out.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../home/presentation/desk_ui.dart';

final roleMatrixProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(hmApiProvider).roleMatrix(),
);

const _roleNames = {
  'SUPPORT_AGENT': 'Support agent',
  'MODERATOR': 'Moderator',
  'REVIEWER': 'Content reviewer',
  'PUBLISHER': 'Publisher',
  'CREATOR': 'Content editor',
  'OPS': 'Ops',
  'FINANCE': 'Finance',
  'INSTITUTION_ADMIN': 'Institution admin',
  'ADMIN': 'Admin',
};

String _err(Object e) =>
    e is HmApiException ? e.message : 'Something went wrong. Please try again.';

class RolesScreen extends ConsumerStatefulWidget {
  const RolesScreen({super.key});
  @override
  ConsumerState<RolesScreen> createState() => _RolesScreenState();
}

class _RolesScreenState extends ConsumerState<RolesScreen> {
  String _role = 'OPS';
  Set<String>? _draft;
  bool _busy = false;

  Future<void> _save(Set<String> perms) async {
    final messenger = HmToast.of(context);
    setState(() => _busy = true);
    try {
      await ref
          .read(hmApiProvider)
          .setRolePermissions(_role, perms.toList()..sort());
      ref.invalidate(roleMatrixProvider);
      if (mounted) setState(() => _draft = null);
      messenger.success('Saved. The change is in the audit log.');
    } on Object catch (e) {
      messenger.show(_err(e), kind: HmToastKind.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(roleMatrixProvider);
    return DeskPage(
      title: 'Role definitions',
      subtitle:
          'What each role may do in Desk. Changes apply at once and are written to the audit log with before and after. Admin always holds everything.',
      pic: HmPic.meyReading,
      onRefresh: () async => ref.invalidate(roleMatrixProvider),
      children: [
        data.when(
          loading: () => const DeskLoading(),
          error: (e, _) => DeskState.error(
            message: _err(e),
            onAction: () => ref.invalidate(roleMatrixProvider),
          ),
          data: (m) {
            final roles = [
              for (final r in (m['roles'] as List? ?? const []))
                if (r is Map) r.cast<String, dynamic>(),
            ];
            final defs = [
              for (final p in (m['permissions'] as List? ?? const []))
                if (p is Map) p.cast<String, dynamic>(),
            ];
            final current = {
              for (final x
                  in ((roles
                              .where((r) => r['role'] == _role)
                              .firstOrNull?['permissions']
                          as List?) ??
                      const []))
                '$x',
            };
            final perms = _draft ?? current;
            final locked = _role == 'ADMIN';
            final groups = <String, List<Map<String, dynamic>>>{};
            for (final d in defs) {
              groups.putIfAbsent('${d['group']}', () => []).add(d);
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final r in _roleNames.entries)
                      ChoiceChip(
                        key: Key('role-${r.key}'),
                        label: Text(r.value),
                        selected: _role == r.key,
                        onSelected: (_) => setState(() {
                          _role = r.key;
                          _draft = null;
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                DeskCard(
                  title: _roleNames[_role],
                  subtitle: locked
                      ? 'Admin holds every permission and cannot be edited.'
                      : '${perms.length} of ${defs.length} permissions',
                  child: Column(
                    children: [
                      for (final g in groups.entries) ...[
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Text(
                              g.key,
                              style: const TextStyle(
                                color: DeskColors.muted,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                        for (final d in g.value)
                          SwitchListTile(
                            key: Key('perm-${d['key']}'),
                            contentPadding: EdgeInsets.zero,
                            title: Text('${d['label']}'),
                            value: perms.contains('${d['key']}'),
                            onChanged: locked || _busy
                                ? null
                                : (v) => setState(() {
                                    final next = {...perms};
                                    v
                                        ? next.add('${d['key']}')
                                        : next.remove('${d['key']}');
                                    _draft = next;
                                  }),
                          ),
                      ],
                      if (!locked && _draft != null) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            DeskButton(
                              key: const Key('roles-save'),
                              label: 'Save changes',
                              busy: _busy,
                              onPressed: _busy
                                  ? null
                                  : () => unawaited(_save(_draft!)),
                            ),
                            const SizedBox(width: 8),
                            DeskButton(
                              label: 'Discard',
                              primary: false,
                              onPressed: () => setState(() => _draft = null),
                            ),
                          ],
                        ),
                      ],
                    ],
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
